<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('followup_reports', function (Blueprint $table) {
            $table->id();
            $table->foreignId('adoption_application_id')->constrained()->cascadeOnDelete();
            $table->unsignedSmallInteger('day');             // 7 | 30 | 90
            $table->string('condition', 24);                 // healthy | needs_attention | see_vet
            $table->json('signs')->nullable();               // appetite & adjustment
            $table->text('notes')->nullable();
            $table->string('photo_path')->nullable();
            $table->timestamp('submitted_at');
            $table->timestamps();
            $table->unique(['adoption_application_id', 'day']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('followup_reports');
    }
};
