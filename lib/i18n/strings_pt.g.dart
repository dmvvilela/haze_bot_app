///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class TranslationsPt extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsPt({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.pt,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <pt>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsPt _root = this; // ignore: unused_field

	@override 
	TranslationsPt $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsPt(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$app$pt app = _Translations$app$pt._(_root);
	@override late final _Translations$expressions$pt expressions = _Translations$expressions$pt._(_root);
	@override late final _Translations$emotion_names$pt emotion_names = _Translations$emotion_names$pt._(_root);
	@override late final _Translations$family$pt family = _Translations$family$pt._(_root);
	@override late final _Translations$songs$pt songs = _Translations$songs$pt._(_root);
	@override late final _Translations$stories$pt stories = _Translations$stories$pt._(_root);
	@override late final _Translations$game$pt game = _Translations$game$pt._(_root);
	@override late final _Translations$lab$pt lab = _Translations$lab$pt._(_root);
	@override late final _Translations$ui$pt ui = _Translations$ui$pt._(_root);
	@override late final _Translations$aurea$pt aurea = _Translations$aurea$pt._(_root);
	@override late final _Translations$board$pt board = _Translations$board$pt._(_root);
	@override late final _Translations$cards$pt cards = _Translations$cards$pt._(_root);
	@override late final _Translations$day$pt day = _Translations$day$pt._(_root);
	@override late final _Translations$home$pt home = _Translations$home$pt._(_root);
	@override late final _Translations$plus$pt plus = _Translations$plus$pt._(_root);
	@override late final _Translations$planner$pt planner = _Translations$planner$pt._(_root);
	@override late final _Translations$world$pt world = _Translations$world$pt._(_root);
}

// Path: app
class _Translations$app$pt extends Translations$app$en {
	_Translations$app$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get title => 'HazeBot Rosto';
}

// Path: expressions
class _Translations$expressions$pt extends Translations$expressions$en {
	_Translations$expressions$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get happy => 'Estou muito feliz!';
	@override String get surprised => 'Nossa! Isso me surpreendeu!';
	@override String get sleepy => 'Estou com sono...';
	@override String get excited => 'Isso é muito emocionante!';
	@override String get confused => 'Hmm, estou confuso...';
	@override String get love => 'Eu te amo!';
	@override String get angry => 'Não estou feliz com isso!';
	@override String get winking => 'Piscadinha!';
	@override String get sad => 'Estou um pouco triste...';
	@override String get scared => 'Ai! Que medo!';
}

// Path: emotion_names
class _Translations$emotion_names$pt extends Translations$emotion_names$en {
	_Translations$emotion_names$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get happy => 'Feliz';
	@override String get surprised => 'Surpreso';
	@override String get sleepy => 'Sonolento';
	@override String get excited => 'Animado';
	@override String get confused => 'Confuso';
	@override String get love => 'Apaixonado';
	@override String get angry => 'Bravo';
	@override String get winking => 'Piscando';
	@override String get sad => 'Triste';
	@override String get scared => 'Assustado';
}

// Path: family
class _Translations$family$pt extends Translations$family$en {
	_Translations$family$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get kids => 'Modo infantil';
	@override String get start => 'Iniciar modo infantil';
	@override String get intro => 'A criança pode escolher Meu dia, a prancha, as histórias, o Ursinho ou o Mundo do Haze. Para sair, segure o cadeado e confirme.';
	@override String get guided => 'Para manter o aparelho no Haze, use o Acesso Guiado em Ajustes de Acessibilidade.';
	@override String get awake => 'Manter a tela ligada';
	@override String get silentTimer => 'O temporizador vai continuar contando. Se terminar no modo infantil, não vai tocar.';
	@override String get awakeHint => 'Só enquanto o modo infantil estiver na tela.';
	@override String get adults => 'Segure para sair';
	@override String get leave => 'Sair do modo infantil?';
	@override String get stay => 'Ficar aqui';
	@override String get exit => 'Voltar ao Haze';
	@override String get sounds => 'Efeitos sonoros';
	@override String get mainHint => 'Sons ao brincar com o Haze';
	@override String get soft => 'Sons suaves';
	@override String get softHint => 'Sons do Haze, exemplos falados no Meu dia e sons suaves nas histórias, com o Ursinho e no jardim.';
	@override String get muted => 'Ative Efeitos sonoros nos ajustes primeiro.';
	@override String get touch => 'Toques suaves';
	@override String get touchHint => 'Vibração leve ao tocar neste aparelho';
	@override String get teddy => 'Ursinho';
	@override String get hug => 'Abraçar o Ursinho';
	@override String get again => 'Mais um abraço';
	@override String get close => 'O Ursinho está aqui.';
	@override String get hello => 'Um abraço ou um pouco de silêncio?';
	@override String get quiet => 'Ficar em silêncio';
	@override String get together => 'Podemos ficar aqui um pouquinho.';
	@override String get invitation => 'O que você quer fazer?';
	@override String get empty => 'Seus cartões vão aparecer aqui.';
}

// Path: songs
class _Translations$songs$pt extends Translations$songs$en {
	_Translations$songs$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Cante com o Haze';
	@override String get allow => 'Mostrar músicas no modo infantil';
	@override String get hint => 'Só desta vez. A música só toca quando a criança pede.';
	@override String get english => 'Inglês';
	@override String get portuguese => 'Português (Brasil)';
	@override String get play => 'Tocar música';
	@override String get pause => 'Pausar';
	@override String get replay => 'Tocar de novo';
	@override String get line => 'Ouvir este verso';
	@override String get previous => 'Verso anterior';
	@override String get next => 'Próximo verso';
	@override String get position => 'Posição na música';
	@override String get unavailable => 'Não foi possível tocar esta música.';
	@override String get retry => 'Tentar de novo';
}

// Path: stories
class _Translations$stories$pt extends Translations$stories$en {
	_Translations$stories$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Histórias com o Haze';
	@override String get feel => 'Como será que o Haze se sente?';
	@override String get both => 'Os dois';
	@override String get tryWhat => 'O que o Haze pode tentar?';
	@override String get listen => 'Ouvir';
	@override String get again => 'Brincar de novo';
	@override String get different => 'Tentar outro final';
	@override String get library => 'Mais histórias';
	@override String get previous => 'Voltar';
	@override String get faces => 'Adivinhe a expressão';
}

// Path: game
class _Translations$game$pt extends Translations$game$en {
	_Translations$game$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Jogo dos Sentimentos';
	@override String get prompt => 'Como o Haze está se sentindo?';
	@override String correct({required Object name}) => 'Isso mesmo — ${name}!';
	@override List<String> get praise => [
		'Muito bem!',
		'Você acertou!',
		'Incrível!',
	];
	@override String get try_again => 'Hmm, olhe de novo...';
	@override String get score => 'Pontos';
	@override String get streak => 'Sequência';
	@override String get play => 'Jogo dos sentimentos';
}

// Path: lab
class _Translations$lab$pt extends Translations$lab$en {
	_Translations$lab$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override late final _Translations$lab$references$pt references = _Translations$lab$references$pt._(_root);
	@override String get title => 'Laboratório do Haze';
	@override String feeling_now({required Object name}) => 'Humor atual: ${name}';
	@override String get boop_reaction => 'Boop! A dopamina e a adrenalina se agitaram.';
	@override String get cuddle_reaction => 'Abraço! A ocitocina e as endorfinas se agitaram.';
	@override String get tell_haze => 'Conte ao Haze o que aconteceu...';
	@override String get send => 'Enviar';
	@override String get chemistry => 'Química do corpo';
	@override String get emotion_mix => 'Mistura de emoções';
	@override String get hint => 'Toque em uma substância para dar uma dosezinha ao Haze — e veja o rosto e as barras reagirem. Os sentimentos passam sozinhos, cada um na sua velocidade.';
	@override String get reset => 'Voltar ao normal';
	@override late final _Translations$lab$challenge$pt challenge = _Translations$lab$challenge$pt._(_root);
	@override late final _Translations$lab$emotions$pt emotions = _Translations$lab$emotions$pt._(_root);
	@override late final _Translations$lab$chemicals$pt chemicals = _Translations$lab$chemicals$pt._(_root);
}

