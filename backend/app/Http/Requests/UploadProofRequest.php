<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Rules\Password;

class UploadProofRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {

        return [
            'proof' => [
                'required', 'file', 'image', 'mimes:jpg,jpeg,png,webp',
                'max:'.config('pawmily.max_upload_kb'),
            ],
        ];
    }
}
