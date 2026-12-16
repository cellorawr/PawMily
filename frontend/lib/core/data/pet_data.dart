import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;

import '../api/api_client.dart';
import '../api/api_exception.dart';
import 'pet.dart';
import 'pet_profile.dart';

/// Data contoh sementara. Nanti diganti response API Laravel.
/// Foto ada di assets/images/pets/ (big_* untuk kartu besar, small_* untuk list).
class PetData {
  PetData._();

  static const String _big = 'assets/images/pets/big_';
  static const String _small = 'assets/images/pets/small_';
  static const String _card = 'assets/images/pets/card_';

  /// Kartu besar "Recomended For You" (urutan = kiri-kanan, atas-bawah).
  static const List<Pet> _recommendedSeed = [
    Pet(
      id: 'orien',
      gender: PetGender.female,
      name: 'Orien',
      breed: 'Munchkin',
      age: '8 Month',
      location: 'Surabaya, Jawa Timur',
      photo: '${_small}32.webp',
      featuredPhoto: '${_big}12.webp',
      type: PetType.cat,
      profile: const PetProfile(size: PetSize.small, ageMonths: 8, energy: 1, companyNeed: 1, grooming: 1, specialCare: 0, monthlyCost: 0, experienceNeeded: 0, shedding: 1, noise: 0, temperament: Temperament.calm),
    ),
    Pet(
      id: 'maxim',
      gender: PetGender.male,
      name: 'Maxim',
      breed: 'Golden',
      age: '3 Month',
      location: 'Sidoarjo, Jawa Timur',
      photo: '${_small}29.webp',
      featuredPhoto: '${_big}13.webp',
      type: PetType.puppy,
      profile: const PetProfile(size: PetSize.large, ageMonths: 3, energy: 2, companyNeed: 2, grooming: 2, specialCare: 1, monthlyCost: 2, experienceNeeded: 1, shedding: 2, noise: 1, needsYard: true, temperament: Temperament.playful),
    ),
    Pet(
      id: 'dominic',
      gender: PetGender.male,
      name: 'Dominic',
      breed: 'Cockapoo',
      age: '4 Month',
      location: 'Malang, Jawa Timur',
      photo: '${_small}30.webp',
      featuredPhoto: '${_big}14.webp',
      type: PetType.puppy,
      profile: const PetProfile(size: PetSize.medium, ageMonths: 4, energy: 2, companyNeed: 2, grooming: 2, specialCare: 1, monthlyCost: 1, experienceNeeded: 1, shedding: 0, noise: 1, temperament: Temperament.playful),
    ),
    Pet(
      id: 'luke',
      gender: PetGender.male,
      name: 'Luke',
      breed: 'Tabby',
      age: '2 Month',
      location: 'Gresik, Jawa Timur',
      photo: '${_small}31.webp',
      featuredPhoto: '${_big}15.webp',
      type: PetType.kitten,
      profile: const PetProfile(size: PetSize.small, ageMonths: 2, energy: 2, companyNeed: 1, grooming: 0, specialCare: 1, monthlyCost: 0, experienceNeeded: 1, shedding: 1, noise: 1, temperament: Temperament.playful),
    ),
  ];

