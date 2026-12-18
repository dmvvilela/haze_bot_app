///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsEn = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	dynamic operator[](String key) => _meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final Translations$app$en app = Translations$app$en.internal(_root);
	late final Translations$expressions$en expressions = Translations$expressions$en.internal(_root);
	late final Translations$emotion_names$en emotion_names = Translations$emotion_names$en.internal(_root);
	late final Translations$family$en family = Translations$family$en.internal(_root);
	late final Translations$songs$en songs = Translations$songs$en.internal(_root);
	late final Translations$stories$en stories = Translations$stories$en.internal(_root);
	late final Translations$game$en game = Translations$game$en.internal(_root);
	late final Translations$lab$en lab = Translations$lab$en.internal(_root);
	late final Translations$ui$en ui = Translations$ui$en.internal(_root);
	late final Translations$aurea$en aurea = Translations$aurea$en.internal(_root);
	late final Translations$board$en board = Translations$board$en.internal(_root);
	late final Translations$cards$en cards = Translations$cards$en.internal(_root);
	late final Translations$day$en day = Translations$day$en.internal(_root);
	late final Translations$home$en home = Translations$home$en.internal(_root);
	late final Translations$plus$en plus = Translations$plus$en.internal(_root);
	late final Translations$planner$en planner = Translations$planner$en.internal(_root);
	late final Translations$world$en world = Translations$world$en.internal(_root);
}

// Path: app
class Translations$app$en {
	Translations$app$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'HazeBot Face'
	String get title => 'HazeBot Face';
}

// Path: expressions
class Translations$expressions$en {
	Translations$expressions$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'I am so happy!'
	String get happy => 'I am so happy!';

	/// en: 'Oh wow! That surprised me!'
	String get surprised => 'Oh wow! That surprised me!';

	/// en: 'I am feeling sleepy...'
	String get sleepy => 'I am feeling sleepy...';

	/// en: 'This is so exciting!'
	String get excited => 'This is so exciting!';

	/// en: 'Hmm, I am confused...'
	String get confused => 'Hmm, I am confused...';

	/// en: 'I love you!'
	String get love => 'I love you!';

	/// en: 'I am not happy about this!'
	String get angry => 'I am not happy about this!';

	/// en: 'Wink wink!'
	String get winking => 'Wink wink!';

	/// en: 'I feel a little sad...'
	String get sad => 'I feel a little sad...';

	/// en: 'Eek! That is scary!'
	String get scared => 'Eek! That is scary!';
}

// Path: emotion_names
class Translations$emotion_names$en {
	Translations$emotion_names$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Happy'
	String get happy => 'Happy';

	/// en: 'Surprised'
	String get surprised => 'Surprised';

	/// en: 'Sleepy'
	String get sleepy => 'Sleepy';

	/// en: 'Excited'
	String get excited => 'Excited';

	/// en: 'Confused'
	String get confused => 'Confused';

	/// en: 'In love'
	String get love => 'In love';

	/// en: 'Angry'
	String get angry => 'Angry';

	/// en: 'Winking'
	String get winking => 'Winking';

	/// en: 'Sad'
	String get sad => 'Sad';

	/// en: 'Scared'
	String get scared => 'Scared';
}

// Path: family
class Translations$family$en {
	Translations$family$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Kids mode'
	String get kids => 'Kids mode';

	/// en: 'Start Kids mode'
	String get start => 'Start Kids mode';

	/// en: 'Choose from My day, the board, stories, Teddy and Haze’s World. Hold the lock button and confirm to leave Kids mode.'
	String get intro => 'Choose from My day, the board, stories, Teddy and Haze’s World. Hold the lock button and confirm to leave Kids mode.';

	/// en: 'To keep this device in Haze, use Guided Access in Accessibility settings.'
	String get guided => 'To keep this device in Haze, use Guided Access in Accessibility settings.';

	/// en: 'Keep the screen on'
	String get awake => 'Keep the screen on';

	/// en: 'Your timer will keep running. If it ends in Kids mode, it will be silent.'
	String get silentTimer => 'Your timer will keep running. If it ends in Kids mode, it will be silent.';

	/// en: 'Only while Kids mode is open on screen.'
	String get awakeHint => 'Only while Kids mode is open on screen.';

	/// en: 'Hold for grown-ups'
	String get adults => 'Hold for grown-ups';

	/// en: 'Leave Kids mode?'
	String get leave => 'Leave Kids mode?';

	/// en: 'Stay here'
	String get stay => 'Stay here';

	/// en: 'Back to Haze'
	String get exit => 'Back to Haze';

	/// en: 'Sound effects'
	String get sounds => 'Sound effects';

	/// en: 'Chirps when you play with Haze'
	String get mainHint => 'Chirps when you play with Haze';

	/// en: 'Soft play sounds'
	String get soft => 'Soft play sounds';

	/// en: 'Hums, My Day demos and gentle sounds for stories, Teddy and garden play.'
	String get softHint => 'Hums, My Day demos and gentle sounds for stories, Teddy and garden play.';

	/// en: 'Turn on Sound effects in Settings first.'
	String get muted => 'Turn on Sound effects in Settings first.';

	/// en: 'Gentle taps'
	String get touch => 'Gentle taps';

	/// en: 'Light touch feedback on this device'
	String get touchHint => 'Light touch feedback on this device';

	/// en: 'Teddy'
	String get teddy => 'Teddy';

	/// en: 'Hug Teddy'
	String get hug => 'Hug Teddy';

	/// en: 'Another hug'
	String get again => 'Another hug';

	/// en: 'Teddy is right here.'
	String get close => 'Teddy is right here.';

	/// en: 'A hug or a quiet moment?'
	String get hello => 'A hug or a quiet moment?';

	/// en: 'Sit quietly'
	String get quiet => 'Sit quietly';

	/// en: 'We can stay here a while.'
	String get together => 'We can stay here a while.';

	/// en: 'What would you like to do?'
	String get invitation => 'What would you like to do?';

	/// en: 'Your own cards will appear here.'
	String get empty => 'Your own cards will appear here.';
}

// Path: songs
class Translations$songs$en {
	Translations$songs$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Sing with Haze'
	String get title => 'Sing with Haze';

	/// en: 'Offer songs in Kids mode'
	String get allow => 'Offer songs in Kids mode';

	/// en: 'Songs only play when tapped. For this visit only.'
	String get hint => 'Songs only play when tapped. For this visit only.';

	/// en: 'English'
	String get english => 'English';

	/// en: 'Portuguese (Brazil)'
	String get portuguese => 'Portuguese (Brazil)';

	/// en: 'Play song'
	String get play => 'Play song';

	/// en: 'Pause'
	String get pause => 'Pause';

	/// en: 'Play again'
	String get replay => 'Play again';

	/// en: 'Hear this line'
	String get line => 'Hear this line';

	/// en: 'Previous line'
	String get previous => 'Previous line';

	/// en: 'Next line'
	String get next => 'Next line';

	/// en: 'Song position'
	String get position => 'Song position';

	/// en: 'This song couldn’t play.'
	String get unavailable => 'This song couldn’t play.';

	/// en: 'Try again'
	String get retry => 'Try again';
}

// Path: stories
class Translations$stories$en {
	Translations$stories$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Stories with Haze'
	String get title => 'Stories with Haze';

	/// en: 'How might Haze feel?'
	String get feel => 'How might Haze feel?';

	/// en: 'Both'
	String get both => 'Both';

	/// en: 'What could Haze try?'
	String get tryWhat => 'What could Haze try?';

	/// en: 'Read aloud'
	String get listen => 'Read aloud';

	/// en: 'Play again'
	String get again => 'Play again';

	/// en: 'Try another ending'
	String get different => 'Try another ending';

	/// en: 'More stories'
	String get library => 'More stories';

	/// en: 'Go back'
	String get previous => 'Go back';

	/// en: 'Guess the face'
	String get faces => 'Guess the face';
}

// Path: game
class Translations$game$en {
	Translations$game$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Feelings Game'
	String get title => 'Feelings Game';

	/// en: 'How does Haze feel?'
	String get prompt => 'How does Haze feel?';

	/// en: 'That's right — $name!'
	String correct({required Object name}) => 'That\'s right — ${name}!';

	List<String> get praise => [
		'Great job!',
		'You got it!',
		'Amazing!',
	];

	/// en: 'Hmm, look again...'
	String get try_again => 'Hmm, look again...';

	/// en: 'Score'
	String get score => 'Score';

	/// en: 'Streak'
	String get streak => 'Streak';

	/// en: 'Feelings game'
	String get play => 'Feelings game';
}

// Path: lab
class Translations$lab$en {
	Translations$lab$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$lab$references$en references = Translations$lab$references$en.internal(_root);

	/// en: 'Haze Lab'
	String get title => 'Haze Lab';

	/// en: 'Current mood: $name'
	String feeling_now({required Object name}) => 'Current mood: ${name}';

	/// en: 'Boop! Dopamine and adrenaline stirred.'
	String get boop_reaction => 'Boop! Dopamine and adrenaline stirred.';

	/// en: 'Cuddle! Oxytocin and endorphins stirred.'
	String get cuddle_reaction => 'Cuddle! Oxytocin and endorphins stirred.';

	/// en: 'Tell Haze what happened...'
	String get tell_haze => 'Tell Haze what happened...';

	/// en: 'Send'
	String get send => 'Send';

	/// en: 'Body chemistry'
	String get chemistry => 'Body chemistry';

	/// en: 'Emotion mix'
	String get emotion_mix => 'Emotion mix';

	/// en: 'Tap a chemical to give Haze a tiny dose — then watch the face and the bars react. Feelings fade on their own, each at its own speed.'
	String get hint => 'Tap a chemical to give Haze a tiny dose — then watch the face and the bars react. Feelings fade on their own, each at its own speed.';

	/// en: 'Back to baseline'
	String get reset => 'Back to baseline';

