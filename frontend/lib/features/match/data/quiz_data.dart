class QuizOption {
  const QuizOption(this.id, this.label);

  final String id;
  final String label;
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.options,
  });

  final String id;
  final String title;
  final String subtitle;
  final List<QuizOption> options;
}

class QuizStep {
  const QuizStep(this.questions);

  final List<QuizQuestion> questions;
}

/// Id pertanyaan (dipakai juga oleh MatchEngine).
class Q {
  Q._();

  static const species = 'species';
  static const size = 'size';
  static const age = 'age';
  static const experience = 'experience';
  static const training = 'training';
  static const specialCare = 'special_care';
  static const space = 'space';
  static const timeHome = 'time_home';
  static const household = 'household';
  static const activity = 'activity';
  static const exercise = 'exercise';
  static const alone = 'alone';
  static const grooming = 'grooming';
  static const budget = 'budget';
  static const emergency = 'emergency';
  static const temperament = 'temperament';
  static const shedding = 'shedding';
  static const noise = 'noise';
  static const approval = 'approval';
  static const commitment = 'commitment';
  static const travel = 'travel';
}

/// 7 langkah kuis, masing-masing 3 pertanyaan (langkah 3 = contoh dari desain).
class QuizData {
  QuizData._();

  static const List<QuizStep> steps = [
    // 1. Preferensi hewan
    QuizStep([
      QuizQuestion(
        id: Q.species,
        title: 'Which pet are you looking for?',
        subtitle: 'Pick the companion that feels right for you.',
        options: [
          QuizOption('dog', 'Dog'),
          QuizOption('cat', 'Cat'),
          QuizOption('any', 'Either one'),
        ],
      ),
      QuizQuestion(
        id: Q.size,
        title: 'What size do you prefer?',
        subtitle: 'Think about your space and how much you can handle.',
        options: [
          QuizOption('small', 'Small'),
          QuizOption('medium', 'Medium'),
          QuizOption('large', 'Large'),
          QuizOption('any', 'Any size'),
        ],
      ),
      QuizQuestion(
        id: Q.age,
        title: 'What age are you open to?',
        subtitle: 'Younger pets need more training and attention.',
        options: [
          QuizOption('baby', 'Puppy or kitten'),
          QuizOption('young', 'Young adult'),
          QuizOption('adult', 'Adult'),
          QuizOption('any', 'Any age'),
        ],
      ),
    ]),
    // 2. Pengalaman
    QuizStep([
      QuizQuestion(
        id: Q.experience,
        title: 'Have you cared for a pet before?',
        subtitle: 'Be honest, we will match you with pets that suit you.',
        options: [
          QuizOption('never', 'Never'),
          QuizOption('little', 'A little'),
          QuizOption('yes', 'Yes, I have experience'),
        ],
      ),
      QuizQuestion(
        id: Q.training,
        title: 'How comfortable are you with training?',
        subtitle: 'Some pets need patient guidance and a steady routine.',
        options: [
          QuizOption('not_yet', 'Not yet'),
          QuizOption('somewhat', 'Somewhat'),
          QuizOption('very', 'Very comfortable'),
        ],
      ),
      QuizQuestion(
        id: Q.specialCare,
        title: 'Can you handle special care needs?',
        subtitle: 'Such as medication, a strict diet, or extra vet visits.',
        options: [
          QuizOption('no', 'No'),
          QuizOption('maybe', 'Maybe'),
          QuizOption('yes', 'Yes'),
        ],
      ),
    ]),
    // 3. Rumah & keluarga (contoh dari desain)
    QuizStep([
      QuizQuestion(
        id: Q.space,
        title: 'What’s your living space like?',
        subtitle:
            'Some pets need extra room to run, while others thrive indoors.',
        options: [
          QuizOption('apartment', 'Apartment or condo'),
          QuizOption('house', 'House without a yard'),
          QuizOption('yard', 'House with a yard'),
        ],
      ),
      QuizQuestion(
        id: Q.timeHome,
        title: 'How much time can you spend at home daily?',
        subtitle: 'Pets need regular companionship, feeding, and playtime.',
        options: [
          QuizOption('lt4', 'Less than 4 hours'),
          QuizOption('mid', '4–8 hours'),
          QuizOption('gt8', 'More than 8 hours'),
        ],
      ),
      QuizQuestion(
        id: Q.household,
        title: 'Do you have kids or other pets at home?',
        subtitle:
            'This helps us match you with pets comfortable around family or other animals.',
        options: [
          QuizOption('kids', 'Young children'),
          QuizOption('pets', 'Other pets'),
          QuizOption('both', 'Both children and pets'),
          QuizOption('none', 'Neither'),
        ],
      ),
    ]),
    // 4. Aktivitas
    QuizStep([
      QuizQuestion(
        id: Q.activity,
        title: 'How active is your daily lifestyle?',
        subtitle: 'Active pets need regular walks and play.',
        options: [
          QuizOption('relaxed', 'Relaxed'),
          QuizOption('moderate', 'Moderately active'),
          QuizOption('active', 'Very active'),
        ],
      ),
      QuizQuestion(
        id: Q.exercise,
        title: 'How much daily exercise can you give a pet?',
        subtitle: 'Include walks, playtime, and time outdoors.',
        options: [
          QuizOption('lt30', 'Under 30 minutes'),
          QuizOption('mid', '30–60 minutes'),
          QuizOption('gt60', 'Over 1 hour'),
        ],
      ),
      QuizQuestion(
        id: Q.alone,
        title: 'How long would your pet be home alone?',
        subtitle: 'Some pets get bored or anxious when left alone.',
        options: [
          QuizOption('rarely', 'Rarely alone'),
          QuizOption('up4', 'Up to 4 hours'),
          QuizOption('up8', '4–8 hours'),
          QuizOption('gt8', 'More than 8 hours'),
        ],
      ),
    ]),
    // 5. Kesiapan perawatan
    QuizStep([
      QuizQuestion(
        id: Q.grooming,
        title: 'How much grooming can you handle?',
        subtitle: 'Long-haired pets need brushing and regular trims.',
        options: [
          QuizOption('minimal', 'Minimal'),
          QuizOption('weekly', 'Weekly'),
          QuizOption('daily', 'Daily brushing is fine'),
        ],
      ),
      QuizQuestion(
        id: Q.budget,
        title: 'Are you ready for monthly pet expenses?',
        subtitle: 'Food, supplies, and routine vet visits add up.',
        options: [
          QuizOption('tight', 'Tight but manageable'),
          QuizOption('comfortable', 'Comfortable'),
          QuizOption('plenty', 'Very comfortable'),
        ],
      ),
      QuizQuestion(
        id: Q.emergency,
        title: 'Can you cover emergency vet costs?',
        subtitle: 'Unexpected illness or injury can happen at any time.',
        options: [
          QuizOption('unsure', 'Not sure yet'),
          QuizOption('savings', 'I have some savings'),
          QuizOption('plan', 'I have a plan or insurance'),
        ],
      ),
    ]),
    // 6. Kepribadian
    QuizStep([
      QuizQuestion(
        id: Q.temperament,
        title: 'What personality fits you best?',
        subtitle: 'Every pet has its own character.',
        options: [
          QuizOption('calm', 'Calm and gentle'),
          QuizOption('playful', 'Playful and energetic'),
          QuizOption('independent', 'Independent and quiet'),
        ],
      ),
      QuizQuestion(
        id: Q.shedding,
        title: 'How do you feel about shedding?',
        subtitle: 'Fur on clothes and furniture comes with many pets.',
        options: [
          QuizOption('low', 'Very little'),
          QuizOption('some', 'A little is okay'),
          QuizOption('fine', 'Not a problem'),
        ],
      ),
      QuizQuestion(
        id: Q.noise,
        title: 'How do you feel about noise?',
        subtitle: 'Some pets bark or meow more than others.',
        options: [
          QuizOption('quiet', 'I need quiet'),
          QuizOption('some', 'Some noise is fine'),
          QuizOption('fine', 'Not a problem'),
        ],
      ),
    ]),
    // 7. Komitmen & rumah tangga
    QuizStep([
      QuizQuestion(
        id: Q.approval,
        title: 'Does everyone at home agree to adopt?',
        subtitle: 'Housemates and landlords should be on board too.',
        options: [
          QuizOption('yes', 'Yes, everyone agrees'),
          QuizOption('discussing', 'Still discussing'),
          QuizOption('landlord', 'I need to ask my landlord'),
        ],
      ),
      QuizQuestion(
        id: Q.commitment,
        title: 'Are you ready for a long-term commitment?',
        subtitle: 'Pets can live 10–15 years or more.',
        options: [
          QuizOption('life', 'Yes, for life'),
          QuizOption('thinking', 'Still thinking'),
          QuizOption('unsure', 'Not sure yet'),
        ],
      ),
      QuizQuestion(
        id: Q.travel,
        title: 'What happens when you travel?',
        subtitle: 'Plan who will care for your pet while you are away.',
        options: [
          QuizOption('help', 'Family or friends help'),
          QuizOption('sitter', 'Pet sitter or boarding'),
          QuizOption('noplan', 'No plan yet'),
        ],
      ),
    ]),
  ];
}