// Path: ui
class _Translations$ui$pt extends Translations$ui$en {
	_Translations$ui$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get choose_colors => 'Escolher Cores';
	@override String get settings => 'Configurações';
	@override String get appIcon => 'Ícone do app';
	@override String get appIconHint => 'Escolha como o Haze aparece na tela de início.';
	@override String get appIconAndroidHint => 'O ícone na tela inicial muda quando você sai do Haze.';
	@override String get mintIcon => 'Menta';
	@override String get midnightIcon => 'Meia-noite';
	@override String get iconError => 'Não foi possível atualizar o ícone. Tente de novo.';
	@override String get iconRetry => 'Tentar de novo';
	@override String get eye_color => 'Cor dos Olhos';
	@override String get mouth_color => 'Cor da Boca';
	@override String get done => 'Pronto';
	@override String get voiceAndLanguage => 'Voz e idioma';
	@override String get voiceHint => 'Escolha como o Haze fala.';
	@override String get hazeVoice => 'Voz do Haze';
	@override String get hazeVoiceHint => 'O Haze conversa com sons e frases curtas. Toque em ▶ para ouvir a resposta inteira. As histórias usam a voz do Haze e os cartões, a do aparelho.';
	@override String get previewHaze => 'Ouvir o Haze';
	@override String get speech_enabled => 'Reações faladas';
	@override String get speech_description => 'O Haze fala quando você escolhe uma expressão.';
	@override String get deviceVoice => 'Voz do aparelho';
	@override String get deviceVoiceHint => 'Estes ajustes valem para os cartões e as falas sem gravação.';
	@override String get testDeviceVoice => 'Testar voz do aparelho';
	@override String get otherVoices => 'Outras vozes para as reações';
	@override String get femaleVoices => 'Vozes femininas';
	@override String get maleVoices => 'Vozes masculinas';
	@override String get speech_rate => 'Velocidade da Fala';
	@override String get speech_pitch => 'Tom da Fala';
	@override String get language => 'Idioma';
	@override String get theme => 'Tema';
	@override String get dark_theme => 'Tema Escuro';
	@override String get light_theme => 'Tema Claro';
	@override String get never_sleep => 'Nunca dormir';
	@override String get never_sleep_description => 'Manter o Haze acordado enquanto o app estiver aberto';
}

// Path: aurea
class _Translations$aurea$pt extends Translations$aurea$en {
	_Translations$aurea$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Aurea · Haze Lab';
	@override String get subtitle => 'O sentido por trás de um sentimento';
	@override String get prototype => 'PROTÓTIPO INTERATIVO';
	@override String get introduction => 'Um momento. Diferentes formas de vivê-lo.';
	@override String get choose => 'Escolha um momento';
	@override String get interpretation => 'Como Haze interpreta isso?';
	@override String get history => 'Experiências anteriores';
	@override String get firstTime => 'Primeira vez';
	@override String get practiced => 'Com prática';
	@override String get historyHint => 'Um passado imaginado para esta cena. A memória do seu companheiro fica separada.';
	@override String get play => 'Ver a reação';
	@override String get replay => 'Rever este momento';
	@override String get pause => 'Pausar';
	@override String get resume => 'Continuar';
	@override String get reset => 'Reiniciar experimento';
	@override List<String> get phases => [
		'Perceber',
		'Entender o momento',
		'Escolher uma resposta',
	];
	@override String get why => 'Por que essa reação?';
	@override String get whyHint => 'Explore os ingredientes da Aurea.';
	@override String get forming => 'Ganhando forma';
	@override String get emerging => 'Se formando';
	@override String get incomplete => 'Algo está faltando';
	@override String get ready => 'Dê o play para ver o sentimento se desenvolver.';
	@override String get sameEvent => 'O acontecimento é o mesmo. O sentido e a experiência mudam a reação.';
	@override String get practiceEffect => 'A prática traz mais firmeza à resposta; o sentimento inicial permanece.';
	@override String get firstEffect => 'Isso é novo para Haze. A resposta é hesitante e ainda pode ganhar forma.';
	@override String get modelNote => 'Inspirado no modelo da Aurea. Tempos, níveis e comportamentos são escolhas experimentais, não medidas sobre uma pessoa.';
	@override String get signalNote => 'As barras mostram a força simulada dos ingredientes, não probabilidades científicas.';
	@override String get website => 'Sobre Aurea · aureasystem.com';
	@override String get websiteError => 'Não foi possível abrir o site. Você pode copiar o link.';
	@override String get copyLink => 'Copiar link';
	@override String get source => 'Fonte: aureasystem.com · versão de 21 set 2026';
	@override String get chemistry => 'Laboratório de química original';
	@override String get loadingError => 'Não foi possível carregar o experimento.';
	@override String get retry => 'Tentar novamente';
	@override String get timeline => 'Linha do tempo da resposta';
	@override List<String> get layers => [
		'Química',
		'Emoção básica',
		'Interpretação',
		'Valor',
		'Composto',
	];
}

// Path: board
class _Translations$board$pt extends Translations$board$en {
	_Translations$board$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get open => 'Prancha';
	@override String get title => 'Minhas palavras';
	@override String get prompt => 'O que você quer dizer?';
	@override String get placeholder => 'Escolha uma figura';
	@override String get clear => 'Limpar';
	@override String get say => 'Falar';
	@override String get stopVoice => 'Parar de falar';
	@override String get feelings => 'Sinto';
	@override String get needs => 'Preciso';
	@override String get activities => 'Quero fazer';
	@override String get mine => 'Meus cartões';
}

// Path: cards
class _Translations$cards$pt extends Translations$cards$en {
	_Translations$cards$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get start => 'Crie seu primeiro cartão';
	@override String get hint => 'Use uma foto ou figura de uma pessoa, comida ou lugar favorito.';
	@override String get add => 'Criar cartão';
	@override String get manage => 'Editar cartões';
	@override String get done => 'Concluir';
	@override String get edit => 'Editar cartão';
	@override String editNamed({required Object name}) => 'Editar ${name}';
	@override String get photo => 'Escolher foto';
	@override String get replace => 'Trocar foto';
	@override String get picture => 'Escolher figura';
	@override String get label => 'Nome do cartão';
	@override String get labelHint => 'Vovó';
	@override String get requiredLabel => 'Dê um nome ao cartão.';
	@override String get phrase => 'O que falar';
	@override String get phraseHint => 'Quero ver a vovó.';
	@override String get phraseHelp => 'Deixe em branco para falar o nome do cartão.';
	@override String get response => 'Reação do Haze';
	@override String get caring => 'Carinho';
	@override String get happy => 'Alegria';
	@override String get quiet => 'Calma';
	@override String get position => 'Posição na prancha';
	@override String get save => 'Salvar cartão';
	@override String get delete => 'Excluir cartão';
	@override String confirm({required Object name}) => 'Excluir “${name}”?';
	@override String get detail => 'O cartão será removido do Haze. A foto original continua na sua galeria.';
	@override String get cancel => 'Cancelar';
	@override String get retry => 'Tentar de novo';
	@override String get local => 'Os cartões ficam neste aparelho.';
	@override String get readError => 'Não foi possível abrir seus cartões.';
	@override String get writeError => 'Não foi possível salvar a alteração. Tente de novo.';
	@override String get photoError => 'Não foi possível abrir a foto. Tente outra ou escolha uma figura.';
}