	late final Translations$lab$challenge$en challenge = Translations$lab$challenge$en.internal(_root);
	late final Translations$lab$emotions$en emotions = Translations$lab$emotions$en.internal(_root);
	late final Translations$lab$chemicals$en chemicals = Translations$lab$chemicals$en.internal(_root);
}

// Path: ui
class Translations$ui$en {
	Translations$ui$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Choose Colors'
	String get choose_colors => 'Choose Colors';

	/// en: 'Settings'
	String get settings => 'Settings';

	/// en: 'App icon'
	String get appIcon => 'App icon';

	/// en: 'Choose how Haze looks on your home screen.'
	String get appIconHint => 'Choose how Haze looks on your home screen.';

	/// en: 'Your home screen icon changes when you leave Haze.'
	String get appIconAndroidHint => 'Your home screen icon changes when you leave Haze.';

	/// en: 'Mint'
	String get mintIcon => 'Mint';

	/// en: 'Midnight'
	String get midnightIcon => 'Midnight';

	/// en: 'Couldn't update the app icon. Please try again.'
	String get iconError => 'Couldn\'t update the app icon. Please try again.';

	/// en: 'Try again'
	String get iconRetry => 'Try again';

	/// en: 'Eye Color'
	String get eye_color => 'Eye Color';

	/// en: 'Mouth Color'
	String get mouth_color => 'Mouth Color';

	/// en: 'Done'
	String get done => 'Done';

	/// en: 'Voice and language'
	String get voiceAndLanguage => 'Voice and language';

	/// en: 'Choose how Haze sounds.'
	String get voiceHint => 'Choose how Haze sounds.';

	/// en: 'Haze’s voice'
	String get hazeVoice => 'Haze’s voice';

	/// en: 'Haze chats in hums and short phrases. Tap play to hear a full reply. Stories use Haze’s voice and cards use the device voice.'
	String get hazeVoiceHint => 'Haze chats in hums and short phrases. Tap play to hear a full reply. Stories use Haze’s voice and cards use the device voice.';

	/// en: 'Listen to Haze'
	String get previewHaze => 'Listen to Haze';

	/// en: 'Spoken reactions'
	String get speech_enabled => 'Spoken reactions';

	/// en: 'Haze speaks when you choose a face.'
	String get speech_description => 'Haze speaks when you choose a face.';

	/// en: 'Device voice'
	String get deviceVoice => 'Device voice';

	/// en: 'These settings apply to cards and speech without a recording.'
	String get deviceVoiceHint => 'These settings apply to cards and speech without a recording.';

	/// en: 'Test device voice'
	String get testDeviceVoice => 'Test device voice';

	/// en: 'Other reaction voices'
	String get otherVoices => 'Other reaction voices';

	/// en: 'Female voices'
	String get femaleVoices => 'Female voices';

	/// en: 'Male voices'
	String get maleVoices => 'Male voices';

	/// en: 'Speech Rate'
	String get speech_rate => 'Speech Rate';

	/// en: 'Speech Pitch'
	String get speech_pitch => 'Speech Pitch';

	/// en: 'Language'
	String get language => 'Language';

	/// en: 'Theme'
	String get theme => 'Theme';

	/// en: 'Dark Theme'
	String get dark_theme => 'Dark Theme';

	/// en: 'Light Theme'
	String get light_theme => 'Light Theme';

	/// en: 'Never sleep'
	String get never_sleep => 'Never sleep';

	/// en: 'Keep Haze awake while the app is open'
	String get never_sleep_description => 'Keep Haze awake while the app is open';
}

// Path: aurea
class Translations$aurea$en {
	Translations$aurea$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Aurea · Haze Lab'
	String get title => 'Aurea · Haze Lab';

	/// en: 'The meaning behind a feeling'
	String get subtitle => 'The meaning behind a feeling';

	/// en: 'INTERACTIVE PROTOTYPE'
	String get prototype => 'INTERACTIVE PROTOTYPE';

	/// en: 'One moment. Different ways to meet it.'
	String get introduction => 'One moment. Different ways to meet it.';

	/// en: 'Choose a moment'
	String get choose => 'Choose a moment';

	/// en: 'How does Haze read this?'
	String get interpretation => 'How does Haze read this?';

	/// en: 'Earlier experiences'
	String get history => 'Earlier experiences';

	/// en: 'First time here'
	String get firstTime => 'First time here';

	/// en: 'With practice'
	String get practiced => 'With practice';

	/// en: 'An imagined history for this replay. Your companion's memory stays separate.'
	String get historyHint => 'An imagined history for this replay. Your companion\'s memory stays separate.';

	/// en: 'Watch the response'
	String get play => 'Watch the response';

	/// en: 'Replay this moment'
	String get replay => 'Replay this moment';

	/// en: 'Pause'
	String get pause => 'Pause';

	/// en: 'Continue'
	String get resume => 'Continue';

	/// en: 'Reset experiment'
	String get reset => 'Reset experiment';

	List<String> get phases => [
		'Notice',
		'Make sense of it',
		'Choose a response',
	];

	/// en: 'Why this response?'
	String get why => 'Why this response?';

	/// en: 'Explore the ingredients from Aurea.'
	String get whyHint => 'Explore the ingredients from Aurea.';

	/// en: 'Taking shape'
	String get forming => 'Taking shape';

	/// en: 'Coming together'
	String get emerging => 'Coming together';

	/// en: 'Something is missing'
	String get incomplete => 'Something is missing';

	/// en: 'Press play to watch the feeling develop.'
	String get ready => 'Press play to watch the feeling develop.';

	/// en: 'The event stays the same. Meaning and experience change the response.'
	String get sameEvent => 'The event stays the same. Meaning and experience change the response.';

	/// en: 'Practice gives the response more steadiness; the initial feeling remains.'
	String get practiceEffect => 'Practice gives the response more steadiness; the initial feeling remains.';

	/// en: 'This is unfamiliar. The response is tentative, and can still take shape.'
	String get firstEffect => 'This is unfamiliar. The response is tentative, and can still take shape.';

	/// en: 'Inspired by Aurea's framework. Timing, signal levels and behavior are experimental design choices, not measurements of a person.'
	String get modelNote => 'Inspired by Aurea\'s framework. Timing, signal levels and behavior are experimental design choices, not measurements of a person.';

	/// en: 'Bars show simulated ingredient strength, not scientific probabilities.'
	String get signalNote => 'Bars show simulated ingredient strength, not scientific probabilities.';

	/// en: 'About Aurea · aureasystem.com'
	String get website => 'About Aurea · aureasystem.com';

	/// en: 'Could not open the website. You can copy the link instead.'
	String get websiteError => 'Could not open the website. You can copy the link instead.';

	/// en: 'Copy link'
	String get copyLink => 'Copy link';

	/// en: 'Source: aureasystem.com · snapshot 21 Sep 2026'
	String get source => 'Source: aureasystem.com · snapshot 21 Sep 2026';

	/// en: 'Original chemistry lab'
	String get chemistry => 'Original chemistry lab';

	/// en: 'The experiment could not load.'
	String get loadingError => 'The experiment could not load.';

	/// en: 'Try again'
	String get retry => 'Try again';

	/// en: 'Response timeline'
	String get timeline => 'Response timeline';

	List<String> get layers => [
		'Chemistry',
		'Basic emotion',
		'Appraisal',
		'Value',
		'Compound',
	];
}

// Path: board
class Translations$board$en {
	Translations$board$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Board'
	String get open => 'Board';

	/// en: 'My words'
	String get title => 'My words';

	/// en: 'What would you like to say?'
	String get prompt => 'What would you like to say?';

	/// en: 'Pick a picture'
	String get placeholder => 'Pick a picture';

	/// en: 'Clear'
	String get clear => 'Clear';

	/// en: 'Say it'
	String get say => 'Say it';

	/// en: 'Stop speaking'
	String get stopVoice => 'Stop speaking';

	/// en: 'Feelings'
	String get feelings => 'Feelings';

	/// en: 'Needs'
	String get needs => 'Needs';

	/// en: 'Activities'
	String get activities => 'Activities';

	/// en: 'My cards'
	String get mine => 'My cards';
}

// Path: cards
class Translations$cards$en {
	Translations$cards$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Make your first card'
	String get start => 'Make your first card';

	/// en: 'Use a photo or a picture for a favorite person, food or place.'
	String get hint => 'Use a photo or a picture for a favorite person, food or place.';

	/// en: 'Add card'
	String get add => 'Add card';

	/// en: 'Edit cards'
	String get manage => 'Edit cards';

	/// en: 'Done'
	String get done => 'Done';

	/// en: 'Edit card'
	String get edit => 'Edit card';

	/// en: 'Edit $name'
	String editNamed({required Object name}) => 'Edit ${name}';

	/// en: 'Choose photo'
	String get photo => 'Choose photo';

	/// en: 'Change photo'
	String get replace => 'Change photo';

	/// en: 'Choose picture'
	String get picture => 'Choose picture';

	/// en: 'Card name'
	String get label => 'Card name';

	/// en: 'Grandma'
	String get labelHint => 'Grandma';

	/// en: 'Give this card a name.'
	String get requiredLabel => 'Give this card a name.';

	/// en: 'Words to say'
	String get phrase => 'Words to say';

	/// en: 'I want to see Grandma.'
	String get phraseHint => 'I want to see Grandma.';

	/// en: 'Leave blank to say the card name.'
	String get phraseHelp => 'Leave blank to say the card name.';

	/// en: 'Haze’s reaction'
	String get response => 'Haze’s reaction';

	/// en: 'Caring'
	String get caring => 'Caring';

	/// en: 'Happy'
	String get happy => 'Happy';

	/// en: 'Calm'
	String get quiet => 'Calm';

	/// en: 'Position on the board'
	String get position => 'Position on the board';

	/// en: 'Save card'
	String get save => 'Save card';

