/// Complete offline multilingual help for Story Word Help.
///
/// The app ships a small, curated glossary alongside the sessions. It covers
/// every English word a learner may tap in the eight sessions, plus the
/// proper names that appear in the stories.
///
/// # Coverage and quality status
///
/// Every definition is written for the meaning required by the stories, not
/// for every dictionary sense of the word. Definitions are full sentences in
/// each language, not merely two- or three-word translations.
///
/// The glossary is created for this application and contains no dictionary
/// source data from a third party. The original client material supplies the
/// story, the target vocabulary and the Filipino and Cebuano forms of those
/// target words. The sentences are authored locally and are intentionally
/// simple enough for Grade 4 learners.
///
/// Proper names are marked notApplicable because dictionary definitions are
/// unnecessary for story names. Lexicographic entries are complete and usable,
/// but they carry [WordHelpReview.needsReview] because a fluent Filipino or
/// Cebuano speaker should check the wording before the app is used as
/// classroom material. A review note is shown in the app for these entries.
library;

enum WordHelpReview { pass, needsReview, notApplicable }

class WordHelpGloss {
  const WordHelpGloss({
    required this.english,
    required this.filipino,
    required this.cebuano,
    required this.review,
    this.source = 'Authored for this app; no third-party dictionary copied.',
    this.note = '',
    this.contextVerified = true,
  });

  final String english;
  final String filipino;
  final String cebuano;
  final WordHelpReview review;
  final String source;
  final String note;
  final bool contextVerified;

  bool get isReady => review == WordHelpReview.pass;

  bool get isReview => review == WordHelpReview.needsReview;

  /// The short translation and the longer explanation for one language.
  ///
  /// Older glossary sentences put both in one line. The popup now shows them
  /// separately, without requiring a second data file.
  WordHelpLine lineFor(String language) {
    final raw = switch (language) {
      'filipino' => filipino,
      'cebuano' => cebuano,
      _ => english,
    };
    return WordHelpLine.fromSentence(raw, language);
  }
}

/// One language line in the word panel: a headword and its explanation.
class WordHelpLine {
  const WordHelpLine({required this.word, required this.definition});

  final String word;
  final String definition;

  static final _filPrefix = RegExp(
    r'^(?:ang|si)\s+(.+?)\s+ay\s+nangangahulugang\s+(.+)$',
    caseSensitive: false,
  );
  static final _filIs = RegExp(
    r'^(?:ang|si)\s+(.+?)\s+ay\s+(.+)$',
    caseSensitive: false,
  );
  static final _cebPrefix = RegExp(
    r'^ang\s+(.+?)\s+(?:nagpasabot|buot ipasabot)\s+nga\s+(.+)$',
    caseSensitive: false,
  );
  static final _cebIs = RegExp(
    r'^ang\s+(.+?)\s+usa ka\s+(.+)$',
    caseSensitive: false,
  );
  static final _enMeans = RegExp(
    r'^(.+?)\s+means\s+(.+)$',
    caseSensitive: false,
  );
  static final _enIs = RegExp(
    r'^(.+?)\s+(?:is|are)\s+(.+)$',
    caseSensitive: false,
  );

  factory WordHelpLine.fromSentence(String sentence, String language) {
    final text = sentence.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (text.isEmpty) return const WordHelpLine(word: '', definition: '');
    final patterns = switch (language) {
      'filipino' => [_filPrefix, _filIs],
      'cebuano' => [_cebPrefix, _cebIs],
      _ => [_enMeans, _enIs],
    };
    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match == null) continue;
      final head = _tidy(match.group(1)!);
      var body = _tidy(match.group(2)!);
      if (language == 'english' &&
          pattern == _enIs &&
          !body.toLowerCase().startsWith(RegExp(r'a |an |the '))) {
        body = '${_article(body)} $body';
      }
      if (head.isNotEmpty && body.isNotEmpty) {
        return WordHelpLine(word: head, definition: _sentence(body));
      }
    }
    return WordHelpLine(word: '', definition: _sentence(text));
  }

  static String _tidy(String value) =>
      value.trim().replaceAll(RegExp(r'[.]+$'), '');

  static String _sentence(String value) {
    if (value.isEmpty) return value;
    final first = value[0].toUpperCase() + value.substring(1);
    return first.endsWith('.') ? first : '$first.';
  }

  static String _article(String value) {
    final lower = value.toLowerCase();
    return RegExp(r'^[aeiou]').hasMatch(lower) ? 'An' : 'A';
  }
}