// Path: day
class _Translations$day$pt extends Translations$day$en {
	_Translations$day$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get mute => 'Silenciar os sons do Meu dia';
	@override String get unmute => 'Ativar os sons do Meu dia';
	@override String get watch => 'Me mostra';
	@override String get continueDemo => 'E depois?';
	@override String get replayDemo => 'De novo';
	@override String get readDemo => 'Ouvir o que o Haze disse';
	@override String get shoesTry => 'Essa tira é difícil de fechar. Posso pedir ajuda.';
	@override String get shoesEnd => 'Fechamos juntos. Agora é só bater os pés!';
	@override String get bagTry => 'O livro vai primeiro.';
	@override String get bagEnd => 'Zíííp! Meu livro está guardadinho.';
	@override String get teethTry => 'Escova, escova… Tem uma bolha na minha antena?';
	@override String get teethEnd => 'Poc! Meu sorriso ficou brilhando.';
	@override String get clothesTry => 'Opa! Minha camiseta cobriu meus olhos.';
	@override String get clothesEnd => 'Achei as mangas! Olha eu aqui.';
	@override String get breakfastTry => 'Vou começar com uma mordidinha. Croc!';
	@override String get breakfastEnd => 'Um gole de água. Posso ir com calma.';
	@override String get tidyTry => 'Lá vai a bola. Um brinquedo de cada vez.';
	@override String get tidyEnd => 'Meu foguete pousou do ladinho dela!';
	@override String get restOffer => 'Uma pausa ou um passinho?';
	@override String get readStep => 'Ler este passo em voz alta';
	@override String get title => 'Meu dia';
	@override String get prompt => 'Como você está se sentindo?';
	@override String get check => 'Como me sinto';
	@override String get unsure => 'Não sei';
	@override String get unsureReply => 'Tudo bem não saber.';
	@override String get skip => 'Pular';
	@override String get pick => 'Por onde vamos começar?';
	@override String get pickNext => 'O que você quer fazer agora?';
	@override String get choose => 'Escolha um passo';
	@override String get switchStep => 'Trocar de passo';
	@override String get now => 'Agora';
	@override String get next => 'Depois';
	@override String get done => 'Consegui!';
	@override String get undo => 'Desfazer';
	@override String get rest => 'Pausa';
	@override String get quiet => 'Sem pressa. Estou aqui.';
	@override String get resume => 'Vamos lá';
	@override String get finish => 'Você terminou sua rotina!';
	@override String get finished => 'Tudo feito';
	@override String get home => 'Voltar ao início';
	@override String get together => 'Fazer junto';
	@override String get time => 'Mais tempo';
	@override String get silence => 'Silêncio';
	@override String get helped => 'O que ajudou hoje?';
	@override String get share => 'Guardar na semana';
	@override String get saved => 'Salvo na semana';
	@override String get preview => 'Guardar isso para hoje?';
	@override String get privateNote => 'Quem usar o Haze neste aparelho poderá ver isso em Nossa semana por 7 dias. Você pode apagar por lá.';
	@override String get replace => 'Isso substitui a anotação de hoje.';
	@override String get save => 'Salvar';
	@override String get week => 'Nossa semana';
	@override String get weekHint => 'Só os momentos que você quis guardar. Ficam neste aparelho por 7 dias.';
	@override String get noNotes => 'Nada compartilhado ainda.';
	@override String get question => 'O que podemos facilitar juntos amanhã?';
	@override String get remove => 'Apagar anotação';
	@override String get forget => 'Apagar esta anotação da nossa semana?';
	@override String get family => 'Família';
	@override String get edit => 'Planejar juntos';
	@override String get instructions => 'Escolham as figuras na ordem que quiserem. Toquem de novo para tirar uma.';
	@override String get savePlan => 'Salvar rotina';
	@override String get routine => 'Minha rotina';
	@override String get empty => 'Vamos escolher figuras juntos.';
	@override String get photo => 'Criar um cartão com foto';
	@override String get writeError => 'Não consegui salvar. Tente de novo.';
	@override String get readError => 'Não consegui abrir seu dia.';
	@override String get teeth => 'Escovar os dentes';
	@override String get clothes => 'Vestir a roupa';
	@override String get breakfast => 'Café da manhã';
	@override String get shoes => 'Calçar os tênis';
	@override String get bag => 'Arrumar a mochila';
	@override String get tidy => 'Guardar os brinquedos';
	@override String get teethWin => 'Você escovou os dentes!';
	@override String get clothesWin => 'Você se vestiu!';
	@override String get breakfastWin => 'Você tomou seu café!';
	@override String get shoesWin => 'Você calçou os tênis!';
	@override String get bagWin => 'Você arrumou a mochila!';
	@override String get tidyWin => 'Você guardou os brinquedos!';
	@override String get win => 'Você conseguiu esse passo!';
	@override String get teethHelp => 'Pode me ajudar a escovar os dentes?';
	@override String get clothesHelp => 'Pode me ajudar a me vestir?';
	@override String get breakfastHelp => 'Pode me ajudar com o café?';
	@override String get shoesHelp => 'Pode me ajudar a calçar os tênis?';
	@override String get bagHelp => 'Pode me ajudar a arrumar a mochila?';
	@override String get tidyHelp => 'Pode me ajudar a guardar os brinquedos?';
	@override String get sideBySide => 'Um passo de cada vez.';
}

// Path: home
class _Translations$home$pt extends Translations$home$en {
	_Translations$home$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get companion => 'Um pouco de companhia.';
	@override String get greeting => 'Aqui com você.';
	@override String get hint => 'Toque para brincar · segure para fazer carinho';
	@override String get talk => 'Conversar';
	@override String get play => 'Brincar';
	@override String get lab => 'Lab';
	@override String get explore => 'Explore um sentimento';
	@override String get exploreHint => 'Um pequeno momento no laboratório Aurea.';
	@override String get mimic => 'Imitar';
	@override String get timer => 'Timer';
	@override String get say => 'Diga alguma coisa';
	@override String get more => 'Mais';
	@override String get colors => 'Cores';
	@override String get light => 'Tema claro';
	@override String get dark => 'Tema escuro';
	@override String get hide => 'Modo tranquilo';
	@override String get show => 'Mostrar controles';
	@override String get listening => 'Ouvindo você…';
	@override String get replaying => 'Repetindo…';
	@override String get thinking => 'Haze está pensando…';
	@override String get waking => 'Haze está acordando…';
	@override String downloading({required Object n}) => 'Preparando… ${n}%';
	@override String get gentleMotion => 'Movimentos suaves';
	@override String get gentleMotionHint => 'Olhos e balões parados. A boca se move ao falar.';
	@override String get muteChat => 'Silenciar a voz na conversa';
	@override String get unmuteChat => 'Ativar a voz na conversa';
	@override String get hello => 'Oi';
	@override String get hug => 'Abraço';
	@override String get proud => 'Consegui!';
	@override String get quiet => 'Silêncio';
	@override String get speaking => 'Haze está falando';
	@override String get done => 'Pronto';
	@override String get close => 'Fechar';
	@override String get send => 'Enviar';
	@override String get chat => 'Um momento com Haze';
	@override String get chatHint => 'Diga algo para Haze…';
	@override String get fallback => 'Usando respostas prontas por enquanto.';
	@override String get resume => 'Continuar';
	@override String get pause => 'Pausar';
	@override String get stop => 'Parar';
	@override String get start => 'Começar';
	@override String get cancel => 'Cancelar';
	@override String get timerTitle => 'Um tempinho juntos';
	@override String get timerHint => 'Escolha quanto tempo ficar com Haze.';
	@override String get timerRunning => 'Tempo juntos';
	@override String get timerPaused => 'Uma pequena pausa';
	@override String minutes({required Object n}) => '${n} min';
	@override String get colorHint => 'Deixe Haze um pouco mais com a sua cara.';
	@override List<String> get colorNames => [
		'Ciano',
		'Azul',
		'Verde',
		'Roxo',
		'Laranja',
		'Vermelho',
		'Amarelo',
		'Rosa',
	];
}

// Path: plus
class _Translations$plus$pt extends Translations$plus$en {
	_Translations$plus$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Haze Plus';
	@override String get headline => 'Um pouco mais você.';
	@override String get description => 'Três novos rostos. Quatro acessórios divertidos. O mesmo Haze.';
	@override String get forever => 'Compra única · Sem assinatura';
	@override String get owned => 'Haze Plus desbloqueado';
	@override String get preview => 'Prévia';
	@override String get preview_hint => 'Toque no Haze para testar outra expressão';
	@override String get styles_title => 'Escolha um rosto';
	@override List<String> get styles => [
		'Clássico',
		'Órbita',
		'Pixel',
		'Aurora',
	];
	@override String get accessories_title => 'Um toque de personalidade';
	@override List<String> get accessories => [
		'Nenhum',
		'Óculos',
		'Coroa',
		'Fones',
		'Cometa',
	];
	@override String get included => 'Incluído';
	@override String get free => 'Grátis';
	@override String get pack => 'Plus';
	@override String buy({required Object price}) => 'Desbloquear Plus · ${price}';
	@override String get apply => 'Usar este visual';
	@override String get applied => 'Seu novo visual está pronto!';
	@override String get restore => 'Restaurar compras';
	@override String get retry => 'Tentar novamente';
	@override String get checking => 'Conectando à loja…';
	@override String get working => 'Aguarde…';
	@override String get unavailable => 'As compras estão indisponíveis no momento. Você ainda pode experimentar todos os visuais.';
	@override String get failed => 'Não foi possível concluir. Tente novamente ou restaure sua compra.';
	@override String get pending => 'Sua compra aguarda confirmação. O Plus será desbloqueado quando a loja confirmar.';
	@override String get unlocked => 'Obrigado! Os três rostos e os quatro acessórios são seus.';
	@override String get restored => 'Sua compra do Haze Plus foi restaurada.';
	@override String get nothing_to_restore => 'Nenhuma compra do Haze Plus foi encontrada nesta conta da loja.';
	@override String get save_failed => 'Não foi possível salvar seu visual. Tente novamente.';
	@override String get free_promise => 'Tudo o que você já usa continua grátis.';
	@override String get free_detail => 'O rosto original, cores personalizadas, vozes, conversas, jogos e laboratórios continuam sendo seus.';
	@override String get restore_detail => 'Restaure com a mesma conta Apple ou Google usada na compra. As compras não são transferidas entre lojas.';
	@override String get keep_classic => 'Manter Clássico · Grátis';
}