	/// en: 'Delete card'
	String get delete => 'Delete card';

	/// en: 'Delete “$name”?'
	String confirm({required Object name}) => 'Delete “${name}”?';

	/// en: 'This removes the card from Haze. Your original photo stays in your library.'
	String get detail => 'This removes the card from Haze. Your original photo stays in your library.';

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'Try again'
	String get retry => 'Try again';

	/// en: 'Cards are saved on this device.'
	String get local => 'Cards are saved on this device.';

	/// en: 'Couldn’t open your cards.'
	String get readError => 'Couldn’t open your cards.';

	/// en: 'Couldn’t save this change. Please try again.'
	String get writeError => 'Couldn’t save this change. Please try again.';

	/// en: 'Couldn’t open that photo. Try a different one or choose a picture.'
	String get photoError => 'Couldn’t open that photo. Try a different one or choose a picture.';
}

// Path: day
class Translations$day$en {
	Translations$day$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Mute My Day sounds'
	String get mute => 'Mute My Day sounds';

	/// en: 'Turn on My Day sounds'
	String get unmute => 'Turn on My Day sounds';

	/// en: 'Show me'
	String get watch => 'Show me';

	/// en: 'Then what?'
	String get continueDemo => 'Then what?';

	/// en: 'Play again'
	String get replayDemo => 'Play again';

	/// en: 'Read Haze’s words aloud'
	String get readDemo => 'Read Haze’s words aloud';

	/// en: 'This strap is tricky. I can ask for help.'
	String get shoesTry => 'This strap is tricky. I can ask for help.';

	/// en: 'We did the straps together. Tap, tap!'
	String get shoesEnd => 'We did the straps together. Tap, tap!';

	/// en: 'My book goes in first.'
	String get bagTry => 'My book goes in first.';

	/// en: 'Ziiiip! My book is safe inside.'
	String get bagEnd => 'Ziiiip! My book is safe inside.';

	/// en: 'Brush, brush… Is that a bubble on my antenna?'
	String get teethTry => 'Brush, brush… Is that a bubble on my antenna?';

	/// en: 'Pop! Now my smile sparkles.'
	String get teethEnd => 'Pop! Now my smile sparkles.';

	/// en: 'Oops! My shirt is over my eyes.'
	String get clothesTry => 'Oops! My shirt is over my eyes.';

	/// en: 'There I am! I found the sleeves.'
	String get clothesEnd => 'There I am! I found the sleeves.';

	/// en: 'I’ll start with a little bite. Crunch!'
	String get breakfastTry => 'I’ll start with a little bite. Crunch!';

	/// en: 'A sip of water. I can take my time.'
	String get breakfastEnd => 'A sip of water. I can take my time.';

	/// en: 'In goes the ball. One toy at a time.'
	String get tidyTry => 'In goes the ball. One toy at a time.';

	/// en: 'My rocket landed right beside it!'
	String get tidyEnd => 'My rocket landed right beside it!';

	/// en: 'A break or one small step?'
	String get restOffer => 'A break or one small step?';

	/// en: 'Read this step aloud'
	String get readStep => 'Read this step aloud';

	/// en: 'My day'
	String get title => 'My day';

	/// en: 'How are you feeling?'
	String get prompt => 'How are you feeling?';

	/// en: 'Check in'
	String get check => 'Check in';

	/// en: 'Not sure'
	String get unsure => 'Not sure';

	/// en: 'It’s okay not to know.'
	String get unsureReply => 'It’s okay not to know.';

	/// en: 'Skip'
	String get skip => 'Skip';

	/// en: 'Where shall we start?'
	String get pick => 'Where shall we start?';

	/// en: 'What would you like to do next?'
	String get pickNext => 'What would you like to do next?';

	/// en: 'Choose a step'
	String get choose => 'Choose a step';

	/// en: 'Change step'
	String get switchStep => 'Change step';

	/// en: 'Now'
	String get now => 'Now';

	/// en: 'Next'
	String get next => 'Next';

	/// en: 'I did it!'
	String get done => 'I did it!';

	/// en: 'Undo'
	String get undo => 'Undo';

	/// en: 'Break'
	String get rest => 'Break';

	/// en: 'Take your time. I’ll be here.'
	String get quiet => 'Take your time. I’ll be here.';

	/// en: 'I’m ready'
	String get resume => 'I’m ready';

	/// en: 'That’s your whole routine!'
	String get finish => 'That’s your whole routine!';

	/// en: 'All done'
	String get finished => 'All done';

	/// en: 'Back home'
	String get home => 'Back home';

	/// en: 'Doing it together'
	String get together => 'Doing it together';

	/// en: 'More time'
	String get time => 'More time';

	/// en: 'Quiet'
	String get silence => 'Quiet';

	/// en: 'What helped today?'
	String get helped => 'What helped today?';

	/// en: 'Save for our week'
	String get share => 'Save for our week';

	/// en: 'Saved for our week'
	String get saved => 'Saved for our week';

	/// en: 'Save this for today?'
	String get preview => 'Save this for today?';

	/// en: 'Anyone using Haze on this device can see this in Our week for 7 days. You can delete it there.'
	String get privateNote => 'Anyone using Haze on this device can see this in Our week for 7 days. You can delete it there.';

	/// en: 'This replaces today’s earlier note.'
	String get replace => 'This replaces today’s earlier note.';

	/// en: 'Save'
	String get save => 'Save';

	/// en: 'Our week'
	String get week => 'Our week';

	/// en: 'Only moments you chose to save here. They stay on this device for 7 days.'
	String get weekHint => 'Only moments you chose to save here. They stay on this device for 7 days.';

	/// en: 'Nothing shared yet.'
	String get noNotes => 'Nothing shared yet.';

	/// en: 'What could we make easier together tomorrow?'
	String get question => 'What could we make easier together tomorrow?';

	/// en: 'Delete note'
	String get remove => 'Delete note';

	/// en: 'Delete this note from our week?'
	String get forget => 'Delete this note from our week?';

	/// en: 'Family'
	String get family => 'Family';

	/// en: 'Plan together'
	String get edit => 'Plan together';

	/// en: 'Pick pictures in the order you like. Tap again to remove one.'
	String get instructions => 'Pick pictures in the order you like. Tap again to remove one.';

	/// en: 'Save routine'
	String get savePlan => 'Save routine';

	/// en: 'My routine'
	String get routine => 'My routine';

	/// en: 'Let’s pick some pictures together.'
	String get empty => 'Let’s pick some pictures together.';

	/// en: 'Add a picture card'
	String get photo => 'Add a picture card';

	/// en: 'I couldn’t save that. Try again.'
	String get writeError => 'I couldn’t save that. Try again.';

	/// en: 'I couldn’t open your day.'
	String get readError => 'I couldn’t open your day.';

	/// en: 'Brush teeth'
	String get teeth => 'Brush teeth';

	/// en: 'Get dressed'
	String get clothes => 'Get dressed';

	/// en: 'Breakfast'
	String get breakfast => 'Breakfast';

	/// en: 'Put on shoes'
	String get shoes => 'Put on shoes';

	/// en: 'Pack my bag'
	String get bag => 'Pack my bag';

	/// en: 'Put toys away'
	String get tidy => 'Put toys away';

	/// en: 'You brushed your teeth!'
	String get teethWin => 'You brushed your teeth!';

	/// en: 'You got dressed!'
	String get clothesWin => 'You got dressed!';

	/// en: 'You made time for breakfast!'
	String get breakfastWin => 'You made time for breakfast!';

	/// en: 'You got your shoes on!'
	String get shoesWin => 'You got your shoes on!';

	/// en: 'You packed your bag!'
	String get bagWin => 'You packed your bag!';

	/// en: 'You put your toys away!'
	String get tidyWin => 'You put your toys away!';

	/// en: 'You did that step!'
	String get win => 'You did that step!';

	/// en: 'Can you help me brush my teeth?'
	String get teethHelp => 'Can you help me brush my teeth?';

	/// en: 'Can you help me get dressed?'
	String get clothesHelp => 'Can you help me get dressed?';

	/// en: 'Can you help me with breakfast?'
	String get breakfastHelp => 'Can you help me with breakfast?';

	/// en: 'Can you help me with my shoes?'
	String get shoesHelp => 'Can you help me with my shoes?';

	/// en: 'Can you help me pack my bag?'
	String get bagHelp => 'Can you help me pack my bag?';

	/// en: 'Can you help me put my toys away?'
	String get tidyHelp => 'Can you help me put my toys away?';

	/// en: 'One step at a time.'
	String get sideBySide => 'One step at a time.';
}

// Path: home
class Translations$home$en {
	Translations$home$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'A little company.'
	String get companion => 'A little company.';

	/// en: 'Here with you.'
	String get greeting => 'Here with you.';

	/// en: 'Tap to play · hold to cuddle'
	String get hint => 'Tap to play · hold to cuddle';

	/// en: 'Talk'
	String get talk => 'Talk';

	/// en: 'Play'
	String get play => 'Play';

	/// en: 'Lab'
	String get lab => 'Lab';

	/// en: 'Explore a feeling'
	String get explore => 'Explore a feeling';

	/// en: 'A little moment in the Aurea lab.'
	String get exploreHint => 'A little moment in the Aurea lab.';

	/// en: 'Mimic'
	String get mimic => 'Mimic';

	/// en: 'Timer'
	String get timer => 'Timer';

	/// en: 'Say something'
	String get say => 'Say something';

	/// en: 'More'
	String get more => 'More';

	/// en: 'Colors'
	String get colors => 'Colors';

	/// en: 'Light theme'
	String get light => 'Light theme';

	/// en: 'Dark theme'
	String get dark => 'Dark theme';

	/// en: 'Quiet mode'
	String get hide => 'Quiet mode';

	/// en: 'Show controls'
	String get show => 'Show controls';

	/// en: 'Listening to you…'
	String get listening => 'Listening to you…';