const Map<String, WordHelpGloss> kWordHelpGlossary = {
  'andrei': WordHelpGloss(
    english: 'Andrei is a boy in the story.',
    filipino: 'Si Andrei ay isang batang lalaki sa kwento.',
    cebuano: 'Si Andrei usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'andrey': WordHelpGloss(
    english: 'Andrey is a boy in the story.',
    filipino: 'Si Andrey ay isang batang lalaki sa kwento.',
    cebuano: 'Si Andrey usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'ayerah': WordHelpGloss(
    english: 'Ayerah is a girl in the story.',
    filipino: 'Si Ayerah ay isang batang babae sa kwento.',
    cebuano: 'Si Ayerah usa ka bata nga babae sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'cassandra': WordHelpGloss(
    english: 'Cassandra is a girl in the story.',
    filipino: 'Si Cassandra ay isang batang babae sa kwento.',
    cebuano: 'Si Cassandra usa ka bata nga babae sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'christian': WordHelpGloss(
    english: 'Christian is a boy in the story.',
    filipino: 'Si Christian ay isang batang lalaki sa kwento.',
    cebuano: 'Si Christian usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'clarence': WordHelpGloss(
    english: 'Clarence is a boy in the story.',
    filipino: 'Si Clarence ay isang batang lalaki sa kwento.',
    cebuano: 'Si Clarence usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'danilo': WordHelpGloss(
    english: 'Danilo is a boy in the story.',
    filipino: 'Si Danilo ay isang batang lalaki sa kwento.',
    cebuano: 'Si Danilo usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'elizabeth': WordHelpGloss(
    english: 'Elizabeth is a girl in the story.',
    filipino: 'Si Elizabeth ay isang batang babae sa kwento.',
    cebuano: 'Si Elizabeth usa ka bata nga babae sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'elvin': WordHelpGloss(
    english: 'Elvin is a boy in the story.',
    filipino: 'Si Elvin ay isang batang lalaki sa kwento.',
    cebuano: 'Si Elvin usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'eric': WordHelpGloss(
    english: 'Eric is a boy in the story.',
    filipino: 'Si Eric ay isang batang lalaki sa kwento.',
    cebuano: 'Si Eric usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'frank': WordHelpGloss(
    english: 'Frank is a boy in the story.',
    filipino: 'Si Frank ay isang batang lalaki sa kwento.',
    cebuano: 'Si Frank usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'gleen': WordHelpGloss(
    english: 'Gleen is part of the name Maria Gleen, a girl in the story.',
    filipino:
        'Ang Gleen ay bahagi ng pangalang Maria Gleen, isang batang babae sa kwento.',
    cebuano:
        'Ang Gleen bahin sa ngalang Maria Gleen, usa ka bata nga babae sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'hanna': WordHelpGloss(
    english: 'Hanna is a girl in the story.',
    filipino: 'Si Hanna ay isang batang babae sa kwento.',
    cebuano: 'Si Hanna usa ka bata nga babae sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'irish': WordHelpGloss(
    english: 'Irish is a girl in the story.',
    filipino: 'Si Irish ay isang batang babae sa kwento.',
    cebuano: 'Si Irish usa ka bata nga babae sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'ivan': WordHelpGloss(
    english: 'Ivan is a boy in the story.',
    filipino: 'Si Ivan ay isang batang lalaki sa kwento.',
    cebuano: 'Si Ivan usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'jazzriel': WordHelpGloss(
    english: 'Jazzriel is a child in the story.',
    filipino: 'Si Jazzriel ay isang bata sa kwento.',
    cebuano: 'Si Jazzriel usa ka bata sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'jean': WordHelpGloss(
    english: 'Jean is a name used in the story.',
    filipino: 'Si Jean ay pangalan ng isang tao sa kwento.',
    cebuano: 'Si Jean usa ka ngalan sa usa ka tawo sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'jed': WordHelpGloss(
    english: 'Jed is a boy in the story.',
    filipino: 'Si Jed ay isang batang lalaki sa kwento.',
    cebuano: 'Si Jed usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'jessie': WordHelpGloss(
    english: 'Jessie is a child in the story.',
    filipino: 'Si Jessie ay isang bata sa kwento.',
    cebuano: 'Si Jessie usa ka bata sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'jheffe': WordHelpGloss(
    english: 'Jheffe is a boy in the story.',
    filipino: 'Si Jheffe ay isang batang lalaki sa kwento.',
    cebuano: 'Si Jheffe usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'jhelibeth': WordHelpGloss(
    english: 'Jhelibeth is a girl in the story.',
    filipino: 'Si Jhelibeth ay isang batang babae sa kwento.',
    cebuano: 'Si Jhelibeth usa ka bata nga babae sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'jio': WordHelpGloss(
    english: 'Jio is a boy in the story.',
    filipino: 'Si Jio ay isang batang lalaki sa kwento.',
    cebuano: 'Si Jio usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'john': WordHelpGloss(
    english: 'John is a boy in the story.',
    filipino: 'Si John ay isang batang lalaki sa kwento.',
    cebuano: 'Si John usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'jomel': WordHelpGloss(
    english: 'Jomel is a boy in the story.',
    filipino: 'Si Jomel ay isang batang lalaki sa kwento.',
    cebuano: 'Si Jomel usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'joyful': WordHelpGloss(
    english: 'Joyful is a child in the story.',
    filipino: 'Si Joyful ay isang bata sa kwento.',
    cebuano: 'Si Joyful usa ka bata sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'jr': WordHelpGloss(
    english: 'Jr is short for Junior and follows a name that may be shared.',
    filipino:
        'Ang Jr ay maikling anyo ng Junior at sumusunod sa isang pangalan.',
    cebuano: 'Ang Jr mubo nga porma sa Junior ug mosunod sa usa ka ngalan.',
    review: WordHelpReview.notApplicable,
  ),
  'katelyn': WordHelpGloss(
    english: 'Katelyn is a girl in the story.',
    filipino: 'Si Katelyn ay isang batang babae sa kwento.',
    cebuano: 'Si Katelyn usa ka bata nga babae sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'kyrie': WordHelpGloss(
    english: 'Kyrie is a child in the story.',
    filipino: 'Si Kyrie ay isang bata sa kwento.',
    cebuano: 'Si Kyrie usa ka bata sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'laica': WordHelpGloss(
    english: 'Laica is a girl in the story.',
    filipino: 'Si Laica ay isang batang babae sa kwento.',
    cebuano: 'Si Laica usa ka bata nga babae sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'larissa': WordHelpGloss(
    english: 'Larissa is part of the name Hanna Larissa, a girl in the story.',
    filipino:
        'Ang Larissa ay bahagi ng pangalang Hanna Larissa, isang batang babae sa kwento.',
    cebuano:
        'Ang Larissa bahin sa ngalang Hanna Larissa, usa ka bata nga babae sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'lj': WordHelpGloss(
    english: 'LJ is the first part of the name LJ Matt, a boy in the story.',
    filipino:
        'Ang LJ ay unang bahagi ng pangalang LJ Matt, isang batang lalaki sa kwento.',
    cebuano:
        'Ang LJ mao ang una bahin sa ngalang LJ Matt, usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'love': WordHelpGloss(
    english: 'Love is part of the name Jheffe Love, a boy in the story.',
    filipino:
        'Ang Love ay bahagi ng pangalang Jheffe Love, isang batang lalaki sa kwento.',
    cebuano:
        'Ang Love bahin sa ngalang Jheffe Love, usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'marco': WordHelpGloss(
    english: 'Marco is part of the name John Marco, a boy in the story.',
    filipino:
        'Ang Marco ay bahagi ng pangalang John Marco, isang batang lalaki sa kwento.',
    cebuano:
        'Ang Marco bahin sa ngalang John Marco, usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'maria': WordHelpGloss(
    english: 'Maria is a girl in the story.',
    filipino: 'Si Maria ay isang batang babae sa kwento.',
    cebuano: 'Si Maria usa ka bata nga babae sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'marian': WordHelpGloss(
    english: 'Marian is part of the name Marian Jean in the story.',
    filipino: 'Ang Marian ay bahagi ng pangalang Marian Jean sa kwento.',
    cebuano: 'Ang Marian bahin sa ngalang Marian Jean sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'mark': WordHelpGloss(
    english: 'Mark is a boy in the story.',
    filipino: 'Si Mark ay isang batang lalaki sa kwento.',
    cebuano: 'Si Mark usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'matt': WordHelpGloss(
    english: 'Matt is part of the name LJ Matt, a boy in the story.',
    filipino:
        'Ang Matt ay bahagi ng pangalang LJ Matt, isang batang lalaki sa kwento.',
    cebuano:
        'Ang Matt bahin sa ngalang LJ Matt, usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'may': WordHelpGloss(
    english: 'May is part of the name Irish May, a girl in the story.',
    filipino:
        'Ang May ay bahagi ng pangalang Irish May, isang batang babae sa kwento.',
    cebuano:
        'Ang May bahin sa ngalang Irish May, usa ka bata nga babae sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'meldred': WordHelpGloss(
    english: 'Meldred is a name used in the story.',
    filipino: 'Si Meldred ay pangalan ng isang tao sa kwento.',
    cebuano: 'Si Meldred usa ka ngalan sa usa ka tawo sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'nick': WordHelpGloss(
    english: 'Nick is a boy in the story.',
    filipino: 'Si Nick ay isang batang lalaki sa kwento.',
    cebuano: 'Si Nick usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'reonah': WordHelpGloss(
    english: 'Reonah is a girl in the story.',
    filipino: 'Si Reonah ay isang batang babae sa kwento.',
    cebuano: 'Si Reonah usa ka bata nga babae sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'riane': WordHelpGloss(
    english: 'Riane is part of the name Riane Jed in the story.',
    filipino: 'Ang Riane ay bahagi ng pangalang Riane Jed sa kwento.',
    cebuano: 'Ang Riane bahin sa ngalang Riane Jed sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'ricks': WordHelpGloss(
    english: 'Ricks is the first part of the name Ricks John in the story.',
    filipino: 'Ang Ricks ay unang bahagi ng pangalang Ricks John sa kwento.',
    cebuano: 'Ang Ricks mao ang una bahin sa ngalang Ricks John sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'rigie': WordHelpGloss(
    english: 'Rigie is a girl in the story.',
    filipino: 'Si Rigie ay isang batang babae sa kwento.',
    cebuano: 'Si Rigie usa ka bata nga babae sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'roy': WordHelpGloss(
    english: 'Roy is a boy in the story.',
    filipino: 'Si Roy ay isang batang lalaki sa kwento.',
    cebuano: 'Si Roy usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'russel': WordHelpGloss(
    english: 'Russel is part of the name Mark Russel in the story.',
    filipino: 'Ang Russel ay bahagi ng pangalang Mark Russel sa kwento.',
    cebuano: 'Ang Russel bahin sa ngalang Mark Russel sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'sweet': WordHelpGloss(
    english: 'Sweet is a name used in the story.',
    filipino: 'Si Sweet ay pangalan ng isang tao sa kwento.',
    cebuano: 'Si Sweet usa ka ngalan sa usa ka tawo sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'trexie': WordHelpGloss(
    english: 'Trexie is a child in the story.',
    filipino: 'Si Trexie ay isang bata sa kwento.',
    cebuano: 'Si Trexie usa ka bata sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'thristan': WordHelpGloss(
    english: 'Thristan is a boy in the story.',
    filipino: 'Si Thristan ay isang batang lalaki sa kwento.',
    cebuano: 'Si Thristan usa ka bata nga lalaki sa istorya.',
    review: WordHelpReview.notApplicable,
  ),
  'a': WordHelpGloss(
    english: 'The word a is used before one thing that has not been named yet.',
    filipino:
        'Ang salitang a ay ginagamit bago ang isang bagay na hindi pa napapangalanan.',
    cebuano:
        'Ang pulong a gigamit sa atubangan sa usa ka butang nga wala pa gihingan.',
    review: WordHelpReview.needsReview,
  ),
  'about': WordHelpGloss(
    english: 'The word about tells what a topic is concerned with.',
    filipino:
        'Ang salitang about ay nagsasabi kung anong paksa ang pinag-uusapan.',
    cebuano:
        'Ang pulong about nagsulti kung unsa nga hilisgutan ang gipagahisgutan.',
    review: WordHelpReview.needsReview,
  ),
  'all': WordHelpGloss(
    english: 'All means every person or thing in a group.',
    filipino:
        'Ang salitang lahat ay nangangahulugang bawat tao o bagay sa isang pangkat.',
    cebuano:
        'Ang pulong tanan nagpasabot nga matag tawo o butang sa usa ka grupo.',
    review: WordHelpReview.needsReview,
  ),
  'an': WordHelpGloss(
    english: 'The word an is used before a vowel sound is spoken.',
    filipino: 'Ang salitang an ay ginagamit bago ang isang tunog na patinig.',
    cebuano: 'Ang pulong an gigamit sa atubangan sa usa ka tingog nga paatras.',
    review: WordHelpReview.needsReview,
  ),
  'and': WordHelpGloss(
    english: 'The word and joins two words, phrases or people into one group.',
    filipino:
        'Ang salitang at ay pinag-uugnay ang dalawang salita o tao sa isang pangkat.',
    cebuano:
        'Ang pulong ug nagdugtong sa duha ka pulong o tawo sa usa ka grupo.',
    review: WordHelpReview.needsReview,
  ),
  'as': WordHelpGloss(
    english:
        'The word as can mean in the same way, or in the role of someone or something.',
    filipino:
        'Ang salitang as ay maaaring mangahulugang sa parehong paraan o bilang isang tungkulin.',
    cebuano:
        'Ang pulong as mahimong nagpasabot sa sama nga paagi, o isip usa ka papel.',
    review: WordHelpReview.needsReview,
  ),
  'at': WordHelpGloss(
    english: 'The word at tells the place or time where something happens.',
    filipino:
        'Ang salitang sa ay nagsasabi kung saan o kailan nangyayari ang isang bagay.',
    cebuano:
        'Ang pulong sa nagsulti kung diin o kanus-a mahitabo ang usa ka butang.',
    review: WordHelpReview.needsReview,
  ),
  'because': WordHelpGloss(
    english: 'The word because gives the reason for something.',
    filipino: 'Ang salitang dahil ay nagbibigay ng dahilan ng isang bagay.',
    cebuano: 'Ang pulong tungod naghatag sa rason sa usa ka butang.',
    review: WordHelpReview.needsReview,
  ),
  'can': WordHelpGloss(
    english: 'The word can shows that somebody is able to do something.',
    filipino:
        'Ang salitang kaya ay nagpapakita na may kakayahan ang isang tao.',
    cebuano: 'Ang pulong maka nagpakita nga kaya sa us aka tawo ang buhat.',
    review: WordHelpReview.needsReview,
  ),
  'day': WordHelpGloss(
    english:
        'A day is the time from morning until night passes to the next morning.',
    filipino: 'Ang araw ay ang oras mula umaga hanggang sa susunod na umaga.',
    cebuano:
        'Ang adlaw mao ang panahon gikan sa kaagahan hangtod sa sunod nga kaagahan.',
    review: WordHelpReview.needsReview,
  ),
  'did': WordHelpGloss(
    english: 'The word did shows that an action happened in the past.',
    filipino:
        'Ang salitang ginawa ay nagpapakita na ang isang kilos ay naganap na.',
    cebuano: 'Ang pulong naka nagpakita nga usa ka lihok nahitabo.',
    review: WordHelpReview.needsReview,
  ),
  'do': WordHelpGloss(
    english: 'To do means to perform an action or complete a task.',
    filipino:
        'Ang gumawa ay nangangahulugang magsagawa o tapusin ang isang gawain.',
    cebuano:
        'Ang paghimo nagpasabot og pagpahigayon o paghuman sa us aka buluhaton.',
    review: WordHelpReview.needsReview,
  ),
  'each': WordHelpGloss(
    english: 'The word each means every one separately and one at a time.',
    filipino:
        'Ang salitang bawat ay nangangahulugang lahat ng isa at isa hanggang matapos.',
    cebuano: 'Ang pulong matag usa nagpasabot og matag usa nga tagsa tagsa.',
    review: WordHelpReview.needsReview,
  ),
  'for': WordHelpGloss(
    english:
        'The word for means intended for someone, because of something, or with a purpose.',
    filipino:
        'Ang salitang para sa ay nangangahulugang para sa isang tao o dahil sa isang bagay.',
    cebuano:
        'Ang pulong para sa nagpasabot og gidisenyo alang sa usa ka tawo, tungod sa usa ka butang, o alang sa usa ka tinguha.',
    review: WordHelpReview.needsReview,
  ),
  'he': WordHelpGloss(
    english: 'The word he is used for a boy or a man already known.',
    filipino:
        'Ang salitang siya ay ginagamit para sa isang batang lalaki o lalaking kilala na.',
    cebuano:
        'Ang pulong siya gigamit alang sa usa ka batang lalaki o lalaki nga nailhan na.',
    review: WordHelpReview.needsReview,
  ),
  'her': WordHelpGloss(
    english: 'The word her means belonging to a girl or a woman.',
    filipino:
        'Ang salitang kanya ay nangangahulugang pag-aari ng isang batang babae.',
    cebuano:
        'Ang pulong niya nagpasabot nga ang pagpanag-iya sa usa ka batang babae o babae.',
    review: WordHelpReview.needsReview,
  ),
  'him': WordHelpGloss(
    english: 'The word him is used for a boy or a man already mentioned.',
    filipino:
        'Ang salitang kanya ay ginagamit para sa isang batang lalaki na pinag-uusapan.',
    cebuano:
        'Ang pulong niya gigamit alang sa usa ka batang lalaki o lalaki nga nahisgotan na.',
    review: WordHelpReview.needsReview,
  ),
  'i': WordHelpGloss(
    english: 'The word I is the one the speaker uses for himself or herself.',
    filipino:
        'Ang salitang ako ay ginagamit ng nagsasalita para sa kanyang sarili.',
    cebuano: 'Ang pulong ako gigamit sa nagsulti para sa iyang kaugalingon.',
    review: WordHelpReview.needsReview,
  ),
  'in': WordHelpGloss(
    english: 'The word in tells where something is located.',
    filipino: 'Ang salitang sa ay nagsasabi kung nasaan ang isang bagay.',
    cebuano: 'Ang pulong sa nagsulti kung diin nahimutang ang usa ka butang.',
    review: WordHelpReview.needsReview,
  ),
  'is': WordHelpGloss(
    english: 'The word is is one form of be for one person or thing.',
    filipino:
        'Ang salitang ay isang anyo ng pandiwa na be para sa isang tao o bagay.',
    cebuano: 'Ang pulong kay usa ka porma sa be alang sa usa ka tawo o butang.',
    review: WordHelpReview.needsReview,
  ),
  'it': WordHelpGloss(
    english: 'The word it is used for one thing or animal already named.',
    filipino:
        'Ang salitang ito ay ginagamit para sa isang bagay o hayop na nabanggit na.',
    cebuano:
        'Ang pulong kini gigamit alang sa usa ka butang o hayop nga gihisgotan na.',
    review: WordHelpReview.needsReview,
  ),
  'let': WordHelpGloss(
    english: 'The word let means allow someone to do something.',
    filipino:
        'Ang salitang payagan ay nangangahulugang pahintulutan ang isang tao.',
    cebuano:
        'Ang pulong tugotan nagpasabot nga pasagdan ang usa ka tawo sa pagbuhat.',
    review: WordHelpReview.needsReview,
  ),
  'many': WordHelpGloss(
    english: 'Many means a large number of people or things.',
    filipino:
        'Ang salitang marami ay nangangahulugang malaking bilang ng tao o bagay.',
    cebuano: 'Ang pulong daghan nagpasabot nga daghang mga tawo o butang.',
    review: WordHelpReview.needsReview,
  ),
  'me': WordHelpGloss(
    english:
        'The word me is used for the speaker after an action or preposition.',
    filipino:
        'Ang salitang ako ay ginagamit para sa nagsasalita pagkatapos ng isang kilos.',
    cebuano:
        'Ang pulong ako gigamit sa nagsulti human sa usa ka lihok o preposition.',
    review: WordHelpReview.needsReview,
  ),
  'more': WordHelpGloss(
    english: 'More means a larger amount or a larger number.',
    filipino:
        'Ang salitang higit ay nangangahulugang mas malaking halaga o bilang.',
    cebuano:
        'Ang pulong dugang nagpasabot nga mas daghan o mas dako nga gidaghanon.',
    review: WordHelpReview.needsReview,
  ),
  'no': WordHelpGloss(
    english: 'The word no means not any, not true, or nothing.',
    filipino:
        'Ang salitang hindi ay nangangahulugang wala, hindi totoo, o napakaintindi.',
    cebuano: 'Ang pulong wala nagpasabot nga walay kahimtang o dili tinuod.',
    review: WordHelpReview.needsReview,
  ),
  'not': WordHelpGloss(
    english: 'The word not makes a word or an action negative.',
    filipino:
        'Ang salitang hindi ginagawang negatibo ang isang salita o kilos.',
    cebuano: 'Ang pulong dili naghimo nga negatibo ang us aka pulong o lihok.',
    review: WordHelpReview.needsReview,
  ),
  'of': WordHelpGloss(
    english: 'The word of shows belonging or a relationship to something.',
    filipino:
        'Ang salitang ng ay nagpapakita ng pag-aari o ugnayan sa isang bagay.',
    cebuano:
        'Ang pulong sa nagpakita og pagpanag-iya o kalabutan sa us aka butang.',
    review: WordHelpReview.needsReview,
  ),
  'on': WordHelpGloss(
    english:
        'The word on shows that something is touching a surface or is found there.',
    filipino:
        'Ang salitang sa ibabaw ay nagpapakita na may bagay na nakalapat o nakapatong sa isang bagay.',
    cebuano:
        'Ang pulong sa ibabaw nagpakita nga adunay butang nga nagdungan o gibutang sa ibabaw.',
    review: WordHelpReview.needsReview,
  ),
  'once': WordHelpGloss(
    english: 'Once means one time, or at an earlier time.',
    filipino:
        'Ang salitang minsan ay nangangahulugang isang beses o noong nakaraan.',
    cebuano:
        'Ang pulong us aka beses nagpasabot nga usa ka higayon o kaniadto.',
    review: WordHelpReview.needsReview,
  ),
  'our': WordHelpGloss(
    english: 'The word our means belonging to us.',
    filipino: 'Ang salitang atin ay nangangahulugang pag-aari natin.',
    cebuano: 'Ang pulong nato nagpasabot nga pagpanag-iya nato.',
    review: WordHelpReview.needsReview,
  ),
  'she': WordHelpGloss(
    english: 'The word she is used for a girl or a woman already known.',
    filipino:
        'Ang salitang siya ay ginagamit para sa isang batang babae o babaeng kilala na.',
    cebuano:
        'Ang pulong siya gigamit alang sa usa ka batang babae o babae nga nailhan na.',
    review: WordHelpReview.needsReview,
  ),
  'that': WordHelpGloss(
    english: 'That is the one being pointed to or talked about.',
    filipino: 'Ang salitang iyon ay nagpapakita ng bagay na pinag-uusapan.',
    cebuano: 'Ang pulong kana nagpakita sa butang nga gihisgotan.',
    review: WordHelpReview.needsReview,
  ),
  'the': WordHelpGloss(
    english: 'The is used before a person or thing known to the speaker.',
    filipino:
        'Ang salitang ang ginagamit bago ang isang taong o bagay na kilala.',
    cebuano:
        'Ang pulong ang gigamit sa atubangan sa usa ka tawo o butang nga nailhan.',
    review: WordHelpReview.needsReview,
  ),
  'their': WordHelpGloss(
    english: 'The word their means belonging to them.',
    filipino: 'Ang salitang kanila ay nangangahulugang pag-aari nila.',
    cebuano: 'Ang pulong ila nagpasabot nga pagpanag-iya nila.',
    review: WordHelpReview.needsReview,
  ),
  'them': WordHelpGloss(
    english: 'Them is used for the people or things already mentioned.',
    filipino:
        'Ang salitang kanila ay ginagamit para sa mga taong o bagay na binanggit na.',
    cebuano:
        'Ang pulong ila gigamit alang sa mga tawo o butang nga gihisgotan na.',
    review: WordHelpReview.needsReview,
  ),
  'then': WordHelpGloss(
    english: 'The word then can mean at that time or afterwards.',
    filipino:
        'Ang salitang noon ay nangangahulugang sa oras na iyon o pagkatapos.',
    cebuano:
        'Ang pulong nianang higayona nagpasabot nga sa maong panahon o human niana.',
    review: WordHelpReview.needsReview,
  ),
  'they': WordHelpGloss(
    english: 'They means those people or those things already named.',
    filipino:
        'Ang salitang sila ay nangangahulugang ang mga taong o bagay na binanggit na.',
    cebuano:
        'Ang pulong sila nagpasabot nga ang mga tawo o mga butang nga gihisgotan na.',
    review: WordHelpReview.needsReview,
  ),
  'to': WordHelpGloss(
    english: 'The word to can show direction or introduce an action.',
    filipino:
        'Ang salitang sa ay nagpapakita ng direksiyon o nagsisimula ng kilos.',
    cebuano:
        'Ang pulong sa nagpakita sa direksiyon o nagsugod sa usa ka lihok.',
    review: WordHelpReview.needsReview,
  ),
  'until': WordHelpGloss(
    english: 'Until marks the time when something happens or stops.',
    filipino:
        'Ang salitang hanggang ay nagmarka ng oras na maaaring mangyari o huminto.',
    cebuano:
        'Ang pulong hangtod nagmarka sa panahon nga mahitabo o mohunong ang usa ka butang.',
    review: WordHelpReview.needsReview,
  ),
  'up': WordHelpGloss(
    english: 'Up means toward a higher place or position.',
    filipino:
        'Ang salitang pataas ay nangangahulugang patungo sa mas mataas na lugar.',
    cebuano: 'Ang pulong pataas nagpasabot nga modulong sa mas taas nga lugar.',
    review: WordHelpReview.needsReview,
  ),
  'us': WordHelpGloss(
    english: 'The word us means us together after an action or preposition.',
    filipino:
        'Ang salitang kami ay nangangahulugang tayo na kasama pagkatapos ng kilos.',
    cebuano:
        'Ang pulong kami nagpasabot nga kita nga magkauban human sa usa ka lihok.',
    review: WordHelpReview.needsReview,
  ),
  'we': WordHelpGloss(
    english: 'We means the speaker and one or more other people.',
    filipino:
        'Ang salitang kami ay ang nagsasalita at ang iba pang tao kasama niya.',
    cebuano:
        'Ang pulong kami mao ang nagsulti ug us aka o daghan pang tawo nga kauban.',
    review: WordHelpReview.needsReview,
  ),
  'what': WordHelpGloss(
    english: 'What asks about a thing, action or choice.',
    filipino: 'Ang salitang ano ay nagtatanong tungkol sa isang bagay o kilos.',
    cebuano: 'Ang pulong unsa nagpangutana bahin sa usa ka butang o lihok.',
    review: WordHelpReview.needsReview,
  ),
  'when': WordHelpGloss(
    english: 'When asks about time or names the moment something happens.',
    filipino:
        'Ang salitang kailan ay nagtatanong tungkol sa oras o nagsasaad ng pagkakataon.',
    cebuano:
        'Ang pulong kanus-a nagpangutana bahin sa panahon o naghisgot sa higayon nga mahitabo ang us aka butang.',
    review: WordHelpReview.needsReview,
  ),
  'will': WordHelpGloss(
    english: 'Will shows that something is going to happen.',
    filipino:
        'Ang salitang ay magpapakita na ang isang bagay ay mangyayari na.',
    cebuano: 'Ang pulong mo nagpakita nga usa ka butang ang mahitabo.',
    review: WordHelpReview.needsReview,
  ),
  'with': WordHelpGloss(
    english: 'With means together with, or by using something.',
    filipino:
        'Ang salitang kasama ay nangangahulugang magkasama o gamit ang isang bagay.',
    cebuano:
        'Ang pulong uban nagpasabot nga magkauban o maggamit sa usa ka butang.',
    review: WordHelpReview.needsReview,
  ),
  'you': WordHelpGloss(
    english: 'You is the word used for the person being spoken to.',
    filipino: 'Ang salitang ikaw ay ginagamit para sa taong kinakausap.',
    cebuano: 'Ang pulong ikaw gigamit alang sa tawo nga giistorya.',
    review: WordHelpReview.needsReview,
  ),
  'arranged': WordHelpGloss(
    english: 'Arranged means things were put in order or in the right place.',
    filipino:
        'Ang inayos ay nangangahulugang pinag-ayos ang mga bagay nang maayos at sunod-sunod.',
    cebuano: 'Ang gihan-ay buot ipasabot nga gihimo nga maayos ang mga butang.',
    review: WordHelpReview.needsReview,
  ),
  'asked': WordHelpGloss(
    english: 'Asked means someone said words to get an answer or help.',
    filipino:
        'Ang asked ay nangangahulugang sinabi ang isang bagay para humingi ng sagot o tulong.',
    cebuano:
        'Ang asked nagpasabot nga adunay giingon aron mangutana og tubag o tabang.',
    review: WordHelpReview.needsReview,
  ),
  'assisted': WordHelpGloss(
    english: 'Assisted means helped someone.',
    filipino:
        'Ang tinulungan ay nangangahulugang binigyan ng tulong ang isang tao.',
    cebuano:
        'Ang gitabangan buot ipasabot nga gihatagan og tabang ang usa ka tawo.',
    review: WordHelpReview.needsReview,
  ),
  'bags': WordHelpGloss(
    english: 'Bags are containers used to carry things.',
    filipino:
        'Ang bags ay mga lalagyang ginagamit sa pagdala ng mga kagamitan.',
    cebuano: 'Ang bags mga lalagyan nga gigamit sa pagdala sa mga butang.',
    review: WordHelpReview.needsReview,
  ),
  'barangay': WordHelpGloss(
    english:
        'A barangay is a small local community or its local office in the Philippines.',
    filipino:
        'Ang barangay ay isang maliit na komunidad o ang lokal na tanggapan nito sa Pilipinas.',
    cebuano:
        'Ang barangay usa ka gamay nga komunidad o ang lokal nga opisina sa Pilipinas.',
    review: WordHelpReview.needsReview,
  ),
  'began': WordHelpGloss(
    english: 'Began means started.',
    filipino: 'Ang began ay nangangahulugang nagsimula.',
    cebuano: 'Ang began nagpasabot nga nagsugod.',
    review: WordHelpReview.needsReview,
  ),
  'better': WordHelpGloss(
    english: 'Better means improved or more suitable.',
    filipino: 'Ang better ay nangangahulugang mas maayos o mas angkop.',
    cebuano: 'Ang better nagpasabot nga mas maayo o mas haom.',
    review: WordHelpReview.needsReview,
  ),
  'big': WordHelpGloss(
    english: 'Big means large in size.',
    filipino: 'Ang big ay nangangahulugang malaki sa laki.',
    cebuano: 'Ang big nagpasabot nga dako sa kadako.',
    review: WordHelpReview.needsReview,
  ),
  'bright': WordHelpGloss(
    english: 'Bright means full of light.',
    filipino: 'Ang bright ay nangangahulugang puno ng liwanag.',
    cebuano: 'Ang bright nagpasabot nga puno sa kahayag.',
    review: WordHelpReview.needsReview,
  ),
  'busy': WordHelpGloss(
    english: 'Busy means having many things to do.',
    filipino: 'Ang busy ay nangangahulugang maraming kailangang gawin.',
    cebuano: 'Ang busy nagpasabot nga daghang butang ang kinahanglan buhaton.',
    review: WordHelpReview.needsReview,
  ),
  'care': WordHelpGloss(
    english: 'Care means looking after something with attention.',
    filipino: 'Ang care ay nangangahulugang pag-aalaga nang may atensyon.',
    cebuano: 'Ang care nagpasabot nga pag-atiman nga adunay pagtagad.',
    review: WordHelpReview.needsReview,
  ),
  'carried': WordHelpGloss(
    english: 'Carried means moved something while holding it.',
    filipino: 'Ang dinala ay nangangahulugang kinuha at inilipat habang hawak.',
    cebuano:
        'Ang gidala buot ipasabot nga gibitbit samtang nagbalhin sa lain nga lugar.',
    review: WordHelpReview.needsReview,
  ),
  'cars': WordHelpGloss(
    english: 'Cars are road vehicles used to move people or things.',
    filipino:
        'Ang cars ay mga sasakyang pandadaanan na ginagamit sa pagdadala ng tao o gamit.',
    cebuano:
        'Ang cars mga sakyanan nga gigamit sa pagdala sa mga tawo o mga butang.',
    review: WordHelpReview.needsReview,
  ),
  'cautiously': WordHelpGloss(
    english: 'Cautiously means carefully, so no one is hurt.',
    filipino:
        'Ang nang maingat ay nangangahulugang ginawa nang may pag-iingat.',
    cebuano:
        'Ang sa mabinantayong paagi buot ipasabot nga gibuhat nga adunay pag-amping.',
    review: WordHelpReview.needsReview,
  ),
  'child': WordHelpGloss(
    english: 'A child is a young person.',
    filipino: 'Ang child ay isang batang tao.',
    cebuano: 'Ang child usa ka bata nga tawo.',
    review: WordHelpReview.needsReview,
  ),
  'children': WordHelpGloss(
    english: 'Children are young people.',
    filipino: 'Ang children ay mga batang tao.',
    cebuano: 'Ang children mga bata nga tawo.',
    review: WordHelpReview.needsReview,
  ),
  'church': WordHelpGloss(
    english: 'A church is a building where people gather to worship.',
    filipino:
        'Ang church ay isang gusali kung saan nagtitipon ang mga tao upang sumamba.',
    cebuano:
        'Ang church usa ka bilding diin magtigom ang mga tawo para magsimba.',
    review: WordHelpReview.needsReview,
  ),
  'class': WordHelpGloss(
    english: 'A class is a group of learners taught together.',
    filipino:
        'Ang class ay isang pangkat ng mga mag-aaral na pinag-aaralan nang sama-sama.',
    cebuano: 'Ang class usa ka grupo sa mga tinun-an nga gitudlo magkauban.',
    review: WordHelpReview.needsReview,
  ),
  'clean': WordHelpGloss(
    english: 'Clean means free from dirt.',
    filipino: 'Ang clean ay nangangahulugang malinis at walang dumi.',
    cebuano: 'Ang clean nagpasabot nga limpyo ug walay hugaw.',
    review: WordHelpReview.needsReview,
  ),
  'clue': WordHelpGloss(
    english:
        'A clue is information that helps someone understand or solve something.',
    filipino:
        'Ang palatandaan ay impormasyon na tumutulong maunawaan o matugunan ang isang bagay.',
    cebuano:
        'Ang timailhan buot ipasabot nga impormasyon nga makatabang sa pagsabot o pagsulbad.',
    review: WordHelpReview.needsReview,
  ),
  'collected': WordHelpGloss(
    english: 'Collected means gathered things together.',
    filipino: 'Ang tinipon ay nangangahulugang pinagsama ang mga bagay.',
    cebuano: 'Ang gipundok buot ipasabot nga gitigom ang mga butang.',
    review: WordHelpReview.needsReview,
  ),
  'come': WordHelpGloss(
    english: 'Come means move or travel towards the speaker or a place.',
    filipino:
        'Ang come ay nangangahulugang lumipat o pumunta patungo sa nagsasalita o isang lugar.',
    cebuano:
        'Ang come nagpasabot nga molihok o moadto sa nagsulti o sa usa ka lugar.',
    review: WordHelpReview.needsReview,
  ),
  'community': WordHelpGloss(
    english: 'A community is a group of people who live and work together.',
    filipino:
        'Ang pamayanan ay isang pangkat ng mga taong naninirahan nang magkakasama.',
    cebuano:
        'Ang komunidad buot ipasabot nga grupo sa mga tawo nga nagpuyo ug nagtrabaho magkauban.',
    review: WordHelpReview.needsReview,
  ),
  'conditions': WordHelpGloss(
    english: 'Conditions are the way things are at a certain time.',
    filipino: 'Ang mga kalagayan ay kung paano ang sitwasyon sa isang oras.',
    cebuano:
        'Ang mga kahimtang buot ipasabot nga kung unsa ka maayo ang sitwasyon sa us aka higayon.',
    review: WordHelpReview.needsReview,
  ),
  'confused': WordHelpGloss(
    english: 'Confused means not sure what to think or do.',
    filipino:
        'Ang nalilito ay nangangahulugang hindi mapa-isip-isip o hindi maunawaan.',
    cebuano:
        'Ang naglibog buot ipasabot nga nagkadugmok ang iyang hunahuna kung unsa ang buhaton.',
    review: WordHelpReview.needsReview,
  ),
  'contribute': WordHelpGloss(
    english: 'Contribute means give something or help make something happen.',
    filipino: 'Ang mag-ambag ay nangangahulugang magbigay o tumulong.',
    cebuano:
        'Ang motampo buot ipasabot nga motampo og usa ka butang o tabang sa us aka kalihokan.',
    review: WordHelpReview.needsReview,
  ),
  'cooperation': WordHelpGloss(
    english: 'Cooperation means people working together towards the same goal.',
    filipino:
        'Ang pakikipagtulungan ay nangangahulugang sama-samang pagtatrabaho para sa iisang layunin.',
    cebuano:
        'Ang pagtinabangay buot ipasabot nga magtinabangay sa us aka tumong.',
    review: WordHelpReview.needsReview,
  ),
  'discover': WordHelpGloss(
    english: 'Discover means find out something you did not know before.',
    filipino:
        'Ang matuklasan ay nangangahulugang malaman ang hindi pa alam noon.',
    cebuano:
        'Ang madiskobre buot ipasabot nga mahibal-an ang wala pa nahibaloan kaniadto.',
    review: WordHelpReview.needsReview,
  ),
  'elderly': WordHelpGloss(
    english: 'An elderly person is an older person.',
    filipino: 'Ang matanda ay isang taong may mahabang edad.',
    cebuano: 'Ang tigulang usa ka tawo nga adunay daghang tuig.',
    review: WordHelpReview.needsReview,
  ),
  'explained': WordHelpGloss(
    english: 'Explained means made something clearer or easier to understand.',
    filipino: 'Ang ipinaliwanag ay nangangahulugang ipinaliwanag nang malinaw.',
    cebuano: 'Ang gipasabot buot ipasabot nga gipaklaro aron masabtan.',
    review: WordHelpReview.needsReview,
  ),
  'felt': WordHelpGloss(
    english:
        'Felt means experienced or became aware of something in the body or mind.',
    filipino: 'Ang felt ay nangangahulugang naramdaman sa katawan o isipan.',
    cebuano: 'Ang felt nagpasabot nga nasinati o naila ang lawas o hunahuna.',
    review: WordHelpReview.needsReview,
  ),
  'floor': WordHelpGloss(
    english: 'The floor is the flat surface inside a room that you walk on.',
    filipino:
        'Ang floor ay ang patag na sahig sa loob ng bahay na tinutuntungan.',
    cebuano:
        'Ang floor mao ang patag nga salog sa sulod sa kwarto nga lakawan.',
    review: WordHelpReview.needsReview,
  ),
  'folks': WordHelpGloss(
    english: 'Folks means people, especially members of a family or community.',
    filipino:
        'Ang folks ay nangangahulugang mga tao, lalo na ang pamilya o komunidad.',
    cebuano:
        'Ang folks nagpasabot nga mga tawo, ilabi na ang pamilya o komunidad.',
    review: WordHelpReview.needsReview,
  ),
  'friends': WordHelpGloss(
    english: 'Friends are people you know and like spending time with.',
    filipino: 'Ang friends ay mga taong kilala mo at gusto mong kasama.',
    cebuano: 'Ang friends mga tawo nga nailhan nimo ug ganahan nimo nga kuyog.',
    review: WordHelpReview.needsReview,
  ),
  'garden': WordHelpGloss(
    english:
        'A garden is a piece of land where plants are grown and cared for.',
    filipino:
        'Ang garden ay isang lupang taniman kung saan inaalagaan ang mga halaman.',
    cebuano: 'Ang garden usa ka yuta diin gipadako ang mga tanum ug atimanon.',
    review: WordHelpReview.needsReview,
  ),
  'gate': WordHelpGloss(
    english: 'A gate is a movable barrier that closes an entrance.',
    filipino: 'Ang gate ay isang harang na isinasara sa pasukan.',
    cebuano: 'Ang gate usa ka babag nga gilampos sa entrada.',
    review: WordHelpReview.needsReview,
  ),
  'gave': WordHelpGloss(
    english: 'Gave means handed something to someone else.',
    filipino: 'Ang gave ay nangangahulugang ibinigay sa isang tao.',
    cebuano: 'Ang gave nagpasabot nga gihatag sa usa ka tawo.',
    review: WordHelpReview.needsReview,
  ),
  'get': WordHelpGloss(
    english: 'Get means receive, obtain, or understand.',
    filipino: 'Ang get ay nangangahulugang matanggap, makuha, o maunawaan.',
    cebuano: 'Ang get nagpasabot nga madawat, makuha, o masabtan.',
    review: WordHelpReview.needsReview,
  ),
  'glad': WordHelpGloss(
    english: 'Glad means happy about something.',
    filipino: 'Ang glad ay nangangahulugang masaya sa isang bagay.',
    cebuano: 'Ang glad nagpasabot nga malipay sa usa ka butang.',
    review: WordHelpReview.needsReview,
  ),
  'go': WordHelpGloss(
    english: 'Go means move from one place to another.',
    filipino:
        'Ang go ay nangangahulugang lumipat mula sa isang lugar patungo sa iba.',
    cebuano:
        'Ang go nagpasabot nga molihok gikan sa us aka lugar adto sa lain.',
    review: WordHelpReview.needsReview,
  ),
  'good': WordHelpGloss(
    english: 'Good means kind, helpful, suitable, or of high quality.',
    filipino:
        'Ang good ay nangangahulugang mabuti, kapaki-pakinabang, o kaaya-aya.',
    cebuano: 'Ang good nagpasabot nga maayo, mapuslanon, o angay.',
    review: WordHelpReview.needsReview,
  ),
  'got': WordHelpGloss(
    english: 'Got means received or obtained something.',
    filipino: 'Ang got ay nangangahulugang natanggap o nakuha.',
    cebuano: 'Ang got nagpasabot nga nadawat o nakuha.',
    review: WordHelpReview.needsReview,
  ),
  'grow': WordHelpGloss(
    english: 'Grow means become bigger or develop over time.',
    filipino:
        'Ang grow ay nangangahulugang lumaki o umunlad sa paglipas ng panahon.',
    cebuano: 'Ang grow nagpasabot nga molambo o motubo sa paglabay sa panahon.',
    review: WordHelpReview.needsReview,
  ),
  'guided': WordHelpGloss(
    english:
        'Guided means showed someone where to go or helped them understand.',
    filipino:
        'Ang ginabayan ay nangangahulugang ipinakita kung paano puntahan.',
    cebuano: 'Ang gigiyahan buot ipasabot nga giuban sa husto nga dalan.',
    review: WordHelpReview.needsReview,
  ),
  'had': WordHelpGloss(
    english: 'Had means possessed or experienced something in the past.',
    filipino: 'Ang had ay nangangahulugang nagkaroon o nakaranas sa nakaraan.',
    cebuano: 'Ang had nagpasabot nga kaniadto aduna o nasinati.',
    review: WordHelpReview.needsReview,
  ),
  'hall': WordHelpGloss(
    english: 'A hall is a large room or building used by many people.',
    filipino: 'Ang hall ay isang malaking silid o gusali para sa maraming tao.',
    cebuano: 'Ang hall usa ka dako nga kwarto o bilding para sa daghang tawo.',
    review: WordHelpReview.needsReview,
  ),
  'heard': WordHelpGloss(
    english: 'Heard means listened to sounds with the ears.',
    filipino: 'Ang heard ay nangangahulugang narinig gamit ang tainga.',
    cebuano: 'Ang heard nagpasabot nga nadungog gamit ang dalunggan.',
    review: WordHelpReview.needsReview,
  ),
  'help': WordHelpGloss(
    english: 'Help means do something for someone who needs it.',
    filipino:
        'Ang help ay nangangahulugang gumawa ng isang bagay para sa taong nangangailangan.',
    cebuano:
        'Ang help nagpasabot nga mohimo og usa ka butang alang sa tawo nga nagkinahanglan.',
    review: WordHelpReview.needsReview,
  ),
  'helped': WordHelpGloss(
    english: 'Helped means gave help to someone.',
    filipino: 'Ang helped ay nangangahulugang tumulong sa isang tao.',
    cebuano: 'Ang helped nagpasabot nga mitabang sa usa ka tawo.',
    review: WordHelpReview.needsReview,
  ),
  'home': WordHelpGloss(
    english: 'Home is the place where a person or family lives.',
    filipino:
        'Ang home ay ang lugar kung saan nakatira ang isang tao o pamilya.',
    cebuano: 'Ang home mao ang lugar diin nagpuyo ang usa ka tawo o pamilya.',
    review: WordHelpReview.needsReview,
  ),
  'house': WordHelpGloss(
    english: 'A house is a building where people live.',
    filipino: 'Ang house ay isang gusali kung saan nakatira ang mga tao.',
    cebuano: 'Ang house usa ka bilding diin nagpuyo ang mga tawo.',
    review: WordHelpReview.needsReview,
  ),
  'household': WordHelpGloss(
    english: 'Household means things or people in a home and its daily life.',
    filipino:
        'Ang pambahay ay nangangahulugang lahat ng tao o gawaing nasa loob ng tahanan.',
    cebuano:
        'Ang may kalabotan sa panimalay buot ipasabot nga ang tanan nga nahisakop sa balay ug sa mga buhaton didto.',
    review: WordHelpReview.needsReview,
  ),
  'hugged': WordHelpGloss(
    english: 'Hugged means held someone closely because of affection.',
    filipino:
        'Ang hugged ay nangangahulugang niyakap ang isang tao dahil sa pagmamahal.',
    cebuano:
        'Ang hugged nagpasabot nga gihimang niya ang us aka tawo tungod sa gugma.',
    review: WordHelpReview.needsReview,
  ),
  'job': WordHelpGloss(
    english: 'A job is a task or piece of work that someone must do.',
    filipino: 'Ang job ay isang gawain o bahagi ng trabaho na dapat gawin.',
    cebuano:
        'Ang job usa ka buluhaton o bahin sa trabaho nga kinahanglan buhaton.',
    review: WordHelpReview.needsReview,
  ),
  'keep': WordHelpGloss(
    english: 'Keep means continue to hold, have, or do something.',
    filipino:
        'Ang keep ay nangangahulugang patuloy na gawin o hawakan ang isang bagay.',
    cebuano:
        'Ang keep nagpasabot nga padayon nga buhaton o kuptan ang us aka butang.',
    review: WordHelpReview.needsReview,
  ),
  'keeps': WordHelpGloss(
    english: 'Keeps means continues to hold or maintain something.',
    filipino:
        'Ang keeps ay nangangahulugang patuloy na inakapan o inaalagaan ang isang bagay.',
    cebuano:
        'Ang keeps nagpasabot nga padayon nga gihuptan o giatiman ang us aka butang.',
    review: WordHelpReview.needsReview,
  ),
  'kid': WordHelpGloss(
    english: 'A kid is a child.',
    filipino: 'Ang kid ay isang bata.',
    cebuano: 'Ang kid usa ka bata.',
    review: WordHelpReview.needsReview,
  ),
  'kids': WordHelpGloss(
    english: 'Kids means children.',
    filipino: 'Ang kids ay nangangahulugang mga bata.',
    cebuano: 'Ang kids nagpasabot nga mga bata.',
    review: WordHelpReview.needsReview,
  ),
  'kindness': WordHelpGloss(
    english: 'Kindness means being caring and helpful to others.',
    filipino: 'Ang kabaitan ay pagiging mabait at matulungin sa kapwa.',
    cebuano:
        'Ang pagkamaayo buot ipasabot nga pagkamaayo ug pagtabang sa uban.',
    review: WordHelpReview.needsReview,
  ),
  'knew': WordHelpGloss(
    english: 'Knew means understood or was sure of something.',
    filipino:
        'Ang knew ay nangangahulugang naunawaan o sigurado sa isang bagay.',
    cebuano: 'Ang knew nagpasabot nga nasabtan o nasiguro sa us aka butang.',
    review: WordHelpReview.needsReview,
  ),
  'learned': WordHelpGloss(
    english: 'Learned means found out or understood something new.',
    filipino:
        'Ang learned ay nangangahulugang natuklasan o naunawaan ang isang bagong bagay.',
    cebuano:
        'Ang learned nagpasabot nga nahibaloan o nasabtan ang us aka bag-ong butang.',
    review: WordHelpReview.needsReview,
  ),
  'line': WordHelpGloss(
    english: 'A line is a row of words, people, or marks.',
    filipino: 'Ang line ay isang hanay ng mga salita, tao, o marka.',
    cebuano: 'Ang line usa ka linya sa mga pulong, tawo, o mga marka.',
    review: WordHelpReview.needsReview,
  ),
  'look': WordHelpGloss(
    english: 'Look means turn the eyes to see.',
    filipino: 'Ang look ay nangangahulugang tumingala o tumingin.',
    cebuano: 'Ang look nagpasabot nga motan-aw.',
    review: WordHelpReview.needsReview,
  ),
  'looked': WordHelpGloss(
    english: 'Looked means used the eyes to see.',
    filipino: 'Ang looked ay nangangahulugang tumingin.',
    cebuano: 'Ang looked nagpasabot nga motan-aw.',
    review: WordHelpReview.needsReview,
  ),
  'lot': WordHelpGloss(
    english: 'A lot means a large amount of something.',
    filipino: 'Ang lot ay nangangahulugang malaking halaga ng isang bagay.',
    cebuano: 'Ang lot nagpasabot nga daghan kaayo nga usa ka butang.',
    review: WordHelpReview.needsReview,
  ),
  'made': WordHelpGloss(
    english: 'Made means created or caused something to happen.',
    filipino:
        'Ang made ay nangangahulugang ginawa o pinatupad ang isang bagay.',
    cebuano:
        'Ang made nagpasabot nga gihimo o gipasunod nga mahitabo ang us aka butang.',
    review: WordHelpReview.needsReview,
  ),
  'maintain': WordHelpGloss(
    english: 'Maintain means keep something in good condition.',
    filipino:
        'Ang alagaan ay nangangahulugang alagaan para manatili na maganda ang kalagayan.',
    cebuano:
        'Ang atimanon buot ipasabot nga atimanon aron magpabilin nga maayo ang kahimtang.',
    review: WordHelpReview.needsReview,
  ),
  'make': WordHelpGloss(
    english: 'Make means create or cause something to happen.',
    filipino: 'Ang make ay nangangahulugang gumawa o magdulot ng isang bagay.',
    cebuano: 'Ang make nagpasabot nga mohimo o mopabuhat og usa ka butang.',
    review: WordHelpReview.needsReview,
  ),
  'man': WordHelpGloss(
    english: 'A man is an adult male person.',
    filipino: 'Ang man ay isang tigulang na lalaki.',
    cebuano: 'Ang man usa ka tigulang nga lalaki.',
    review: WordHelpReview.needsReview,
  ),
  'memories': WordHelpGloss(
    english: 'Memories are things remembered from the past.',
    filipino: 'Ang mga alaala ay mga oras na naalala mula sa nakaraan.',
    cebuano:
        'Ang mga handumanan buot ipasabot nga mga higayon nga nahinumduman.',
    review: WordHelpReview.needsReview,
  ),
  'mom': WordHelpGloss(
    english: 'Mom is the mother of a child.',
    filipino: 'Ang mom ay ina ng isang bata.',
    cebuano: 'Ang mom ina sa usa ka bata.',
    review: WordHelpReview.needsReview,
  ),
  'morning': WordHelpGloss(
    english: 'Morning is the early part of the day.',
    filipino: 'Ang morning ay ang maagang bahagi ng araw.',
    cebuano: 'Ang morning mao ang unang bahin sa adlaw.',
    review: WordHelpReview.needsReview,
  ),
  'near': WordHelpGloss(
    english: 'Near means close to something.',
    filipino: 'Ang near ay nangangahulugang malapit sa isang bagay.',
    cebuano: 'Ang near nagpasabot nga duol sa us aka butang.',
    review: WordHelpReview.needsReview,
  ),
  'neat': WordHelpGloss(
    english: 'Neat means clean and arranged well.',
    filipino: 'Ang neat ay nangangahulugang malinis at maayos ang pagkakaayos.',
    cebuano: 'Ang neat nagpasabot nga limpyo ug maayo ang pagkahan-ay.',
    review: WordHelpReview.needsReview,
  ),
  'need': WordHelpGloss(
    english: 'Need means must have or must do something.',
    filipino: 'Ang need ay nangangahulugang kailangan ng isang bagay o gawin.',
    cebuano: 'Ang need nagpasabot nga kinahanglan ang usa ka butang o buhaton.',
    review: WordHelpReview.needsReview,
  ),
  'next': WordHelpGloss(
    english: 'Next means coming after this one.',
    filipino: 'Ang next ay nangangahulugang susunod pagkatapos nito.',
    cebuano: 'Ang next nagpasabot nga mosunod human niini.',
    review: WordHelpReview.needsReview,
  ),
  'notes': WordHelpGloss(
    english: 'Notes are short written records of information.',
    filipino: 'Ang notes ay maiikling nakasulat na tala ng impormasyon.',
    cebuano: 'Ang notes mga mubo nga sinulat nga rekord sa impormasyon.',
    review: WordHelpReview.needsReview,
  ),
  'old': WordHelpGloss(
    english: 'Old means having lived or existed for many years.',
    filipino:
        'Ang old ay nangangahulugang matanda o mayroon nang maraming taon.',
    cebuano: 'Ang old nagpasabot nga tigulang na o daghang tuig na.',
    review: WordHelpReview.needsReview,
  ),
  'one': WordHelpGloss(
    english: 'One is the number before two.',
    filipino: 'Ang one ay ang bilang bago ang dalawa.',
    cebuano: 'Ang one mao ang numero sa wala pa ang duha.',
    review: WordHelpReview.needsReview,
  ),
  'open': WordHelpGloss(
    english: 'Open means not shut or closed.',
    filipino: 'Ang open ay nangangahulugang hindi nakasara.',
    cebuano: 'Ang open nagpasabot nga dili sirado.',
    review: WordHelpReview.needsReview,
  ),
  'organized': WordHelpGloss(
    english: 'Organized means arranged things neatly and in order.',
    filipino:
        'Ang inayos ay nangangahulugang inilapat nang maayos at sunod-sunod.',
    cebuano: 'Ang gihan-ay buot ipasabot nga gihimo nga maayos ug sunod-sunod.',
    review: WordHelpReview.needsReview,
  ),
  'outside': WordHelpGloss(
    english: 'Outside means not inside a place.',
    filipino: 'Ang outside ay nangangahulugang hindi sa loob ng isang lugar.',
    cebuano: 'Ang outside nagpasabot nga wala sa sulod sa us aka dapit.',
    review: WordHelpReview.needsReview,
  ),
  'paragraph': WordHelpGloss(
    english: 'A paragraph is a group of sentences about one main idea.',
    filipino:
        'Ang talata ay isang pangkat ng mga pangungusap tungkol sa iisang ideya.',
    cebuano:
        'Ang parapo buot ipasabot nga hugpong sa mga sentence nga mahitungod sa us aka ideya.',
    review: WordHelpReview.needsReview,
  ),
  'part': WordHelpGloss(
    english: 'A part is a piece of a whole thing.',
    filipino: 'Ang part ay isang bahagi ng isang buo.',
    cebuano: 'Ang part usa ka bahin sa us aka buok.',
    review: WordHelpReview.needsReview,
  ),
  'participated': WordHelpGloss(
    english: 'Participated means took part in an activity or event.',
    filipino: 'Ang nakilahok ay nangangahulugang sumabay sa isang gawain.',
    cebuano: 'Ang miapil buot ipasabot nga miapil sa us aka kalihokan.',
    review: WordHelpReview.needsReview,
  ),
  'path': WordHelpGloss(
    english: 'A path is a way or track used for walking.',
    filipino: 'Ang path ay isang daanan para sa paglalakad.',
    cebuano: 'Ang path usa ka dalan alang sa paglakaw.',
    review: WordHelpReview.needsReview,
  ),
  'pedestrian': WordHelpGloss(
    english: 'A pedestrian is a person walking along a road or path.',
    filipino: 'Ang taong naglalakad ay isang taong naglalakad sa daan.',
    cebuano: 'Ang tawo nga naglakaw usa ka tawo nga naglakaw sa dalan.',
    review: WordHelpReview.needsReview,
  ),
  'photographs': WordHelpGloss(
    english: 'Photographs are pictures taken with a camera.',
    filipino: 'Ang mga litrato ay mga larawang nakunan gamit ang camera.',
    cebuano:
        'Ang mga litrato buot ipasabot nga hulagway nga gikuha gamit ang kamera.',
    review: WordHelpReview.needsReview,
  ),
  'picks': WordHelpGloss(
    english: 'Picks means chooses one thing from a group.',
    filipino:
        'Ang picks ay nangangahulugang pumipili ng isang bagay mula sa grupo.',
    cebuano: 'Ang picks nagpasabot nga mipili sa us aka butang gikan sa grupo.',
    review: WordHelpReview.needsReview,
  ),
  'pictures': WordHelpGloss(
    english: 'Pictures are images or photographs of people or things.',
    filipino: 'Ang pictures ay mga imahe o larawan ng tao o bagay.',
    cebuano: 'Ang pictures mga hulagway o litrato sa mga tawo o butang.',
    review: WordHelpReview.needsReview,
  ),
  'place': WordHelpGloss(
    english: 'A place is a spot or position where something is or happens.',
    filipino:
        'Ang place ay isang lugar o posisyon kung saan naroroon o nangyayari ang isang bagay.',
    cebuano:
        'Ang place usa ka lugar o posisyon diin anaa o mahitabo ang usa ka butang.',
    review: WordHelpReview.needsReview,
  ),
  'plants': WordHelpGloss(
    english: 'Plants are living things that grow in the ground.',
    filipino: 'Ang plants ay mga buhay na bagay na tumutubo sa lupa.',
    cebuano: 'Ang plants mga buhi nga butang nga motubo sa yuta.',
    review: WordHelpReview.needsReview,
  ),
  'plates': WordHelpGloss(
    english: 'Plates are flat round dishes used to put food on.',
    filipino:
        'Ang plates ay mga patag na bilog na plato na ginagamit sa pagkain.',
    cebuano: 'Ang plates mga patag nga bilog nga plato nga gigamit sa pagkaon.',
    review: WordHelpReview.needsReview,
  ),
  'please': WordHelpGloss(
    english: 'Please is a polite word used when asking for something.',
    filipino:
        'Ang please ay isang magalang na salita na ginagamit sa paghingi.',
    cebuano: 'Ang please usa ka maayong pulong nga gigamit sa pagpangayo.',
    review: WordHelpReview.needsReview,
  ),
  'politely': WordHelpGloss(
    english: 'Politely means in a respectful and kind way.',
    filipino:
        'Ang nang magalang ay nangangahulugang ginawa nang may paggalang.',
    cebuano:
        'Ang sa matinahurong paagi buot ipasabot nga gibuhat nga adunay pagtahod.',
    review: WordHelpReview.needsReview,
  ),
  'pulled': WordHelpGloss(
    english: 'Pulled means moved something towards you with force.',
    filipino: 'Ang pulled ay nangangahulugang hinila ang isang bagay.',
    cebuano: 'Ang pulled nagpasabot nga gikuha og lig-on ang usa ka butang.',
    review: WordHelpReview.needsReview,
  ),
  'put': WordHelpGloss(
    english: 'Put means place or set something somewhere.',
    filipino:
        'Ang put ay nangangahulugang ilagay ang isang bagay sa isang lugar.',
    cebuano:
        'Ang put nagpasabot nga ibutang ang usa ka butang sa usa ka lugar.',
    review: WordHelpReview.needsReview,
  ),
  'quietly': WordHelpGloss(
    english: 'Quietly means without making much noise.',
    filipino: 'Ang nang tahimik ay nangangahulugang ginawa nang walang ingay.',
    cebuano:
        'Ang sa hilom nga paagi buot ipasabot nga gibuhat nga walay daghan nga kasabaha.',
    review: WordHelpReview.needsReview,
  ),
  'ran': WordHelpGloss(
    english: 'Ran means moved quickly on foot.',
    filipino: 'Ang ran ay nangangahulugang tumakbo.',
    cebuano: 'Ang ran nagpasabot nga nagdagan.',
    review: WordHelpReview.needsReview,
  ),
  'read': WordHelpGloss(
    english: 'Read means looked at words and understood them.',
    filipino:
        'Ang read ay nangangahulugang nagbasa at naunawaan ang mga salita.',
    cebuano: 'Ang read nagpasabot nga nagbasa ug nasabtan ang mga pulong.',
    review: WordHelpReview.needsReview,
  ),
  'ready': WordHelpGloss(
    english: 'Ready means prepared for something.',
    filipino: 'Ang ready ay nangangahulugang handa sa isang bagay.',
    cebuano: 'Ang ready nagpasabot nga andam na sa usa ka butang.',
    review: WordHelpReview.needsReview,
  ),
  'regularly': WordHelpGloss(
    english: 'Regularly means at repeated or planned times.',
    filipino:
        'Ang regular ay nangangahulugang paulit-ulit ayon sa takdang panahon.',
    cebuano:
        'Ang kanunay sa gitakdang panahon buot ipasabot nga gibuhat pag-usab matag itakdang higayon.',
    review: WordHelpReview.needsReview,
  ),
  'respect': WordHelpGloss(
    english: 'Respect means treating others with care and consideration.',
    filipino:
        'Ang paggalang ay pagpapakita ng maingat at magalang na pakikitungo sa kapwa.',
    cebuano:
        'Ang pagtahod buot ipasabot nga pagpakita og matinahurong paagi sa uban.',
    review: WordHelpReview.needsReview,
  ),
  'responsibility': WordHelpGloss(
    english: 'Responsibility is a task or duty that someone must do.',
    filipino: 'Ang pananagutan ay isang tungkuling dapat gampanan.',
    cebuano:
        'Ang responsibilidad buot ipasabot nga adunay buluhaton nga angay atimanon.',
    review: WordHelpReview.needsReview,
  ),
  'road': WordHelpGloss(
    english: 'A road is a hard way used by cars and people to travel.',
    filipino: 'Ang road ay isang daan na ginagamit ng mga sasakyan at tao.',
    cebuano: 'Ang road usa ka dalan nga gigamit sa mga sakyanan ug mga tawo.',
    review: WordHelpReview.needsReview,
  ),
  'sacks': WordHelpGloss(
    english: 'Sacks are large bags used for carrying many things.',
    filipino:
        'Ang sacks ay malalaking sako na ginagamit sa pagdala ng maraming bagay.',
    cebuano:
        'Ang sacks mga dagkong sako nga gigamit sa pagdala sa daghang butang.',
    review: WordHelpReview.needsReview,
  ),
  'safe': WordHelpGloss(
    english: 'Safe means not in danger.',
    filipino: 'Ang safe ay nangangahulugang walang panganib.',
    cebuano: 'Ang safe nagpasabot nga walay peligro.',
    review: WordHelpReview.needsReview,
  ),
  'safer': WordHelpGloss(
    english: 'Safer means less likely to cause harm or danger.',
    filipino: 'Ang safer ay nangangahulugang mas ligtas.',
    cebuano: 'Ang safer nagpasabot nga mas luwas.',
    review: WordHelpReview.needsReview,
  ),
  'said': WordHelpGloss(
    english: 'Said means spoke words to someone.',
    filipino: 'Ang said ay nangangahulugang nagsalita.',
    cebuano: 'Ang said nagpasabot nga nagsulti.',
    review: WordHelpReview.needsReview,
  ),
  'sat': WordHelpGloss(
    english: 'Sat means rested on a seat.',
    filipino: 'Ang sat ay nangangahulugang umupo sa upuan.',
    cebuano: 'Ang sat nagpasabot nga naglingkod sa lingkoranan.',
    review: WordHelpReview.needsReview,
  ),
  'saw': WordHelpGloss(
    english: 'Saw means used the eyes to see.',
    filipino: 'Ang saw ay nangangahulugang nakakita.',
    cebuano: 'Ang saw nagpasabot nga nakakita.',
    review: WordHelpReview.needsReview,
  ),
  'school': WordHelpGloss(
    english: 'A school is a place where children learn.',
    filipino: 'Ang school ay isang lugar kung saan nag-aaral ang mga bata.',
    cebuano: 'Ang school usa ka lugar diin nagtuon ang mga bata.',
    review: WordHelpReview.needsReview,
  ),
  'seat': WordHelpGloss(
    english: 'A seat is a place or furniture for sitting.',
    filipino: 'Ang seat ay isang upuan o lugar kung saan umupo.',
    cebuano: 'Ang seat usa ka lingkoranan o lugar diin dapat molingkod.',
    review: WordHelpReview.needsReview,
  ),
  'seedlings': WordHelpGloss(
    english: 'Seedlings are young plants grown from seed.',
    filipino: 'Ang mga punla ay mga batang halaman na mula sa binhi.',
    cebuano: 'Ang mga punla buot ipasabot nga mga batang tanom gikan sa liso.',
    review: WordHelpReview.needsReview,
  ),
  'set': WordHelpGloss(
    english: 'Set means put in place or prepared.',
    filipino: 'Ang set ay nangangahulugang inilagay o inihanda.',
    cebuano: 'Ang set nagpasabot nga gibutang o giandam.',
    review: WordHelpReview.needsReview,
  ),
  'shared': WordHelpGloss(
    english: 'Shared means gave part of something to others.',
    filipino: 'Ang shared ay nangangahulugang nagbahagi sa iba.',
    cebuano: 'Ang shared nagpasabot nga mipakita o naghandog sa lain.',
    review: WordHelpReview.needsReview,
  ),
  'show': WordHelpGloss(
    english: 'Show means let others see something.',
    filipino: 'Ang show ay nangangahulugang magpakita.',
    cebuano: 'Ang show nagpasabot nga magpakita.',
    review: WordHelpReview.needsReview,
  ),
  'showed': WordHelpGloss(
    english: 'Showed means let someone see.',
    filipino: 'Ang showed ay nangangahulugang pinakita.',
    cebuano: 'Ang showed nagpasabot nga gipakita.',
    review: WordHelpReview.needsReview,
  ),
  'shown': WordHelpGloss(
    english: 'Shown means let someone see.',
    filipino: 'Ang shown ay nangangahulugang ipinakita.',
    cebuano: 'Ang shown nagpasabot nga gipakita.',
    review: WordHelpReview.needsReview,
  ),
  'slippery': WordHelpGloss(
    english: 'Slippery means easy to slide on.',
    filipino:
        'Ang madulas ay nangangahulugang madaling madapa dahil walang kapit.',
    cebuano:
        'Ang danlog buot ipasabot nga dali nga madulas ang tawo o sakyanan.',
    review: WordHelpReview.needsReview,
  ),
  'slow': WordHelpGloss(
    english: 'Slow means not fast.',
    filipino: 'Ang slow ay nangangahulugang hindi mabilis.',
    cebuano: 'Ang slow nagpasabot nga hinay.',
    review: WordHelpReview.needsReview,
  ),
  'smiled': WordHelpGloss(
    english: 'Smiled means showed happiness with the face.',
    filipino: 'Ang smiled ay nangangahulugang ngumiti.',
    cebuano: 'Ang smiled nagpasabot nga mipahiyom.',
    review: WordHelpReview.needsReview,
  ),
  'soil': WordHelpGloss(
    english: 'Soil is the top layer of earth where plants grow.',
    filipino:
        'Ang lupa ay ang tuktok na bahagi ng lupa na kinatataniman ng halaman.',
    cebuano:
        'Ang yuta buot ipasabot nga ibabaw nga hut-ong sa yuta nga tumtumban sa mga tanum.',
    review: WordHelpReview.needsReview,
  ),
  'soon': WordHelpGloss(
    english: 'Soon means in a short time.',
    filipino: 'Ang soon ay nangangahulugang sa maikling panahon.',
    cebuano: 'Ang soon nagpasabot nga dali ra nga panahon.',
    review: WordHelpReview.needsReview,
  ),
  'still': WordHelpGloss(
    english: 'Still means without moving or making noise.',
    filipino: 'Ang still ay nangangahulugang walang galaw at walang ingay.',
    cebuano: 'Ang still nagpasabot nga walay lihok ug walay kasabaha.',
    review: WordHelpReview.needsReview,
  ),
  'story': WordHelpGloss(
    english: 'A story is a report of events, real or made up.',
    filipino: 'Ang story ay isang salaysay tungkol sa mga pangyayari.',
    cebuano: 'Ang story usa ka kasaysayan sa mga panghitabo.',
    review: WordHelpReview.needsReview,
  ),
  'suggested': WordHelpGloss(
    english: 'Suggested means offered an idea or proposal.',
    filipino: 'Ang iminungkahi ay nangangahulugang nagmungkahi ng isang ideya.',
    cebuano: 'Ang gisugyot buot ipasabot nga misugyot sa usa ka ideya.',
    review: WordHelpReview.needsReview,
  ),
  'sunday': WordHelpGloss(
    english: 'Sunday is the day of the week after Saturday.',
    filipino: 'Ang Sunday ay ang araw pagkatapos ng Sabado.',
    cebuano: 'Ang Sunday mao ang adlaw pagkahuman sa Sabado.',
    review: WordHelpReview.needsReview,
  ),
  'sunny': WordHelpGloss(
    english: 'Sunny means bright with sunlight.',
    filipino: 'Ang sunny ay nangangahulugang maliwanag dahil sa sinag ng araw.',
    cebuano: 'Ang sunny nagpasabot nga maliwanag tungod sa silaw sa adlaw.',
    review: WordHelpReview.needsReview,
  ),
  'supplies': WordHelpGloss(
    english: 'Supplies are materials or items needed for a task.',
    filipino: 'Ang mga kagamitan ay mga kagamitan na kailangan sa gawain.',
    cebuano:
        'Ang mga gamit buot ipasabot nga mga butang nga kinahanglan sa buhat.',
    review: WordHelpReview.needsReview,
  ),
  'swept': WordHelpGloss(
    english: 'Swept means cleaned a floor by brushing it.',
    filipino:
        'Ang swept ay nangangahulugang inlinis ang sahig sa pamamagitan ng pagwalis.',
    cebuano:
        'Ang swept nagpasabot nga gilimpyohan ang salog pinaagi sa pagwali.',
    review: WordHelpReview.needsReview,
  ),
  'table': WordHelpGloss(
    english: 'A table is a flat piece of furniture with legs.',
    filipino: 'Ang table ay isang patag na kasangkapan na may paa.',
    cebuano: 'Ang table usa ka patag nga gamit sa balay nga adunay mga tiil.',
    review: WordHelpReview.needsReview,
  ),
  'take': WordHelpGloss(
    english: 'Take means pick up or hold something.',
    filipino: 'Ang take ay nangangahulugang kunin ang isang bagay.',
    cebuano: 'Ang take nagpasabot nga kuhaon ang usa ka butang.',
    review: WordHelpReview.needsReview,
  ),
  'tales': WordHelpGloss(
    english: 'Tales means stories.',
    filipino: 'Ang tales ay nangangahulugang mga kwento.',
    cebuano: 'Ang tales nagpasabot nga mga istorya.',
    review: WordHelpReview.needsReview,
  ),
  'talk': WordHelpGloss(
    english: 'Talk means speak to someone.',
    filipino: 'Ang talk ay nangangahulugang magsalita sa tao.',
    cebuano: 'Ang talk nagpasabot nga mosulti sa us aka tawo.',
    review: WordHelpReview.needsReview,
  ),
  'team': WordHelpGloss(
    english: 'A team is a group of people working together.',
    filipino: 'Ang team ay isang pangkat ng mga tao na nagtutulungan.',
    cebuano: 'Ang team usa ka grupo sa mga tawo nga nagtinabangay.',
    review: WordHelpReview.needsReview,
  ),
  'thank': WordHelpGloss(
    english: 'Thank means say you are grateful for something.',
    filipino: 'Ang thank ay nangangahulugang magpasalamat.',
    cebuano: 'Ang thank nagpasabot nga magpasalamat.',
    review: WordHelpReview.needsReview,
  ),
  'time': WordHelpGloss(
    english: 'Time is the passing of moments and the occasion for something.',
    filipino: 'Ang time ay ang pagdaan ng mga sandali at ang pagkakataon.',
    cebuano:
        'Ang time mao ang paglabay sa mga higayon ug ang higayon alang sa us aka butang.',
    review: WordHelpReview.needsReview,
  ),
  'tired': WordHelpGloss(
    english: 'Tired means needing rest after effort.',
    filipino: 'Ang tired ay nangangahulugang nangangailangan ng pahinga.',
    cebuano: 'Ang tired nagpasabot nga nagkinahanglan og pahuway.',
    review: WordHelpReview.needsReview,
  ),
  'together': WordHelpGloss(
    english: 'Together means with each other or in the same group.',
    filipino: 'Ang together ay nangangahulugang magkasama.',
    cebuano: 'Ang together nagpasabot nga magkauban.',
    review: WordHelpReview.needsReview,
  ),
  'took': WordHelpGloss(
    english: 'Took means picked up or carried something.',
    filipino: 'Ang took ay nangangahulugang kinuha.',
    cebuano: 'Ang took nagpasabot nga gikuha.',
    review: WordHelpReview.needsReview,
  ),
  'tools': WordHelpGloss(
    english: 'Tools are things used to do work.',
    filipino: 'Ang tools ay mga gamit na ginagamit sa trabaho.',
    cebuano: 'Ang tools mga gamit nga gigamit sa pagtrabaho.',
    review: WordHelpReview.needsReview,
  ),
  'town': WordHelpGloss(
    english: 'A town is a place where many people live and work.',
    filipino:
        'Ang town ay isang lugar kung saan tirahan at trabaho ng maraming tao.',
    cebuano:
        'Ang town usa ka lugar diin nagpuyo ug nagtrabaho ang daghang tawo.',
    review: WordHelpReview.needsReview,
  ),
  'tradition': WordHelpGloss(
    english: 'A tradition is a custom passed from one generation to another.',
    filipino:
        'Ang tradisyon ay isang kaugalian na isinalin mula sa mga ninuno.',
    cebuano:
        'Ang tradisyon buot ipasabot nga kaugalian nga gipasa gikan sa mga katigulangan.',
    review: WordHelpReview.needsReview,
  ),
  'trash': WordHelpGloss(
    english: 'Trash is things thrown away because they are not needed.',
    filipino: 'Ang trash ay mga gamit na tinapon dahil hindi na kailangan.',
    cebuano: 'Ang trash mga butang nga gilabay kay wala na gikinahanglan.',
    review: WordHelpReview.needsReview,
  ),
  'two': WordHelpGloss(
    english: 'Two is the number after one and before three.',
    filipino: 'Ang two ay ang bilang pagkatapos ng isa at bago ang tatlo.',
    cebuano: 'Ang two mao ang numero pagkahuman sa usa ug sa wala pa ang tulo.',
    review: WordHelpReview.needsReview,
  ),
  'unfamiliar': WordHelpGloss(
    english: 'Unfamiliar means not known or recognized.',
    filipino:
        'Ang hindi pamilyar ay nangangahulugang hindi kilala o hindi pa nakikita.',
    cebuano:
        'Ang dili pamilyar buot ipasabot nga dili nailhan o wala pa makita.',
    review: WordHelpReview.needsReview,
  ),
  'visitor': WordHelpGloss(
    english: 'A visitor is someone who comes to a place.',
    filipino: 'Ang bisita ay isang tao na bumibisita sa isang lugar.',
    cebuano: 'Ang bisita usa ka tawo nga moadto sa us aka lugar.',
    review: WordHelpReview.needsReview,
  ),
  'walked': WordHelpGloss(
    english: 'Walked means moved on foot.',
    filipino: 'Ang walked ay nangangahulugang naglakad.',
    cebuano: 'Ang walked nagpasabot nga naglakaw.',
    review: WordHelpReview.needsReview,
  ),
  'want': WordHelpGloss(
    english: 'Want means wish to have or do something.',
    filipino: 'Ang want ay nangangahulugang nais o gusto.',
    cebuano: 'Ang want nagpasabot nga gusto o nga ganahan.',
    review: WordHelpReview.needsReview,
  ),
  'was': WordHelpGloss(
    english: 'Was is a form of be used for one person or thing in the past.',
    filipino:
        'Ang was ay isang anyo ng be na ginagamit para sa isang tao o bagay sa nakaraan.',
    cebuano:
        'Ang was usa ka porma sa be nga gigamit para sa usa ka tawo o butang sa kaniadto.',
    review: WordHelpReview.needsReview,
  ),
  'watch': WordHelpGloss(
    english: 'Watch means look carefully at something.',
    filipino: 'Ang watch ay nangangahulugang tumingin nang mabuti.',
    cebuano: 'Ang watch nagpasabot nga tan-awon pag-ayo.',
    review: WordHelpReview.needsReview,
  ),
  'water': WordHelpGloss(
    english: 'Water is the clear liquid needed by plants and people.',
    filipino:
        'Ang water ay ang malinaw na likido na kailangan ng halaman at tao.',
    cebuano:
        'Ang water mao ang tin-aw nga tubig nga kinahanglan sa mga tanum ug mga tawo.',
    review: WordHelpReview.needsReview,
  ),
  'watered': WordHelpGloss(
    english: 'Watered means gave water to plants.',
    filipino:
        'Ang diniligan ay nangangahulugang binuhusan ng tubig ang mga halaman.',
    cebuano:
        'Ang gibubuan og tubig buot ipasabot nga gihatagan og tubig ang mga tanom.',
    review: WordHelpReview.needsReview,
  ),
  'way': WordHelpGloss(
    english: 'A way is a path or method for doing something.',
    filipino: 'Ang way ay isang daanan o paraan ng paggawa ng isang bagay.',
    cebuano: 'Ang way usa ka dalan o paagi sa paghimo sa us aka butang.',
    review: WordHelpReview.needsReview,
  ),
  'weeds': WordHelpGloss(
    english: 'Weeds are plants growing where they are not wanted.',
    filipino: 'Ang mga damo ay mga damo na tumutubo kung hindi ito gusto.',
    cebuano:
        'Ang mga sagbot buot ipasabot nga mga tanum nga motubo diin wala kini gikinahanglan.',
    review: WordHelpReview.needsReview,
  ),
  'week': WordHelpGloss(
    english: 'A week is a period of seven days.',
    filipino: 'Ang week ay pitong araw.',
    cebuano: 'Ang week usa ka pito ka adlaw.',
    review: WordHelpReview.needsReview,
  ),
  'went': WordHelpGloss(
    english: 'Went means moved from one place to another.',
    filipino: 'Ang went ay nangangahulugang lumipat sa ibang lugar.',
    cebuano: 'Ang went nagpasabot nga molihok og lain nga lugar.',
    review: WordHelpReview.needsReview,
  ),
  'were': WordHelpGloss(
    english: 'Were is a form of be used for more than one person or thing.',
    filipino:
        'Ang were ay isang anyo ng be na ginagamit para sa marami sa nakaraan.',
    cebuano:
        'Ang were usa ka porma sa be nga gigamit para sa daghan sa kaniadto.',
    review: WordHelpReview.needsReview,
  ),
  'woke': WordHelpGloss(
    english: 'Woke means stopped sleeping.',
    filipino: 'Ang woke ay nangangahulugang nagising.',
    cebuano: 'Ang woke nagpasabot nga nagmata.',
    review: WordHelpReview.needsReview,
  ),
  'word': WordHelpGloss(
    english: 'A word is a single unit of language.',
    filipino: 'Ang word ay isang salita.',
    cebuano: 'Ang word usa ka pulong.',
    review: WordHelpReview.needsReview,
  ),
  'words': WordHelpGloss(
    english: 'Words are units of language used to communicate.',
    filipino: 'Ang words ay mga salita na ginagamit sa pakikipag-usap.',
    cebuano: 'Ang words mga pulong nga gigamit sa pakigkomunikasyon.',
    review: WordHelpReview.needsReview,
  ),
  'work': WordHelpGloss(
    english: 'Work is a job or effort that someone does.',
    filipino: 'Ang work ay isang trabaho o pagsisikap.',
    cebuano: 'Ang work usa ka trabaho o paningkamot.',
    review: WordHelpReview.needsReview,
  ),
  'worked': WordHelpGloss(
    english: 'Worked means did a job or effort.',
    filipino: 'Ang worked ay nangangahulugang gumawa ng trabaho o pagsisikap.',
    cebuano: 'Ang worked nagpasabot nga nagtrabaho o naningkamot.',
    review: WordHelpReview.needsReview,
  ),
  'again': WordHelpGloss(
    english: 'Again means one more time.',
    filipino: 'Ang again ay nangangahulugang isa pang beses.',
    cebuano: 'Ang again nagpasabot nga us aka higayon pa.',
    review: WordHelpReview.needsReview,
  ),
  'be': WordHelpGloss(
    english:
        'Be is a word that shows a person or thing exists or has a quality.',
    filipino:
        'Ang be ay salitang nagpapakita ng pagiging tao o bagay at kalidad nito.',
    cebuano:
        'Ang be usa ka pulong nga nagpakita nga ang us aka tawo o butang anaa o adunay hiyas.',
    review: WordHelpReview.needsReview,
  ),
  'buy': WordHelpGloss(
    english: 'Buy means get something by paying money for it.',
    filipino: 'Ang buy ay nangangahulugang bumili gamit ang pera.',
    cebuano: 'Ang buy nagpasabot nga mopalit gamit ang kwarta.',
    review: WordHelpReview.needsReview,
  ),
  'called': WordHelpGloss(
    english: 'Called means named or given a title.',
    filipino: 'Ang called ay nangangahulugang pinangalanan.',
    cebuano: 'Ang called nagpasabot nga gitawag o gipangalanan.',
    review: WordHelpReview.needsReview,
  ),
  'counted': WordHelpGloss(
    english: 'Counted means said numbers one by one in order.',
    filipino: 'Ang counted ay nangangahulugang binilang.',
    cebuano: 'Ang counted nagpasabot nga giihap.',
    review: WordHelpReview.needsReview,
  ),
  'down': WordHelpGloss(
    english: 'Down means toward a lower place or position.',
    filipino: 'Ang down ay nangangahulugang pababa.',
    cebuano: 'Ang down nagpasabot nga paubos.',
    review: WordHelpReview.needsReview,
  ),
  'drop': WordHelpGloss(
    english: 'Drop means let something fall.',
    filipino: 'Ang drop ay nangangahulugang patak o ibagsak ang isang bagay.',
    cebuano: 'Ang drop nagpasabot nga pasagdan nga mahulog ang us aka butang.',
    review: WordHelpReview.needsReview,
  ),
  'early': WordHelpGloss(
    english: 'Early means before the usual or expected time.',
    filipino: 'Ang early ay nangangahulugang mas maaga kaysa karaniwan.',
    cebuano: 'Ang early nagpasabot nga mas una kaysa sa kinaandan.',
    review: WordHelpReview.needsReview,
  ),
  'every': WordHelpGloss(
    english: 'Every means all of the people or things, one by one.',
    filipino: 'Ang every ay nangangahulugang lahat nang isa-isa.',
    cebuano: 'Ang every nagpasabot nga matag usa.',
    review: WordHelpReview.needsReview,
  ),
  'everything': WordHelpGloss(
    english: 'Everything means all things of any kind.',
    filipino: 'Ang everything ay nangangahulugang lahat ng bagay.',
    cebuano: 'Ang everything nagpasabot nga tanan nga butang.',
    review: WordHelpReview.needsReview,
  ),
  'filled': WordHelpGloss(
    english: 'Filled means made full.',
    filipino: 'Ang filled ay nangangahulugang pinuno.',
    cebuano: 'Ang filled nagpasabot nga gipuno.',
    review: WordHelpReview.needsReview,
  ),
  'finished': WordHelpGloss(
    english: 'Finished means completed.',
    filipino: 'Ang finished ay nangangahulugang tapos na.',
    cebuano: 'Ang finished nagpasabot nga nahuman na.',
    review: WordHelpReview.needsReview,
  ),
  'fish': WordHelpGloss(
    english: 'A fish is an animal that lives in water.',
    filipino: 'Ang fish ay hayop na nabubuhay sa tubig.',
    cebuano: 'Ang fish usa ka mananap nga nagpuyo sa tubig.',
    review: WordHelpReview.needsReview,
  ),
  'food': WordHelpGloss(
    english: 'Food is what people and animals eat.',
    filipino: 'Ang food ay kinakain ng mga tao at hayop.',
    cebuano: 'Ang food mao ang gikan sa pagkaon sa mga tawo ug hayop.',
    review: WordHelpReview.needsReview,
  ),
  'fresh': WordHelpGloss(
    english: 'Fresh means recently made, picked, or not old.',
    filipino: 'Ang fresh ay nangangahulugang sariwa.',
    cebuano: 'Ang fresh nagpasabot nga bag-o.',
    review: WordHelpReview.needsReview,
  ),
  'friendly': WordHelpGloss(
    english: 'Friendly means kind and pleasant to be with.',
    filipino: 'Ang friendly ay nangangahulugang mabait at masayahing kasama.',
    cebuano: 'Ang friendly nagpasabot nga mabination nga kauban.',
    review: WordHelpReview.needsReview,
  ),
  'from': WordHelpGloss(
    english: 'From tells the starting point, source, or origin.',
    filipino: 'Ang from ay nagpapakita ng pinagmulan.',
    cebuano: 'Ang from nagpakita sa sinugdanan o gigikanan.',
    review: WordHelpReview.needsReview,
  ),
  'fruits': WordHelpGloss(
    english: 'Fruits are the sweet parts of plants that people eat.',
    filipino: 'Ang fruits ay matamis na bahagi ng halaman na kinakain.',
    cebuano: 'Ang fruits mga tam-is nga bahin sa tanum nga gikaon.',
    review: WordHelpReview.needsReview,
  ),
  'goods': WordHelpGloss(
    english: 'Goods are things that are made or sold.',
    filipino: 'Ang goods ay mga bagay na ginagawa o ibinebenta.',
    cebuano: 'Ang goods mga butang nga gihimo o gibaligya.',
    review: WordHelpReview.needsReview,
  ),
  'has': WordHelpGloss(
    english: 'Has means possesses or experiences something now.',
    filipino: 'Ang has ay nangangahulugang mayroon sa kasalukuyan.',
    cebuano: 'Ang has nagpasabot nga aduna karon.',
    review: WordHelpReview.needsReview,
  ),
  'helping': WordHelpGloss(
    english: 'Helping means giving assistance to someone.',
    filipino: 'Ang helping ay nangangahulugang tumutulong.',
    cebuano: 'Ang helping nagpasabot nga nagtabang.',
    review: WordHelpReview.needsReview,
  ),
  'like': WordHelpGloss(
    english: 'Like means similar to, or enjoy.',
    filipino: 'Ang like ay nangangahulugang katulad ng, o gusto.',
    cebuano: 'Ang like nagpasabot nga pareho sa, o ganahan sa.',
    review: WordHelpReview.needsReview,
  ),
  'long': WordHelpGloss(
    english: 'Long means having great length or time.',
    filipino: 'Ang long ay nangangahulugang mahaba sa haba o oras.',
    cebuano: 'Ang long nagpasabot nga taas sa kahalaba o panahon.',
    review: WordHelpReview.needsReview,
  ),
  'mother': WordHelpGloss(
    english: 'A mother is a female parent.',
    filipino: 'Ang mother ay isang inang babae.',
    cebuano: 'Ang mother usa ka babayeng ginikanan.',
    review: WordHelpReview.needsReview,
  ),
  'now': WordHelpGloss(
    english: 'Now means at this moment.',
    filipino: 'Ang now ay nangangahulugang sa sandaling ito.',
    cebuano: 'Ang now nagpasabot nga karon.',
    review: WordHelpReview.needsReview,
  ),
  'out': WordHelpGloss(
    english: 'Out means away from inside.',
    filipino: 'Ang out ay nangangahulugang labas.',
    cebuano: 'Ang out nagpasabot nga gawas.',
    review: WordHelpReview.needsReview,
  ),
  'people': WordHelpGloss(
    english: 'People are human beings in general.',
    filipino: 'Ang people ay mga tao.',
    cebuano: 'Ang people mga tawo.',
    review: WordHelpReview.needsReview,
  ),
  'purse': WordHelpGloss(
    english: 'A purse is a small bag for carrying money.',
    filipino: 'Ang purse ay isang maliit na bag para sa pera.',
    cebuano: 'Ang purse usa ka gamay nga bag para sa kwarta.',
    review: WordHelpReview.needsReview,
  ),
  'remember': WordHelpGloss(
    english: 'Remember means bring something back into the mind.',
    filipino: 'Ang remember ay nangangahulugang alalahanin.',
    cebuano: 'Ang remember nagpasabot nga hinumdoman.',
    review: WordHelpReview.needsReview,
  ),
  'river': WordHelpGloss(
    english: 'A river is a large stream of water that flows to the sea.',
    filipino: 'Ang river ay isang malaking agos ng tubig patungo sa dagat.',
    cebuano: 'Ang river usa ka dako nga suba nga mahidlaw sa dagat.',
    review: WordHelpReview.needsReview,
  ),
  'small': WordHelpGloss(
    english: 'Small means not large.',
    filipino: 'Ang small ay nangangahulugang hindi malaki.',
    cebuano: 'Ang small nagpasabot nga gamay.',
    review: WordHelpReview.needsReview,
  ),
  'soft': WordHelpGloss(
    english: 'Soft means not hard to touch.',
    filipino: 'Ang soft ay nangangahulugang hindi matigas.',
    cebuano: 'Ang soft nagpasabot nga humok.',
    review: WordHelpReview.needsReview,
  ),
  'something': WordHelpGloss(
    english: 'Something means a thing that is not named exactly.',
    filipino:
        'Ang something ay nangangahulugang isang bagay na hindi eksakto ang tawag.',
    cebuano:
        'Ang something nagpasabot nga usa ka butang nga wala gihingan og tukma.',
    review: WordHelpReview.needsReview,
  ),
  'sound': WordHelpGloss(
    english: 'Sound is what we hear with our ears.',
    filipino: 'Ang sound ay ang naririnig ng tainga.',
    cebuano: 'Ang sound mao ang nadungog sa dalunggan.',
    review: WordHelpReview.needsReview,
  ),
  'telling': WordHelpGloss(
    english: 'Telling means saying or narrating something.',
    filipino: 'Ang telling ay nangangahulugang nagsasabi o nagsasalaysay.',
    cebuano: 'Ang telling nagpasabot nga nagsulti o nagsaysay.',
    review: WordHelpReview.needsReview,
  ),
  'thanked': WordHelpGloss(
    english: 'Thanked means said you are grateful.',
    filipino: 'Ang thanked ay nangangahulugang nagpasalamat.',
    cebuano: 'Ang thanked nagpasabot nga nagpasalamat.',
    review: WordHelpReview.needsReview,
  ),
  'this': WordHelpGloss(
    english: 'This is the one near the speaker or being pointed to.',
    filipino: 'Ang this ay ang malapit sa nagsasalita o tinitingnan.',
    cebuano: 'Ang this mao ang duol sa nagsulti o mao kanang gipakita.',
    review: WordHelpReview.needsReview,
  ),
  'thought': WordHelpGloss(
    english: 'Thought means used the mind to consider something.',
    filipino: 'Ang thought ay nangangahulugang nag-isip.',
    cebuano: 'Ang thought nagpasabot nga naghunahuna.',
    review: WordHelpReview.needsReview,
  ),
  'too': WordHelpGloss(
    english: 'Too means also, or more than wanted.',
    filipino: 'Ang too ay nangangahulugang din o sobra.',
    cebuano: 'Ang too nagpasabot nga pud o sab ug sobra.',
    review: WordHelpReview.needsReview,
  ),
  'tried': WordHelpGloss(
    english: 'Tried means made an effort to do something.',
    filipino: 'Ang tried ay nangangahulugang sinubukan.',
    cebuano: 'Ang tried nagpasabot nga misulay.',
    review: WordHelpReview.needsReview,
  ),
  'understood': WordHelpGloss(
    english: 'Understood means knew the meaning of something.',
    filipino: 'Ang understood ay nangangahulugang naunawaan.',
    cebuano: 'Ang understood nagpasabot nga nasabtan.',
    review: WordHelpReview.needsReview,
  ),
  'vegetables': WordHelpGloss(
    english: 'Vegetables are edible parts of plants.',
    filipino: 'Ang vegetables ay mga nakakain na bahagi ng halaman.',
    cebuano: 'Ang vegetables mga makakaon nga bahin sa tanum.',
    review: WordHelpReview.needsReview,
  ),
  'why': WordHelpGloss(
    english: 'Why asks about the reason for something.',
    filipino: 'Ang why ay nagtatanong tungkol sa dahilan.',
    cebuano: 'Ang why nagpangutana bahin sa rason.',
    review: WordHelpReview.needsReview,
  ),
  'would': WordHelpGloss(
    english: 'Would is used for a possible action or a polite request.',
    filipino:
        'Ang would ay ginagamit para sa posibleng kilos o magalang na hiling.',
    cebuano: 'Ang would gigamit para sa posibling lihok o maayong tinguha.',
    review: WordHelpReview.needsReview,
  ),
  'year': WordHelpGloss(
    english: 'A year is a period of twelve months.',
    filipino: 'Ang year ay labindalawang buwan.',
    cebuano: 'Ang year usa ka dose ka bulan.',
    review: WordHelpReview.needsReview,
  ),
};

/// Find a full gloss entry by token.
///
/// The lookup ignores case and simple regular plural endings. A word with no
/// glossary entry returns null so the caller can choose a plain fallback.
WordHelpGloss? lookupWordHelp(String word) {
  final key = _normaliseGlossWord(word);
  if (key.isEmpty) return null;
  final direct = kWordHelpGlossary[key];
  if (direct != null) return direct;
  if (key.endsWith('ies')) {
    final singular = '${key.substring(0, key.length - 3)}y';
    return kWordHelpGlossary[singular];
  }
  if (key.endsWith('es')) {
    return kWordHelpGlossary[key.substring(0, key.length - 2)];
  }
  if (key.endsWith('s')) {
    return kWordHelpGlossary[key.substring(0, key.length - 1)];
  }
  return null;
}

String _normaliseGlossWord(String word) =>
    word.trim().toLowerCase().replaceAll(RegExp(r"[^a-z']"), '');
