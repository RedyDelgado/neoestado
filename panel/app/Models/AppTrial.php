<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str;

/** Correos que ya usaron su prueba gratis (solo la huella: queda aunque la cuenta se elimine). */
class AppTrial extends Model
{
    protected $fillable = ['email_hash'];

    /** Marca la prueba como usada; false si ese correo ya la había usado. */
    public static function claim(string $email): bool
    {
        return self::firstOrCreate(['email_hash' => self::hash($email)])->wasRecentlyCreated;
    }

    /** ana.perez+algo@gmail.com y anaperez@gmail.com son el mismo buzón: cuentan como un solo correo. */
    private static function hash(string $email): string
    {
        [$user, $domain] = explode('@', Str::lower(trim($email)), 2) + [1 => ''];
        $user = Str::before($user, '+');
        if (in_array($domain, ['gmail.com', 'googlemail.com'], true)) {
            $user = str_replace('.', '', $user);
            $domain = 'gmail.com';
        }

        return hash_hmac('sha256', $user.'@'.$domain, (string) config('app.key'));
    }
}
