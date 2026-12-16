/// English to Cebuano vocabulary for the words a pupil can tap in a story.
///
/// # Where this data comes from
///
/// Every entry was written for this project, by hand, for the words that
/// actually appear in the stories. Nothing is downloaded, nothing is machine
/// translated at runtime, and there is no account, key or network call
/// anywhere near this file.
///
/// The wording follows everyday Cebuano as spoken in schools and homes, and
/// the headword is the dictionary form a Grade 4 pupil would meet in a
/// dictionary: the infinitive for a verb ("gud" for to buy), the plain noun
/// for a thing ("merkado"), and the plain word for an idea ("maayo").
///
/// # Licence
///
/// This is the project's own content and ships with the app under the same
/// terms as the rest of the stories. It carries no third-party licence
/// because no third-party data was used.
///
/// # Review status
///
/// [CebuanoEntry.needsReview] marks a word whose best translation is not
/// certain - either because Cebuano has no single equivalent, or because two
/// common English words map to the same Cebuano word and the headword needs
/// a teacher's eye. Those entries carry a note explaining the choice. The
/// panel in the app shows the note, so nothing is presented to a child as
/// settled fact when it is not. A native speaker should sign off on the
/// marked entries before the app is used as classroom material.
library;

/// One English word and its Cebuano translation.
class CebuanoEntry {
  /// The English word, in lower case.
  final String word;

  /// The Cebuano translation, in the dictionary form.
  final String cebuano;

  /// A short note about the meaning, the context, or an alternative word.
  final String note;

  /// True when the translation should be checked by a native speaker.
  final bool needsReview;

  const CebuanoEntry({
    required this.word,
    required this.cebuano,
    this.note = '',
    this.needsReview = false,
  });
}

