<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('pets', function (Blueprint $table) {
            // photo_path (kartu kecil) sudah ada. Foto lain bersifat opsional.
            $table->string('featured_photo_path')->nullable()->after('photo_path'); // kartu besar & hero detail
            $table->string('card_photo_path')->nullable()->after('featured_photo_path'); // kartu persegi
            $table->string('hero_color', 9)->nullable()->after('card_photo_path'); // latar hero, mis. #D2C7B6
        });
    }

    public function down(): void
    {
        Schema::table('pets', function (Blueprint $table) {
            $table->dropColumn(['featured_photo_path', 'card_photo_path', 'hero_color']);
        });
    }
};
