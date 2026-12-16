<?php

namespace App\Http\Requests\Admin;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Rules\Password;

class VerifyPaymentRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {

        return [
            'decision' => ['required', Rule::in(['paid', 'rejected'])],
            'amount_matched' => ['required', 'boolean'],
            'account_matched' => ['required', 'boolean'],
            'date_valid' => ['required', 'boolean'],
            'funds_received' => ['required', 'boolean'],
            'reason' => ['required_if:decision,rejected', 'nullable', 'string', 'max:1000'],
        ];
    }
}
