<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('adoption_applications', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('pet_id')->constrained()->cascadeOnDelete();
            $table->string('status', 24)->default('submitted')->index();
            $table->json('answers');                       // personal, living, experience
            $table->string('contact_method', 32)->nullable();
            $table->boolean('commitment_accepted')->default(false);
            $table->text('decision_note')->nullable();     // alasan keputusan / pembatalan
            $table->timestamp('decided_at')->nullable();
            $table->timestamp('completed_at')->nullable();
            $table->timestamp('cancelled_at')->nullable();
            $table->string('pickup_code')->nullable()->unique();
            $table->string('certificate_number')->nullable()->unique();
            $table->timestamps();
            $table->index(['pet_id', 'status']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('adoption_applications');
    }
};