  /// Kartu kecil "Near You" dan halaman Explore.
  static const List<Pet> _nearbySeed = [
    Pet(
      id: 'lucie',
      gender: PetGender.male,
      summary: 'Lucie is a sweet, curious 4-month-old puppy rescued in Sidoarjo with a playful and gentle heart. He loves outdoor play, human companionship, and learning new things. Since he is still growing, he needs a patient, caring home ready to guide him with basic house routines and daily walks.',
      careCost: 450000,
      name: 'Lucie',
      breed: 'Aussie',
      age: '4 Month',
      location: 'Sidoarjo, Jawa Timur',
      photo: '${_small}29.webp',
      type: PetType.puppy,
      profile: const PetProfile(size: PetSize.medium, ageMonths: 4, energy: 2, companyNeed: 2, grooming: 2, specialCare: 1, monthlyCost: 2, experienceNeeded: 1, shedding: 2, noise: 1, needsYard: true, temperament: Temperament.playful),
    ),
    Pet(
      id: 'mowie',
      gender: PetGender.female,
      name: 'Mowie',
      breed: 'Golden',
      age: '3 Month',
      location: 'Mojokerto, Jawa Timur',
      photo: '${_small}33.webp',
      type: PetType.cat,
      profile: const PetProfile(size: PetSize.medium, ageMonths: 3, energy: 1, companyNeed: 0, grooming: 2, specialCare: 1, monthlyCost: 1, experienceNeeded: 1, shedding: 2, noise: 0, temperament: Temperament.independent),
    ),
    Pet(
      id: 'bobon',
      gender: PetGender.male,
      name: 'Bobon',
      breed: 'Golden',
      age: '3 Month',
      location: 'Sidoarjo, Jawa Timur',
      photo: '${_small}30.webp',
      type: PetType.puppy,
      profile: const PetProfile(size: PetSize.medium, ageMonths: 3, energy: 2, companyNeed: 2, grooming: 0, specialCare: 0, monthlyCost: 1, experienceNeeded: 1, shedding: 1, noise: 2, needsYard: true, temperament: Temperament.playful),
    ),
    Pet(
      id: 'snowie',
      gender: PetGender.female,
      name: 'Snowie',
      breed: 'Golden',
      age: '3 Month',
      location: 'Sidoarjo, Jawa Timur',
      photo: '${_small}31.webp',
      type: PetType.kitten,
      profile: const PetProfile(size: PetSize.small, ageMonths: 3, energy: 2, companyNeed: 1, grooming: 0, specialCare: 1, monthlyCost: 0, experienceNeeded: 0, shedding: 1, noise: 1, temperament: Temperament.playful),
    ),
    Pet(
      id: 'catthie',
      gender: PetGender.female,
      name: 'Catthie',
      breed: 'Golden',
      age: '3 Month',
      location: 'Sidoarjo, Jawa Timur',
      photo: '${_small}32.webp',
      type: PetType.cat,
      profile: const PetProfile(size: PetSize.medium, ageMonths: 3, energy: 0, companyNeed: 1, grooming: 2, specialCare: 1, monthlyCost: 1, experienceNeeded: 1, shedding: 2, noise: 0, goodWithKids: false, temperament: Temperament.calm),
    ),
    Pet(
      id: 'monie',
      gender: PetGender.female,
      name: 'Monie',
      breed: 'Golden',
      age: '3 Month',
      location: 'Sidoarjo, Jawa Timur',
      photo: '${_small}29.webp',
      type: PetType.puppy,
      profile: const PetProfile(size: PetSize.medium, ageMonths: 3, energy: 2, companyNeed: 2, grooming: 1, specialCare: 0, monthlyCost: 1, experienceNeeded: 2, shedding: 1, noise: 1, needsYard: true, temperament: Temperament.playful),
    ),
    Pet(
      id: 'mochi',
      gender: PetGender.female,
      name: 'Mochi',
      breed: 'Maine Coon',
      age: '1 Year',
      location: 'Surabaya, Jawa Timur',
      photo: '${_small}33.webp',
      type: PetType.cat,
      profile: const PetProfile(size: PetSize.large, ageMonths: 12, energy: 1, companyNeed: 0, grooming: 2, specialCare: 1, monthlyCost: 2, experienceNeeded: 1, shedding: 2, noise: 0, temperament: Temperament.calm),
    ),
    Pet(
      id: 'cooper',
      gender: PetGender.male,
      name: 'Cooper',
      breed: 'Beagle',
      age: '4 Month',
      location: 'Gresik, Jawa Timur',
      photo: '${_small}30.webp',
      type: PetType.puppy,
      profile: const PetProfile(size: PetSize.medium, ageMonths: 4, energy: 2, companyNeed: 2, grooming: 0, specialCare: 0, monthlyCost: 1, experienceNeeded: 1, shedding: 1, noise: 2, needsYard: true, temperament: Temperament.playful),
    ),
    Pet(
      id: 'luna',
      gender: PetGender.female,
      name: 'Luna',
      breed: 'Domestic',
      age: '2 Month',
      location: 'Malang, Jawa Timur',
      photo: '${_small}31.webp',
      type: PetType.kitten,
      profile: const PetProfile(size: PetSize.small, ageMonths: 2, energy: 2, companyNeed: 1, grooming: 0, specialCare: 1, monthlyCost: 0, experienceNeeded: 0, shedding: 1, noise: 1, temperament: Temperament.playful),
    ),
    Pet(
      id: 'ollie',
      gender: PetGender.male,
      name: 'Ollie',
      breed: 'Aussie',
      age: '5 Month',
      location: 'Sidoarjo, Jawa Timur',
      photo: '${_small}29.webp',
      type: PetType.puppy,
      profile: const PetProfile(size: PetSize.medium, ageMonths: 5, energy: 2, companyNeed: 2, grooming: 1, specialCare: 0, monthlyCost: 1, experienceNeeded: 2, shedding: 1, noise: 1, needsYard: true, temperament: Temperament.playful),
    ),
    Pet(
      id: 'cleo',
      gender: PetGender.female,
      name: 'Cleo',
      breed: 'Persian',
      age: '2 Year',
      location: 'Surabaya, Jawa Timur',
      photo: '${_small}32.webp',
      type: PetType.cat,
      profile: const PetProfile(size: PetSize.medium, ageMonths: 24, energy: 0, companyNeed: 1, grooming: 2, specialCare: 1, monthlyCost: 1, experienceNeeded: 1, shedding: 2, noise: 0, temperament: Temperament.independent),
    ),
    Pet(
      id: 'bruno',
      gender: PetGender.male,
      name: 'Bruno',
      breed: 'Beagle',
      age: '1 Year',
      location: 'Mojokerto, Jawa Timur',
      photo: '${_small}30.webp',
      type: PetType.dog,
      profile: const PetProfile(size: PetSize.medium, ageMonths: 12, energy: 2, companyNeed: 1, grooming: 0, specialCare: 0, monthlyCost: 1, experienceNeeded: 1, shedding: 1, noise: 2, goodWithPets: false, needsYard: true, temperament: Temperament.independent),
    ),
    Pet(
      id: 'collie',
      gender: PetGender.female,
      name: 'Collie',
      breed: 'Maltipoo',
      age: '3 Month',
      location: 'Sidoarjo, Jawa Timur',
      photo: '${_card}51.webp',
      cardPhoto: '${_card}51.webp',
      type: PetType.puppy,
      profile: const PetProfile(size: PetSize.small, ageMonths: 3, energy: 1, companyNeed: 2, grooming: 1, specialCare: 0, monthlyCost: 1, experienceNeeded: 0, shedding: 0, noise: 1, temperament: Temperament.playful),
    ),
    Pet(
      id: 'kyla',
      gender: PetGender.female,
      name: 'Kyla',
      breed: 'Labrador',
      age: '15 Month',
      location: 'Surabaya, Jawa Timur',
      photo: '${_card}53.webp',
      cardPhoto: '${_card}53.webp',
      type: PetType.dog,
      profile: const PetProfile(size: PetSize.large, ageMonths: 15, energy: 2, companyNeed: 1, grooming: 1, specialCare: 0, monthlyCost: 2, experienceNeeded: 1, shedding: 2, noise: 1, temperament: Temperament.calm),
    ),
    Pet(
      id: 'jasper',
      gender: PetGender.male,
      name: 'Jasper',
      breed: 'Labrador',
      age: '1 Month',
      location: 'Malang, Jawa Timur',
      photo: '${_card}52.webp',
      cardPhoto: '${_card}52.webp',
      type: PetType.puppy,
      profile: const PetProfile(size: PetSize.large, ageMonths: 1, energy: 2, companyNeed: 2, grooming: 1, specialCare: 1, monthlyCost: 2, experienceNeeded: 1, shedding: 2, noise: 1, needsYard: true, temperament: Temperament.playful),
    ),
    Pet(
      id: 'choco',
      gender: PetGender.male,
      name: 'Choco',
      breed: 'Domestic Shorthair',
      age: '18 Month',
      location: 'Gresik, Jawa Timur',
      photo: '${_card}48.webp',
      cardPhoto: '${_card}48.webp',
      type: PetType.cat,
      profile: const PetProfile(size: PetSize.medium, ageMonths: 18, energy: 0, companyNeed: 0, grooming: 0, specialCare: 0, monthlyCost: 0, experienceNeeded: 0, shedding: 1, noise: 0, temperament: Temperament.calm),
    ),
    Pet(
      id: 'ginger',
      gender: PetGender.female,
      name: 'Ginger',
      breed: 'Orange Tabby',
      age: '2 Year',
      location: 'Sidoarjo, Jawa Timur',
      photo: '${_card}49.webp',
      cardPhoto: '${_card}49.webp',
      type: PetType.cat,
      profile: const PetProfile(size: PetSize.medium, ageMonths: 24, energy: 1, companyNeed: 1, grooming: 1, specialCare: 0, monthlyCost: 1, experienceNeeded: 0, shedding: 1, noise: 1, temperament: Temperament.playful),
    ),
    Pet(
      id: 'misty',
      gender: PetGender.male,
      name: 'Misty',
      breed: 'Russian Blue',
      age: '3 Year',
      location: 'Surabaya, Jawa Timur',
      photo: '${_card}50.webp',
      cardPhoto: '${_card}50.webp',
      type: PetType.cat,
      profile: const PetProfile(size: PetSize.small, ageMonths: 36, energy: 0, companyNeed: 1, grooming: 1, specialCare: 0, monthlyCost: 1, experienceNeeded: 0, shedding: 1, noise: 0, temperament: Temperament.independent),
    ),
  ];

