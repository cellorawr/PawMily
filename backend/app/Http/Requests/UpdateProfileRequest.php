<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Rules\Password;

class UpdateProfileRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {

        $id = $this->user()->id;

        return [
            'name' => ['sometimes', 'required', 'string', 'max:120'],
            'username' => ['sometimes', 'nullable', 'string', 'min:3', 'max:30', 'alpha_dash', Rule::unique('users', 'username')->ignore($id)],
            'email' => ['sometimes', 'required', 'email', 'max:190', Rule::unique('users', 'email')->ignore($id)],
            'phone' => ['sometimes', 'nullable', 'string', 'regex:/^\+?[0-9\s\-]{8,18}$/'],
            'address' => ['sometimes', 'nullable', 'string', 'max:500'],
            'preferences' => ['sometimes', 'array'],
            'preferences.followup_reminders' => ['sometimes', 'boolean'],
            'remove_photo' => ['sometimes', 'boolean'],
            'photo' => ['sometimes', 'image', 'mimes:jpg,jpeg,png,webp', 'max:'.config('pawmily.max_upload_kb')],
        ];
    }
}
