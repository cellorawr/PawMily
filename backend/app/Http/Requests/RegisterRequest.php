<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Rules\Password;

class RegisterRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {

        return [
            'name' => ['required', 'string', 'max:120'],
            'email' => ['required', 'email', 'max:190', 'unique:users,email'],
            'phone' => ['required', 'string', 'regex:/^\+?[0-9\s\-]{8,18}$/'],
            'password' => ['required', 'confirmed', Password::min(8)->letters()->numbers()],
            // Komitmen adopsi wajib disetujui (blueprint 4.3).
            'commitment' => ['required', 'accepted'],
        ];
    }
}
