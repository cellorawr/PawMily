/// Penulis artikel (foto profil di assets/images/articles/).
class ArticleAuthor {
  const ArticleAuthor(this.name, this.avatar);

  final String name;
  final String avatar;
}

class Article {
  const Article({
    required this.id,
    required this.title,
    required this.species,
    required this.topics,
    required this.photo,
    required this.author,
    required this.date,
    required this.readMinutes,
    this.hero,
  });

  final String id;
  final String title;

  /// Tag yang tampil di kartu: "Dog" atau "Cat".
  final String species;

  /// Topik tambahan untuk filter chip (mis. Nutrition, Vaccination).
  final List<String> topics;
  final String photo;
  final ArticleAuthor author;
  final String date;
  final int readMinutes;

  /// Foto besar untuk halaman detail (resolusi tinggi). Bila null dipakai [photo].
  final String? hero;

  String get meta => '$date  •  $readMinutes min read';

  bool inCategory(String chip) {
    if (chip == 'All') return true;
    return species == chip || topics.contains(chip);
  }
}

class ArticleBanner {
  const ArticleBanner({
    required this.title,
    required this.subtitle,
    required this.photo,
    required this.articleId,
    this.darkText = false,
  });

  final String title;
  final String subtitle;
  final String photo;

  /// Artikel yang dibuka saat banner diketuk.
  final String articleId;

  /// true = teks hitam (untuk foto yang terang) dan tanpa lapisan gelap.
  final bool darkText;
}

/// Data contoh sementara. Nanti diganti response API Laravel.
class ArticleData {
  ArticleData._();

  static const String _img = 'assets/images/articles/';

  static const List<String> categories = [
    'All',
    'Dog',
    'Cat',
    'Nutrition',
    'Vaccination',
    'Adoption',
    'Training',
  ];

  static const List<ArticleBanner> banners = [
    ArticleBanner(
      title: 'Preparing Your\nHome for a new Dog',
      subtitle: 'Because every pet\ndeserves a home',
      photo: '${_img}banner_56.webp',
      articleId: 'a2',
    ),
    ArticleBanner(
      title: 'Playtime Every Day\nKeeps Dogs Happy',
      subtitle: 'Simple ways to burn\nenergy together',
      photo: '${_img}banner_57.webp',
      articleId: 'a9',
    ),
    ArticleBanner(
      title: 'Cats and Dogs\nUnder One Roof',
      subtitle: 'Tips for a calm\nfirst meeting',
      photo: '${_img}banner_cat_dog.webp',
      articleId: 'a4',
      darkText: true,
    ),
  ];

  // Avatar penulis = 6 foto wajah dari article.zip (64 sampai 69).
  static const ArticleAuthor _cattielove = ArticleAuthor('Cattielove', '${_img}avatar_66.webp');
  static const ArticleAuthor _markiesyah = ArticleAuthor('Markiesyah', '${_img}avatar_69.webp');
  static const ArticleAuthor _blondie = ArticleAuthor('Blondie.vet', '${_img}avatar_64.webp');
  static const ArticleAuthor _hoodie = ArticleAuthor('Hoodie.paws', '${_img}avatar_65.webp');
  static const ArticleAuthor _sunny = ArticleAuthor('Sunnypaws', '${_img}avatar_67.webp');
  static const ArticleAuthor _pawdrey = ArticleAuthor('Pawdrey', '${_img}avatar_68.webp');

  static const List<Article> all = [
    Article(
      id: 'a1',
      title: 'Why Pet Vaccines\nNeed a Vet’s Assessment',
      species: 'Cat',
      topics: ['Vaccination'],
      photo: '${_img}photo_59.webp',
      author: _cattielove,
      date: 'Sept 21, 2026',
      readMinutes: 4,
    ),
    Article(
      id: 'a2',
      title: 'Introducing a New Dog\nto Your Home',
      species: 'Dog',
      topics: ['Adoption', 'Training'],
      photo: '${_img}photo_60.webp',
      author: _markiesyah,
      date: 'Nov 27, 2026',
      readMinutes: 7,
    ),
    Article(
      id: 'a3',
      title: 'Essential Daily Nutrition\nfor Dogs',
      species: 'Dog',
      topics: ['Nutrition'],
      photo: '${_img}photo_63.webp',
      author: _blondie,
      date: 'Oct 5, 2026',
      readMinutes: 6,
    ),
    Article(
      id: 'a4',
      title: 'Helping Cats and Dogs\nLive Together',
      species: 'Cat',
      topics: ['Adoption'],
      photo: '${_img}photo_61.webp',
      author: _hoodie,
      date: 'Oct 18, 2026',
      readMinutes: 5,
    ),
    Article(
      id: 'a5',
      title: 'Puppy Vaccination:\nWhat to Ask Your Vet',
      species: 'Dog',
      topics: ['Vaccination'],
      photo: '${_img}photo_58.webp',
      author: _pawdrey,
      date: 'Sept 30, 2026',
      readMinutes: 5,
    ),
    Article(
      id: 'a6',
      title: 'Choosing Food for\nYour Growing Kitten',
      species: 'Cat',
      topics: ['Nutrition'],
      photo: '${_img}photo_62.webp',
      author: _sunny,
      date: 'Nov 3, 2026',
      readMinutes: 6,
    ),
    Article(
      id: 'a7',
      title: 'Beach Day Safety\nfor Active Dogs',
      species: 'Dog',
      topics: ['Training'],
      photo: '${_img}photo_63.webp',
      author: _pawdrey,
      date: 'Nov 12, 2026',
      readMinutes: 4,
    ),
    Article(
      id: 'a8',
      title: 'Reading Your Cat’s\nBody Language',
      species: 'Cat',
      topics: ['Training'],
      photo: '${_img}photo_61.webp',
      author: _blondie,
      date: 'Nov 19, 2026',
      readMinutes: 5,
    ),
    Article(
      id: 'a9',
      title: 'Small Dogs, Big Energy:\nDaily Play Ideas',
      species: 'Dog',
      topics: ['Training'],
      photo: '${_img}photo_60.webp',
      author: _cattielove,
      date: 'Dec 1, 2026',
      readMinutes: 3,
    ),
    Article(
      id: 'a10',
      title: 'Welcoming a Rescue Cat:\nThe First Week',
      species: 'Cat',
      topics: ['Adoption'],
      photo: '${_img}photo_62.webp',
      author: _markiesyah,
      date: 'Dec 4, 2026',
      readMinutes: 6,
    ),
  ];

  static Article? byId(String id) {
    for (final a in all) {
      if (a.id == id) return a;
    }
    return null;
  }
}
