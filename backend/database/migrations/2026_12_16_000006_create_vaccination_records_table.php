<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('vaccination_records', function (Blueprint $table) {
            $table->id();
            $table->foreignId('pet_id')->constrained()->cascadeOnDelete();
            $table->foreignId('health_document_id')->nullable()->constrained()->nullOnDelete();
            $table->string('vaccine_name');
            $table->unsignedTinyInteger('dose_number')->default(1);
            $table->date('administered_on');
            $table->string('clinic')->nullable();
            $table->string('vet_name')->nullable();
            $table->date('next_due_on')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('vaccination_records');
    }
};
