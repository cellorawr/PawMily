<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('shelters', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('type', 16)->default('shelter'); // shelter | rescuer
            $table->string('city')->nullable();
            $table->string('location')->nullable();
            $table->string('phone', 32)->nullable();
            $table->string('whatsapp', 32)->nullable();
            $table->boolean('verified')->default(false);          // shelter/rescuer terverifikasi
            $table->boolean('authority_checked')->default(false); // kewenangan penyerahan diperiksa
            // Rekening resmi penerima kontribusi (transfer manual).
            $table->string('bank_name')->nullable();
            $table->string('account_number', 64)->nullable();
            $table->string('account_holder')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('shelters');
    }
};