// Path: planner
class _Translations$planner$pt extends Translations$planner$en {
	_Translations$planner$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get name => 'Haze Family';
	@override String get title => 'Planejador semanal';
	@override String get headline => 'Cada dia tem seu ritmo';
	@override String get pitch => 'Monte rotinas para dias de aula, fins de semana ou qualquer outro dia. Meu dia escolhe a rotina certa automaticamente a cada manhã.';
	@override String get sample => 'Uma semana com o Haze';
	@override String get school => 'Dias de aula';
	@override String get weekend => 'Fim de semana';
	@override String get defaultPlan => 'Rotina de sempre';
	@override String get normal => 'Uma rotina diária, cartões pessoais, histórias e o Ursinho são grátis. Os visuais do Haze Plus são uma compra separada.';
	@override String get saved => 'As rotinas ficam neste aparelho. Se você cancelar a assinatura, poderá continuar usando as rotinas salvas manualmente.';
	@override String get renewal => 'A renovação é automática pelo preço exibido até o cancelamento. Gerencie ou cancele na conta da loja antes da renovação. Sem teste grátis.';
	@override String get monthly => 'Mensal';
	@override String get annual => 'Anual';
	@override String perMonth({required Object price}) => '${price} por mês';
	@override String perYear({required Object price}) => '${price} por ano';
	@override String subscribe({required Object price}) => 'Assinar · ${price}';
	@override String get manage => 'Gerenciar assinatura';
	@override String get active => 'O planejador semanal está ativo.';
	@override String get plan => 'Planejar a semana';
	@override String get unavailable => 'Não foi possível carregar os preços. Tente de novo ou restaure uma compra.';
	@override String get restored => 'Sua assinatura do Haze Family foi restaurada.';
	@override String get absent => 'Nenhuma assinatura ativa do Haze Family nesta conta da loja.';
	@override String get pending => 'Aguardando a confirmação da assinatura pela loja.';
	@override List<String> get days => [
		'Segunda',
		'Terça',
		'Quarta',
		'Quinta',
		'Sexta',
		'Sábado',
		'Domingo',
	];
	@override String get useDefault => 'Usar rotina de sempre';
	@override String get hint => 'Toque em um dia para mudar as figuras. Se a rotina de hoje já começou, ela continua como estava.';
	@override String get manual => 'Escolha uma rotina salva para usar todos os dias. A troca automática precisa do Haze Family.';
	@override String get use => 'Usar como rotina de sempre';
	@override String get reused => 'A rotina de sempre foi atualizada.';
	@override String get terms => 'Termos de uso';
	@override String get privacy => 'Política de privacidade';
	@override String get linkError => 'Não foi possível abrir o link.';
	@override String get gate => 'Para adultos';
	@override String question({required Object a, required Object b}) => 'Peça a um adulto para resolver ${a} × ${b}.';
	@override String get answer => 'Resposta';
	@override String get confirm => 'Continuar';
	@override String get incorrect => 'Tente novamente com um adulto.';
	@override String get report => 'Denunciar uma resposta';
	@override String get reportDetail => 'Envie ao desenvolvedor apenas o motivo escolhido. A mensagem, a resposta do Haze e os dados pessoais ficam neste aparelho.';
	@override List<String> get reasons => [
		'Sugestão perigosa',
		'Linguagem inadequada',
		'Resposta indelicada',
		'Outra preocupação',
	];
	@override String get send => 'Enviar denúncia';
	@override String get sent => 'Agradecemos. Recebemos sua denúncia.';
	@override String get sendError => 'A denúncia não foi enviada. Confira a conexão e tente novamente.';
}

// Path: world
class _Translations$world$pt extends Translations$world$en {
	_Translations$world$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Mundo do Haze';
	@override String get home => 'Voltar ao Haze';
	@override String get kids => 'Voltar ao modo infantil';
	@override String get pause => 'Pausar o jardim';
	@override String get resume => 'Continuar no jardim';
	@override String get teddyHint => 'Arraste o ursinho até o Haze, o balanço ou o Pingo';
	@override String get swing => 'Colocar o ursinho no balanço';
	@override String get nap => 'Tirar uma soneca com o Pingo';
	@override String get fish => 'Pescar com o Haze';
	@override String get shareTeddy => 'Dar o ursinho ao Pingo';
	@override String get toss => 'Jogar a bola para o Pingo';
	@override String get pingo => 'Brincar com o Pingo';
	@override String get butterfly => 'Seguir a borboleta';
	@override String get duck => 'Brincar com o patinho';
	@override String get dance => 'Dançar com o Haze';
	@override String get day => 'Mostrar o dia';
	@override String get night => 'Mostrar a noite';
	@override String get blocks => 'Montar uma torre com o Pingo';
	@override String get music => 'Música do jardim';
	@override String get musicHint => 'Tocar música no Mundo do Haze, com uma melodia mais tranquila à noite.';
	@override String get playMusic => 'Tocar a música do jardim';
	@override String get muteMusic => 'Silenciar a música do jardim';
	@override String get playEffects => 'Ativar os sons das brincadeiras';
	@override String get muteEffects => 'Silenciar os sons das brincadeiras';
}

// Path: lab.references
class _Translations$lab$references$pt extends Translations$lab$references$en {
	_Translations$lab$references$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Comece com uma referência';
	@override List<String> get names => [
		'Contente',
		'Animado',
		'Carinhoso',
		'Tenso',
		'Triste',
	];
	@override List<String> get descriptions => [
		'Confortável e positivo, com pouca agitação.',
		'Cheio de energia e expectativa.',
		'Acolhedor e conectado.',
		'Agitado, com raiva e ansiedade juntas.',
		'Desanimado e retraído.',
	];
	@override String get model => 'Exemplos das emoções simuladas do Haze, não receitas da química cerebral humana.';
	@override String try_change({required Object chemical}) => 'Experimente aumentar ${chemical}. O que muda?';
	@override String get paused => 'Tempo pausado — suas mudanças ficam estáveis.';
	@override String get running => 'O tempo está passando — a mistura evolui.';
	@override String get resume => 'Retomar tempo';
	@override String get pause => 'Pausar tempo';
	@override String get restore => 'Restaurar estado inicial';
	@override String get free => 'Experimentar livremente';
	@override String get no_change => 'Nenhuma mudança mensurável — este controle pode ter atingido o limite.';
	@override String get comparison => 'Estado inicial → Agora';
	@override String changed({required Object chemical}) => 'Último ajuste de ${chemical} (pontos de intensidade):';
	@override String get unchanged => 'Faça uma mudança para comparar o efeito.';
}

// Path: lab.challenge
class _Translations$lab$challenge$pt extends Translations$lab$challenge$en {
	_Translations$lab$challenge$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get title => 'Desafio de química';
	@override String get explanation => 'O Haze vai escolher um sentimento. Mude as substâncias — ou interaja com ele — até o corpo e o rosto chegarem lá.';
	@override String get active => 'Desafio em andamento';
	@override String current({required Object name}) => 'Objetivo atual: ${name}';
	@override String get start => 'Começar um desafio';
	@override String get stop => 'Voltar ao modo livre';
	@override String target({required Object name}) => 'Faça o Haze se sentir ${name}!';
	@override String shifted({required Object name}) => 'O humor do Haze mudou! Misture as substâncias até ele se sentir ${name}.';
	@override String solved({required Object name}) => 'Você conseguiu — o Haze está se sentindo ${name}!';
}

// Path: lab.emotions
class _Translations$lab$emotions$pt extends Translations$lab$emotions$en {
	_Translations$lab$emotions$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get happiness => 'feliz';
	@override String get excitement => 'animado';
	@override String get anger => 'bravinho';
	@override String get calm => 'calmo';
	@override String get bonding => 'amado';
	@override String get anxiety => 'preocupado';
	@override String get sadness => 'triste';
	@override String get euphoria => 'euforia';
}

// Path: lab.chemicals
class _Translations$lab$chemicals$pt extends Translations$lab$chemicals$en {
	_Translations$lab$chemicals$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override late final _Translations$lab$chemicals$dopamine$pt dopamine = _Translations$lab$chemicals$dopamine$pt._(_root);
	@override late final _Translations$lab$chemicals$serotonin$pt serotonin = _Translations$lab$chemicals$serotonin$pt._(_root);
	@override late final _Translations$lab$chemicals$oxytocin$pt oxytocin = _Translations$lab$chemicals$oxytocin$pt._(_root);
	@override late final _Translations$lab$chemicals$testosterone$pt testosterone = _Translations$lab$chemicals$testosterone$pt._(_root);
	@override late final _Translations$lab$chemicals$cortisol$pt cortisol = _Translations$lab$chemicals$cortisol$pt._(_root);
	@override late final _Translations$lab$chemicals$adrenaline$pt adrenaline = _Translations$lab$chemicals$adrenaline$pt._(_root);
	@override late final _Translations$lab$chemicals$endorphins$pt endorphins = _Translations$lab$chemicals$endorphins$pt._(_root);
	@override late final _Translations$lab$chemicals$gaba$pt gaba = _Translations$lab$chemicals$gaba$pt._(_root);
}

// Path: lab.chemicals.dopamine
class _Translations$lab$chemicals$dopamine$pt extends Translations$lab$chemicals$dopamine$en {
	_Translations$lab$chemicals$dopamine$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get name => 'Dopamina';
	@override String get tag => 'a faísca da recompensa';
}

