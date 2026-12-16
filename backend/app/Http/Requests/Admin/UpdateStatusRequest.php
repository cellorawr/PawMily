<?php

namespace App\Http\Requests\Admin;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Rules\Password;

class UpdateStatusRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {

        return [
            'status' => ['required', Rule::in(['under_review', 'interview', 'approved', 'rejected', 'cancelled'])],
            // Alasan wajib untuk penolakan / pembatalan (blueprint 4.10).
            'note' => ['required_if:status,rejected,cancelled', 'nullable', 'string', 'max:1000'],
        ];
    }
}
