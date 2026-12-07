import '../../../core/data/pet.dart';
import '../../../core/data/pet_profile.dart';
import 'quiz_data.dart';

class MatchResult {
  const MatchResult({
    required this.pet,
    required this.score,
    required this.reasons,
    required this.considerations,
    required this.critical,
  });

  final Pet pet;

  /// 0-100, hasil hitungan bobot di [MatchEngine] (bukan angka acak).
  final int score;

  /// Alasan cocok (maks. 3).
  final List<String> reasons;

  /// Hal yang perlu dipertimbangkan (maks. 3).
  final List<String> considerations;

  /// Ketidakcocokan kritis (mis. tidak cocok dengan anak kecil).
  /// Tidak boleh tertutup oleh skor tinggi, jadi diurutkan paling bawah.
  final bool critical;
}

class _Crit {
  const _Crit(this.weight, this.fraction, {this.reason, this.note, this.critical = false});

  final double weight;
  final double fraction; // 0..1
  final String? reason;
  final String? note;
  final bool critical;
}

/// Weighted scoring sederhana (Blueprint 11.2). Rekomendasi awal saja:
/// keputusan akhir tetap di shelter/rescuer.
///
/// Bobot (total 100): ukuran 8, usia 6, pengalaman 10, tempat tinggal 10,
/// waktu 14, keluarga 12, energi 14, grooming 6, perawatan khusus 4,
/// biaya 4, kepribadian 6, bulu rontok 3, suara 3.
class MatchEngine {
  MatchEngine._();

  static List<MatchResult> recommend(Map<String, String> a, List<Pet> pets) {
    final species = a[Q.species] ?? 'any';
    final candidates = pets.where((p) {
      if (species == 'dog') return p.type == PetType.dog || p.type == PetType.puppy;
      if (species == 'cat') return p.type == PetType.cat || p.type == PetType.kitten;
      return true;
    });

    final results = candidates.map((p) => _evaluate(p, a)).toList()
      ..sort((x, y) {
        if (x.critical != y.critical) return x.critical ? 1 : -1;
        return y.score.compareTo(x.score);
      });
    return results;
  }

  /// Catatan persiapan dari jawaban komitmen/rumah tangga (tidak memengaruhi skor).
  static List<String> preparationNotes(Map<String, String> a) {
    final notes = <String>[];
    if (a[Q.approval] != null && a[Q.approval] != 'yes') {
      notes.add('Make sure everyone at home (and your landlord) agrees before applying.');
    }
    if (a[Q.commitment] != null && a[Q.commitment] != 'life') {
      notes.add('Take your time. Adoption is a long-term commitment.');
    }
    if (a[Q.travel] == 'noplan') {
      notes.add('Plan who will care for your pet when you travel.');
    }
    if (a[Q.emergency] == 'unsure') {
      notes.add('Prepare a plan for emergency vet costs.');
    }
    return notes;
  }

  // ---------------------------------------------------------------------------

  static MatchResult _evaluate(Pet pet, Map<String, String> a) {
    final pr = pet.profile;
    final crits = <_Crit>[
      _size(pr, a),
      _age(pr, a),
      _experience(pr, a),
      _space(pr, a),
      _time(pr, a),
      _family(pr, a),
      _energy(pr, a),
      _atLeastCrit(6, _idx(a[Q.grooming], const ['minimal', 'weekly', 'daily']), pr.grooming,
          note: 'Needs more grooming than you prefer'),
      _atLeastCrit(4, _idx(a[Q.specialCare], const ['no', 'maybe', 'yes']), pr.specialCare,
          note: 'May need extra care and vet visits'),
      _atLeastCrit(4, _idx(a[Q.budget], const ['tight', 'comfortable', 'plenty']), pr.monthlyCost,
          note: 'Monthly costs may be above your budget'),
      _temperament(pr, a),
      _atLeastCrit(3, _idx(a[Q.shedding], const ['low', 'some', 'fine']), pr.shedding,
          note: 'Sheds more than you would like'),
      _atLeastCrit(3, _idx(a[Q.noise], const ['quiet', 'some', 'fine']), pr.noise,
          note: 'Can be quite vocal'),
    ];

    final total = crits.fold<double>(0, (s, c) => s + c.weight * c.fraction);
    final reasons = [for (final c in crits) if (c.reason != null) c.reason!];
    final notes = [for (final c in crits) if (c.note != null) c.note!];
    final critical = crits.any((c) => c.critical);

    return MatchResult(
      pet: pet,
      score: total.round().clamp(0, 100).toInt(),
      reasons: reasons.take(3).toList(),
      considerations: notes.take(3).toList(),
      critical: critical,
    );
  }

  static int _idx(String? id, List<String> order) {
    final i = id == null ? -1 : order.indexOf(id);
    return i < 0 ? 1 : i; // tidak dijawab -> netral (sedang)
  }

  static double _atLeast(num have, num need) =>
      have >= need ? 1.0 : (1 - (need - have) * 0.5).clamp(0.0, 1.0).toDouble();

