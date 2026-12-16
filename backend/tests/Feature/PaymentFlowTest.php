<?php

namespace Tests\Feature;

use App\Models\Clinic;
use App\Models\Pet;
use App\Models\Shelter;
use App\Models\User;
use App\Models\AdoptionCost;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class PaymentFlowTest extends TestCase
{
    use RefreshDatabase;

    private function setUpData(): array
    {
        Storage::fake('local');
        $shelter = Shelter::create(['name' => 'Happy Paws', 'bank_name' => 'BCA', 'account_number' => '123', 'account_holder' => 'HP']);
        $clinic = Clinic::create(['name' => 'Klinik', 'address' => 'Jl. A']);
        $pet = Pet::create([
            'slug' => 'orien', 'shelter_id' => $shelter->id, 'clinic_id' => $clinic->id, 'name' => 'Orien',
            'species' => 'cat', 'breed' => 'Munchkin', 'gender' => 'female', 'age_months' => 8,
        ]);
        AdoptionCost::create(['pet_id' => $pet->id, 'type' => 'expense', 'name' => 'Vaccination', 'amount' => 300000]);
        $adopter = User::factory()->create(['role' => 'adopter']);
        $admin = User::factory()->create(['role' => 'admin']);

        return [$pet, $adopter, $admin, $clinic];
    }

    private function applyPayload(Pet $pet): array
    {
        return [
            'pet_id' => $pet->id, 'contact_method' => 'whatsapp',
            'answers' => [
                'personal' => ['full_name' => 'Demo', 'age' => 25, 'phone' => '08123', 'email' => 'a@b.co', 'address' => 'Jl. B', 'city' => 'Surabaya'],
                'living' => ['home_type' => 'House', 'tenure' => 'Owned', 'household_agrees' => 'Yes', 'other_pets' => 'None'],
                'experience' => ['experience' => 'Some', 'time_alone' => '4h', 'travel_plan' => 'Sitter', 'care_costs' => 'Yes', 'reason' => 'Love cats'],
            ],
            'commitments' => [
                'information_true' => true, 'home_visit_ok' => true, 'no_guarantee_ack' => true,
            ],
        ];
    }

    private function approve(Pet $pet, User $adopter, User $admin): int
    {
        Sanctum::actingAs($adopter);
        $id = $this->postJson('/api/applications', $this->applyPayload($pet))->assertCreated()->json('data.id');

        Sanctum::actingAs($admin);
        $this->postJson("/api/admin/applications/{$id}/status", ['status' => 'under_review'])->assertOk();
        $this->postJson("/api/admin/applications/{$id}/status", ['status' => 'approved'])->assertOk();

        return $id;
    }

    public function test_full_flow_to_certificate(): void
    {
        [$pet, $adopter, $admin] = $this->setUpData();
        $id = $this->approve($pet, $adopter, $admin);
        $this->assertSame('reserved', $pet->refresh()->status->value);

        Sanctum::actingAs($adopter);
        $this->getJson("/api/applications/{$id}/payment")->assertOk()->assertJsonPath('data.status', 'pending_payment');
        $this->getJson("/api/applications/{$id}/pickup")->assertForbidden();
        $this->postJson("/api/applications/{$id}/payment/proofs", ['proof' => UploadedFile::fake()->image('p.jpg')])->assertCreated();

        Sanctum::actingAs($admin);
        $payment = \App\Models\Payment::first();
        $this->postJson("/api/admin/payments/{$payment->id}/verify", [
            'decision' => 'paid', 'amount_matched' => true, 'account_matched' => true,
            'date_valid' => true, 'funds_received' => true,
        ])->assertOk();
        $this->postJson("/api/admin/applications/{$id}/handover")->assertOk();

        $this->assertSame('adopted', $pet->refresh()->status->value);
        Sanctum::actingAs($adopter);
        $this->getJson("/api/applications/{$id}/certificate")->assertOk();
    }

    public function test_unpaid_application_cannot_be_completed(): void
    {
        [$pet, $adopter, $admin] = $this->setUpData();
        $id = $this->approve($pet, $adopter, $admin);

        Sanctum::actingAs($admin);
        $this->postJson("/api/admin/applications/{$id}/handover")->assertStatus(422);
    }

    public function test_expired_code_cancels_and_releases_pet(): void
    {
        [$pet, $adopter, $admin] = $this->setUpData();
        $id = $this->approve($pet, $adopter, $admin);

        $this->travel(25)->hours();
        $this->artisan('payments:expire')->assertSuccessful();

        $this->assertSame('available', $pet->refresh()->status->value);
        $this->assertSame('cancelled', \App\Models\AdoptionApplication::find($id)->status->value);
    }

    public function test_pending_proof_prevents_auto_cancel(): void
    {
        [$pet, $adopter, $admin] = $this->setUpData();
        $id = $this->approve($pet, $adopter, $admin);

        Sanctum::actingAs($adopter);
        $this->postJson("/api/applications/{$id}/payment/proofs", ['proof' => UploadedFile::fake()->image('p.jpg')])->assertCreated();

        $this->travel(25)->hours();
        $this->artisan('payments:expire')->assertSuccessful();

        $this->assertSame('approved', \App\Models\AdoptionApplication::find($id)->status->value);
        $this->assertSame('reserved', $pet->refresh()->status->value);
    }

    public function test_adopter_cannot_use_admin_routes(): void
    {
        [, $adopter] = $this->setUpData();
        Sanctum::actingAs($adopter);
        $this->getJson('/api/admin/applications')->assertForbidden();
    }
}
