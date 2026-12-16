<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Rules\Password;

class StoreApplicationRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {

        return [
            'pet_id' => ['required', 'integer', 'exists:pets,id'],
            'contact_method' => ['required', Rule::in(['whatsapp', 'phone', 'email'])],

            // Tahap 1 - Data adopter
            'answers.personal.full_name' => ['required', 'string', 'max:120'],
            'answers.personal.age' => ['required', 'integer', 'min:17', 'max:100'],
            'answers.personal.phone' => ['required', 'string', 'max:32'],
            'answers.personal.email' => ['required', 'email', 'max:190'],
            'answers.personal.address' => ['required', 'string', 'max:500'],
            'answers.personal.city' => ['required', 'string', 'max:120'],

            // Tahap 2 - Kondisi tempat tinggal
            'answers.living.home_type' => ['required', 'string', 'max:120'],
            'answers.living.tenure' => ['required', 'string', 'max:120'],
            'answers.living.landlord_allows' => ['nullable', 'string', 'max:120'],
            'answers.living.household_agrees' => ['required', 'string', 'max:120'],
            'answers.living.other_pets' => ['required', 'string', 'max:120'],

            // Tahap 3 - Pengalaman dan perawatan
            'answers.experience.experience' => ['required', 'string', 'max:120'],
            'answers.experience.time_alone' => ['required', 'string', 'max:120'],
            'answers.experience.travel_plan' => ['required', 'string', 'max:120'],
            'answers.experience.care_costs' => ['required', 'string', 'max:120'],
            'answers.experience.reason' => ['required', 'string', 'max:1000'],

            // Tahap 4 - Kesiapan finansial dan komitmen
            // Tiga kotak persetujuan di langkah 4 formulir.
            'commitments.information_true' => ['required', 'accepted'],
            'commitments.home_visit_ok' => ['required', 'accepted'],
            'commitments.no_guarantee_ack' => ['required', 'accepted'],
        ];
    }
}
