<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Rules\Password;

class FollowUpRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {

        return [
            'day' => ['required', 'integer', Rule::in(config('pawmily.follow_up_days'))],
            'condition' => ['required', Rule::in(['healthy', 'needs_attention', 'see_vet'])],
            'signs' => ['nullable', 'array'],
            'signs.*' => ['string', 'max:64'],
            'notes' => ['nullable', 'string', 'max:2000'],
            'photo' => ['nullable', 'image', 'mimes:jpg,jpeg,png,webp', 'max:'.config('pawmily.max_upload_kb')],
        ];
    }
}
