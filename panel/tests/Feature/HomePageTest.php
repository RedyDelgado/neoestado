<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class HomePageTest extends TestCase
{
    use RefreshDatabase;

    public function test_guests_see_how_to_subscribe_with_the_limits_and_payment_number(): void
    {
        config(['panel.contact.phone' => '987 654 321', 'panel.price' => 5, 'panel.days' => 15]);

        $this->get('/')->assertOk()
            ->assertSee('¿Cómo me suscribo?')
            ->assertSee('987 654 321')
            ->assertSee('https://wa.me/51987654321', false)
            ->assertSee('Hasta '.config('panel.limits.keywords'))
            ->assertSee('S/ 5 cada 15 días', false);
    }

    public function test_public_pages_never_name_the_uniq(): void
    {
        foreach (['/', '/como-funciona', '/app', '/privacidad', '/terminos'] as $page) {
            $this->assertDoesNotMatchRegularExpression('/\buniq\b|quillabamba/i', $this->get($page)->assertOk()->getContent(), $page);
        }
    }

    public function test_without_a_payment_number_the_page_still_works_without_whatsapp(): void
    {
        config(['panel.contact.phone' => null]);

        $this->get('/como-funciona')->assertOk()->assertDontSee('wa.me', false);
    }

    public function test_admin_goes_from_the_root_to_the_panel_but_can_open_the_public_page(): void
    {
        $this->actingAs(User::factory()->create());

        $this->get('/')->assertRedirect(route('subscribers.index'));
        $this->get('/como-funciona')->assertOk();
    }
}
