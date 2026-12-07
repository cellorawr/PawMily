enum PetSize { small, medium, large }

enum Temperament { calm, playful, independent }

/// Atribut hewan yang dipakai Find My Match (bobot sederhana, transparan).
/// Semua level: 0 = rendah, 1 = sedang, 2 = tinggi.
/// Nanti datanya berasal dari API / verifikasi admin.
class PetProfile {
  const PetProfile({
    required this.size,
    required this.ageMonths,
    this.energy = 1,
    this.companyNeed = 1,
    this.grooming = 1,
    this.specialCare = 0,
    this.monthlyCost = 1,
    this.experienceNeeded = 1,
    this.shedding = 1,
    this.noise = 1,
    this.goodWithKids = true,
    this.goodWithPets = true,
    this.needsYard = false,
    this.temperament = Temperament.calm,
  });

  final PetSize size;
  final int ageMonths;

  /// Kebutuhan aktivitas/olahraga.
  final int energy;

  /// Seberapa sering perlu ditemani (tinggi = tidak boleh sering ditinggal).
  final int companyNeed;
  final int grooming;
  final int specialCare;
  final int monthlyCost;

  /// Pengalaman pemilik yang dibutuhkan.
  final int experienceNeeded;
  final int shedding;
  final int noise;
  final bool goodWithKids;
  final bool goodWithPets;
  final bool needsYard;
  final Temperament temperament;
}