  /// Semua hewan tanpa duplikat id (recommended lebih dulu).
  // ---- Data dari server ----

  /// slug -> hewan yang sudah dipadukan dengan data server.
  /// Null = belum dimuat (aplikasi memakai data contoh lokal).
  static Map<String, Pet>? _live;

  /// Naik setiap kali daftar hewan berubah, supaya layar bisa refresh.
  static final ValueNotifier<int> revision = ValueNotifier(0);

  static bool get isLive => _live != null;

  /// Slug hewan yang hanya ada di database (tidak ada di data contoh lokal).
  static List<String> _extras = const [];

  static String? _url(Object? v) => (v is String && v.isNotEmpty) ? v : null;

  static Color? _hex(Object? v) {
    if (v is! String || !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(v)) return null;
    return Color(0xFF000000 | int.parse(v.substring(1), radix: 16));
  }

  static Pet _fromServer(Map<String, dynamic> m, String slug, String photo, String? featured,
      String? card, Color? tint, PetGender gender, String? shelter) {
    final months = (m['age_months'] as int?) ?? 6;
    final isCat = m['species'] == 'cat';
    final p = (m['profile'] as Map?) ?? const {};
    int lv(String k, int d) => (p[k] as int?) ?? d;
    return Pet(
      id: slug,
      name: m['name'] as String,
      breed: m['breed'] as String,
      age: months < 24 ? '$months Month' : '${months ~/ 12} Year',
      location: (m['location'] as String?) ?? '',
      photo: photo,
      featuredPhoto: featured,
      cardPhoto: card,
      type: isCat ? (months < 12 ? PetType.kitten : PetType.cat) : (months < 12 ? PetType.puppy : PetType.dog),
      gender: gender,
      shelter: shelter ?? 'Happy Paws Shelter',
      summary: m['summary'] as String?,
      careCost: m['care_cost_total'] as int?,
      serverId: m['id'] as int,
      heroTint: tint,
      profile: PetProfile(
        size: PetSize.values.asNameMap()[m['size']] ?? PetSize.medium,
        ageMonths: months,
        energy: lv('energy', 1),
        companyNeed: lv('company_need', 1),
        grooming: lv('grooming', 1),
        specialCare: lv('special_care', 0),
        monthlyCost: lv('monthly_cost', 1),
        experienceNeeded: lv('experience_needed', 0),
        shedding: lv('shedding', 1),
        noise: lv('noise', 0),
        temperament: Temperament.values.asNameMap()[m['temperament']] ?? Temperament.calm,
      ),
    );
  }

