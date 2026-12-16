<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('payments', function (Blueprint $table) {
            $table->id();
            $table->foreignId('adoption_application_id')->constrained()->cascadeOnDelete();
            $table->string('code')->unique();               // kode pembayaran unik (bukan Virtual Account)
            $table->unsignedBigInteger('amount');
            $table->string('bank_name')->nullable();
            $table->string('account_number', 64)->nullable();
            $table->string('account_holder')->nullable();
            $table->string('status', 24)->default('pending_payment')->index();
            $table->timestamp('issued_at');
            $table->timestamp('expires_at')->index();       // tenggat 24 jam, waktu server
            $table->timestamp('paid_at')->nullable();
            $table->text('reject_reason')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('payments');
    }
};