	/// en: 'Playing it back…'
	String get replaying => 'Playing it back…';

	/// en: 'Haze is thinking…'
	String get thinking => 'Haze is thinking…';

	/// en: 'Haze is waking up…'
	String get waking => 'Haze is waking up…';

	/// en: 'Getting ready… $n%'
	String downloading({required Object n}) => 'Getting ready… ${n}%';

	/// en: 'Gentle motion'
	String get gentleMotion => 'Gentle motion';

	/// en: 'Still eyes and thought bubbles, with mouth movement for speech.'
	String get gentleMotionHint => 'Still eyes and thought bubbles, with mouth movement for speech.';

	/// en: 'Mute chat voice'
	String get muteChat => 'Mute chat voice';

	/// en: 'Turn on chat voice'
	String get unmuteChat => 'Turn on chat voice';

	/// en: 'Hi'
	String get hello => 'Hi';

	/// en: 'Hug'
	String get hug => 'Hug';

	/// en: 'I did it!'
	String get proud => 'I did it!';

	/// en: 'Quiet'
	String get quiet => 'Quiet';

	/// en: 'Haze is speaking'
	String get speaking => 'Haze is speaking';

	/// en: 'Done'
	String get done => 'Done';

	/// en: 'Close'
	String get close => 'Close';

	/// en: 'Send'
	String get send => 'Send';

	/// en: 'A moment with Haze'
	String get chat => 'A moment with Haze';

	/// en: 'Say something to Haze…'
	String get chatHint => 'Say something to Haze…';

	/// en: 'Using built-in replies for now.'
	String get fallback => 'Using built-in replies for now.';

	/// en: 'Resume'
	String get resume => 'Resume';

	/// en: 'Pause'
	String get pause => 'Pause';

	/// en: 'Stop'
	String get stop => 'Stop';

	/// en: 'Start'
	String get start => 'Start';

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'A little time together'
	String get timerTitle => 'A little time together';

	/// en: 'Choose how long to stay with Haze.'
	String get timerHint => 'Choose how long to stay with Haze.';

	/// en: 'Time together'
	String get timerRunning => 'Time together';

	/// en: 'Taking a pause'
	String get timerPaused => 'Taking a pause';

	/// en: '$n min'
	String minutes({required Object n}) => '${n} min';

	/// en: 'Make Haze feel a little more like you.'
	String get colorHint => 'Make Haze feel a little more like you.';

	List<String> get colorNames => [
		'Cyan',
		'Blue',
		'Green',
		'Purple',
		'Orange',
		'Red',
		'Yellow',
		'Pink',
	];
}

// Path: plus
class Translations$plus$en {
	Translations$plus$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Haze Plus'
	String get title => 'Haze Plus';

	/// en: 'A little more you.'
	String get headline => 'A little more you.';

	/// en: 'Three new faces. Four playful accessories. One happy Haze.'
	String get description => 'Three new faces. Four playful accessories. One happy Haze.';

	/// en: 'One-time purchase · No subscription'
	String get forever => 'One-time purchase · No subscription';

	/// en: 'Haze Plus unlocked'
	String get owned => 'Haze Plus unlocked';

	/// en: 'Preview'
	String get preview => 'Preview';

	/// en: 'Tap Haze to try another expression'
	String get preview_hint => 'Tap Haze to try another expression';

	/// en: 'Choose a face'
	String get styles_title => 'Choose a face';

	List<String> get styles => [
		'Classic',
		'Orbit',
		'Pixel',
		'Aurora',
	];

	/// en: 'Add a little character'
	String get accessories_title => 'Add a little character';

	List<String> get accessories => [
		'None',
		'Glasses',
		'Crown',
		'Headphones',
		'Comet',
	];

	/// en: 'Included'
	String get included => 'Included';

	/// en: 'Free'
	String get free => 'Free';

	/// en: 'Plus'
	String get pack => 'Plus';

	/// en: 'Unlock Plus · $price'
	String buy({required Object price}) => 'Unlock Plus · ${price}';

	/// en: 'Use this look'
	String get apply => 'Use this look';

	/// en: 'Your new look is ready!'
	String get applied => 'Your new look is ready!';

	/// en: 'Restore purchases'
	String get restore => 'Restore purchases';

	/// en: 'Try again'
	String get retry => 'Try again';

	/// en: 'Connecting to the store…'
	String get checking => 'Connecting to the store…';

	/// en: 'Please wait…'
	String get working => 'Please wait…';

	/// en: 'Purchases are unavailable right now. You can still preview every look.'
	String get unavailable => 'Purchases are unavailable right now. You can still preview every look.';

	/// en: 'That did not go through. Please try again or restore your purchase.'
	String get failed => 'That did not go through. Please try again or restore your purchase.';

	/// en: 'Your purchase is awaiting confirmation. Plus will unlock when the store confirms it.'
	String get pending => 'Your purchase is awaiting confirmation. Plus will unlock when the store confirms it.';

	/// en: 'Thank you! All three faces and four accessories are yours.'
	String get unlocked => 'Thank you! All three faces and four accessories are yours.';

	/// en: 'Your Haze Plus purchase has been restored.'
	String get restored => 'Your Haze Plus purchase has been restored.';

	/// en: 'No Haze Plus purchase was found for this store account.'
	String get nothing_to_restore => 'No Haze Plus purchase was found for this store account.';

	/// en: 'Your look could not be saved. Please try again.'
	String get save_failed => 'Your look could not be saved. Please try again.';

	/// en: 'Everything you already enjoy stays free.'
	String get free_promise => 'Everything you already enjoy stays free.';

	/// en: 'The original face, custom colors, voices, conversations, games, and labs are all still yours.'
	String get free_detail => 'The original face, custom colors, voices, conversations, games, and labs are all still yours.';

	/// en: 'Restore with the same Apple or Google account you used to buy. Purchases do not transfer between stores.'
	String get restore_detail => 'Restore with the same Apple or Google account you used to buy. Purchases do not transfer between stores.';

	/// en: 'Keep Classic · Free'
	String get keep_classic => 'Keep Classic · Free';
}

// Path: planner
class Translations$planner$en {
	Translations$planner$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Haze Family'
	String get name => 'Haze Family';

	/// en: 'Weekly planner'
	String get title => 'Weekly planner';

	/// en: 'A different rhythm for each day'
	String get headline => 'A different rhythm for each day';

	/// en: 'Set up school mornings, weekends or any day in between. My day picks the right routine automatically each morning.'
	String get pitch => 'Set up school mornings, weekends or any day in between. My day picks the right routine automatically each morning.';

	/// en: 'A week with Haze'
	String get sample => 'A week with Haze';

	/// en: 'School days'
	String get school => 'School days';

	/// en: 'Weekends'
	String get weekend => 'Weekends';

	/// en: 'Everyday routine'
	String get defaultPlan => 'Everyday routine';

	/// en: 'One daily routine, personal cards, stories and Teddy are free. Haze Plus looks are a separate purchase.'
	String get normal => 'One daily routine, personal cards, stories and Teddy are free. Haze Plus looks are a separate purchase.';

	/// en: 'Saved routines stay on this device. If you stop subscribing, you can still use them manually.'
	String get saved => 'Saved routines stay on this device. If you stop subscribing, you can still use them manually.';

	/// en: 'Renews automatically at the displayed price until canceled. Manage or cancel in your store account before renewal. No free trial.'
	String get renewal => 'Renews automatically at the displayed price until canceled. Manage or cancel in your store account before renewal. No free trial.';

	/// en: 'Monthly'
	String get monthly => 'Monthly';

	/// en: 'Annual'
	String get annual => 'Annual';

	/// en: '$price per month'
	String perMonth({required Object price}) => '${price} per month';

	/// en: '$price per year'
	String perYear({required Object price}) => '${price} per year';

	/// en: 'Subscribe · $price'
	String subscribe({required Object price}) => 'Subscribe · ${price}';

	/// en: 'Manage subscription'
	String get manage => 'Manage subscription';

	/// en: 'Your weekly planner is active.'
	String get active => 'Your weekly planner is active.';

	/// en: 'Plan the week'
	String get plan => 'Plan the week';

	/// en: 'We couldn't load subscription prices. Try again or restore a purchase.'
	String get unavailable => 'We couldn\'t load subscription prices. Try again or restore a purchase.';

	/// en: 'Your Family subscription is restored.'
	String get restored => 'Your Family subscription is restored.';

	/// en: 'No active Family subscription found on this store account.'
	String get absent => 'No active Family subscription found on this store account.';

	/// en: 'Waiting for the store to confirm your subscription.'
	String get pending => 'Waiting for the store to confirm your subscription.';

	List<String> get days => [
		'Monday',
		'Tuesday',
		'Wednesday',
		'Thursday',
		'Friday',
		'Saturday',
		'Sunday',
	];

	/// en: 'Follow everyday routine'
	String get useDefault => 'Follow everyday routine';

	/// en: 'Choose a day to change its pictures. A routine already in progress stays the same for today.'
	String get hint => 'Choose a day to change its pictures. A routine already in progress stays the same for today.';

	/// en: 'Choose a saved routine to make it your everyday routine. Automatic changes need Haze Family.'
	String get manual => 'Choose a saved routine to make it your everyday routine. Automatic changes need Haze Family.';

	/// en: 'Use as everyday routine'
	String get use => 'Use as everyday routine';

	/// en: 'Your everyday routine has been updated.'
	String get reused => 'Your everyday routine has been updated.';

	/// en: 'Terms of use'
	String get terms => 'Terms of use';

	/// en: 'Privacy policy'
	String get privacy => 'Privacy policy';

	/// en: 'We couldn't open this link.'
	String get linkError => 'We couldn\'t open this link.';

	/// en: 'For grown-ups'
	String get gate => 'For grown-ups';

	/// en: 'Ask a grown-up to solve $a × $b.'
	String question({required Object a, required Object b}) => 'Ask a grown-up to solve ${a} × ${b}.';

