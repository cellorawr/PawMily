<?php

namespace Database\Seeders;

use App\Models\AdoptionCost;
use App\Models\Article;
use App\Models\Clinic;
use App\Models\HealthDocument;
use App\Models\Pet;
use App\Models\Shelter;
use App\Models\User;
use App\Models\VaccinationRecord;
use Illuminate\Support\Facades\Storage;
use Illuminate\Database\Seeder;

/**
 * Data contoh. Ganti rekening, klinik, dan dokumen dengan data asli sebelum produksi.
 */
class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        User::updateOrCreate(['email' => 'admin@pawmily.test'], [
            'name' => 'PawMily Admin', 'username' => 'admin', 'password' => 'password', 'role' => 'admin',
        ]);
        User::updateOrCreate(['email' => 'adopter@pawmily.test'], [
            'name' => 'Demo Adopter', 'username' => 'demo_adopter', 'phone' => '+628123456789',
            'password' => 'password', 'role' => 'adopter', 'preferences' => ['followup_reminders' => true],
        ]);

        $shelter = Shelter::updateOrCreate(['name' => 'Happy Paws Shelter'], [
            'type' => 'shelter', 'city' => 'Surabaya', 'location' => 'Surabaya, Jawa Timur',
            'phone' => '+62 31 5550 100', 'verified' => true, 'authority_checked' => true,
            'bank_name' => 'BCA', 'account_number' => '8830124567', 'account_holder' => 'Happy Paws Shelter',
        ]);

        $clinic = Clinic::updateOrCreate(['name' => 'Klinik Hewan Surabaya'], [
            'address' => 'Jl. Raya Darmo No. 45, Surabaya', 'city' => 'Surabaya',
            'phone' => '+62 31 5550 142', 'hours' => 'Mon–Sat, 09:00–17:00',
        ]);

        $pets = json_decode(file_get_contents(database_path('data/pets.json')), true);
        $photoMap = json_decode(file_get_contents(database_path('data/pet-photos.json')), true);
        foreach ($pets as $i => $p) {
            $prof = $p['prof'];
            $species = in_array($p['type'], ['cat', 'kitten']) ? 'cat' : 'dog';
            $enum = fn (?string $v, string $d) => $v ? strtolower(substr(strrchr('.'.$v, '.'), 1)) : $d;

            $pet = Pet::updateOrCreate(['slug' => $p['slug']], [
                'shelter_id' => $shelter->id,
                'clinic_id' => $clinic->id,
                'name' => $p['name'],
                'species' => $species,
                'breed' => $p['breed'],
                'gender' => $p['gender'],
                'age_months' => (int) ($prof['ageMonths'] ?? 6),
                'size' => $enum($prof['size'] ?? null, 'medium'),
                'location' => $p['location'],
                'summary' => $p['summary'],
                'health_verified' => true,
                'vet_assessment' => 'Healthy and active at the last check-up.',
                'temperament' => $enum($prof['temperament'] ?? null, 'calm'),
                'energy' => (int) ($prof['energy'] ?? 1),
                'company_need' => (int) ($prof['companyNeed'] ?? 1),
                'grooming' => (int) ($prof['grooming'] ?? 1),
                'special_care' => (int) ($prof['specialCare'] ?? 0),
                'monthly_cost' => (int) ($prof['monthlyCost'] ?? 1),
                'experience_needed' => (int) ($prof['experienceNeeded'] ?? 0),
                'shedding' => (int) ($prof['shedding'] ?? 1),
                'noise' => (int) ($prof['noise'] ?? 0),
            ]);

            $this->seedPhotos($pet, $photoMap[$p['slug']] ?? []);

            // Dokumen kesehatan + riwayat vaksin.
            $vaccine = $species === 'dog' ? 'DHPPi' : 'F3 (Tricat)';
            $issued = now()->subMonths(2)->toDateString();
            $doc = HealthDocument::updateOrCreate(['pet_id' => $pet->id, 'kind' => 'vaccination'], [
                'name' => 'Vaccination Certificate', 'type' => 'Vaccination', 'issued_on' => $issued,
                'issuer' => $clinic->name, 'vet_name' => 'drh. Ayu Pratama', 'vaccine' => $vaccine,
                'dose_dates' => now()->subMonths(2)->format('j M Y'),
                'next_due' => now()->addMonth()->format('j M Y'), 'status' => 'document_reviewed',
            ]);
            HealthDocument::updateOrCreate(['pet_id' => $pet->id, 'kind' => 'checkup'], [
                'name' => 'Health Check-up', 'type' => 'Check-up', 'issued_on' => now()->subMonth()->toDateString(),
                'issuer' => $clinic->name, 'vet_name' => 'drh. Ayu Pratama',
                'findings' => 'Healthy and active. No signs of illness at the time of examination.',
                'status' => 'document_reviewed',
            ]);
            VaccinationRecord::updateOrCreate(['pet_id' => $pet->id, 'vaccine_name' => $vaccine, 'dose_number' => 1], [
                'health_document_id' => $doc->id, 'administered_on' => $issued, 'clinic' => $clinic->name,
                'vet_name' => 'drh. Ayu Pratama', 'next_due_on' => now()->addMonth()->toDateString(),
            ]);

            // Kontribusi biaya aktual: total = careCost atau rumus; dipecah per komponen.
            $total = (int) ($p['care'] ?? (300000 + (int) ($prof['monthlyCost'] ?? 1) * 150000));
            $round = fn (float $v) => (int) (round($v / 5000) * 5000);
            $vac = $round($total * 0.52);
            $chk = $round($total * 0.17);
            $dew = $round($total * 0.05);
            $food = $total - $vac - $chk - $dew;
            AdoptionCost::where('pet_id', $pet->id)->delete();
            foreach ([
                ['Vaccination', $vac, $doc->id], ['Health check-up', $chk, null],
                ['Deworming', $dew, null], ['Food & care', $food, null],
            ] as [$name, $amount, $docId]) {
                AdoptionCost::create([
                    'pet_id' => $pet->id, 'health_document_id' => $docId, 'type' => 'expense',
                    'name' => $name, 'amount' => $amount, 'date_label' => now()->subMonths(2)->format('M Y'),
                ]);
            }
        }

        foreach ([
            ['First week with your new cat', 'care', 'Settling in: a quiet room, a litter box, and patience.'],
            ['Understanding vaccine schedules', 'health', 'A plain-language guide. Always ask your vet.'],
            ['Preparing your home for a puppy', 'care', 'Safe spaces, routines, and the first vet visit.'],
        ] as [$title, $cat, $excerpt]) {
            Article::updateOrCreate(['title' => $title], [
                'category' => $cat, 'excerpt' => $excerpt, 'body' => $excerpt."\n\nSample content.",
                'author' => 'PawMily Team', 'published_at' => now(),
            ]);
        }
    }

    /**
     * Salin foto dari database/data/pet-photos/ ke Laravel Storage (disk public)
     * bila berkas ada. Taruh foto dari Flutter (assets/images/pets/*.webp) di folder itu.
     */
    private function seedPhotos(Pet $pet, array $map): void
    {
        $dir = database_path('data/pet-photos');
        $cols = ['photo' => 'photo_path', 'featured' => 'featured_photo_path', 'card' => 'card_photo_path'];
        $update = [];
        foreach ($cols as $key => $column) {
            $file = $map[$key] ?? null;
            if (! $file || ! is_file("$dir/$file")) {
                continue;
            }
            $target = "pets/{$pet->slug}/{$key}.webp";
            Storage::disk('public')->put($target, file_get_contents("$dir/$file"));
            $update[$column] = $target;
        }
        if (! empty($map['hero'])) {
            $update['hero_color'] = $map['hero'];
        }
        if ($update) {
            $pet->update($update);
        }
    }
}