/// The translations, keyed by the lower-case English word.
const Map<String, CebuanoEntry> kCebuanoVocabulary = {
  // --- The story's key words ---------------------------------------------
  'whispering': CebuanoEntry(
    word: 'whispering',
    cebuano: 'hudhud',
    note: 'To whisper. The river "hudhud" is speaking softly.',
  ),
  'harvest': CebuanoEntry(
    word: 'harvest',
    cebuano: 'pamngag',
    note: 'The gathering of ripe crops; also the harvest season.',
  ),
  'market': CebuanoEntry(
    word: 'market',
    cebuano: 'merkado',
    note: 'The place where people buy and sell. "Palike" is market day.',
  ),
  'village': CebuanoEntry(
    word: 'village',
    cebuano: 'pueblo',
    note: 'A small community of homes.',
  ),
  'coins': CebuanoEntry(
    word: 'coins',
    cebuano: 'barya',
    note: 'Round pieces of money.',
  ),
  'basket': CebuanoEntry(
    word: 'basket',
    cebuano: 'hamnong',
    note: 'A woven container carried on the arm.',
  ),
  'community': CebuanoEntry(
    word: 'community',
    cebuano: 'komunidad',
    note: 'People who live and work together.',
  ),
  'together': CebuanoEntry(
    word: 'together',
    cebuano: 'kaayo',
    note: 'In company with each other.',
  ),
  'carefully': CebuanoEntry(
    word: 'carefully',
    cebuano: 'maingat',
    note: 'With great care, so nothing is spilled or broken.',
  ),
  'reminding': CebuanoEntry(
    word: 'reminding',
    cebuano: 'hinumot',
    note: 'To remind; to help someone remember.',
  ),
  'vendors': CebuanoEntry(
    word: 'vendors',
    cebuano: 'mga tindero',
    note: 'The people who sell in the market.',
  ),

  // --- Words from the story text ------------------------------------------
  'a': CebuanoEntry(word: 'a', cebuano: 'usa'),
  'again': CebuanoEntry(word: 'again', cebuano: 'usab'),
  'and': CebuanoEntry(word: 'and', cebuano: 'ug'),
  'asked': CebuanoEntry(
    word: 'asked',
    cebuano: 'nagpangutana',
    note: 'To ask a question.',
  ),
  'at': CebuanoEntry(word: 'at', cebuano: 'sa'),
  'be': CebuanoEntry(word: 'be', cebuano: 'ka', note: 'To be; to exist.'),
  'because': CebuanoEntry(
    word: 'because',
    cebuano: 'kay',
    note: 'The reason why. "Tungod" is used the same way.',
  ),
  'buy': CebuanoEntry(
    word: 'buy',
    cebuano: 'gud',
    note: 'To buy. The same word also means to cook or prepare food.',
  ),
  'called': CebuanoEntry(
    word: 'called',
    cebuano: 'nagtawag',
    note: 'To call out to someone.',
  ),
  'carried': CebuanoEntry(
    word: 'carried',
    cebuano: 'nagdala',
    note: 'To carry something along.',
  ),
  'counted': CebuanoEntry(
    word: 'counted',
    cebuano: 'gipibilang',
    note: 'To count, one by one.',
  ),
  'day': CebuanoEntry(word: 'day', cebuano: 'adlaw'),
  'did': CebuanoEntry(
    word: 'did',
    cebuano: 'gini',
    note: 'The marker for a finished action in the past.',
  ),
  'down': CebuanoEntry(word: 'down', cebuano: 'ubos'),
  'drop': CebuanoEntry(
    word: 'drop',
    cebuano: 'pugsa',
    note: 'To fall or to let something fall.',
  ),
  'early': CebuanoEntry(word: 'early', cebuano: 'dali'),
  'every': CebuanoEntry(word: 'every', cebuano: 'matag'),
  'everything': CebuanoEntry(word: 'everything', cebuano: 'tanan'),
  'filled': CebuanoEntry(
    word: 'filled',
    cebuano: 'gipuno',
    note: 'To fill up until it is full.',
  ),
  'finished': CebuanoEntry(
    word: 'finished',
    cebuano: 'natapos',
    note: 'Already done; completed.',
  ),
  'fish': CebuanoEntry(word: 'fish', cebuano: 'isda'),
  'folks': CebuanoEntry(
    word: 'folks',
    cebuano: 'ka mga tawo',
    note: 'People in general.',
  ),
  'food': CebuanoEntry(word: 'food', cebuano: 'kaon'),
  'for': CebuanoEntry(word: 'for', cebuano: 'para'),
  'fresh': CebuanoEntry(word: 'fresh', cebuano: 'bag-o'),
  'friendly': CebuanoEntry(
    word: 'friendly',
    cebuano: 'maibigan',
    note: 'Kind and pleasant to be with. Worth a native speaker\'s check.',
    needsReview: true,
  ),
  'from': CebuanoEntry(word: 'from', cebuano: 'gikan sa'),
  'fruits': CebuanoEntry(word: 'fruits', cebuano: 'mga prutas'),
  'good': CebuanoEntry(word: 'good', cebuano: 'maayo'),
  'goods': CebuanoEntry(word: 'goods', cebuano: 'mga kalakal'),
  'had': CebuanoEntry(word: 'had', cebuano: 'adunay'),
  'has': CebuanoEntry(word: 'has', cebuano: 'adunay'),
  'helping': CebuanoEntry(
    word: 'helping',
    cebuano: 'nagtabang',
    note: 'To help; to give a hand.',
  ),
  'her': CebuanoEntry(
    word: 'her',
    cebuano: 'niya',
    note: 'Belonging to her, she says "iyang".',
  ),
  'home': CebuanoEntry(word: 'home', cebuano: 'uyab'),
  'in': CebuanoEntry(word: 'in', cebuano: 'sa'),
  'is': CebuanoEntry(word: 'is', cebuano: 'mao', note: 'It is; this is.'),
  'it': CebuanoEntry(
    word: 'it',
    cebuano: 'kana',
    note: 'That one; the thing just spoken about.',
  ),
  'keep': CebuanoEntry(
    word: 'keep',
    cebuano: 'kuyogon',
    note: 'To hold on to; to keep safe.',
  ),
  'like': CebuanoEntry(
    word: 'like',
    cebuano: 'gusto',
    note: 'To enjoy; to find good.',
  ),
  'long': CebuanoEntry(
    word: 'long',
    cebuano: 'dug-long',
    note: 'Long in time. "Silay" is used for something long and thin.',
  ),
  'looked': CebuanoEntry(
    word: 'looked',
    cebuano: 'tanawa',
    note: 'To look; to see.',
  ),
  'made': CebuanoEntry(
    word: 'made',
    cebuano: 'gina',
    note: 'The marker for a finished action in the past.',
  ),
  'maria': CebuanoEntry(
    word: 'maria',
    cebuano: 'Maria',
    note: 'A person\'s name, so it stays the same.',
  ),
  'morning': CebuanoEntry(word: 'morning', cebuano: 'kaagahan'),
  'mother': CebuanoEntry(word: 'mother', cebuano: 'nanay'),
  'not': CebuanoEntry(word: 'not', cebuano: 'dili'),
  'now': CebuanoEntry(word: 'now', cebuano: 'karon'),
  'of': CebuanoEntry(
    word: 'of',
    cebuano: 'ni',
    note: 'Belonging to. It is put before the name or thing.',
  ),
  'old': CebuanoEntry(
    word: 'old',
    cebuano: 'gulang',
    note: 'Aged; grown old. "Daan" means old as in long ago.',
  ),
  'on': CebuanoEntry(word: 'on', cebuano: 'sa'),
  'one': CebuanoEntry(word: 'one', cebuano: 'usa'),
  'our': CebuanoEntry(word: 'our', cebuano: 'ato'),
  'out': CebuanoEntry(
    word: 'out',
    cebuano: 'gikan',
    note: 'Away from inside; outside.',
  ),
  'people': CebuanoEntry(word: 'people', cebuano: 'mga tawo'),
  'place': CebuanoEntry(word: 'place', cebuano: 'lugod'),
  'purse': CebuanoEntry(
    word: 'purse',
    cebuano: 'sling',
    note: 'A small bag that holds money.',
  ),
  'remember': CebuanoEntry(
    word: 'remember',
    cebuano: 'hinumot',
    note: 'To recall; to bring back to mind.',
  ),
  'river': CebuanoEntry(word: 'river', cebuano: 'suba'),
  'said': CebuanoEntry(
    word: 'said',
    cebuano: 'nagsulti',
    note: 'To speak; to say.',
  ),
  'she': CebuanoEntry(word: 'she', cebuano: 'siya'),
  'small': CebuanoEntry(word: 'small', cebuano: 'gamay'),
  'soft': CebuanoEntry(
    word: 'soft',
    cebuano: 'manghina',
    note: 'Soft to the touch; gentle.',
  ),
  'something': CebuanoEntry(
    word: 'something',
    cebuano: 'butang',
    note: 'A thing; some thing or other. Worth a native speaker\'s check.',
    needsReview: true,
  ),
  'sound': CebuanoEntry(word: 'sound', cebuano: 'tunog'),
  'still': CebuanoEntry(
    word: 'still',
    cebuano: 'padulag',
    note: 'Not moving; quiet.',
  ),
  'story': CebuanoEntry(word: 'story', cebuano: 'istorya'),
  'telling': CebuanoEntry(
    word: 'telling',
    cebuano: 'nagsulti',
    note: 'To tell a story; to speak.',
  ),
  'thanked': CebuanoEntry(
    word: 'thanked',
    cebuano: 'makisalamat',
    note: 'To say thank you.',
  ),
  'that': CebuanoEntry(word: 'that', cebuano: 'kadtong'),
  'the': CebuanoEntry(word: 'the', cebuano: 'ang'),
  'their': CebuanoEntry(word: 'their', cebuano: 'ila'),
  'they': CebuanoEntry(word: 'they', cebuano: 'sila'),
  'this': CebuanoEntry(word: 'this', cebuano: 'kini'),
  'thought': CebuanoEntry(
    word: 'thought',
    cebuano: 'hunong',
    note: 'To think over something.',
  ),
  'time': CebuanoEntry(word: 'time', cebuano: 'panahon'),
  'to': CebuanoEntry(word: 'to', cebuano: 'para'),
  'too': CebuanoEntry(word: 'too', cebuano: 'usab', note: 'Also; as well.'),
  'tried': CebuanoEntry(
    word: 'tried',
    cebuano: 'tiningkag',
    note:
        'To try; to attempt. "Gusto" is used the same way. Worth a native '
        'speaker\'s check.',
    needsReview: true,
  ),
  'understood': CebuanoEntry(
    word: 'understood',
    cebuano: 'nakat-on',
    note: 'To understand; to know the meaning of.',
  ),
  'us': CebuanoEntry(word: 'us', cebuano: 'kami'),
  'vegetables': CebuanoEntry(word: 'vegetables', cebuano: 'mga gulay'),
  'walked': CebuanoEntry(
    word: 'walked',
    cebuano: 'naglakad',
    note: 'To walk; to go on foot.',
  ),
  'want': CebuanoEntry(
    word: 'want',
    cebuano: 'gusto',
    note: 'To wish for; to like to have.',
  ),
  'was': CebuanoEntry(
    word: 'was',
    cebuano: 'na',
    note: 'The marker for a finished action in the past.',
  ),
  'water': CebuanoEntry(word: 'water', cebuano: 'tubig'),
  'way': CebuanoEntry(
    word: 'way',
    cebuano: 'paraan',
    note: 'A manner or method. "Dalan" is a path or road.',
  ),
  'when': CebuanoEntry(
    word: 'when',
    cebuano: 'kanus-a',
    note: 'At what time; at the moment that.',
  ),
  'why': CebuanoEntry(word: 'why', cebuano: 'ngano', note: 'For what reason.'),
  'with': CebuanoEntry(
    word: 'with',
    cebuano: 'tambalan',
    note: 'Together with; alongside.',
  ),
  'work': CebuanoEntry(word: 'work', cebuano: 'trabaho'),
  'would': CebuanoEntry(
    word: 'would',
    cebuano: 'una',
    note:
        'Used for a habit in the past, and for a polite request. Worth a '
        'native speaker\'s check.',
    needsReview: true,
  ),
  'year': CebuanoEntry(word: 'year', cebuano: 'tuig'),
  // --- The target vocabulary of the eight sessions -------------------------
  // The Cebuano (and Filipino) below are the ones printed in the client's own
  // session documents, not machine translations.
  'arranged': CebuanoEntry(
    word: 'arranged',
    cebuano: 'Gihan-ay',
    note: 'Put things in order.',
  ),
  'watered': CebuanoEntry(
    word: 'watered',
    cebuano: 'Gibubuan og tubig',
    note: 'Gave water to plants.',
  ),
  'cooperation': CebuanoEntry(
    word: 'cooperation',
    cebuano: 'Pagtinabangay',
    note: 'Working together to reach a goal.',
  ),
  'household': CebuanoEntry(
    word: 'household',
    cebuano: 'May kalabotan sa panimalay',
    note: 'Relating to a home and its daily tasks.',
  ),
  'responsibility': CebuanoEntry(
    word: 'responsibility',
    cebuano: 'Responsibilidad',
    note: 'A task or duty that someone should do.',
  ),
  'elderly': CebuanoEntry(
    word: 'elderly',
    cebuano: 'tigulang',
    note: 'An older person.',
  ),
  'kindness': CebuanoEntry(
    word: 'kindness',
    cebuano: 'pagkamaayo',
    note: 'Being caring and helpful.',
  ),
  'assisted': CebuanoEntry(
    word: 'assisted',
    cebuano: 'gitabangan',
    note: 'Helped someone.',
  ),
  'respect': CebuanoEntry(
    word: 'respect',
    cebuano: 'pagtahod',
    note: 'Treating others with care.',
  ),
  'visitor': CebuanoEntry(
    word: 'visitor',
    cebuano: 'bisita',
    note: 'Someone who comes to a place.',
  ),
  'politely': CebuanoEntry(
    word: 'politely',
    cebuano: 'sa matinahurong paagi',
    note: 'In a respectful way.',
  ),
  'quietly': CebuanoEntry(
    word: 'quietly',
    cebuano: 'sa hilom nga paagi',
    note: 'Without making much noise.',
  ),
  'guided': CebuanoEntry(
    word: 'guided',
    cebuano: 'gigiyahan',
    note: 'Showed someone where to go.',
  ),
  // Session 4 - The Helpful Classmates
  'unfamiliar': CebuanoEntry(
    word: 'unfamiliar',
    cebuano: 'dili pamilyar',
    note: 'Not known or recognized.',
  ),
  'explained': CebuanoEntry(
    word: 'explained',
    cebuano: 'gipasabot',
    note: 'Made something easier to understand.',
  ),
  'paragraph': CebuanoEntry(
    word: 'paragraph',
    cebuano: 'parapo',
    note: 'A group of sentences about one main idea.',
  ),
  'clue': CebuanoEntry(
    word: 'clue',
    cebuano: 'timailhan',
    note: 'Information that helps someone understand or solve something.',
  ),
  'confused': CebuanoEntry(
    word: 'confused',
    cebuano: 'naglibog',
    note: 'Unsure or unable to understand something.',
  ),
  // Session 5 - Our School Garden
  'seedlings': CebuanoEntry(
    word: 'seedlings',
    cebuano: 'mga punla',
    note: 'Young plants.',
  ),
  'regularly': CebuanoEntry(
    word: 'regularly',
    cebuano: 'kanunay sa gitakdang panahon',
    note: 'At repeated or planned times.',
  ),
  'maintain': CebuanoEntry(
    word: 'maintain',
    cebuano: 'atimanon',
    note: 'Take care of something so it stays in good condition.',
  ),
  'soil': CebuanoEntry(
    word: 'soil',
    cebuano: 'yuta',
    note: 'The top layer of earth where plants can grow.',
  ),
  'weeds': CebuanoEntry(
    word: 'weeds',
    cebuano: 'mga sagbot',
    note: 'Plants growing where they are not wanted.',
  ),
  // Session 6 - The Safe Road
  'slippery': CebuanoEntry(
    word: 'slippery',
    cebuano: 'danlog',
    note: 'Easy to slide on.',
  ),
  'suggested': CebuanoEntry(
    word: 'suggested',
    cebuano: 'gisugyot',
    note: 'Offered an idea or recommendation.',
  ),
  'conditions': CebuanoEntry(
    word: 'conditions',
    cebuano: 'mga kahimtang',
    note: 'The way things are at a particular time.',
  ),
  'pedestrian': CebuanoEntry(
    word: 'pedestrian',
    cebuano: 'tawo nga naglakaw',
    note: 'A person walking along a road or path.',
  ),
  'cautiously': CebuanoEntry(
    word: 'cautiously',
    cebuano: 'sa mabinantayong paagi',
    note: 'Carefully, to avoid danger or mistakes.',
  ),
  // Session 7 - Helping Our Barangay
  'collected': CebuanoEntry(
    word: 'collected',
    cebuano: 'gipundok',
    note: 'Gathered things together.',
  ),
  'organized': CebuanoEntry(
    word: 'organized',
    cebuano: 'gihan-ay',
    note: 'Arranged things in order.',
  ),
  'supplies': CebuanoEntry(
    word: 'supplies',
    cebuano: 'mga gamit',
    note: 'Materials or items needed for a task.',
  ),
  'participated': CebuanoEntry(
    word: 'participated',
    cebuano: 'miapil',
    note: 'Took part in an activity.',
  ),
  // Session 8 - Learning About Our Place
  'photographs': CebuanoEntry(
    word: 'photographs',
    cebuano: 'mga litrato',
    note: 'Pictures taken with a camera.',
  ),
  'contribute': CebuanoEntry(
    word: 'contribute',
    cebuano: 'motampo',
    note: 'Give or do something to help.',
  ),
  'discover': CebuanoEntry(
    word: 'discover',
    cebuano: 'madiskobre',
    note: 'Find out something new.',
  ),
  'memories': CebuanoEntry(
    word: 'memories',
    cebuano: 'mga handumanan',
    note: 'Things remembered from the past.',
  ),
  'tradition': CebuanoEntry(
    word: 'tradition',
    cebuano: 'tradisyon',
    note: 'A custom or practice passed from one generation to another.',
  ),
};