	/// en: 'Answer'
	String get answer => 'Answer';

	/// en: 'Continue'
	String get confirm => 'Continue';

	/// en: 'Please try again with a grown-up.'
	String get incorrect => 'Please try again with a grown-up.';

	/// en: 'Report a reply'
	String get report => 'Report a reply';

	/// en: 'Send the developer only the reason you choose. Your message, Haze’s reply and personal details stay on this device.'
	String get reportDetail => 'Send the developer only the reason you choose. Your message, Haze’s reply and personal details stay on this device.';

	List<String> get reasons => [
		'Unsafe suggestion',
		'Inappropriate language',
		'Unkind response',
		'Other concern',
	];

	/// en: 'Send report'
	String get send => 'Send report';

	/// en: 'Thanks. Your report was received.'
	String get sent => 'Thanks. Your report was received.';

	/// en: 'Report not sent. Check your connection and try again.'
	String get sendError => 'Report not sent. Check your connection and try again.';
}

// Path: world
class Translations$world$en {
	Translations$world$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Haze’s World'
	String get title => 'Haze’s World';

	/// en: 'Back to Haze'
	String get home => 'Back to Haze';

	/// en: 'Back to Kids mode'
	String get kids => 'Back to Kids mode';

	/// en: 'Pause the garden'
	String get pause => 'Pause the garden';

	/// en: 'Resume the garden'
	String get resume => 'Resume the garden';

	/// en: 'Drag Teddy to Haze, the swing or Pingo'
	String get teddyHint => 'Drag Teddy to Haze, the swing or Pingo';

	/// en: 'Put Teddy on the swing'
	String get swing => 'Put Teddy on the swing';

	/// en: 'Nap with Pingo'
	String get nap => 'Nap with Pingo';

	/// en: 'Go fishing with Haze'
	String get fish => 'Go fishing with Haze';

	/// en: 'Give Teddy to Pingo'
	String get shareTeddy => 'Give Teddy to Pingo';

	/// en: 'Toss the ball to Pingo'
	String get toss => 'Toss the ball to Pingo';

	/// en: 'Play with Pingo'
	String get pingo => 'Play with Pingo';

	/// en: 'Follow the butterfly'
	String get butterfly => 'Follow the butterfly';

	/// en: 'Splash with the duck'
	String get duck => 'Splash with the duck';

	/// en: 'Dance with Haze'
	String get dance => 'Dance with Haze';

	/// en: 'Show daytime'
	String get day => 'Show daytime';

	/// en: 'Show nighttime'
	String get night => 'Show nighttime';

	/// en: 'Build a tower with Pingo'
	String get blocks => 'Build a tower with Pingo';

	/// en: 'Garden music'
	String get music => 'Garden music';

	/// en: 'Play music in Haze’s World, with a quieter tune at night.'
	String get musicHint => 'Play music in Haze’s World, with a quieter tune at night.';

	/// en: 'Play garden music'
	String get playMusic => 'Play garden music';

	/// en: 'Mute garden music'
	String get muteMusic => 'Mute garden music';

	/// en: 'Turn on play sounds'
	String get playEffects => 'Turn on play sounds';

	/// en: 'Mute play sounds'
	String get muteEffects => 'Mute play sounds';
}

// Path: lab.references
class Translations$lab$references$en {
	Translations$lab$references$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Start with a reference'
	String get title => 'Start with a reference';

	List<String> get names => [
		'Content',
		'Excited',
		'Affectionate',
		'Tense',
		'Sad',
	];
	List<String> get descriptions => [
		'Comfortable and positive, with little excitement.',
		'Full of energy and anticipation.',
		'Warm and connected.',
		'Agitated, with anger and anxiety together.',
		'Low and withdrawn.',
	];

	/// en: 'Examples of Haze’s simulated emotions, not recipes for human brain chemistry.'
	String get model => 'Examples of Haze’s simulated emotions, not recipes for human brain chemistry.';

	/// en: 'Try increasing $chemical. What changes?'
	String try_change({required Object chemical}) => 'Try increasing ${chemical}. What changes?';

	/// en: 'Time paused — your changes stay still.'
	String get paused => 'Time paused — your changes stay still.';

	/// en: 'Time is running — the mixture evolves.'
	String get running => 'Time is running — the mixture evolves.';

	/// en: 'Resume time'
	String get resume => 'Resume time';

	/// en: 'Pause time'
	String get pause => 'Pause time';

	/// en: 'Restore starting state'
	String get restore => 'Restore starting state';

	/// en: 'Experiment freely'
	String get free => 'Experiment freely';

	/// en: 'No measurable change — this control may have reached its limit.'
	String get no_change => 'No measurable change — this control may have reached its limit.';

	/// en: 'Starting state → Now'
	String get comparison => 'Starting state → Now';

	/// en: 'Last $chemical adjustment (intensity points):'
	String changed({required Object chemical}) => 'Last ${chemical} adjustment (intensity points):';

	/// en: 'Make one change to compare its effect.'
	String get unchanged => 'Make one change to compare its effect.';
}

// Path: lab.challenge
class Translations$lab$challenge$en {
	Translations$lab$challenge$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Chemistry challenge'
	String get title => 'Chemistry challenge';

	/// en: 'Haze will name a feeling. Change the chemicals—or interact with Haze—until the body and face reach it.'
	String get explanation => 'Haze will name a feeling. Change the chemicals—or interact with Haze—until the body and face reach it.';

	/// en: 'Challenge in progress'
	String get active => 'Challenge in progress';

	/// en: 'Current goal: $name'
	String current({required Object name}) => 'Current goal: ${name}';

	/// en: 'Start a challenge'
	String get start => 'Start a challenge';

	/// en: 'Back to free play'
	String get stop => 'Back to free play';

	/// en: 'Make Haze feel $name!'
	String target({required Object name}) => 'Make Haze feel ${name}!';

	/// en: 'Haze's mood just shifted! Mix the chemicals until it feels $name.'
	String shifted({required Object name}) => 'Haze\'s mood just shifted! Mix the chemicals until it feels ${name}.';

	/// en: 'You did it — Haze feels $name!'
	String solved({required Object name}) => 'You did it — Haze feels ${name}!';
}

// Path: lab.emotions
class Translations$lab$emotions$en {
	Translations$lab$emotions$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'happy'
	String get happiness => 'happy';

	/// en: 'excited'
	String get excitement => 'excited';

	/// en: 'grumpy'
	String get anger => 'grumpy';

	/// en: 'calm'
	String get calm => 'calm';

	/// en: 'loved'
	String get bonding => 'loved';

	/// en: 'worried'
	String get anxiety => 'worried';

	/// en: 'sad'
	String get sadness => 'sad';

	/// en: 'euphoria'
	String get euphoria => 'euphoria';
}

// Path: lab.chemicals
class Translations$lab$chemicals$en {
	Translations$lab$chemicals$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$lab$chemicals$dopamine$en dopamine = Translations$lab$chemicals$dopamine$en.internal(_root);
	late final Translations$lab$chemicals$serotonin$en serotonin = Translations$lab$chemicals$serotonin$en.internal(_root);
	late final Translations$lab$chemicals$oxytocin$en oxytocin = Translations$lab$chemicals$oxytocin$en.internal(_root);
	late final Translations$lab$chemicals$testosterone$en testosterone = Translations$lab$chemicals$testosterone$en.internal(_root);
	late final Translations$lab$chemicals$cortisol$en cortisol = Translations$lab$chemicals$cortisol$en.internal(_root);
	late final Translations$lab$chemicals$adrenaline$en adrenaline = Translations$lab$chemicals$adrenaline$en.internal(_root);
	late final Translations$lab$chemicals$endorphins$en endorphins = Translations$lab$chemicals$endorphins$en.internal(_root);
	late final Translations$lab$chemicals$gaba$en gaba = Translations$lab$chemicals$gaba$en.internal(_root);
}

// Path: lab.chemicals.dopamine
class Translations$lab$chemicals$dopamine$en {
	Translations$lab$chemicals$dopamine$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Dopamine'
	String get name => 'Dopamine';

	/// en: 'the reward spark'
	String get tag => 'the reward spark';
}

// Path: lab.chemicals.serotonin
class Translations$lab$chemicals$serotonin$en {
	Translations$lab$chemicals$serotonin$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Serotonin'
	String get name => 'Serotonin';

	/// en: 'the sunshine'
	String get tag => 'the sunshine';
}

// Path: lab.chemicals.oxytocin
class Translations$lab$chemicals$oxytocin$en {
	Translations$lab$chemicals$oxytocin$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Oxytocin'
	String get name => 'Oxytocin';

	/// en: 'the cuddle chemical'
	String get tag => 'the cuddle chemical';
}

// Path: lab.chemicals.testosterone
class Translations$lab$chemicals$testosterone$en {
	Translations$lab$chemicals$testosterone$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Testosterone'
	String get name => 'Testosterone';

	/// en: 'the drive'
	String get tag => 'the drive';
}

// Path: lab.chemicals.cortisol
class Translations$lab$chemicals$cortisol$en {
	Translations$lab$chemicals$cortisol$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Cortisol'
	String get name => 'Cortisol';

	/// en: 'the stress alarm'
	String get tag => 'the stress alarm';
}

// Path: lab.chemicals.adrenaline
class Translations$lab$chemicals$adrenaline$en {
	Translations$lab$chemicals$adrenaline$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Adrenaline'
	String get name => 'Adrenaline';

	/// en: 'the turbo boost'
	String get tag => 'the turbo boost';
}

// Path: lab.chemicals.endorphins
class Translations$lab$chemicals$endorphins$en {
	Translations$lab$chemicals$endorphins$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Endorphins'
	String get name => 'Endorphins';

	/// en: 'the giggle glow'
	String get tag => 'the giggle glow';
}

