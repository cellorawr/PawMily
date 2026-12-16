<?php

namespace App\Http\Controllers\Api;

use App\Enums\PetStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\HealthDocumentResource;
use App\Http\Resources\PetResource;
use App\Models\HealthDocument;
use App\Models\Pet;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class PetController extends Controller
{
    /** Katalog: hanya hewan Available yang sudah dipublikasikan. */
    public function index(Request $request)
    {
        $q = Pet::published()->with('shelter')->where('status', PetStatus::Available->value);

        if ($s = trim((string) $request->query('q'))) {
            $q->where(fn ($w) => $w->where('name', 'like', "%{$s}%")
                ->orWhere('breed', 'like', "%{$s}%")
                ->orWhere('location', 'like', "%{$s}%"));
        }
        foreach (['species', 'gender', 'size', 'temperament'] as $col) {
            if ($v = $request->query($col)) {
                $q->where($col, $v);
            }
        }
        if ($city = $request->query('city')) {
            $q->where('location', 'like', "%{$city}%");
        }
        match ($request->query('age_group')) {
            'baby' => $q->where('age_months', '<', 12),
            'young' => $q->whereBetween('age_months', [12, 35]),
            'adult' => $q->where('age_months', '>=', 36),
            default => null,
        };

        match ($request->query('sort')) {
            'oldest' => $q->orderBy('created_at'),
            'age_asc' => $q->orderBy('age_months'),
            'age_desc' => $q->orderByDesc('age_months'),
            'name' => $q->orderBy('name'),
            default => $q->latest('id'),
        };

        return PetResource::collection($q->paginate(min((int) $request->query('per_page', 20), 50)));
    }

    public function show(Pet $pet): PetResource
    {
        abort_unless($pet->listing_status === 'published', 404);

        return new PetResource($pet->load('shelter'));
    }

    /** Rincian kontribusi biaya aktual (bukan harga jual hewan). */
    public function costs(Pet $pet): JsonResponse
    {
        abort_unless($pet->listing_status === 'published', 404);

        $costs = $pet->costs()->orderBy('id')->get();
        $expenses = $costs->where('type', 'expense');
        $donation = (int) $costs->where('type', 'donation')->sum('amount');
        $subtotal = (int) $expenses->sum('amount');

        return response()->json(['data' => [
            'items' => $expenses->values()->map(fn ($c) => [
                'id' => $c->id,
                'name' => $c->name,
                'date_label' => $c->date_label,
                'amount' => $c->amount,
                'proof_document_id' => $c->health_document_id,
            ]),
            'subtotal' => $subtotal,
            'special_donation' => $donation,
            'total' => max(0, $subtotal - $donation),
            'updated_at' => optional($costs->max('updated_at'))->toIso8601String(),
            'note' => 'Based on actual care costs, not a purchase price. Pets are never sold on PawMily.',
        ]]);
    }

    /** Health Record: vaksinasi, dokumen, dan jadwal berikutnya. */
    public function healthRecord(Pet $pet): JsonResponse
    {
        abort_unless($pet->listing_status === 'published', 404);

        return response()->json(['data' => [
            'vaccinations' => $pet->vaccinationRecords()->orderBy('administered_on')->get()->map(fn ($v) => [
                'vaccine_name' => $v->vaccine_name,
                'dose_number' => $v->dose_number,
                'administered_on' => $v->administered_on?->toDateString(),
                'clinic' => $v->clinic,
                'vet_name' => $v->vet_name,
                'next_due_on' => $v->next_due_on?->toDateString(),
            ]),
            'documents' => HealthDocumentResource::collection($pet->healthDocuments()->orderBy('issued_on')->get()),
            'health_documents_reviewed' => $pet->health_verified,
            'vet_assessment' => $pet->vet_assessment,
            'disclaimer' => '"Document reviewed" means the record was checked by an admin. It does not guarantee '
                .'a complete vaccine series or that the pet is disease-free.',
        ]]);
    }

    public function documents(Pet $pet)
    {
        abort_unless($pet->listing_status === 'published', 404);

        return HealthDocumentResource::collection($pet->healthDocuments()->orderBy('issued_on')->get());
    }

    /** File dokumen kesehatan: akses terkontrol, hanya pengguna login. */
    public function documentFile(HealthDocument $document)
    {
        abort_unless($document->pet->listing_status === 'published', 404);
        abort_unless($document->file_path && Storage::disk('local')->exists($document->file_path), 404, 'File not found.');

        return Storage::disk('local')->response($document->file_path);
    }
}