// Path: lab.chemicals.serotonin
class _Translations$lab$chemicals$serotonin$pt extends Translations$lab$chemicals$serotonin$en {
	_Translations$lab$chemicals$serotonin$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get name => 'Serotonina';
	@override String get tag => 'o solzinho';
}

// Path: lab.chemicals.oxytocin
class _Translations$lab$chemicals$oxytocin$pt extends Translations$lab$chemicals$oxytocin$en {
	_Translations$lab$chemicals$oxytocin$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get name => 'Ocitocina';
	@override String get tag => 'a química do abraço';
}

// Path: lab.chemicals.testosterone
class _Translations$lab$chemicals$testosterone$pt extends Translations$lab$chemicals$testosterone$en {
	_Translations$lab$chemicals$testosterone$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get name => 'Testosterona';
	@override String get tag => 'a garra';
}

// Path: lab.chemicals.cortisol
class _Translations$lab$chemicals$cortisol$pt extends Translations$lab$chemicals$cortisol$en {
	_Translations$lab$chemicals$cortisol$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get name => 'Cortisol';
	@override String get tag => 'o alarme do estresse';
}

// Path: lab.chemicals.adrenaline
class _Translations$lab$chemicals$adrenaline$pt extends Translations$lab$chemicals$adrenaline$en {
	_Translations$lab$chemicals$adrenaline$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get name => 'Adrenalina';
	@override String get tag => 'o turbo';
}

// Path: lab.chemicals.endorphins
class _Translations$lab$chemicals$endorphins$pt extends Translations$lab$chemicals$endorphins$en {
	_Translations$lab$chemicals$endorphins$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get name => 'Endorfinas';
	@override String get tag => 'o brilho da risada';
}

// Path: lab.chemicals.gaba
class _Translations$lab$chemicals$gaba$pt extends Translations$lab$chemicals$gaba$en {
	_Translations$lab$chemicals$gaba$pt._(TranslationsPt root) : this._root = root, super.internal(root);

	final TranslationsPt _root; // ignore: unused_field

	// Translations
	@override String get name => 'GABA';
	@override String get tag => 'o cobertor da calma';
}

