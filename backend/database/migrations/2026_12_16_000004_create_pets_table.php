<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('pets', function (Blueprint $table) {
            $table->id();
            $table->string('slug')->unique();
            $table->foreignId('shelter_id')->constrained()->cascadeOnDelete();
            $table->foreignId('clinic_id')->nullable()->constrained()->nullOnDelete(); // klinik/vet mitra pengambilan
            $table->string('name');
            $table->string('species', 8);           // dog | cat
            $table->string('breed');
            $table->string('gender', 8);            // male | female
            $table->unsignedSmallInteger('age_months');
            $table->string('size', 8)->default('medium'); // small | medium | large
            $table->string('location')->nullable();
            $table->text('summary')->nullable();
            $table->string('photo_path')->nullable();     // Laravel Storage (disk public)
            $table->string('status', 16)->default('available')->index();       // PetStatus
            $table->string('listing_status', 24)->default('published')->index(); // blueprint 6.4
            $table->boolean('health_verified')->default(false);
            $table->text('vet_assessment')->nullable();
            // Atribut Find My Match.
            $table->string('temperament', 16)->default('calm');
            $table->unsignedTinyInteger('energy')->default(1);
            $table->unsignedTinyInteger('company_need')->default(1);
            $table->unsignedTinyInteger('grooming')->default(1);
            $table->unsignedTinyInteger('special_care')->default(0);
            $table->unsignedTinyInteger('monthly_cost')->default(1);
            $table->unsignedTinyInteger('experience_needed')->default(0);
            $table->unsignedTinyInteger('shedding')->default(1);
            $table->unsignedTinyInteger('noise')->default(0);
            $table->timestamps();
            $table->index(['species', 'status']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('pets');
    }
};