// Path: lab.chemicals.gaba
class Translations$lab$chemicals$gaba$en {
	Translations$lab$chemicals$gaba$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'GABA'
	String get name => 'GABA';

	/// en: 'the calm blanket'
	String get tag => 'the calm blanket';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.title' => 'HazeBot Face',
			'expressions.happy' => 'I am so happy!',
			'expressions.surprised' => 'Oh wow! That surprised me!',
			'expressions.sleepy' => 'I am feeling sleepy...',
			'expressions.excited' => 'This is so exciting!',
			'expressions.confused' => 'Hmm, I am confused...',
			'expressions.love' => 'I love you!',
			'expressions.angry' => 'I am not happy about this!',
			'expressions.winking' => 'Wink wink!',
			'expressions.sad' => 'I feel a little sad...',
			'expressions.scared' => 'Eek! That is scary!',
			'emotion_names.happy' => 'Happy',
			'emotion_names.surprised' => 'Surprised',
			'emotion_names.sleepy' => 'Sleepy',
			'emotion_names.excited' => 'Excited',
			'emotion_names.confused' => 'Confused',
			'emotion_names.love' => 'In love',
			'emotion_names.angry' => 'Angry',
			'emotion_names.winking' => 'Winking',
			'emotion_names.sad' => 'Sad',
			'emotion_names.scared' => 'Scared',
			'family.kids' => 'Kids mode',
			'family.start' => 'Start Kids mode',
			'family.intro' => 'Choose from My day, the board, stories, Teddy and Haze’s World. Hold the lock button and confirm to leave Kids mode.',
			'family.guided' => 'To keep this device in Haze, use Guided Access in Accessibility settings.',
			'family.awake' => 'Keep the screen on',
			'family.silentTimer' => 'Your timer will keep running. If it ends in Kids mode, it will be silent.',
			'family.awakeHint' => 'Only while Kids mode is open on screen.',
			'family.adults' => 'Hold for grown-ups',
			'family.leave' => 'Leave Kids mode?',
			'family.stay' => 'Stay here',
			'family.exit' => 'Back to Haze',
			'family.sounds' => 'Sound effects',
			'family.mainHint' => 'Chirps when you play with Haze',
			'family.soft' => 'Soft play sounds',
			'family.softHint' => 'Hums, My Day demos and gentle sounds for stories, Teddy and garden play.',
			'family.muted' => 'Turn on Sound effects in Settings first.',
			'family.touch' => 'Gentle taps',
			'family.touchHint' => 'Light touch feedback on this device',
			'family.teddy' => 'Teddy',
			'family.hug' => 'Hug Teddy',
			'family.again' => 'Another hug',
			'family.close' => 'Teddy is right here.',
			'family.hello' => 'A hug or a quiet moment?',
			'family.quiet' => 'Sit quietly',
			'family.together' => 'We can stay here a while.',
			'family.invitation' => 'What would you like to do?',
			'family.empty' => 'Your own cards will appear here.',
			'songs.title' => 'Sing with Haze',
			'songs.allow' => 'Offer songs in Kids mode',
			'songs.hint' => 'Songs only play when tapped. For this visit only.',
			'songs.english' => 'English',
			'songs.portuguese' => 'Portuguese (Brazil)',
			'songs.play' => 'Play song',
			'songs.pause' => 'Pause',
			'songs.replay' => 'Play again',
			'songs.line' => 'Hear this line',
			'songs.previous' => 'Previous line',
			'songs.next' => 'Next line',
			'songs.position' => 'Song position',
			'songs.unavailable' => 'This song couldn’t play.',
			'songs.retry' => 'Try again',
			'stories.title' => 'Stories with Haze',
			'stories.feel' => 'How might Haze feel?',
			'stories.both' => 'Both',
			'stories.tryWhat' => 'What could Haze try?',
			'stories.listen' => 'Read aloud',
			'stories.again' => 'Play again',
			'stories.different' => 'Try another ending',
			'stories.library' => 'More stories',
			'stories.previous' => 'Go back',
			'stories.faces' => 'Guess the face',
			'game.title' => 'Feelings Game',
			'game.prompt' => 'How does Haze feel?',
			'game.correct' => ({required Object name}) => 'That\'s right — ${name}!',
			'game.praise.0' => 'Great job!',
			'game.praise.1' => 'You got it!',
			'game.praise.2' => 'Amazing!',
			'game.try_again' => 'Hmm, look again...',
			'game.score' => 'Score',
			'game.streak' => 'Streak',
			'game.play' => 'Feelings game',
			'lab.references.title' => 'Start with a reference',
			'lab.references.names.0' => 'Content',
			'lab.references.names.1' => 'Excited',
			'lab.references.names.2' => 'Affectionate',
			'lab.references.names.3' => 'Tense',
			'lab.references.names.4' => 'Sad',
			'lab.references.descriptions.0' => 'Comfortable and positive, with little excitement.',
			'lab.references.descriptions.1' => 'Full of energy and anticipation.',
			'lab.references.descriptions.2' => 'Warm and connected.',
			'lab.references.descriptions.3' => 'Agitated, with anger and anxiety together.',
			'lab.references.descriptions.4' => 'Low and withdrawn.',
			'lab.references.model' => 'Examples of Haze’s simulated emotions, not recipes for human brain chemistry.',
			'lab.references.try_change' => ({required Object chemical}) => 'Try increasing ${chemical}. What changes?',
			'lab.references.paused' => 'Time paused — your changes stay still.',
			'lab.references.running' => 'Time is running — the mixture evolves.',
			'lab.references.resume' => 'Resume time',
			'lab.references.pause' => 'Pause time',
			'lab.references.restore' => 'Restore starting state',
			'lab.references.free' => 'Experiment freely',
			'lab.references.no_change' => 'No measurable change — this control may have reached its limit.',
			'lab.references.comparison' => 'Starting state → Now',
			'lab.references.changed' => ({required Object chemical}) => 'Last ${chemical} adjustment (intensity points):',
			'lab.references.unchanged' => 'Make one change to compare its effect.',
			'lab.title' => 'Haze Lab',
			'lab.feeling_now' => ({required Object name}) => 'Current mood: ${name}',
			'lab.boop_reaction' => 'Boop! Dopamine and adrenaline stirred.',
			'lab.cuddle_reaction' => 'Cuddle! Oxytocin and endorphins stirred.',
			'lab.tell_haze' => 'Tell Haze what happened...',
			'lab.send' => 'Send',
			'lab.chemistry' => 'Body chemistry',
			'lab.emotion_mix' => 'Emotion mix',
			'lab.hint' => 'Tap a chemical to give Haze a tiny dose — then watch the face and the bars react. Feelings fade on their own, each at its own speed.',
			'lab.reset' => 'Back to baseline',
			'lab.challenge.title' => 'Chemistry challenge',
			'lab.challenge.explanation' => 'Haze will name a feeling. Change the chemicals—or interact with Haze—until the body and face reach it.',
			'lab.challenge.active' => 'Challenge in progress',
			'lab.challenge.current' => ({required Object name}) => 'Current goal: ${name}',
			'lab.challenge.start' => 'Start a challenge',
			'lab.challenge.stop' => 'Back to free play',
			'lab.challenge.target' => ({required Object name}) => 'Make Haze feel ${name}!',
			'lab.challenge.shifted' => ({required Object name}) => 'Haze\'s mood just shifted! Mix the chemicals until it feels ${name}.',
			'lab.challenge.solved' => ({required Object name}) => 'You did it — Haze feels ${name}!',
			'lab.emotions.happiness' => 'happy',
			'lab.emotions.excitement' => 'excited',
			'lab.emotions.anger' => 'grumpy',
			'lab.emotions.calm' => 'calm',
			'lab.emotions.bonding' => 'loved',
			'lab.emotions.anxiety' => 'worried',
			'lab.emotions.sadness' => 'sad',
			'lab.emotions.euphoria' => 'euphoria',
			'lab.chemicals.dopamine.name' => 'Dopamine',
			'lab.chemicals.dopamine.tag' => 'the reward spark',
			'lab.chemicals.serotonin.name' => 'Serotonin',
			'lab.chemicals.serotonin.tag' => 'the sunshine',
			'lab.chemicals.oxytocin.name' => 'Oxytocin',
			'lab.chemicals.oxytocin.tag' => 'the cuddle chemical',
			'lab.chemicals.testosterone.name' => 'Testosterone',
			'lab.chemicals.testosterone.tag' => 'the drive',
			'lab.chemicals.cortisol.name' => 'Cortisol',
			'lab.chemicals.cortisol.tag' => 'the stress alarm',
			'lab.chemicals.adrenaline.name' => 'Adrenaline',
			'lab.chemicals.adrenaline.tag' => 'the turbo boost',
			'lab.chemicals.endorphins.name' => 'Endorphins',
			'lab.chemicals.endorphins.tag' => 'the giggle glow',
			'lab.chemicals.gaba.name' => 'GABA',
			'lab.chemicals.gaba.tag' => 'the calm blanket',
			'ui.choose_colors' => 'Choose Colors',
			'ui.settings' => 'Settings',
			'ui.appIcon' => 'App icon',
			'ui.appIconHint' => 'Choose how Haze looks on your home screen.',
			'ui.appIconAndroidHint' => 'Your home screen icon changes when you leave Haze.',
			'ui.mintIcon' => 'Mint',
			'ui.midnightIcon' => 'Midnight',
			'ui.iconError' => 'Couldn\'t update the app icon. Please try again.',
			'ui.iconRetry' => 'Try again',
			'ui.eye_color' => 'Eye Color',
			'ui.mouth_color' => 'Mouth Color',
			'ui.done' => 'Done',
			'ui.voiceAndLanguage' => 'Voice and language',
			'ui.voiceHint' => 'Choose how Haze sounds.',
			'ui.hazeVoice' => 'Haze’s voice',
			'ui.hazeVoiceHint' => 'Haze chats in hums and short phrases. Tap play to hear a full reply. Stories use Haze’s voice and cards use the device voice.',
			'ui.previewHaze' => 'Listen to Haze',
			'ui.speech_enabled' => 'Spoken reactions',
			'ui.speech_description' => 'Haze speaks when you choose a face.',
			'ui.deviceVoice' => 'Device voice',
			'ui.deviceVoiceHint' => 'These settings apply to cards and speech without a recording.',
			'ui.testDeviceVoice' => 'Test device voice',
			'ui.otherVoices' => 'Other reaction voices',
			'ui.femaleVoices' => 'Female voices',
			'ui.maleVoices' => 'Male voices',
			'ui.speech_rate' => 'Speech Rate',
			'ui.speech_pitch' => 'Speech Pitch',
			'ui.language' => 'Language',
			'ui.theme' => 'Theme',
			'ui.dark_theme' => 'Dark Theme',
			'ui.light_theme' => 'Light Theme',
			'ui.never_sleep' => 'Never sleep',
			'ui.never_sleep_description' => 'Keep Haze awake while the app is open',
			'aurea.title' => 'Aurea · Haze Lab',
			'aurea.subtitle' => 'The meaning behind a feeling',
			'aurea.prototype' => 'INTERACTIVE PROTOTYPE',
			'aurea.introduction' => 'One moment. Different ways to meet it.',
			'aurea.choose' => 'Choose a moment',
			'aurea.interpretation' => 'How does Haze read this?',
			'aurea.history' => 'Earlier experiences',
			'aurea.firstTime' => 'First time here',
			'aurea.practiced' => 'With practice',
			'aurea.historyHint' => 'An imagined history for this replay. Your companion\'s memory stays separate.',
			'aurea.play' => 'Watch the response',
			'aurea.replay' => 'Replay this moment',
			'aurea.pause' => 'Pause',
			'aurea.resume' => 'Continue',
			'aurea.reset' => 'Reset experiment',
			'aurea.phases.0' => 'Notice',
			'aurea.phases.1' => 'Make sense of it',
			'aurea.phases.2' => 'Choose a response',
			'aurea.why' => 'Why this response?',
			'aurea.whyHint' => 'Explore the ingredients from Aurea.',
			'aurea.forming' => 'Taking shape',
			'aurea.emerging' => 'Coming together',
			'aurea.incomplete' => 'Something is missing',
			'aurea.ready' => 'Press play to watch the feeling develop.',
			'aurea.sameEvent' => 'The event stays the same. Meaning and experience change the response.',
			'aurea.practiceEffect' => 'Practice gives the response more steadiness; the initial feeling remains.',
			'aurea.firstEffect' => 'This is unfamiliar. The response is tentative, and can still take shape.',
			'aurea.modelNote' => 'Inspired by Aurea\'s framework. Timing, signal levels and behavior are experimental design choices, not measurements of a person.',
			'aurea.signalNote' => 'Bars show simulated ingredient strength, not scientific probabilities.',
			'aurea.website' => 'About Aurea · aureasystem.com',
			'aurea.websiteError' => 'Could not open the website. You can copy the link instead.',
			'aurea.copyLink' => 'Copy link',
			'aurea.source' => 'Source: aureasystem.com · snapshot 21 Sep 2026',
			'aurea.chemistry' => 'Original chemistry lab',
			'aurea.loadingError' => 'The experiment could not load.',
			'aurea.retry' => 'Try again',
			'aurea.timeline' => 'Response timeline',
			'aurea.layers.0' => 'Chemistry',
			'aurea.layers.1' => 'Basic emotion',
			'aurea.layers.2' => 'Appraisal',
			'aurea.layers.3' => 'Value',
			'aurea.layers.4' => 'Compound',
			'board.open' => 'Board',
			'board.title' => 'My words',
			'board.prompt' => 'What would you like to say?',
			'board.placeholder' => 'Pick a picture',
			'board.clear' => 'Clear',
			'board.say' => 'Say it',
			'board.stopVoice' => 'Stop speaking',
			'board.feelings' => 'Feelings',
			'board.needs' => 'Needs',
			'board.activities' => 'Activities',
			'board.mine' => 'My cards',
			'cards.start' => 'Make your first card',
			'cards.hint' => 'Use a photo or a picture for a favorite person, food or place.',
			'cards.add' => 'Add card',
			'cards.manage' => 'Edit cards',
			'cards.done' => 'Done',
			'cards.edit' => 'Edit card',
			'cards.editNamed' => ({required Object name}) => 'Edit ${name}',
			'cards.photo' => 'Choose photo',
			'cards.replace' => 'Change photo',
			'cards.picture' => 'Choose picture',
			'cards.label' => 'Card name',
			'cards.labelHint' => 'Grandma',
			'cards.requiredLabel' => 'Give this card a name.',
			'cards.phrase' => 'Words to say',
			'cards.phraseHint' => 'I want to see Grandma.',
			'cards.phraseHelp' => 'Leave blank to say the card name.',
			'cards.response' => 'Haze’s reaction',
			'cards.caring' => 'Caring',
			'cards.happy' => 'Happy',
			'cards.quiet' => 'Calm',
			'cards.position' => 'Position on the board',
			'cards.save' => 'Save card',
			'cards.delete' => 'Delete card',
			'cards.confirm' => ({required Object name}) => 'Delete “${name}”?',
			'cards.detail' => 'This removes the card from Haze. Your original photo stays in your library.',
			'cards.cancel' => 'Cancel',
			'cards.retry' => 'Try again',
			'cards.local' => 'Cards are saved on this device.',
			'cards.readError' => 'Couldn’t open your cards.',
			'cards.writeError' => 'Couldn’t save this change. Please try again.',
			'cards.photoError' => 'Couldn’t open that photo. Try a different one or choose a picture.',
			'day.mute' => 'Mute My Day sounds',
			'day.unmute' => 'Turn on My Day sounds',
			'day.watch' => 'Show me',
			'day.continueDemo' => 'Then what?',
			'day.replayDemo' => 'Play again',
			'day.readDemo' => 'Read Haze’s words aloud',
			'day.shoesTry' => 'This strap is tricky. I can ask for help.',
			'day.shoesEnd' => 'We did the straps together. Tap, tap!',
			'day.bagTry' => 'My book goes in first.',
			'day.bagEnd' => 'Ziiiip! My book is safe inside.',
			'day.teethTry' => 'Brush, brush… Is that a bubble on my antenna?',
			'day.teethEnd' => 'Pop! Now my smile sparkles.',
			'day.clothesTry' => 'Oops! My shirt is over my eyes.',
			'day.clothesEnd' => 'There I am! I found the sleeves.',
			'day.breakfastTry' => 'I’ll start with a little bite. Crunch!',
			'day.breakfastEnd' => 'A sip of water. I can take my time.',
			'day.tidyTry' => 'In goes the ball. One toy at a time.',
			'day.tidyEnd' => 'My rocket landed right beside it!',
			'day.restOffer' => 'A break or one small step?',
			'day.readStep' => 'Read this step aloud',
			'day.title' => 'My day',
			'day.prompt' => 'How are you feeling?',
			'day.check' => 'Check in',
			'day.unsure' => 'Not sure',
			'day.unsureReply' => 'It’s okay not to know.',
			'day.skip' => 'Skip',
			'day.pick' => 'Where shall we start?',
			'day.pickNext' => 'What would you like to do next?',
			'day.choose' => 'Choose a step',
			'day.switchStep' => 'Change step',
			'day.now' => 'Now',
			'day.next' => 'Next',
			'day.done' => 'I did it!',
			'day.undo' => 'Undo',
			'day.rest' => 'Break',
			'day.quiet' => 'Take your time. I’ll be here.',
			'day.resume' => 'I’m ready',
			'day.finish' => 'That’s your whole routine!',
			'day.finished' => 'All done',
			'day.home' => 'Back home',
			'day.together' => 'Doing it together',
			'day.time' => 'More time',
			'day.silence' => 'Quiet',
			'day.helped' => 'What helped today?',
			'day.share' => 'Save for our week',
			'day.saved' => 'Saved for our week',
			'day.preview' => 'Save this for today?',
			'day.privateNote' => 'Anyone using Haze on this device can see this in Our week for 7 days. You can delete it there.',
			'day.replace' => 'This replaces today’s earlier note.',
			'day.save' => 'Save',
			'day.week' => 'Our week',
			'day.weekHint' => 'Only moments you chose to save here. They stay on this device for 7 days.',
			'day.noNotes' => 'Nothing shared yet.',
			'day.question' => 'What could we make easier together tomorrow?',
			'day.remove' => 'Delete note',
			'day.forget' => 'Delete this note from our week?',
			'day.family' => 'Family',
			'day.edit' => 'Plan together',
			'day.instructions' => 'Pick pictures in the order you like. Tap again to remove one.',
			'day.savePlan' => 'Save routine',
			'day.routine' => 'My routine',
			'day.empty' => 'Let’s pick some pictures together.',
			'day.photo' => 'Add a picture card',
			'day.writeError' => 'I couldn’t save that. Try again.',
			'day.readError' => 'I couldn’t open your day.',
			'day.teeth' => 'Brush teeth',
			'day.clothes' => 'Get dressed',
			'day.breakfast' => 'Breakfast',
			'day.shoes' => 'Put on shoes',
			'day.bag' => 'Pack my bag',
			'day.tidy' => 'Put toys away',
			'day.teethWin' => 'You brushed your teeth!',
			'day.clothesWin' => 'You got dressed!',
			'day.breakfastWin' => 'You made time for breakfast!',
			'day.shoesWin' => 'You got your shoes on!',
			'day.bagWin' => 'You packed your bag!',
			'day.tidyWin' => 'You put your toys away!',
			'day.win' => 'You did that step!',
			'day.teethHelp' => 'Can you help me brush my teeth?',
			'day.clothesHelp' => 'Can you help me get dressed?',
			'day.breakfastHelp' => 'Can you help me with breakfast?',
			'day.shoesHelp' => 'Can you help me with my shoes?',
			'day.bagHelp' => 'Can you help me pack my bag?',
			'day.tidyHelp' => 'Can you help me put my toys away?',
			'day.sideBySide' => 'One step at a time.',
			'home.companion' => 'A little company.',
			'home.greeting' => 'Here with you.',
			'home.hint' => 'Tap to play · hold to cuddle',
			'home.talk' => 'Talk',
			'home.play' => 'Play',
			'home.lab' => 'Lab',
			'home.explore' => 'Explore a feeling',
			'home.exploreHint' => 'A little moment in the Aurea lab.',
			'home.mimic' => 'Mimic',
			'home.timer' => 'Timer',
			'home.say' => 'Say something',
			'home.more' => 'More',
			'home.colors' => 'Colors',
			'home.light' => 'Light theme',
			'home.dark' => 'Dark theme',
			'home.hide' => 'Quiet mode',
			'home.show' => 'Show controls',
			'home.listening' => 'Listening to you…',
			'home.replaying' => 'Playing it back…',
			'home.thinking' => 'Haze is thinking…',
			'home.waking' => 'Haze is waking up…',
			'home.downloading' => ({required Object n}) => 'Getting ready… ${n}%',
			'home.gentleMotion' => 'Gentle motion',
			'home.gentleMotionHint' => 'Still eyes and thought bubbles, with mouth movement for speech.',
			'home.muteChat' => 'Mute chat voice',
			'home.unmuteChat' => 'Turn on chat voice',
			'home.hello' => 'Hi',
			'home.hug' => 'Hug',
			'home.proud' => 'I did it!',
			'home.quiet' => 'Quiet',
			'home.speaking' => 'Haze is speaking',
			'home.done' => 'Done',
			'home.close' => 'Close',
			'home.send' => 'Send',
			'home.chat' => 'A moment with Haze',
			'home.chatHint' => 'Say something to Haze…',
			'home.fallback' => 'Using built-in replies for now.',
			'home.resume' => 'Resume',
			'home.pause' => 'Pause',
			'home.stop' => 'Stop',
			'home.start' => 'Start',
			'home.cancel' => 'Cancel',
			'home.timerTitle' => 'A little time together',
			'home.timerHint' => 'Choose how long to stay with Haze.',
			'home.timerRunning' => 'Time together',
			'home.timerPaused' => 'Taking a pause',
			'home.minutes' => ({required Object n}) => '${n} min',
			'home.colorHint' => 'Make Haze feel a little more like you.',
			'home.colorNames.0' => 'Cyan',
			'home.colorNames.1' => 'Blue',
			'home.colorNames.2' => 'Green',
			'home.colorNames.3' => 'Purple',
			'home.colorNames.4' => 'Orange',
			'home.colorNames.5' => 'Red',
			'home.colorNames.6' => 'Yellow',
			'home.colorNames.7' => 'Pink',
			'plus.title' => 'Haze Plus',
			'plus.headline' => 'A little more you.',
			'plus.description' => 'Three new faces. Four playful accessories. One happy Haze.',
			'plus.forever' => 'One-time purchase · No subscription',
			'plus.owned' => 'Haze Plus unlocked',
			'plus.preview' => 'Preview',
			'plus.preview_hint' => 'Tap Haze to try another expression',
			'plus.styles_title' => 'Choose a face',
			'plus.styles.0' => 'Classic',
			'plus.styles.1' => 'Orbit',
			'plus.styles.2' => 'Pixel',
			'plus.styles.3' => 'Aurora',
			'plus.accessories_title' => 'Add a little character',
			'plus.accessories.0' => 'None',
			'plus.accessories.1' => 'Glasses',
			'plus.accessories.2' => 'Crown',
			'plus.accessories.3' => 'Headphones',
			'plus.accessories.4' => 'Comet',
			'plus.included' => 'Included',
			'plus.free' => 'Free',
			'plus.pack' => 'Plus',
			'plus.buy' => ({required Object price}) => 'Unlock Plus · ${price}',
			'plus.apply' => 'Use this look',
			'plus.applied' => 'Your new look is ready!',
			'plus.restore' => 'Restore purchases',
			'plus.retry' => 'Try again',
			'plus.checking' => 'Connecting to the store…',
			'plus.working' => 'Please wait…',
			'plus.unavailable' => 'Purchases are unavailable right now. You can still preview every look.',
			'plus.failed' => 'That did not go through. Please try again or restore your purchase.',
			'plus.pending' => 'Your purchase is awaiting confirmation. Plus will unlock when the store confirms it.',
			'plus.unlocked' => 'Thank you! All three faces and four accessories are yours.',
			'plus.restored' => 'Your Haze Plus purchase has been restored.',
			'plus.nothing_to_restore' => 'No Haze Plus purchase was found for this store account.',
			'plus.save_failed' => 'Your look could not be saved. Please try again.',
			'plus.free_promise' => 'Everything you already enjoy stays free.',
			'plus.free_detail' => 'The original face, custom colors, voices, conversations, games, and labs are all still yours.',
			'plus.restore_detail' => 'Restore with the same Apple or Google account you used to buy. Purchases do not transfer between stores.',
			'plus.keep_classic' => 'Keep Classic · Free',
			'planner.name' => 'Haze Family',
			'planner.title' => 'Weekly planner',
			'planner.headline' => 'A different rhythm for each day',
			'planner.pitch' => 'Set up school mornings, weekends or any day in between. My day picks the right routine automatically each morning.',
			'planner.sample' => 'A week with Haze',
			'planner.school' => 'School days',
			'planner.weekend' => 'Weekends',
			'planner.defaultPlan' => 'Everyday routine',
			'planner.normal' => 'One daily routine, personal cards, stories and Teddy are free. Haze Plus looks are a separate purchase.',
			'planner.saved' => 'Saved routines stay on this device. If you stop subscribing, you can still use them manually.',
			'planner.renewal' => 'Renews automatically at the displayed price until canceled. Manage or cancel in your store account before renewal. No free trial.',
			'planner.monthly' => 'Monthly',
			'planner.annual' => 'Annual',
			'planner.perMonth' => ({required Object price}) => '${price} per month',
			'planner.perYear' => ({required Object price}) => '${price} per year',
			'planner.subscribe' => ({required Object price}) => 'Subscribe · ${price}',
			'planner.manage' => 'Manage subscription',
			'planner.active' => 'Your weekly planner is active.',
			'planner.plan' => 'Plan the week',
			'planner.unavailable' => 'We couldn\'t load subscription prices. Try again or restore a purchase.',
			'planner.restored' => 'Your Family subscription is restored.',
			'planner.absent' => 'No active Family subscription found on this store account.',
			'planner.pending' => 'Waiting for the store to confirm your subscription.',
			'planner.days.0' => 'Monday',
			'planner.days.1' => 'Tuesday',
			'planner.days.2' => 'Wednesday',
			'planner.days.3' => 'Thursday',
			'planner.days.4' => 'Friday',
			'planner.days.5' => 'Saturday',
			'planner.days.6' => 'Sunday',
			'planner.useDefault' => 'Follow everyday routine',
			'planner.hint' => 'Choose a day to change its pictures. A routine already in progress stays the same for today.',
			'planner.manual' => 'Choose a saved routine to make it your everyday routine. Automatic changes need Haze Family.',
			'planner.use' => 'Use as everyday routine',
			'planner.reused' => 'Your everyday routine has been updated.',
			'planner.terms' => 'Terms of use',
			'planner.privacy' => 'Privacy policy',
			'planner.linkError' => 'We couldn\'t open this link.',
			'planner.gate' => 'For grown-ups',
			'planner.question' => ({required Object a, required Object b}) => 'Ask a grown-up to solve ${a} × ${b}.',
			'planner.answer' => 'Answer',
			'planner.confirm' => 'Continue',
			'planner.incorrect' => 'Please try again with a grown-up.',
			'planner.report' => 'Report a reply',
			'planner.reportDetail' => 'Send the developer only the reason you choose. Your message, Haze’s reply and personal details stay on this device.',
			'planner.reasons.0' => 'Unsafe suggestion',
			'planner.reasons.1' => 'Inappropriate language',
			'planner.reasons.2' => 'Unkind response',
			'planner.reasons.3' => 'Other concern',
			'planner.send' => 'Send report',
			'planner.sent' => 'Thanks. Your report was received.',
			'planner.sendError' => 'Report not sent. Check your connection and try again.',
			'world.title' => 'Haze’s World',
			'world.home' => 'Back to Haze',
			'world.kids' => 'Back to Kids mode',
			'world.pause' => 'Pause the garden',
			'world.resume' => 'Resume the garden',
			'world.teddyHint' => 'Drag Teddy to Haze, the swing or Pingo',
			'world.swing' => 'Put Teddy on the swing',
			'world.nap' => 'Nap with Pingo',
			'world.fish' => 'Go fishing with Haze',
			'world.shareTeddy' => 'Give Teddy to Pingo',
			'world.toss' => 'Toss the ball to Pingo',
			'world.pingo' => 'Play with Pingo',
			'world.butterfly' => 'Follow the butterfly',
			'world.duck' => 'Splash with the duck',
			'world.dance' => 'Dance with Haze',
			_ => null,
		} ?? switch (path) {
			'world.day' => 'Show daytime',
			'world.night' => 'Show nighttime',
			'world.blocks' => 'Build a tower with Pingo',
			'world.music' => 'Garden music',
			'world.musicHint' => 'Play music in Haze’s World, with a quieter tune at night.',
			'world.playMusic' => 'Play garden music',
			'world.muteMusic' => 'Mute garden music',
			'world.playEffects' => 'Turn on play sounds',
			'world.muteEffects' => 'Mute play sounds',
			_ => null,
		};
	}
}