/// The flat map containing all translations for locale <pt>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsPt {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.title' => 'HazeBot Rosto',
			'expressions.happy' => 'Estou muito feliz!',
			'expressions.surprised' => 'Nossa! Isso me surpreendeu!',
			'expressions.sleepy' => 'Estou com sono...',
			'expressions.excited' => 'Isso é muito emocionante!',
			'expressions.confused' => 'Hmm, estou confuso...',
			'expressions.love' => 'Eu te amo!',
			'expressions.angry' => 'Não estou feliz com isso!',
			'expressions.winking' => 'Piscadinha!',
			'expressions.sad' => 'Estou um pouco triste...',
			'expressions.scared' => 'Ai! Que medo!',
			'emotion_names.happy' => 'Feliz',
			'emotion_names.surprised' => 'Surpreso',
			'emotion_names.sleepy' => 'Sonolento',
			'emotion_names.excited' => 'Animado',
			'emotion_names.confused' => 'Confuso',
			'emotion_names.love' => 'Apaixonado',
			'emotion_names.angry' => 'Bravo',
			'emotion_names.winking' => 'Piscando',
			'emotion_names.sad' => 'Triste',
			'emotion_names.scared' => 'Assustado',
			'family.kids' => 'Modo infantil',
			'family.start' => 'Iniciar modo infantil',
			'family.intro' => 'A criança pode escolher Meu dia, a prancha, as histórias, o Ursinho ou o Mundo do Haze. Para sair, segure o cadeado e confirme.',
			'family.guided' => 'Para manter o aparelho no Haze, use o Acesso Guiado em Ajustes de Acessibilidade.',
			'family.awake' => 'Manter a tela ligada',
			'family.silentTimer' => 'O temporizador vai continuar contando. Se terminar no modo infantil, não vai tocar.',
			'family.awakeHint' => 'Só enquanto o modo infantil estiver na tela.',
			'family.adults' => 'Segure para sair',
			'family.leave' => 'Sair do modo infantil?',
			'family.stay' => 'Ficar aqui',
			'family.exit' => 'Voltar ao Haze',
			'family.sounds' => 'Efeitos sonoros',
			'family.mainHint' => 'Sons ao brincar com o Haze',
			'family.soft' => 'Sons suaves',
			'family.softHint' => 'Sons do Haze, exemplos falados no Meu dia e sons suaves nas histórias, com o Ursinho e no jardim.',
			'family.muted' => 'Ative Efeitos sonoros nos ajustes primeiro.',
			'family.touch' => 'Toques suaves',
			'family.touchHint' => 'Vibração leve ao tocar neste aparelho',
			'family.teddy' => 'Ursinho',
			'family.hug' => 'Abraçar o Ursinho',
			'family.again' => 'Mais um abraço',
			'family.close' => 'O Ursinho está aqui.',
			'family.hello' => 'Um abraço ou um pouco de silêncio?',
			'family.quiet' => 'Ficar em silêncio',
			'family.together' => 'Podemos ficar aqui um pouquinho.',
			'family.invitation' => 'O que você quer fazer?',
			'family.empty' => 'Seus cartões vão aparecer aqui.',
			'songs.title' => 'Cante com o Haze',
			'songs.allow' => 'Mostrar músicas no modo infantil',
			'songs.hint' => 'Só desta vez. A música só toca quando a criança pede.',
			'songs.english' => 'Inglês',
			'songs.portuguese' => 'Português (Brasil)',
			'songs.play' => 'Tocar música',
			'songs.pause' => 'Pausar',
			'songs.replay' => 'Tocar de novo',
			'songs.line' => 'Ouvir este verso',
			'songs.previous' => 'Verso anterior',
			'songs.next' => 'Próximo verso',
			'songs.position' => 'Posição na música',
			'songs.unavailable' => 'Não foi possível tocar esta música.',
			'songs.retry' => 'Tentar de novo',
			'stories.title' => 'Histórias com o Haze',
			'stories.feel' => 'Como será que o Haze se sente?',
			'stories.both' => 'Os dois',
			'stories.tryWhat' => 'O que o Haze pode tentar?',
			'stories.listen' => 'Ouvir',
			'stories.again' => 'Brincar de novo',
			'stories.different' => 'Tentar outro final',
			'stories.library' => 'Mais histórias',
			'stories.previous' => 'Voltar',
			'stories.faces' => 'Adivinhe a expressão',
			'game.title' => 'Jogo dos Sentimentos',
			'game.prompt' => 'Como o Haze está se sentindo?',
			'game.correct' => ({required Object name}) => 'Isso mesmo — ${name}!',
			'game.praise.0' => 'Muito bem!',
			'game.praise.1' => 'Você acertou!',
			'game.praise.2' => 'Incrível!',
			'game.try_again' => 'Hmm, olhe de novo...',
			'game.score' => 'Pontos',
			'game.streak' => 'Sequência',
			'game.play' => 'Jogo dos sentimentos',
			'lab.references.title' => 'Comece com uma referência',
			'lab.references.names.0' => 'Contente',
			'lab.references.names.1' => 'Animado',
			'lab.references.names.2' => 'Carinhoso',
			'lab.references.names.3' => 'Tenso',
			'lab.references.names.4' => 'Triste',
			'lab.references.descriptions.0' => 'Confortável e positivo, com pouca agitação.',
			'lab.references.descriptions.1' => 'Cheio de energia e expectativa.',
			'lab.references.descriptions.2' => 'Acolhedor e conectado.',
			'lab.references.descriptions.3' => 'Agitado, com raiva e ansiedade juntas.',
			'lab.references.descriptions.4' => 'Desanimado e retraído.',
			'lab.references.model' => 'Exemplos das emoções simuladas do Haze, não receitas da química cerebral humana.',
			'lab.references.try_change' => ({required Object chemical}) => 'Experimente aumentar ${chemical}. O que muda?',
			'lab.references.paused' => 'Tempo pausado — suas mudanças ficam estáveis.',
			'lab.references.running' => 'O tempo está passando — a mistura evolui.',
			'lab.references.resume' => 'Retomar tempo',
			'lab.references.pause' => 'Pausar tempo',
			'lab.references.restore' => 'Restaurar estado inicial',
			'lab.references.free' => 'Experimentar livremente',
			'lab.references.no_change' => 'Nenhuma mudança mensurável — este controle pode ter atingido o limite.',
			'lab.references.comparison' => 'Estado inicial → Agora',
			'lab.references.changed' => ({required Object chemical}) => 'Último ajuste de ${chemical} (pontos de intensidade):',
			'lab.references.unchanged' => 'Faça uma mudança para comparar o efeito.',
			'lab.title' => 'Laboratório do Haze',
			'lab.feeling_now' => ({required Object name}) => 'Humor atual: ${name}',
			'lab.boop_reaction' => 'Boop! A dopamina e a adrenalina se agitaram.',
			'lab.cuddle_reaction' => 'Abraço! A ocitocina e as endorfinas se agitaram.',
			'lab.tell_haze' => 'Conte ao Haze o que aconteceu...',
			'lab.send' => 'Enviar',
			'lab.chemistry' => 'Química do corpo',
			'lab.emotion_mix' => 'Mistura de emoções',
			'lab.hint' => 'Toque em uma substância para dar uma dosezinha ao Haze — e veja o rosto e as barras reagirem. Os sentimentos passam sozinhos, cada um na sua velocidade.',
			'lab.reset' => 'Voltar ao normal',
			'lab.challenge.title' => 'Desafio de química',
			'lab.challenge.explanation' => 'O Haze vai escolher um sentimento. Mude as substâncias — ou interaja com ele — até o corpo e o rosto chegarem lá.',
			'lab.challenge.active' => 'Desafio em andamento',
			'lab.challenge.current' => ({required Object name}) => 'Objetivo atual: ${name}',
			'lab.challenge.start' => 'Começar um desafio',
			'lab.challenge.stop' => 'Voltar ao modo livre',
			'lab.challenge.target' => ({required Object name}) => 'Faça o Haze se sentir ${name}!',
			'lab.challenge.shifted' => ({required Object name}) => 'O humor do Haze mudou! Misture as substâncias até ele se sentir ${name}.',
			'lab.challenge.solved' => ({required Object name}) => 'Você conseguiu — o Haze está se sentindo ${name}!',
			'lab.emotions.happiness' => 'feliz',
			'lab.emotions.excitement' => 'animado',
			'lab.emotions.anger' => 'bravinho',
			'lab.emotions.calm' => 'calmo',
			'lab.emotions.bonding' => 'amado',
			'lab.emotions.anxiety' => 'preocupado',
			'lab.emotions.sadness' => 'triste',
			'lab.emotions.euphoria' => 'euforia',
			'lab.chemicals.dopamine.name' => 'Dopamina',
			'lab.chemicals.dopamine.tag' => 'a faísca da recompensa',
			'lab.chemicals.serotonin.name' => 'Serotonina',
			'lab.chemicals.serotonin.tag' => 'o solzinho',
			'lab.chemicals.oxytocin.name' => 'Ocitocina',
			'lab.chemicals.oxytocin.tag' => 'a química do abraço',
			'lab.chemicals.testosterone.name' => 'Testosterona',
			'lab.chemicals.testosterone.tag' => 'a garra',
			'lab.chemicals.cortisol.name' => 'Cortisol',
			'lab.chemicals.cortisol.tag' => 'o alarme do estresse',
			'lab.chemicals.adrenaline.name' => 'Adrenalina',
			'lab.chemicals.adrenaline.tag' => 'o turbo',
			'lab.chemicals.endorphins.name' => 'Endorfinas',
			'lab.chemicals.endorphins.tag' => 'o brilho da risada',
			'lab.chemicals.gaba.name' => 'GABA',
			'lab.chemicals.gaba.tag' => 'o cobertor da calma',
			'ui.choose_colors' => 'Escolher Cores',
			'ui.settings' => 'Configurações',
			'ui.appIcon' => 'Ícone do app',
			'ui.appIconHint' => 'Escolha como o Haze aparece na tela de início.',
			'ui.appIconAndroidHint' => 'O ícone na tela inicial muda quando você sai do Haze.',
			'ui.mintIcon' => 'Menta',
			'ui.midnightIcon' => 'Meia-noite',
			'ui.iconError' => 'Não foi possível atualizar o ícone. Tente de novo.',
			'ui.iconRetry' => 'Tentar de novo',
			'ui.eye_color' => 'Cor dos Olhos',
			'ui.mouth_color' => 'Cor da Boca',
			'ui.done' => 'Pronto',
			'ui.voiceAndLanguage' => 'Voz e idioma',
			'ui.voiceHint' => 'Escolha como o Haze fala.',
			'ui.hazeVoice' => 'Voz do Haze',
			'ui.hazeVoiceHint' => 'O Haze conversa com sons e frases curtas. Toque em ▶ para ouvir a resposta inteira. As histórias usam a voz do Haze e os cartões, a do aparelho.',
			'ui.previewHaze' => 'Ouvir o Haze',
			'ui.speech_enabled' => 'Reações faladas',
			'ui.speech_description' => 'O Haze fala quando você escolhe uma expressão.',
			'ui.deviceVoice' => 'Voz do aparelho',
			'ui.deviceVoiceHint' => 'Estes ajustes valem para os cartões e as falas sem gravação.',
			'ui.testDeviceVoice' => 'Testar voz do aparelho',
			'ui.otherVoices' => 'Outras vozes para as reações',
			'ui.femaleVoices' => 'Vozes femininas',
			'ui.maleVoices' => 'Vozes masculinas',
			'ui.speech_rate' => 'Velocidade da Fala',
			'ui.speech_pitch' => 'Tom da Fala',
			'ui.language' => 'Idioma',
			'ui.theme' => 'Tema',
			'ui.dark_theme' => 'Tema Escuro',
			'ui.light_theme' => 'Tema Claro',
			'ui.never_sleep' => 'Nunca dormir',
			'ui.never_sleep_description' => 'Manter o Haze acordado enquanto o app estiver aberto',
			'aurea.title' => 'Aurea · Haze Lab',
			'aurea.subtitle' => 'O sentido por trás de um sentimento',
			'aurea.prototype' => 'PROTÓTIPO INTERATIVO',
			'aurea.introduction' => 'Um momento. Diferentes formas de vivê-lo.',
			'aurea.choose' => 'Escolha um momento',
			'aurea.interpretation' => 'Como Haze interpreta isso?',
			'aurea.history' => 'Experiências anteriores',
			'aurea.firstTime' => 'Primeira vez',
			'aurea.practiced' => 'Com prática',
			'aurea.historyHint' => 'Um passado imaginado para esta cena. A memória do seu companheiro fica separada.',
			'aurea.play' => 'Ver a reação',
			'aurea.replay' => 'Rever este momento',
			'aurea.pause' => 'Pausar',
			'aurea.resume' => 'Continuar',
			'aurea.reset' => 'Reiniciar experimento',
			'aurea.phases.0' => 'Perceber',
			'aurea.phases.1' => 'Entender o momento',
			'aurea.phases.2' => 'Escolher uma resposta',
			'aurea.why' => 'Por que essa reação?',
			'aurea.whyHint' => 'Explore os ingredientes da Aurea.',
			'aurea.forming' => 'Ganhando forma',
			'aurea.emerging' => 'Se formando',
			'aurea.incomplete' => 'Algo está faltando',
			'aurea.ready' => 'Dê o play para ver o sentimento se desenvolver.',
			'aurea.sameEvent' => 'O acontecimento é o mesmo. O sentido e a experiência mudam a reação.',
			'aurea.practiceEffect' => 'A prática traz mais firmeza à resposta; o sentimento inicial permanece.',
			'aurea.firstEffect' => 'Isso é novo para Haze. A resposta é hesitante e ainda pode ganhar forma.',
			'aurea.modelNote' => 'Inspirado no modelo da Aurea. Tempos, níveis e comportamentos são escolhas experimentais, não medidas sobre uma pessoa.',
			'aurea.signalNote' => 'As barras mostram a força simulada dos ingredientes, não probabilidades científicas.',
			'aurea.website' => 'Sobre Aurea · aureasystem.com',
			'aurea.websiteError' => 'Não foi possível abrir o site. Você pode copiar o link.',
			'aurea.copyLink' => 'Copiar link',
			'aurea.source' => 'Fonte: aureasystem.com · versão de 21 set 2026',
			'aurea.chemistry' => 'Laboratório de química original',
			'aurea.loadingError' => 'Não foi possível carregar o experimento.',
			'aurea.retry' => 'Tentar novamente',
			'aurea.timeline' => 'Linha do tempo da resposta',
			'aurea.layers.0' => 'Química',
			'aurea.layers.1' => 'Emoção básica',
			'aurea.layers.2' => 'Interpretação',
			'aurea.layers.3' => 'Valor',
			'aurea.layers.4' => 'Composto',
			'board.open' => 'Prancha',
			'board.title' => 'Minhas palavras',
			'board.prompt' => 'O que você quer dizer?',
			'board.placeholder' => 'Escolha uma figura',
			'board.clear' => 'Limpar',
			'board.say' => 'Falar',
			'board.stopVoice' => 'Parar de falar',
			'board.feelings' => 'Sinto',
			'board.needs' => 'Preciso',
			'board.activities' => 'Quero fazer',
			'board.mine' => 'Meus cartões',
			'cards.start' => 'Crie seu primeiro cartão',
			'cards.hint' => 'Use uma foto ou figura de uma pessoa, comida ou lugar favorito.',
			'cards.add' => 'Criar cartão',
			'cards.manage' => 'Editar cartões',
			'cards.done' => 'Concluir',
			'cards.edit' => 'Editar cartão',
			'cards.editNamed' => ({required Object name}) => 'Editar ${name}',
			'cards.photo' => 'Escolher foto',
			'cards.replace' => 'Trocar foto',
			'cards.picture' => 'Escolher figura',
			'cards.label' => 'Nome do cartão',
			'cards.labelHint' => 'Vovó',
			'cards.requiredLabel' => 'Dê um nome ao cartão.',
			'cards.phrase' => 'O que falar',
			'cards.phraseHint' => 'Quero ver a vovó.',
			'cards.phraseHelp' => 'Deixe em branco para falar o nome do cartão.',
			'cards.response' => 'Reação do Haze',
			'cards.caring' => 'Carinho',
			'cards.happy' => 'Alegria',
			'cards.quiet' => 'Calma',
			'cards.position' => 'Posição na prancha',
			'cards.save' => 'Salvar cartão',
			'cards.delete' => 'Excluir cartão',
			'cards.confirm' => ({required Object name}) => 'Excluir “${name}”?',
			'cards.detail' => 'O cartão será removido do Haze. A foto original continua na sua galeria.',
			'cards.cancel' => 'Cancelar',
			'cards.retry' => 'Tentar de novo',
			'cards.local' => 'Os cartões ficam neste aparelho.',
			'cards.readError' => 'Não foi possível abrir seus cartões.',
			'cards.writeError' => 'Não foi possível salvar a alteração. Tente de novo.',
			'cards.photoError' => 'Não foi possível abrir a foto. Tente outra ou escolha uma figura.',
			'day.mute' => 'Silenciar os sons do Meu dia',
			'day.unmute' => 'Ativar os sons do Meu dia',
			'day.watch' => 'Me mostra',
			'day.continueDemo' => 'E depois?',
			'day.replayDemo' => 'De novo',
			'day.readDemo' => 'Ouvir o que o Haze disse',
			'day.shoesTry' => 'Essa tira é difícil de fechar. Posso pedir ajuda.',
			'day.shoesEnd' => 'Fechamos juntos. Agora é só bater os pés!',
			'day.bagTry' => 'O livro vai primeiro.',
			'day.bagEnd' => 'Zíííp! Meu livro está guardadinho.',
			'day.teethTry' => 'Escova, escova… Tem uma bolha na minha antena?',
			'day.teethEnd' => 'Poc! Meu sorriso ficou brilhando.',
			'day.clothesTry' => 'Opa! Minha camiseta cobriu meus olhos.',
			'day.clothesEnd' => 'Achei as mangas! Olha eu aqui.',
			'day.breakfastTry' => 'Vou começar com uma mordidinha. Croc!',
			'day.breakfastEnd' => 'Um gole de água. Posso ir com calma.',
			'day.tidyTry' => 'Lá vai a bola. Um brinquedo de cada vez.',
			'day.tidyEnd' => 'Meu foguete pousou do ladinho dela!',
			'day.restOffer' => 'Uma pausa ou um passinho?',
			'day.readStep' => 'Ler este passo em voz alta',
			'day.title' => 'Meu dia',
			'day.prompt' => 'Como você está se sentindo?',
			'day.check' => 'Como me sinto',
			'day.unsure' => 'Não sei',
			'day.unsureReply' => 'Tudo bem não saber.',
			'day.skip' => 'Pular',
			'day.pick' => 'Por onde vamos começar?',
			'day.pickNext' => 'O que você quer fazer agora?',
			'day.choose' => 'Escolha um passo',
			'day.switchStep' => 'Trocar de passo',
			'day.now' => 'Agora',
			'day.next' => 'Depois',
			'day.done' => 'Consegui!',
			'day.undo' => 'Desfazer',
			'day.rest' => 'Pausa',
			'day.quiet' => 'Sem pressa. Estou aqui.',
			'day.resume' => 'Vamos lá',
			'day.finish' => 'Você terminou sua rotina!',
			'day.finished' => 'Tudo feito',
			'day.home' => 'Voltar ao início',
			'day.together' => 'Fazer junto',
			'day.time' => 'Mais tempo',
			'day.silence' => 'Silêncio',
			'day.helped' => 'O que ajudou hoje?',
			'day.share' => 'Guardar na semana',
			'day.saved' => 'Salvo na semana',
			'day.preview' => 'Guardar isso para hoje?',
			'day.privateNote' => 'Quem usar o Haze neste aparelho poderá ver isso em Nossa semana por 7 dias. Você pode apagar por lá.',
			'day.replace' => 'Isso substitui a anotação de hoje.',
			'day.save' => 'Salvar',
			'day.week' => 'Nossa semana',
			'day.weekHint' => 'Só os momentos que você quis guardar. Ficam neste aparelho por 7 dias.',
			'day.noNotes' => 'Nada compartilhado ainda.',
			'day.question' => 'O que podemos facilitar juntos amanhã?',
			'day.remove' => 'Apagar anotação',
			'day.forget' => 'Apagar esta anotação da nossa semana?',
			'day.family' => 'Família',
			'day.edit' => 'Planejar juntos',
			'day.instructions' => 'Escolham as figuras na ordem que quiserem. Toquem de novo para tirar uma.',
			'day.savePlan' => 'Salvar rotina',
			'day.routine' => 'Minha rotina',
			'day.empty' => 'Vamos escolher figuras juntos.',
			'day.photo' => 'Criar um cartão com foto',
			'day.writeError' => 'Não consegui salvar. Tente de novo.',
			'day.readError' => 'Não consegui abrir seu dia.',
			'day.teeth' => 'Escovar os dentes',
			'day.clothes' => 'Vestir a roupa',
			'day.breakfast' => 'Café da manhã',
			'day.shoes' => 'Calçar os tênis',
			'day.bag' => 'Arrumar a mochila',
			'day.tidy' => 'Guardar os brinquedos',
			'day.teethWin' => 'Você escovou os dentes!',
			'day.clothesWin' => 'Você se vestiu!',
			'day.breakfastWin' => 'Você tomou seu café!',
			'day.shoesWin' => 'Você calçou os tênis!',
			'day.bagWin' => 'Você arrumou a mochila!',
			'day.tidyWin' => 'Você guardou os brinquedos!',
			'day.win' => 'Você conseguiu esse passo!',
			'day.teethHelp' => 'Pode me ajudar a escovar os dentes?',
			'day.clothesHelp' => 'Pode me ajudar a me vestir?',
			'day.breakfastHelp' => 'Pode me ajudar com o café?',
			'day.shoesHelp' => 'Pode me ajudar a calçar os tênis?',
			'day.bagHelp' => 'Pode me ajudar a arrumar a mochila?',
			'day.tidyHelp' => 'Pode me ajudar a guardar os brinquedos?',
			'day.sideBySide' => 'Um passo de cada vez.',
			'home.companion' => 'Um pouco de companhia.',
			'home.greeting' => 'Aqui com você.',
			'home.hint' => 'Toque para brincar · segure para fazer carinho',
			'home.talk' => 'Conversar',
			'home.play' => 'Brincar',
			'home.lab' => 'Lab',
			'home.explore' => 'Explore um sentimento',
			'home.exploreHint' => 'Um pequeno momento no laboratório Aurea.',
			'home.mimic' => 'Imitar',
			'home.timer' => 'Timer',
			'home.say' => 'Diga alguma coisa',
			'home.more' => 'Mais',
			'home.colors' => 'Cores',
			'home.light' => 'Tema claro',
			'home.dark' => 'Tema escuro',
			'home.hide' => 'Modo tranquilo',
			'home.show' => 'Mostrar controles',
			'home.listening' => 'Ouvindo você…',
			'home.replaying' => 'Repetindo…',
			'home.thinking' => 'Haze está pensando…',
			'home.waking' => 'Haze está acordando…',
			'home.downloading' => ({required Object n}) => 'Preparando… ${n}%',
			'home.gentleMotion' => 'Movimentos suaves',
			'home.gentleMotionHint' => 'Olhos e balões parados. A boca se move ao falar.',
			'home.muteChat' => 'Silenciar a voz na conversa',
			'home.unmuteChat' => 'Ativar a voz na conversa',
			'home.hello' => 'Oi',
			'home.hug' => 'Abraço',
			'home.proud' => 'Consegui!',
			'home.quiet' => 'Silêncio',
			'home.speaking' => 'Haze está falando',
			'home.done' => 'Pronto',
			'home.close' => 'Fechar',
			'home.send' => 'Enviar',
			'home.chat' => 'Um momento com Haze',
			'home.chatHint' => 'Diga algo para Haze…',
			'home.fallback' => 'Usando respostas prontas por enquanto.',
			'home.resume' => 'Continuar',
			'home.pause' => 'Pausar',
			'home.stop' => 'Parar',
			'home.start' => 'Começar',
			'home.cancel' => 'Cancelar',
			'home.timerTitle' => 'Um tempinho juntos',
			'home.timerHint' => 'Escolha quanto tempo ficar com Haze.',
			'home.timerRunning' => 'Tempo juntos',
			'home.timerPaused' => 'Uma pequena pausa',
			'home.minutes' => ({required Object n}) => '${n} min',
			'home.colorHint' => 'Deixe Haze um pouco mais com a sua cara.',
			'home.colorNames.0' => 'Ciano',
			'home.colorNames.1' => 'Azul',
			'home.colorNames.2' => 'Verde',
			'home.colorNames.3' => 'Roxo',
			'home.colorNames.4' => 'Laranja',
			'home.colorNames.5' => 'Vermelho',
			'home.colorNames.6' => 'Amarelo',
			'home.colorNames.7' => 'Rosa',
			'plus.title' => 'Haze Plus',
			'plus.headline' => 'Um pouco mais você.',
			'plus.description' => 'Três novos rostos. Quatro acessórios divertidos. O mesmo Haze.',
			'plus.forever' => 'Compra única · Sem assinatura',
			'plus.owned' => 'Haze Plus desbloqueado',
			'plus.preview' => 'Prévia',
			'plus.preview_hint' => 'Toque no Haze para testar outra expressão',
			'plus.styles_title' => 'Escolha um rosto',
			'plus.styles.0' => 'Clássico',
			'plus.styles.1' => 'Órbita',
			'plus.styles.2' => 'Pixel',
			'plus.styles.3' => 'Aurora',
			'plus.accessories_title' => 'Um toque de personalidade',
			'plus.accessories.0' => 'Nenhum',
			'plus.accessories.1' => 'Óculos',
			'plus.accessories.2' => 'Coroa',
			'plus.accessories.3' => 'Fones',
			'plus.accessories.4' => 'Cometa',
			'plus.included' => 'Incluído',
			'plus.free' => 'Grátis',
			'plus.pack' => 'Plus',
			'plus.buy' => ({required Object price}) => 'Desbloquear Plus · ${price}',
			'plus.apply' => 'Usar este visual',
			'plus.applied' => 'Seu novo visual está pronto!',
			'plus.restore' => 'Restaurar compras',
			'plus.retry' => 'Tentar novamente',
			'plus.checking' => 'Conectando à loja…',
			'plus.working' => 'Aguarde…',
			'plus.unavailable' => 'As compras estão indisponíveis no momento. Você ainda pode experimentar todos os visuais.',
			'plus.failed' => 'Não foi possível concluir. Tente novamente ou restaure sua compra.',
			'plus.pending' => 'Sua compra aguarda confirmação. O Plus será desbloqueado quando a loja confirmar.',
			'plus.unlocked' => 'Obrigado! Os três rostos e os quatro acessórios são seus.',
			'plus.restored' => 'Sua compra do Haze Plus foi restaurada.',
			'plus.nothing_to_restore' => 'Nenhuma compra do Haze Plus foi encontrada nesta conta da loja.',
			'plus.save_failed' => 'Não foi possível salvar seu visual. Tente novamente.',
			'plus.free_promise' => 'Tudo o que você já usa continua grátis.',
			'plus.free_detail' => 'O rosto original, cores personalizadas, vozes, conversas, jogos e laboratórios continuam sendo seus.',
			'plus.restore_detail' => 'Restaure com a mesma conta Apple ou Google usada na compra. As compras não são transferidas entre lojas.',
			'plus.keep_classic' => 'Manter Clássico · Grátis',
			'planner.name' => 'Haze Family',
			'planner.title' => 'Planejador semanal',
			'planner.headline' => 'Cada dia tem seu ritmo',
			'planner.pitch' => 'Monte rotinas para dias de aula, fins de semana ou qualquer outro dia. Meu dia escolhe a rotina certa automaticamente a cada manhã.',
			'planner.sample' => 'Uma semana com o Haze',
			'planner.school' => 'Dias de aula',
			'planner.weekend' => 'Fim de semana',
			'planner.defaultPlan' => 'Rotina de sempre',
			'planner.normal' => 'Uma rotina diária, cartões pessoais, histórias e o Ursinho são grátis. Os visuais do Haze Plus são uma compra separada.',
			'planner.saved' => 'As rotinas ficam neste aparelho. Se você cancelar a assinatura, poderá continuar usando as rotinas salvas manualmente.',
			'planner.renewal' => 'A renovação é automática pelo preço exibido até o cancelamento. Gerencie ou cancele na conta da loja antes da renovação. Sem teste grátis.',
			'planner.monthly' => 'Mensal',
			'planner.annual' => 'Anual',
			'planner.perMonth' => ({required Object price}) => '${price} por mês',
			'planner.perYear' => ({required Object price}) => '${price} por ano',
			'planner.subscribe' => ({required Object price}) => 'Assinar · ${price}',
			'planner.manage' => 'Gerenciar assinatura',
			'planner.active' => 'O planejador semanal está ativo.',
			'planner.plan' => 'Planejar a semana',
			'planner.unavailable' => 'Não foi possível carregar os preços. Tente de novo ou restaure uma compra.',
			'planner.restored' => 'Sua assinatura do Haze Family foi restaurada.',
			'planner.absent' => 'Nenhuma assinatura ativa do Haze Family nesta conta da loja.',
			'planner.pending' => 'Aguardando a confirmação da assinatura pela loja.',
			'planner.days.0' => 'Segunda',
			'planner.days.1' => 'Terça',
			'planner.days.2' => 'Quarta',
			'planner.days.3' => 'Quinta',
			'planner.days.4' => 'Sexta',
			'planner.days.5' => 'Sábado',
			'planner.days.6' => 'Domingo',
			'planner.useDefault' => 'Usar rotina de sempre',
			'planner.hint' => 'Toque em um dia para mudar as figuras. Se a rotina de hoje já começou, ela continua como estava.',
			'planner.manual' => 'Escolha uma rotina salva para usar todos os dias. A troca automática precisa do Haze Family.',
			'planner.use' => 'Usar como rotina de sempre',
			'planner.reused' => 'A rotina de sempre foi atualizada.',
			'planner.terms' => 'Termos de uso',
			'planner.privacy' => 'Política de privacidade',
			'planner.linkError' => 'Não foi possível abrir o link.',
			'planner.gate' => 'Para adultos',
			'planner.question' => ({required Object a, required Object b}) => 'Peça a um adulto para resolver ${a} × ${b}.',
			'planner.answer' => 'Resposta',
			'planner.confirm' => 'Continuar',
			'planner.incorrect' => 'Tente novamente com um adulto.',
			'planner.report' => 'Denunciar uma resposta',
			'planner.reportDetail' => 'Envie ao desenvolvedor apenas o motivo escolhido. A mensagem, a resposta do Haze e os dados pessoais ficam neste aparelho.',
			'planner.reasons.0' => 'Sugestão perigosa',
			'planner.reasons.1' => 'Linguagem inadequada',
			'planner.reasons.2' => 'Resposta indelicada',
			'planner.reasons.3' => 'Outra preocupação',
			'planner.send' => 'Enviar denúncia',
			'planner.sent' => 'Agradecemos. Recebemos sua denúncia.',
			'planner.sendError' => 'A denúncia não foi enviada. Confira a conexão e tente novamente.',
			'world.title' => 'Mundo do Haze',
			'world.home' => 'Voltar ao Haze',
			'world.kids' => 'Voltar ao modo infantil',
			'world.pause' => 'Pausar o jardim',
			'world.resume' => 'Continuar no jardim',
			'world.teddyHint' => 'Arraste o ursinho até o Haze, o balanço ou o Pingo',
			'world.swing' => 'Colocar o ursinho no balanço',
			'world.nap' => 'Tirar uma soneca com o Pingo',
			'world.fish' => 'Pescar com o Haze',
			'world.shareTeddy' => 'Dar o ursinho ao Pingo',
			'world.toss' => 'Jogar a bola para o Pingo',
			'world.pingo' => 'Brincar com o Pingo',
			'world.butterfly' => 'Seguir a borboleta',
			'world.duck' => 'Brincar com o patinho',
			'world.dance' => 'Dançar com o Haze',
			_ => null,
		} ?? switch (path) {
			'world.day' => 'Mostrar o dia',
			'world.night' => 'Mostrar a noite',
			'world.blocks' => 'Montar uma torre com o Pingo',
			'world.music' => 'Música do jardim',
			'world.musicHint' => 'Tocar música no Mundo do Haze, com uma melodia mais tranquila à noite.',
			'world.playMusic' => 'Tocar a música do jardim',
			'world.muteMusic' => 'Silenciar a música do jardim',
			'world.playEffects' => 'Ativar os sons das brincadeiras',
			'world.muteEffects' => 'Silenciar os sons das brincadeiras',
			_ => null,
		};
	}
}