  static List<Pet> _resolve(List<Pet> seed) {
    final live = _live;
    if (live == null) return seed;
    // Hanya hewan Available yang dikirim server; yang Reserved/Adopted tersembunyi.
    return [for (final p in seed) if (live[p.id] != null) live[p.id]!];
  }

  /// Kartu besar "Recomended For You".
  static List<Pet> get recommended => _resolve(_recommendedSeed);

  /// List "Near You" dan Explore.
  static List<Pet> get nearby => [..._resolve(_nearbySeed), ..._extraPets];

  static List<Pet> get _extraPets {
    final live = _live;
    if (live == null) return const [];
    return [for (final s in _extras) if (live[s] != null) live[s]!];
  }

  static List<Pet> get all {
    final seen = <String>{};
    return [
      for (final p in [...recommended, ...nearby])
        if (seen.add(p.id)) p,
    ];
  }

  /// Cari hewan berdasarkan slug. Hewan yang sudah Adopted/Reserved tetap
  /// ditemukan (dari data lokal) supaya riwayat adopsi tetap tampil.
  static Pet? byId(String id) {
    final live = _live?[id];
    if (live != null) return live;
    for (final p in [..._recommendedSeed, ..._nearbySeed]) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Id database dari slug, untuk memanggil API. Null bila belum dimuat.
  static int? serverIdOf(String slug) => _live?[slug]?.serverId ?? byId(slug)?.serverId;

  /// Muat daftar hewan dari GET /api/pets. Aman dipanggil berulang; bila
  /// server tidak terjangkau, data sebelumnya (atau contoh lokal) tetap dipakai.
  static Future<void> refresh() async {
    final api = ApiClient.instance;
    if (!api.hasToken) return;
    try {
      final seeds = {for (final p in [..._recommendedSeed, ..._nearbySeed]) p.id: p};
      final merged = <String, Pet>{};
      final extras = <String>[];
      var page = 1;
      while (true) {
        final res = await api.get('/pets', query: {'per_page': 50, 'page': page});
        for (final raw in (res['data'] as List? ?? const [])) {
          final m = raw as Map<String, dynamic>;
          final slug = m['slug'] as String;
          final shelter = m['shelter'];
          final photo = _url(m['photo_url']);
          final featured = _url(m['featured_photo_url']);
          final card = _url(m['card_photo_url']);
          final tint = _hex(m['hero_color']);
          final gender = m['gender'] == 'female' ? PetGender.female : PetGender.male;
          final shelterName = shelter is Map ? shelter['name'] as String? : null;

          final local = seeds[slug];
          if (local != null) {
            merged[slug] = local.withServer(
              serverId: m['id'] as int,
              careCost: m['care_cost_total'] as int?,
              summary: m['summary'] as String?,
              location: m['location'] as String?,
              gender: gender,
              shelter: shelterName,
              photo: photo,
              featuredPhoto: featured,
              cardPhoto: card,
              heroTint: tint,
            );
          } else if (photo != null) {
            // Hewan baru dari database: dipakai bila punya foto dari server.
            final extra = _fromServer(m, slug, photo, featured, card, tint, gender, shelterName);
            merged[slug] = extra;
            extras.add(slug);
          }
        }
        final meta = res['meta'];
        final last = meta is Map ? (meta['last_page'] as int? ?? 1) : 1;
        if (page >= last) break;
        page++;
      }
      _live = merged;
      _extras = extras;
      revision.value++;
    } on ApiException catch (_) {
      // Biarkan data lama dipakai.
    }
  }

  static void clearLive() {
    _live = null;
    revision.value++;
  }
}
