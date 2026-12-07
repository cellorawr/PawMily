import 'pet_profile.dart';

enum PetType { dog, puppy, cat, kitten }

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

  /// Atribut untuk Find My Match.
  final PetProfile profile;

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