  static _Crit _atLeastCrit(double w, int have, int need, {required String note}) {
    final f = _atLeast(have, need);
    return _Crit(w, f, note: f < 0.6 ? note : null);
  }

  static _Crit _size(PetProfile p, Map<String, String> a) {
    final pref = a[Q.size];
    if (pref == null || pref == 'any') return const _Crit(8, 1);
    final want = _idx(pref, const ['small', 'medium', 'large']);
    final diff = (p.size.index - want).abs();
    final f = 1 - diff * 0.5;
    return _Crit(
      8,
      f,
      reason: diff == 0 ? 'Right size for you' : null,
      note: diff >= 2 ? 'Size is quite different from what you want' : null,
    );
  }

  static int _band(int months) => months <= 6 ? 0 : (months <= 24 ? 1 : 2);

  static _Crit _age(PetProfile p, Map<String, String> a) {
    final pref = a[Q.age];
    if (pref == null || pref == 'any') return const _Crit(6, 1);
    final want = _idx(pref, const ['baby', 'young', 'adult']);
    final diff = (_band(p.ageMonths) - want).abs();
    return _Crit(
      6,
      1 - diff * 0.5,
      reason: diff == 0 ? 'Fits your preferred age' : null,
      note: diff >= 2 ? 'Age is different from what you prefer' : null,
    );
  }

  static _Crit _experience(PetProfile p, Map<String, String> a) {
    final exp = _idx(a[Q.experience], const ['never', 'little', 'yes']);
    final train = _idx(a[Q.training], const ['not_yet', 'somewhat', 'very']);
    final eff = (exp + train) / 2;
    final f = _atLeast(eff, p.experienceNeeded);
    return _Crit(
      10,
      f,
      reason: (p.experienceNeeded == 0 && exp == 0)
          ? 'Easy for first-time adopters'
          : (f == 1 && p.experienceNeeded >= 1 ? 'Fits your experience' : null),
      note: f < 0.6 ? 'Needs an owner with more experience' : null,
    );
  }

  static _Crit _space(PetProfile p, Map<String, String> a) {
    final space = _idx(a[Q.space], const ['apartment', 'house', 'yard']);
    if (p.needsYard && space < 2) {
      return const _Crit(10, 0.3, note: 'Needs a yard to run and play');
    }
    if (p.size == PetSize.large && space == 0) {
      return const _Crit(10, 0.4, note: 'Large pets can feel cramped in an apartment');
    }
    return _Crit(
      10,
      1,
      reason: (space == 2 && p.energy == 2) ? 'Plenty of room to run and play' : null,
    );
  }

  static _Crit _time(PetProfile p, Map<String, String> a) {
    final home = _idx(a[Q.timeHome], const ['lt4', 'mid', 'gt8']);
    final alone = _idx(a[Q.alone], const ['rarely', 'up4', 'up8', 'gt8']);
    final availability = (home + (3 - alone) * 2 / 3) / 2; // 0..2
    final f = _atLeast(availability, p.companyNeed);
    return _Crit(
      14,
      f,
      reason: (f == 1 && p.companyNeed >= 1) ? 'You have the time it needs' : null,
      note: f < 0.6 ? 'Needs more company than your schedule allows' : null,
    );
  }

  static _Crit _family(PetProfile p, Map<String, String> a) {
    final h = a[Q.household] ?? 'none';
    final kids = h == 'kids' || h == 'both';
    final pets = h == 'pets' || h == 'both';
    final kidsFail = kids && !p.goodWithKids;
    final petsFail = pets && !p.goodWithPets;
    final double f = 1 - (kidsFail ? 0.5 : 0.0) - (petsFail ? 0.5 : 0.0);
    return _Crit(
      12,
      f,
      reason: (kids && p.goodWithKids)
          ? 'Good with children'
          : ((pets && p.goodWithPets) ? 'Gets along with other pets' : null),
      note: kidsFail
          ? 'Not recommended for homes with young children'
          : (petsFail ? 'May not get along with other pets' : null),
      critical: kidsFail || petsFail,
    );
  }

  static _Crit _energy(PetProfile p, Map<String, String> a) {
    final act = _idx(a[Q.activity], const ['relaxed', 'moderate', 'active']);
    final ex = _idx(a[Q.exercise], const ['lt30', 'mid', 'gt60']);
    final user = (act + ex) / 2;
    final diff = p.energy - user;
    final f = (diff > 0 ? 1 - diff * 0.6 : 1 + diff * 0.3).clamp(0.0, 1.0).toDouble();
    return _Crit(
      14,
      f,
      reason: diff.abs() <= 0.5 ? 'Energy level fits your lifestyle' : null,
      note: diff >= 1 ? 'High energy, needs more exercise than you plan' : null,
    );
  }

  static _Crit _temperament(PetProfile p, Map<String, String> a) {
    final pref = a[Q.temperament];
    if (pref == null) return const _Crit(6, 1);
    final match = pref == p.temperament.name;
    return _Crit(6, match ? 1 : 0.4, reason: match ? 'Personality matches what you want' : null);
  }
}
