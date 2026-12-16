<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\FindsOwnApplication;
use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class CertificateController extends Controller
{
    use FindsOwnApplication;

    /** Data sertifikat adopsi. Hanya setelah serah terima selesai (Completed). */
    public function show(Request $request, int $id): JsonResponse
    {
        $app = $this->ownApplication($request, $id, ['pet.shelter', 'user']);
        abort_unless($app->completed_at !== null, 403, 'The adoption certificate is issued after the handover is complete.');

        return response()->json(['data' => [
            'certificate_number' => $app->certificate_number,
            'issued_at' => $app->completed_at->toIso8601String(),
            'application_reference' => $app->reference,
            'adopter_name' => $app->answers['personal']['full_name'] ?? $app->user->name,
            'pet' => [
                'name' => $app->pet->name,
                'species' => $app->pet->species,
                'breed' => $app->pet->breed,
                'gender' => $app->pet->gender,
                'age_months' => $app->pet->age_months,
            ],
            'shelter' => $app->pet->shelter->name,
            'note' => 'This certificate is a keepsake of your adoption, not a proof of ownership.',
        ]]);
    }
}
