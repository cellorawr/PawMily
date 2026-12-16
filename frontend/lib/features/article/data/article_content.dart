import 'article_data.dart';

enum ArticleBlockKind { heading, paragraph, callout }

/// Satu blok isi artikel: judul bagian, paragraf, atau kotak catatan (callout).
class ArticleBlock {
  const ArticleBlock.heading(this.text)
      : kind = ArticleBlockKind.heading,
        title = null;

  const ArticleBlock.paragraph(this.text)
      : kind = ArticleBlockKind.paragraph,
        title = null;

  const ArticleBlock.callout(this.title, this.text) : kind = ArticleBlockKind.callout;

  final ArticleBlockKind kind;
  final String? title;
  final String text;
}

/// Isi lengkap satu artikel untuk halaman detail.
class ArticleContent {
  const ArticleContent({required this.tags, required this.readers, required this.blocks});

  /// Teks chip di atas judul, mis. "Vaccination • Pet Health".
  final String tags;

  /// Jumlah pembaca (teks), mis. "1.2k".
  final String readers;
  final List<ArticleBlock> blocks;
}

/// Isi contoh artikel. TODO(API): ganti dengan body artikel dari backend
/// (sebaiknya berupa daftar blok seperti [ArticleBlock]).
class ArticleContentData {
  ArticleContentData._();

  static const String _vaccineIntro =
      'This article is for educational purposes only and does not replace a '
      'professional veterinary exam, diagnosis, or personalized vaccine schedule. '
      'During a checkup, a veterinarian separates vaccines into two groups: core '
      'and non-core. Core vaccines—such as DHPPi and rabies for dogs, or F3 (FVRCP) '
      'and rabies for cats—protect against widespread, life-threatening diseases '
      'regardless of where the pet lives. Non-core vaccines are recommended based on '
      'daily lifestyle, such as whether your pet spends time outdoors, visits '
      'grooming salons, or shares a home with other animals.';

  static const List<String> _readers = ['1.2k', '980', '2.1k', '640', '1.5k'];

  static ArticleContent of(Article article) {
    final n = int.tryParse(article.id.replaceAll(RegExp(r'\D'), '')) ?? 0;
    final readers = _readers[n % _readers.length];
    final topic = article.topics.isNotEmpty ? article.topics.first : article.species;

    switch (topic) {
      case 'Vaccination':
        return ArticleContent(
          tags: 'Vaccination • Pet Health',
          readers: readers,
          blocks: const [
            ArticleBlock.heading('Why veterinary guidance matters'),
            ArticleBlock.paragraph(_vaccineIntro),
            ArticleBlock.callout(
              'What to observe before and after a vet visit',
              'A pet should be healthy, active, and free from fever or severe parasites '
                  'before receiving any vaccine. After the shot, mild sleepiness or slight '
                  'tenderness at the injection site for 24 hours is common. However, if you '
                  'notice facial swelling, persistent vomiting, or difficulty breathing, '
                  'contact a veterinary clinic immediately.',
            ),
            ArticleBlock.paragraph(_vaccineIntro),
          ],
        );
      case 'Nutrition':
        return ArticleContent(
          tags: 'Nutrition • Pet Care',
          readers: readers,
          blocks: const [
            ArticleBlock.heading('Feeding with a plan'),
            ArticleBlock.paragraph(
              'Balanced nutrition is the foundation of a long, healthy life. Choose a complete '
              'and balanced food made for your pet’s life stage—puppy or kitten, adult, or '
              'senior—and measure portions instead of free-feeding. Sudden food changes can '
              'upset the stomach, so switch gradually over seven to ten days by mixing in a '
              'little more of the new food each day.',
            ),
            ArticleBlock.callout(
              'What to watch for',
              'Healthy pets keep a steady weight, have a shiny coat, and produce firm stools. '
                  'If you notice repeated vomiting, loose stools lasting more than a day, or a '
                  'sudden loss of appetite, talk to your veterinarian before changing the diet again.',
            ),
            ArticleBlock.heading('Treats and fresh water'),
            ArticleBlock.paragraph(
              'Treats should stay under about ten percent of daily calories. Keep fresh water '
              'available at all times and wash bowls daily. Foods such as chocolate, grapes, '
              'onions, and xylitol are toxic to pets and should always be kept out of reach.',
            ),
          ],
        );
      case 'Adoption':
        return ArticleContent(
          tags: 'Adoption • First Days',
          readers: readers,
          blocks: const [
            ArticleBlock.heading('Making the first days easy'),
            ArticleBlock.paragraph(
              'The first days in a new home are a big adjustment. Prepare a quiet, safe space '
              'with a bed, water, food, and a few toys before your new friend arrives, and keep '
              'introductions to family members and other pets slow and calm. Let your pet '
              'explore at their own pace instead of rushing affection.',
            ),
            ArticleBlock.callout(
              'Signs your pet is settling in',
              'Eating regularly, using the litter box or going outside on schedule, and starting '
                  'to seek out your company are all good signs. Hiding or a smaller appetite for '
                  'the first day or two is common; if it lasts longer, contact the shelter or '
                  'your vet.',
            ),
            ArticleBlock.heading('Build a routine'),
            ArticleBlock.paragraph(
              'Consistent feeding, play, and rest times help your pet feel secure. Plan a vet '
              'visit within the first week for a health check and to confirm the vaccination '
              'schedule your shelter provided.',
            ),
          ],
        );
      default:
        return ArticleContent(
          tags: 'Training • Behavior',
          readers: readers,
          blocks: const [
            ArticleBlock.heading('Start with short, positive sessions'),
            ArticleBlock.paragraph(
              'Pets learn best through short, friendly sessions of five to ten minutes. Reward '
              'the behavior you want right away with a treat, praise, or play, and keep cues '
              'simple and consistent so everyone in the household uses the same words. Patience '
              'matters more than repetition.',
            ),
            ArticleBlock.callout(
              'Keep it positive',
              'Avoid punishment; it can create fear and slow learning. If your pet seems tired, '
                  'distracted, or stressed, end on an easy success and try again later.',
            ),
            ArticleBlock.heading('Make it part of daily life'),
            ArticleBlock.paragraph(
              'Practice during everyday moments, like asking for a sit before meals or a calm '
              'greeting at the door. Regular exercise and mental games such as puzzle feeders '
              'also reduce unwanted behaviors caused by boredom.',
            ),
          ],
        );
    }
  }
}
