<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /** Registro desde la app con días de prueba gratis (una sola vez por correo). */
    public function up(): void
    {
        Schema::table('subscribers', function (Blueprint $table) {
            $table->date('trial_until')->nullable()->after('paid_until'); // último día de la prueba (null = no la tuvo)
        });

        Schema::table('app_login_codes', function (Blueprint $table) {
            $table->unsignedBigInteger('subscriber_id')->nullable()->change(); // null = aún se está registrando
            $table->string('name', 60)->nullable()->after('email');
        });

        // Queda aunque la cuenta se elimine, para no repetir la prueba. No guarda el correo, solo su huella.
        Schema::create('app_trials', function (Blueprint $table) {
            $table->id();
            $table->string('email_hash', 64)->unique();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('app_trials');
        DB::table('app_login_codes')->whereNull('subscriber_id')->delete();
        Schema::table('app_login_codes', function (Blueprint $table) {
            $table->dropColumn('name');
            $table->unsignedBigInteger('subscriber_id')->nullable(false)->change();
        });
        Schema::table('subscribers', function (Blueprint $table) {
            $table->dropColumn('trial_until');
        });
    }
};
