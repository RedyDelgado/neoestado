<?php

namespace Tests\Feature;

use App\Mail\AppLoginCodeMail;
use App\Models\Subscriber;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Mail;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AppTrialTest extends TestCase
{
    use RefreshDatabase;

    private function register(string $email, string $name = 'Luz Quispe'): string
    {
        Mail::fake();
        $this->postJson('/api/app/register/code', ['email' => $email, 'name' => $name])->assertOk();
        $code = null;
        Mail::assertSent(AppLoginCodeMail::class, function (AppLoginCodeMail $mail) use (&$code) {
            $code = $mail->code;

            return true;
        });

        return $this->postJson('/api/app/login/verify', ['email' => $email, 'code' => $code])->assertOk()->json('token');
    }

    public function test_new_user_registers_and_gets_seven_free_days(): void
    {
        $token = $this->register('Luz@Example.com');

        $this->withToken($token)->getJson('/api/app/me')->assertOk()
            ->assertJsonPath('data.name', 'Luz Quispe')
            ->assertJsonPath('data.active', true)
            ->assertJsonPath('data.trial', true)
            ->assertJsonPath('data.days_left', 7);
        $this->assertSame(['luz@example.com'], Subscriber::sole()->emails);
        $this->assertSame(0, Subscriber::sole()->payments()->count());
    }

    public function test_the_account_is_only_created_with_the_right_code(): void
    {
        Mail::fake();
        $this->postJson('/api/app/register/code', ['email' => 'luz@example.com', 'name' => 'Luz'])->assertOk();
        $this->assertSame(0, Subscriber::count());
        $this->postJson('/api/app/register/code', ['email' => 'luz@example.com'])->assertUnprocessable();
    }

    public function test_the_bot_only_sees_the_new_user_after_choosing_what_to_search(): void
    {
        $this->register('luz@example.com');
        $subscriber = Subscriber::sole();
        $bot = User::factory()->create();
        Sanctum::actingAs($bot, ['bot']);
        $this->getJson('/api/bot/profiles')->assertOk()->assertJsonCount(0, 'data');

        Sanctum::actingAs($subscriber, ['app']);
        $this->putJson('/api/app/preferences', ['purchases' => ['enabled' => true, 'keywords' => ['cemento']], 'jobs' => ['enabled' => false]])->assertOk();

        Sanctum::actingAs($bot, ['bot']);
        $this->getJson('/api/bot/profiles?pending=1')->assertOk()->assertJsonCount(1, 'data')->assertJsonPath('data.0.palabras_clave', 'cemento');
    }

    public function test_registering_with_a_known_email_enters_that_account_without_extra_days(): void
    {
        $known = Subscriber::create(['name' => 'Ana', 'emails' => ['ana@example.com'], 'keywords' => ['cemento'], 'paid_until' => today()->subDay()]);

        $this->register('ana@example.com', 'Otra');

        $this->assertSame(1, Subscriber::count());
        $this->assertFalse($known->fresh()->isDeliverable());
    }

    public function test_the_trial_is_once_per_mailbox_even_after_deleting_the_account(): void
    {
        $token = $this->register('luz.quispe@gmail.com');
        $this->withToken($token)->deleteJson('/api/app/me')->assertNoContent();
        $this->assertSame(0, Subscriber::count());
        $this->assertDatabaseCount('personal_access_tokens', 0);
        $this->app['auth']->forgetGuards();

        $this->register('luzquispe+2@gmail.com');
        $this->assertNull(Subscriber::sole()->paid_until);
        $this->assertFalse(Subscriber::sole()->isDeliverable());
    }

    public function test_when_the_trial_ends_the_feed_says_so_and_a_payment_reactivates_it(): void
    {
        $this->register('luz@example.com');
        $this->travel(7)->days();
        $subscriber = Subscriber::sole();
        Sanctum::actingAs($subscriber, ['app']);
        $this->getJson('/api/app/feed')->assertOk();

        $this->travel(1)->days();
        $response = $this->getJson('/api/app/feed')->assertStatus(402)->assertJsonPath('account.trial', true);
        $this->assertStringContainsString('prueba gratis terminó', $response->json('message'));

        $subscriber->registerPayment(['method' => 'yape']);
        $this->getJson('/api/app/me')->assertJsonPath('data.active', true)->assertJsonPath('data.trial', false);
    }

    public function test_deleting_an_account_with_payments_keeps_them_without_personal_data(): void
    {
        $subscriber = Subscriber::create(['name' => 'Ana', 'emails' => ['ana@example.com'], 'keywords' => ['cemento']]);
        $subscriber->registerPayment(['method' => 'yape']);
        Sanctum::actingAs($subscriber, ['app']);

        $this->deleteJson('/api/app/me')->assertNoContent();

        $erased = $subscriber->fresh();
        $this->assertSame(1, $erased->payments()->count());
        $this->assertSame([], $erased->emails);
        $this->assertStringNotContainsString('Ana', $erased->name.$erased->state_key);
        $this->assertNull(Subscriber::findByEmail('ana@example.com'));
        $this->actingAs(User::factory()->create())->get('/subscribers')->assertOk();
    }

    public function test_google_registers_only_when_asked(): void
    {
        config(['panel.app.google_client_ids' => ['web-client']]);
        Http::fake(['oauth2.googleapis.com/*' => Http::response(['aud' => 'web-client', 'iss' => 'accounts.google.com', 'email' => 'luz@gmail.com', 'email_verified' => 'true', 'exp' => time() + 60])]);

        $this->postJson('/api/app/login/google', ['id_token' => 'x'])->assertNotFound()->assertJsonPath('can_register', true);
        $this->postJson('/api/app/login/google', ['id_token' => 'x', 'register' => true, 'name' => 'Luz'])
            ->assertOk()->assertJsonPath('account.trial', true);
    }

    public function test_repeated_or_odd_names_stay_unique_and_valid_for_the_bot(): void
    {
        $this->register('a@example.com', 'Luz [admin]');
        $this->register('b@example.com', 'Luz admin');

        $this->assertSame(['Luz admin', 'Luz admin (2)'], Subscriber::orderBy('id')->pluck('name')->all());
        $this->assertSame(2, Subscriber::distinct()->count('state_key'));
    }

    public function test_registration_can_be_closed(): void
    {
        config(['panel.trial_days' => 0]);

        $this->postJson('/api/app/register/code', ['email' => 'luz@example.com', 'name' => 'Luz'])
            ->assertNotFound()->assertJsonPath('can_register', false);
    }

    public function test_the_panel_marks_and_filters_the_trials(): void
    {
        $this->register('luz@example.com');
        Subscriber::create(['name' => 'Ana', 'emails' => ['ana@example.com'], 'keywords' => ['cemento'], 'paid_until' => today()->addDays(9)]);

        $this->actingAs(User::factory()->create())->get('/subscribers?estado=prueba')
            ->assertOk()->assertSee('luz@example.com')->assertDontSee('ana@example.com');
    }
}
