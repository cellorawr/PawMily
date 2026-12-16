import 'dart:ui' show Color;

import 'pet_profile.dart';

enum PetType { dog, puppy, cat, kitten }

enum PetGender { male, female }

enum PetCategory { all, dog, cat, kitten, puppies }

class Pet {
  const Pet({
    required this.id,
    required this.name,
    required this.breed,
    required this.age,
    required this.location,
    required this.photo,
    required this.type,
    required this.profile,
    this.featuredPhoto,
    this.cardPhoto,
    this.gender = PetGender.male,
    this.shelter = 'Happy Paws Shelter',
    this.summary,
    this.careCost,
    this.serverId,
    this.heroTint,
  });

  final String id;
  final String name;
  final String breed;
  final String age;
  final String location;

  /// Foto kartu kecil (list "Near You" dan Explore).
  final String photo;

  /// Foto kartu besar (Recomended For You). Bila null, [photo] dipakai.
  final String? featuredPhoto;
  final PetType type;

  /// Foto persegi untuk kartu hasil Find My Match. Bila null, [photo] dipakai.
  final String? cardPhoto;

  final PetGender gender;

  /// Nama shelter / rescuer yang menampung hewan ini.
  final String shelter;

  /// Deskripsi di halaman detail. Bila null dibuat otomatis dari data hewan.
  final String? summary;

  /// Kontribusi biaya perawatan (Rp). Bila null dihitung dari profil biaya.
  final int? careCost;

  /// Atribut untuk Find My Match.
  final PetProfile profile;

  /// Id numerik di database Laravel (dipakai untuk memanggil API).
  /// Null selama data belum dimuat dari server.
  final int? serverId;

  /// Warna latar hero dari server (bila ada); kalau tidak, dari nama berkas.
  final Color? heroTint;

  /// Salinan dengan data dari server. Foto dari server (URL) menggantikan
  /// foto asset; bila server belum punya foto, asset lokal tetap dipakai.
  Pet withServer({
    required int serverId,
    int? careCost,
    String? summary,
    String? location,
    PetGender? gender,
    String? shelter,
    String? photo,
    String? featuredPhoto,
    String? cardPhoto,
    Color? heroTint,
  }) =>
      Pet(
        id: id,
        name: name,
        breed: breed,
        age: age,
        location: location ?? this.location,
        photo: photo ?? this.photo,
        type: type,
        profile: profile,
        featuredPhoto: featuredPhoto ?? this.featuredPhoto,
        cardPhoto: cardPhoto ?? this.cardPhoto,
        gender: gender ?? this.gender,
        shelter: shelter ?? this.shelter,
        summary: summary ?? this.summary,
        careCost: careCost ?? this.careCost,
        serverId: serverId,
        heroTint: heroTint ?? this.heroTint,
      );

  bool get isDog => type == PetType.dog || type == PetType.puppy;

  String get species => isDog ? 'Dog' : 'Cat';

  String get genderLabel => gender == PetGender.male ? 'Male' : 'Female';

  String get sizeLabel {
    switch (profile.size) {
      case PetSize.small:
        return 'Small';
      case PetSize.medium:
        return 'Medium';
      case PetSize.large:
        return 'Large';
    }
  }

  /// Kota saja, mis. "Sidoarjo" dari "Sidoarjo, Jawa Timur".
  String get city => location.split(',').first.trim();

  /// Usia untuk halaman detail, mis. "4 months".
  String get ageLabel {
    final m = profile.ageMonths;
    if (m < 24) return m == 1 ? '1 month' : '$m months';
    final y = m ~/ 12;
    return y == 1 ? '1 year' : '$y years';
  }

  /// Usia untuk kartu hasil, mis. "3 Month".
  String get ageShort => age;

  String get pronoun => gender == PetGender.male ? 'he' : 'she';
  String get pronounCap => gender == PetGender.male ? 'He' : 'She';
  String get objectPronoun => gender == PetGender.male ? 'him' : 'her';

  String get summaryText {
    if (summary != null) return summary!;
    final play = profile.energy >= 2
        ? 'loves to play and explore'
        : (profile.energy == 1 ? 'enjoys gentle play and cuddles' : 'loves quiet cuddles and calm company');
    return '$name is a sweet ${profile.ageMonths}-month-old $breed rescued in $city '
        'with a ${profile.temperament.name} heart. $pronounCap $play, '
        'and enjoys human companionship. Since $pronoun is still growing, '
        '$pronoun needs a patient, caring home ready to guide $objectPronoun '
        'with basic house routines and daily care.';
  }

  int get careCostValue => careCost ?? (300000 + profile.monthlyCost * 150000);

  /// "Rp 450.000"
  String get careCostLabel {
    final digits = careCostValue.toString();
    final b = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) b.write('.');
      b.write(digits[i]);
    }
    return 'Rp $b';
  }

  /// Foto untuk hero halaman detail.
  String get heroPhoto => featuredPhoto ?? photo;

  /// Warna latar hero = warna latar foto, supaya menyatu.
  Color get heroColor {
    final name = heroPhoto.split('/').last;
    return heroTint ?? _photoBackground[name] ?? const Color(0xFFEBDED0);
  }

  static const Map<String, Color> _photoBackground = {
    'small_29.webp': Color(0xFFECDED1),
    'small_30.webp': Color(0xFFEDE0D9),
    'small_31.webp': Color(0xFFB2A7A4),
    'small_32.webp': Color(0xFFE0DAD5),
    'small_33.webp': Color(0xFF3C3533),
    'big_12.webp': Color(0xFFD2C7B6),
    'big_13.webp': Color(0xFFFFC48B),
    'big_14.webp': Color(0xFFDBC6AD),
    'big_15.webp': Color(0xFF968B7F),
    'card_48.webp': Color(0xFFD2BEAE),
    'card_49.webp': Color(0xFFD0B0A2),
    'card_50.webp': Color(0xFFE8DCD2),
    'card_51.webp': Color(0xFF4B3734),
    'card_52.webp': Color(0xFFB19A8B),
    'card_53.webp': Color(0xFFD2BEAE),
  };

  String get breedAge => '$breed · $age';

  bool matches(PetCategory category) {
    switch (category) {
      case PetCategory.all:
        return true;
      case PetCategory.dog:
        return type == PetType.dog || type == PetType.puppy;
      case PetCategory.cat:
        return type == PetType.cat || type == PetType.kitten;
      case PetCategory.kitten:
        return type == PetType.kitten;
      case PetCategory.puppies:
        return type == PetType.puppy;
    }
  }

  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        breed.toLowerCase().contains(q) ||
        location.toLowerCase().contains(q);
  }
}
