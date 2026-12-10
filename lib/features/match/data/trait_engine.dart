import 'quiz_data.dart';

/// 6 trait stamp di hasil Find My Match.
enum PetTrait {
  calm('Calm & cuddly', 'assets/images/stamps/calm.webp'),
  indoor('Indoor-friendly', 'assets/images/stamps/indoor.webp'),
  beginner('Beginner-friendly', 'assets/images/stamps/beginner.webp'),
  lowMaintenance('Low maintenance', 'assets/images/stamps/low_maintenance.webp'),
  yard('Needs yard space', 'assets/images/stamps/yard.webp'),
  playful('Playful & social', 'assets/images/stamps/playful.webp');

  const PetTrait(this.label, this.asset);

  final String label;
  final String asset;
}

class TraitScore {
  const TraitScore(this.trait, this.percent);

  final PetTrait trait;

  /// 0-100, kekuatan trait ini dibanding trait terkuat milik user.
  final int percent;
}

/// Mengubah jawaban kuis jadi 3 trait teratas (gaya hidup user).
/// Tiap trait = rata-rata skor 0..1 dari beberapa jawaban yang relevan.
/// Persentase dinormalkan terhadap trait terkuat (=100) lalu dibulatkan ke
/// 5 terdekat. Ini ukuran kecenderungan gaya hidup, bukan peluang adopsi.
class TraitEngine {
  TraitEngine._();

  static List<TraitScore> top(Map<String, String> a, {int count = 3}) {
    final raw = <PetTrait, double>{
      PetTrait.calm: _avg([
        _pick(a[Q.activity], const {'relaxed': 1, 'moderate': .5, 'active': 0}),
        _pick(a[Q.exercise], const {'lt30': 1, 'mid': .5, 'gt60': 0}),
        _pick(a[Q.temperament], const {'calm': 1, 'independent': .5, 'playful': 0}),
        _pick(a[Q.noise], const {'quiet': 1, 'some': .5, 'fine': .3}),
      ]),
      PetTrait.indoor: _avg([
        _pick(a[Q.space], const {'apartment': 1, 'house': .6, 'yard': .2}),
        _pick(a[Q.size], const {'small': 1, 'medium': .6, 'large': .1, 'any': .5}),
        _pick(a[Q.exercise], const {'lt30': .8, 'mid': .5, 'gt60': .2}),
      ]),
      PetTrait.beginner: _avg([
        _pick(a[Q.experience], const {'never': 1, 'little': .6, 'yes': .1}),
        _pick(a[Q.training], const {'not_yet': 1, 'somewhat': .6, 'very': .1}),
        _pick(a[Q.specialCare], const {'no': .8, 'maybe': .5, 'yes': .2}),
      ]),
      PetTrait.lowMaintenance: _avg([
        _pick(a[Q.grooming], const {'minimal': 1, 'weekly': .5, 'daily': 0}),
        _pick(a[Q.shedding], const {'low': 1, 'some': .5, 'fine': .1}),
        _pick(a[Q.budget], const {'tight': 1, 'comfortable': .5, 'plenty': .2}),
        _pick(a[Q.timeHome], const {'lt4': .8, 'mid': .5, 'gt8': .2}),
      ]),
      PetTrait.yard: _avg([
        _pick(a[Q.space], const {'apartment': 0, 'house': .4, 'yard': 1}),
        _pick(a[Q.activity], const {'relaxed': 0, 'moderate': .5, 'active': 1}),
        _pick(a[Q.size], const {'small': 0, 'medium': .5, 'large': 1, 'any': .4}),
      ]),
      PetTrait.playful: _avg([
        _pick(a[Q.activity], const {'relaxed': 0, 'moderate': .5, 'active': 1}),
        _pick(a[Q.exercise], const {'lt30': 0, 'mid': .5, 'gt60': 1}),
        _pick(a[Q.temperament], const {'calm': 0, 'independent': .2, 'playful': 1}),
        _pick(a[Q.household], const {'none': .3, 'pets': .8, 'kids': .8, 'both': 1}),
      ]),
    };

    final sorted = raw.entries.toList()
      ..sort((x, y) {
        final c = y.value.compareTo(x.value);
        return c != 0 ? c : x.key.index.compareTo(y.key.index);
      });
    final best = sorted.first.value <= 0 ? 1.0 : sorted.first.value;
    return [
      for (final e in sorted.take(count))
        TraitScore(e.key, ((e.value / best * 100) / 5).round() * 5),
    ];
  }

  /// Nilai jawaban; jawaban kosong / tak dikenal = netral (null → diabaikan).
  static double? _pick(String? id, Map<String, double> table) =>
      id == null ? null : table[id];

  static double _avg(List<double?> values) {
    final v = values.whereType<double>().toList();
    if (v.isEmpty) return 0.5;
    return v.fold<double>(0, (s, x) => s + x) / v.length;
  }
}
