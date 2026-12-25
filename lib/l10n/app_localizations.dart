import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt')
  ];

  /// No description provided for @appTitle.
  ///
  /// In pt, this message translates to:
  /// **'Arena Football'**
  String get appTitle;

  /// No description provided for @commonRequiredField.
  ///
  /// In pt, this message translates to:
  /// **'Campo obrigatório'**
  String get commonRequiredField;

  /// No description provided for @commonTryAgain.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get commonTryAgain;

  /// No description provided for @commonLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando...'**
  String get commonLoading;

  /// No description provided for @commonSave.
  ///
  /// In pt, this message translates to:
  /// **'SALVAR'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get commonConfirm;

  /// No description provided for @commonDelete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get commonEdit;

  /// No description provided for @commonGenericError.
  ///
  /// In pt, this message translates to:
  /// **'Algo deu errado. Tente novamente.'**
  String get commonGenericError;

  /// No description provided for @loginEmailLabel.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get loginEmailLabel;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In pt, this message translates to:
  /// **'Senha'**
  String get loginPasswordLabel;

  /// No description provided for @loginButton.
  ///
  /// In pt, this message translates to:
  /// **'ENTRAR'**
  String get loginButton;

  /// No description provided for @loginCreateAccountButton.
  ///
  /// In pt, this message translates to:
  /// **'CRIAR CONTA'**
  String get loginCreateAccountButton;

  /// No description provided for @loginSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Usuário Logado!'**
  String get loginSuccess;

  /// No description provided for @loginInvalidEmail.
  ///
  /// In pt, this message translates to:
  /// **'E-mail inválido!'**
  String get loginInvalidEmail;

  /// No description provided for @loginInvalidPassword.
  ///
  /// In pt, this message translates to:
  /// **'Senha inválida! Utilize no mínimo 8 caracteres.'**
  String get loginInvalidPassword;

  /// No description provided for @registerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Criar conta'**
  String get registerTitle;

  /// No description provided for @registerNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get registerNameLabel;

  /// No description provided for @registerEmailLabel.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get registerEmailLabel;

  /// No description provided for @registerPasswordLabel.
  ///
  /// In pt, this message translates to:
  /// **'Senha'**
  String get registerPasswordLabel;

  /// No description provided for @registerRegionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Região'**
  String get registerRegionLabel;

  /// No description provided for @registerTeamLabel.
  ///
  /// In pt, this message translates to:
  /// **'Time do coração'**
  String get registerTeamLabel;

  /// No description provided for @registerHaveAccountButton.
  ///
  /// In pt, this message translates to:
  /// **'Já tenho uma conta!'**
  String get registerHaveAccountButton;

  /// No description provided for @registerSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Usuário Cadastrado com Sucesso!'**
  String get registerSuccess;

  /// No description provided for @registerNameTooShort.
  ///
  /// In pt, this message translates to:
  /// **'Seu nome de usuário deve conter no mínimo 3 caracteres'**
  String get registerNameTooShort;

  /// No description provided for @registerEmailExample.
  ///
  /// In pt, this message translates to:
  /// **'Informe um e-mail válido, ex.: nome@email.com'**
  String get registerEmailExample;

  /// No description provided for @registerPasswordTooShort.
  ///
  /// In pt, this message translates to:
  /// **'Sua senha deve conter no mínimo 8 caracteres'**
  String get registerPasswordTooShort;

  /// No description provided for @homeTabHome.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get homeTabHome;

  /// No description provided for @homeTabChampionships.
  ///
  /// In pt, this message translates to:
  /// **'Campeonatos'**
  String get homeTabChampionships;

  /// No description provided for @homeTabTeams.
  ///
  /// In pt, this message translates to:
  /// **'Times'**
  String get homeTabTeams;

  /// No description provided for @homeTabTables.
  ///
  /// In pt, this message translates to:
  /// **'Tabelas'**
  String get homeTabTables;

  /// No description provided for @fanRankingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ranking de torcidas'**
  String get fanRankingTitle;

  /// No description provided for @qrCodesTitle.
  ///
  /// In pt, this message translates to:
  /// **'QR codes'**
  String get qrCodesTitle;

  /// No description provided for @qrKindNow.
  ///
  /// In pt, this message translates to:
  /// **'Acontecendo agora'**
  String get qrKindNow;

  /// No description provided for @qrNowTitle.
  ///
  /// In pt, this message translates to:
  /// **'QR fixo de {region}'**
  String qrNowTitle(String region);

  /// No description provided for @qrNowSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Sempre leva ao que está acontecendo agora: votação, jogo ao vivo, eventos e palpites'**
  String get qrNowSubtitle;

  /// No description provided for @qrNowPosterTitle.
  ///
  /// In pt, this message translates to:
  /// **'Acontecendo agora em {region}'**
  String qrNowPosterTitle(String region);

  /// No description provided for @nowTitle.
  ///
  /// In pt, this message translates to:
  /// **'Acontecendo agora'**
  String get nowTitle;

  /// No description provided for @nowIn.
  ///
  /// In pt, this message translates to:
  /// **'em {region}'**
  String nowIn(String region);

  /// No description provided for @nowRegionGone.
  ///
  /// In pt, this message translates to:
  /// **'Esta região não existe mais no app.'**
  String get nowRegionGone;

  /// No description provided for @nowQuiet.
  ///
  /// In pt, this message translates to:
  /// **'Nada acontecendo agora em {region}. Que tal palpitar no próximo jogo?'**
  String nowQuiet(String region);

  /// No description provided for @nowSectionVotes.
  ///
  /// In pt, this message translates to:
  /// **'Votações do craque abertas'**
  String get nowSectionVotes;

  /// No description provided for @nowSectionLive.
  ///
  /// In pt, this message translates to:
  /// **'Ao vivo'**
  String get nowSectionLive;

  /// No description provided for @nowSectionEvents.
  ///
  /// In pt, this message translates to:
  /// **'Eventos de votação'**
  String get nowSectionEvents;

  /// No description provided for @nowSectionUpcoming.
  ///
  /// In pt, this message translates to:
  /// **'Próximos jogos'**
  String get nowSectionUpcoming;

  /// No description provided for @nowSectionMore.
  ///
  /// In pt, this message translates to:
  /// **'Participe também'**
  String get nowSectionMore;

  /// No description provided for @nowVote.
  ///
  /// In pt, this message translates to:
  /// **'VOTAR NO CRAQUE'**
  String get nowVote;

  /// No description provided for @nowWatch.
  ///
  /// In pt, this message translates to:
  /// **'VER A PARTIDA'**
  String get nowWatch;

  /// No description provided for @nowEventVote.
  ///
  /// In pt, this message translates to:
  /// **'VOTAR NO EVENTO'**
  String get nowEventVote;

  /// No description provided for @nowPredict.
  ///
  /// In pt, this message translates to:
  /// **'DAR PALPITE'**
  String get nowPredict;

  /// No description provided for @nowPool.
  ///
  /// In pt, this message translates to:
  /// **'ABRIR O BOLÃO'**
  String get nowPool;

  /// No description provided for @nowLiveBadge.
  ///
  /// In pt, this message translates to:
  /// **'AO VIVO'**
  String get nowLiveBadge;

  /// No description provided for @qrCodesIntro.
  ///
  /// In pt, this message translates to:
  /// **'Gere o QR code do que está acontecendo agora: imprima, mostre no telão ou poste nas redes.'**
  String get qrCodesIntro;

  /// No description provided for @qrSectionAlways.
  ///
  /// In pt, this message translates to:
  /// **'Sempre ativos'**
  String get qrSectionAlways;

  /// No description provided for @qrSectionEvents.
  ///
  /// In pt, this message translates to:
  /// **'Eventos de votação abertos'**
  String get qrSectionEvents;

  /// No description provided for @qrSectionVotes.
  ///
  /// In pt, this message translates to:
  /// **'Votações do craque abertas'**
  String get qrSectionVotes;

  /// No description provided for @qrSectionMatches.
  ///
  /// In pt, this message translates to:
  /// **'Próximas partidas (palpite)'**
  String get qrSectionMatches;

  /// No description provided for @qrSectionEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nada aberto agora.'**
  String get qrSectionEmpty;

  /// No description provided for @qrKindVote.
  ///
  /// In pt, this message translates to:
  /// **'Vote no craque'**
  String get qrKindVote;

  /// No description provided for @qrKindMatch.
  ///
  /// In pt, this message translates to:
  /// **'Dê o seu palpite'**
  String get qrKindMatch;

  /// No description provided for @qrKindPool.
  ///
  /// In pt, this message translates to:
  /// **'Bolão'**
  String get qrKindPool;

  /// No description provided for @qrKindAlbum.
  ///
  /// In pt, this message translates to:
  /// **'Álbum de figurinhas'**
  String get qrKindAlbum;

  /// No description provided for @qrKindEvent.
  ///
  /// In pt, this message translates to:
  /// **'Evento de votação'**
  String get qrKindEvent;

  /// No description provided for @qrPoolTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bolão do Arena Football'**
  String get qrPoolTitle;

  /// No description provided for @qrPoolSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Palpite nos jogos e dispute o ranking da sua região'**
  String get qrPoolSubtitle;

  /// No description provided for @qrAlbumSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Abra pacotinhos e complete o álbum'**
  String get qrAlbumSubtitle;

  /// No description provided for @qrScanCta.
  ///
  /// In pt, this message translates to:
  /// **'Aponte a câmera e participe!'**
  String get qrScanCta;

  /// No description provided for @qrPosterTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cartaz do QR code'**
  String get qrPosterTitle;

  /// No description provided for @qrCopyLink.
  ///
  /// In pt, this message translates to:
  /// **'Copiar link'**
  String get qrCopyLink;

  /// No description provided for @qrLinkCopied.
  ///
  /// In pt, this message translates to:
  /// **'Link copiado!'**
  String get qrLinkCopied;

  /// No description provided for @qrShareText.
  ///
  /// In pt, this message translates to:
  /// **'{title} — aponte a câmera ou toque no link e participe! ⚽\n{link}'**
  String qrShareText(String title, String link);

  /// No description provided for @qrMatchVote.
  ///
  /// In pt, this message translates to:
  /// **'QR code da votação'**
  String get qrMatchVote;

  /// No description provided for @qrMatchMatch.
  ///
  /// In pt, this message translates to:
  /// **'QR code da partida'**
  String get qrMatchMatch;

  /// No description provided for @qrMenu.
  ///
  /// In pt, this message translates to:
  /// **'QR code'**
  String get qrMenu;

  /// No description provided for @fanRankingScopeRegion.
  ///
  /// In pt, this message translates to:
  /// **'Região'**
  String get fanRankingScopeRegion;

  /// No description provided for @fanRankingScopeOverall.
  ///
  /// In pt, this message translates to:
  /// **'Geral'**
  String get fanRankingScopeOverall;

  /// No description provided for @fanRankingBiggestIn.
  ///
  /// In pt, this message translates to:
  /// **'Maior torcida de {region}'**
  String fanRankingBiggestIn(String region);

  /// No description provided for @fanRankingBiggestOverall.
  ///
  /// In pt, this message translates to:
  /// **'Maior torcida do app'**
  String get fanRankingBiggestOverall;

  /// No description provided for @fanRankingTopTie.
  ///
  /// In pt, this message translates to:
  /// **'Empate no topo'**
  String get fanRankingTopTie;

  /// No description provided for @fanRankingShareOf.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% da torcida'**
  String fanRankingShareOf(int percent);

  /// No description provided for @fanRankingSplit.
  ///
  /// In pt, this message translates to:
  /// **'Divisão das torcidas'**
  String get fanRankingSplit;

  /// No description provided for @fanRankingOthers.
  ///
  /// In pt, this message translates to:
  /// **'Outros'**
  String get fanRankingOthers;

  /// No description provided for @fanRankingGap.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 torcedor para passar {team}} other{Faltam {count} torcedores para passar {team}}}'**
  String fanRankingGap(int count, String team);

  /// No description provided for @fanRankingYouLead.
  ///
  /// In pt, this message translates to:
  /// **'Sua torcida lidera!'**
  String get fanRankingYouLead;

  /// No description provided for @fanRankingRally.
  ///
  /// In pt, this message translates to:
  /// **'Convocar a torcida'**
  String get fanRankingRally;

  /// No description provided for @fanRankingRallyText.
  ///
  /// In pt, this message translates to:
  /// **'Ajude o {team} a subir no ranking de torcidas do Arena Football! Baixe o app e escolha o {team} como time do coração ⚽\n{link}'**
  String fanRankingRallyText(String team, String link);

  /// No description provided for @fanRankingChooseTitle.
  ///
  /// In pt, this message translates to:
  /// **'Entre na disputa!'**
  String get fanRankingChooseTitle;

  /// No description provided for @fanRankingChooseText.
  ///
  /// In pt, this message translates to:
  /// **'Escolha seu time do coração e ajude a sua torcida a subir no ranking.'**
  String get fanRankingChooseText;

  /// No description provided for @fanRankingFullRanking.
  ///
  /// In pt, this message translates to:
  /// **'Ranking completo'**
  String get fanRankingFullRanking;

  /// No description provided for @fanRankingBattle.
  ///
  /// In pt, this message translates to:
  /// **'Guerra das torcidas'**
  String get fanRankingBattle;

  /// No description provided for @fanRankingFansLabel.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{torcedor} other{torcedores}}'**
  String fanRankingFansLabel(int count);

  /// No description provided for @fanRankingFans.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{nenhum torcedor} =1{1 torcedor} other{{count} torcedores}}'**
  String fanRankingFans(int count);

  /// No description provided for @fanRankingYourFans.
  ///
  /// In pt, this message translates to:
  /// **'Sua torcida'**
  String get fanRankingYourFans;

  /// No description provided for @fanRankingUpdatedAt.
  ///
  /// In pt, this message translates to:
  /// **'Atualizado às {time} · conta os usuários do app pelo time do coração'**
  String fanRankingUpdatedAt(String time);

  /// No description provided for @fanRankingPreparing.
  ///
  /// In pt, this message translates to:
  /// **'O ranking de torcidas está sendo preparado. Volte daqui a pouco!'**
  String get fanRankingPreparing;

  /// No description provided for @fanRankingNoTeams.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum time nesta região ainda.'**
  String get fanRankingNoTeams;

  /// No description provided for @fanRankingError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar o ranking de torcidas.'**
  String get fanRankingError;

  /// No description provided for @drawerResults.
  ///
  /// In pt, this message translates to:
  /// **'Resultados pelo mundo'**
  String get drawerResults;

  /// No description provided for @drawerRegisterHighlight.
  ///
  /// In pt, this message translates to:
  /// **'Destaques'**
  String get drawerRegisterHighlight;

  /// No description provided for @drawerRegisterPlayer.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar jogador'**
  String get drawerRegisterPlayer;

  /// No description provided for @drawerRegisterMatch.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar partida'**
  String get drawerRegisterMatch;

  /// No description provided for @drawerRegisterNews.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar notícia'**
  String get drawerRegisterNews;

  /// No description provided for @drawerRegisterTeam.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar time'**
  String get drawerRegisterTeam;

  /// No description provided for @drawerFanOf.
  ///
  /// In pt, this message translates to:
  /// **'Torcedor do {team}'**
  String drawerFanOf(String team);

  /// No description provided for @drawerGuest.
  ///
  /// In pt, this message translates to:
  /// **'Visitante'**
  String get drawerGuest;

  /// No description provided for @commonTakePhoto.
  ///
  /// In pt, this message translates to:
  /// **'Tirar foto'**
  String get commonTakePhoto;

  /// No description provided for @commonGallery.
  ///
  /// In pt, this message translates to:
  /// **'Galeria'**
  String get commonGallery;

  /// No description provided for @newsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma notícia registrada'**
  String get newsEmpty;

  /// No description provided for @newsLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar as notícias.'**
  String get newsLoadError;

  /// No description provided for @newsDeleteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'DESEJA REALMENTE EXCLUIR ESSA NOTÍCIA ?'**
  String get newsDeleteConfirm;

  /// No description provided for @newsMoveRegion.
  ///
  /// In pt, this message translates to:
  /// **'Mudar região'**
  String get newsMoveRegion;

  /// No description provided for @newsMoveRegionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mover para {region}?'**
  String newsMoveRegionTitle(String region);

  /// No description provided for @newsMoveRegionMessage.
  ///
  /// In pt, this message translates to:
  /// **'O card passa a aparecer só no feed de {region}. O push já enviado não é desfeito.'**
  String newsMoveRegionMessage(String region);

  /// No description provided for @newsMoveRegionLiveNote.
  ///
  /// In pt, this message translates to:
  /// **'Card ao vivo da partida: corrija também a região/competição da partida, senão o próximo lance o traz de volta.'**
  String get newsMoveRegionLiveNote;

  /// No description provided for @newsMovedRegion.
  ///
  /// In pt, this message translates to:
  /// **'Notícia movida para {region}'**
  String newsMovedRegion(String region);

  /// No description provided for @newsRepublish.
  ///
  /// In pt, this message translates to:
  /// **'Republicar'**
  String get newsRepublish;

  /// No description provided for @newsRepublishTitle.
  ///
  /// In pt, this message translates to:
  /// **'Republicar?'**
  String get newsRepublishTitle;

  /// No description provided for @newsRepublishMessage.
  ///
  /// In pt, this message translates to:
  /// **'O card volta ao topo do feed e um novo push é enviado para a região.'**
  String get newsRepublishMessage;

  /// No description provided for @newsRepublishNoPushMessage.
  ///
  /// In pt, this message translates to:
  /// **'O card volta ao topo do feed, sem enviar push.'**
  String get newsRepublishNoPushMessage;

  /// No description provided for @newsRepublished.
  ///
  /// In pt, this message translates to:
  /// **'Republicada: o card voltou ao topo do feed'**
  String get newsRepublished;

  /// No description provided for @newsAdPlaceholder.
  ///
  /// In pt, this message translates to:
  /// **'PUBLICIDADE'**
  String get newsAdPlaceholder;

  /// No description provided for @newsCreateTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nova notícia'**
  String get newsCreateTitle;

  /// No description provided for @newsEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar notícia'**
  String get newsEditTitle;

  /// No description provided for @newsTitleLabel.
  ///
  /// In pt, this message translates to:
  /// **'Título'**
  String get newsTitleLabel;

  /// No description provided for @newsCoverAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar capa'**
  String get newsCoverAdd;

  /// No description provided for @newsCoverHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque para tirar uma foto ou escolher da galeria'**
  String get newsCoverHint;

  /// No description provided for @newsCoverChange.
  ///
  /// In pt, this message translates to:
  /// **'Trocar'**
  String get newsCoverChange;

  /// No description provided for @newsCoverRemove.
  ///
  /// In pt, this message translates to:
  /// **'Remover'**
  String get newsCoverRemove;

  /// No description provided for @newsSectionContent.
  ///
  /// In pt, this message translates to:
  /// **'Conteúdo'**
  String get newsSectionContent;

  /// No description provided for @newsSectionAlbum.
  ///
  /// In pt, this message translates to:
  /// **'Álbum de fotos'**
  String get newsSectionAlbum;

  /// No description provided for @newsSectionPublish.
  ///
  /// In pt, this message translates to:
  /// **'Publicação'**
  String get newsSectionPublish;

  /// No description provided for @newsAlbumCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{nenhuma foto} =1{1 foto} other{{count} fotos}}'**
  String newsAlbumCount(int count);

  /// No description provided for @newsAlbumAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get newsAlbumAdd;

  /// No description provided for @newsAlbumHint.
  ///
  /// In pt, this message translates to:
  /// **'As fotos aparecem na galeria da notícia.'**
  String get newsAlbumHint;

  /// No description provided for @newsRegion.
  ///
  /// In pt, this message translates to:
  /// **'Região'**
  String get newsRegion;

  /// No description provided for @newsHighlight.
  ///
  /// In pt, this message translates to:
  /// **'Destaque'**
  String get newsHighlight;

  /// No description provided for @newsHighlightNone.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum'**
  String get newsHighlightNone;

  /// No description provided for @newsHighlightHint.
  ///
  /// In pt, this message translates to:
  /// **'A notícia também aparece dentro do destaque escolhido.'**
  String get newsHighlightHint;

  /// No description provided for @newsHighlightNotYours.
  ///
  /// In pt, this message translates to:
  /// **'Esta notícia está ligada a um destaque que não é seu. Escolha um destaque seu ou \"Nenhum\" para salvar.'**
  String get newsHighlightNotYours;

  /// No description provided for @newsHighlightNoneOwn.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não tem destaques. Crie um para ligar suas notícias a ele.'**
  String get newsHighlightNoneOwn;

  /// No description provided for @newsHighlightCreate.
  ///
  /// In pt, this message translates to:
  /// **'Criar destaque'**
  String get newsHighlightCreate;

  /// No description provided for @newsHighlightUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Não disponível'**
  String get newsHighlightUnavailable;

  /// No description provided for @newsLinkHint.
  ///
  /// In pt, this message translates to:
  /// **'Link externo (opcional)'**
  String get newsLinkHint;

  /// No description provided for @newsVisibleHint.
  ///
  /// In pt, this message translates to:
  /// **'Desligado, só você e o admin veem a publicação.'**
  String get newsVisibleHint;

  /// No description provided for @newsVisibleOnHint.
  ///
  /// In pt, this message translates to:
  /// **'A notícia aparece no feed do app.'**
  String get newsVisibleOnHint;

  /// No description provided for @newsPreview.
  ///
  /// In pt, this message translates to:
  /// **'Pré-visualizar'**
  String get newsPreview;

  /// No description provided for @newsPreviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como vai aparecer no feed'**
  String get newsPreviewTitle;

  /// No description provided for @newsDiscardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Descartar alterações?'**
  String get newsDiscardTitle;

  /// No description provided for @newsDiscardMessage.
  ///
  /// In pt, this message translates to:
  /// **'O que você preencheu será perdido.'**
  String get newsDiscardMessage;

  /// No description provided for @newsDiscardKeep.
  ///
  /// In pt, this message translates to:
  /// **'Continuar editando'**
  String get newsDiscardKeep;

  /// No description provided for @newsDiscardConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Descartar'**
  String get newsDiscardConfirm;

  /// No description provided for @newsPublish.
  ///
  /// In pt, this message translates to:
  /// **'Publicar notícia'**
  String get newsPublish;

  /// No description provided for @newsSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar alterações'**
  String get newsSave;

  /// No description provided for @newsDescriptionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Descrição'**
  String get newsDescriptionLabel;

  /// No description provided for @newsLinkLabel.
  ///
  /// In pt, this message translates to:
  /// **'Link'**
  String get newsLinkLabel;

  /// No description provided for @newsVisibleLabel.
  ///
  /// In pt, this message translates to:
  /// **'Visível no app'**
  String get newsVisibleLabel;

  /// No description provided for @newsTitleRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe o título da notícia'**
  String get newsTitleRequired;

  /// No description provided for @newsTitleTooShort.
  ///
  /// In pt, this message translates to:
  /// **'O título da notícia deve conter no mínimo 3 caracteres'**
  String get newsTitleTooShort;

  /// No description provided for @newsCreated.
  ///
  /// In pt, this message translates to:
  /// **'Notícia publicada!'**
  String get newsCreated;

  /// No description provided for @newsUpdated.
  ///
  /// In pt, this message translates to:
  /// **'Notícia atualizada!'**
  String get newsUpdated;

  /// No description provided for @newsRegionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Região:'**
  String get newsRegionLabel;

  /// No description provided for @newsGoalTitle.
  ///
  /// In pt, this message translates to:
  /// **'Card de gol'**
  String get newsGoalTitle;

  /// No description provided for @newsPublishButton.
  ///
  /// In pt, this message translates to:
  /// **'Publicar'**
  String get newsPublishButton;

  /// No description provided for @newsGoalCreated.
  ///
  /// In pt, this message translates to:
  /// **'Gol publicado!'**
  String get newsGoalCreated;

  /// No description provided for @goalTodayMatches.
  ///
  /// In pt, this message translates to:
  /// **'Jogos de hoje'**
  String get goalTodayMatches;

  /// No description provided for @goalTodayMatchesHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque para preencher os times e o placar.'**
  String get goalTodayMatchesHint;

  /// No description provided for @goalChampionship.
  ///
  /// In pt, this message translates to:
  /// **'Competição'**
  String get goalChampionship;

  /// No description provided for @goalChampionshipHint.
  ///
  /// In pt, this message translates to:
  /// **'O gol soma nos números do atleta nesta competição.'**
  String get goalChampionshipHint;

  /// No description provided for @goalScoreboard.
  ///
  /// In pt, this message translates to:
  /// **'Placar'**
  String get goalScoreboard;

  /// No description provided for @goalPickTeam.
  ///
  /// In pt, this message translates to:
  /// **'Escolher time'**
  String get goalPickTeam;

  /// No description provided for @goalHome.
  ///
  /// In pt, this message translates to:
  /// **'Mandante'**
  String get goalHome;

  /// No description provided for @goalAway.
  ///
  /// In pt, this message translates to:
  /// **'Visitante'**
  String get goalAway;

  /// No description provided for @goalSameTeam.
  ///
  /// In pt, this message translates to:
  /// **'Escolha dois times diferentes.'**
  String get goalSameTeam;

  /// No description provided for @goalNoTeams.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum time cadastrado nesta região.'**
  String get goalNoTeams;

  /// No description provided for @goalSearchTeam.
  ///
  /// In pt, this message translates to:
  /// **'Buscar time'**
  String get goalSearchTeam;

  /// No description provided for @goalUpdateMatch.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar placar da partida'**
  String get goalUpdateMatch;

  /// No description provided for @goalUpdateMatchHint.
  ///
  /// In pt, this message translates to:
  /// **'Grava o mesmo placar na partida da tabela.'**
  String get goalUpdateMatchHint;

  /// No description provided for @goalPreview.
  ///
  /// In pt, this message translates to:
  /// **'Prévia no feed'**
  String get goalPreview;

  /// No description provided for @goalPublish.
  ///
  /// In pt, this message translates to:
  /// **'Publicar gol'**
  String get goalPublish;

  /// No description provided for @goalConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Publicar card de gol?'**
  String get goalConfirmTitle;

  /// No description provided for @goalConfirmMessage.
  ///
  /// In pt, this message translates to:
  /// **'{home} {homeGoals} × {awayGoals} {away}'**
  String goalConfirmMessage(
      String home, int homeGoals, int awayGoals, String away);

  /// No description provided for @goalMatchUpdated.
  ///
  /// In pt, this message translates to:
  /// **'Gol publicado e placar da partida atualizado!'**
  String get goalMatchUpdated;

  /// No description provided for @goalMatchUpdateFailed.
  ///
  /// In pt, this message translates to:
  /// **'Gol publicado, mas não foi possível atualizar o placar da partida.'**
  String get goalMatchUpdateFailed;

  /// No description provided for @goalOfTeam.
  ///
  /// In pt, this message translates to:
  /// **'Gol do {team}'**
  String goalOfTeam(String team);

  /// No description provided for @goalWhoScoredQ.
  ///
  /// In pt, this message translates to:
  /// **'Quem fez o gol?'**
  String get goalWhoScoredQ;

  /// No description provided for @goalWhoAssistedQ.
  ///
  /// In pt, this message translates to:
  /// **'Quem deu o passe para {scorer}?'**
  String goalWhoAssistedQ(String scorer);

  /// No description provided for @goalSkip.
  ///
  /// In pt, this message translates to:
  /// **'Pular'**
  String get goalSkip;

  /// No description provided for @goalNoAssist.
  ///
  /// In pt, this message translates to:
  /// **'Sem assistência'**
  String get goalNoAssist;

  /// No description provided for @goalBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get goalBack;

  /// No description provided for @goalEditScorer.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get goalEditScorer;

  /// No description provided for @goalSearchPlayer.
  ///
  /// In pt, this message translates to:
  /// **'Buscar jogador'**
  String get goalSearchPlayer;

  /// No description provided for @goalClear.
  ///
  /// In pt, this message translates to:
  /// **'Limpar'**
  String get goalClear;

  /// No description provided for @goalScorerLine.
  ///
  /// In pt, this message translates to:
  /// **'{scorer}'**
  String goalScorerLine(String scorer);

  /// No description provided for @goalScorerAssistLine.
  ///
  /// In pt, this message translates to:
  /// **'{scorer} · assist. {assistant}'**
  String goalScorerAssistLine(String scorer, String assistant);

  /// No description provided for @goalStatsSaved.
  ///
  /// In pt, this message translates to:
  /// **'Gol publicado! {scorer} +1 gol.'**
  String goalStatsSaved(String scorer);

  /// No description provided for @goalStatsSavedWithAssist.
  ///
  /// In pt, this message translates to:
  /// **'Gol publicado! {scorer} +1 gol, {assistant} +1 assistência.'**
  String goalStatsSavedWithAssist(String scorer, String assistant);

  /// No description provided for @goalStatsFailed.
  ///
  /// In pt, this message translates to:
  /// **'Gol publicado, mas não foi possível somar nos números dos jogadores.'**
  String get goalStatsFailed;

  /// No description provided for @goalIncrease.
  ///
  /// In pt, this message translates to:
  /// **'Aumentar'**
  String get goalIncrease;

  /// No description provided for @goalDecrease.
  ///
  /// In pt, this message translates to:
  /// **'Diminuir'**
  String get goalDecrease;

  /// No description provided for @newsAdCreated.
  ///
  /// In pt, this message translates to:
  /// **'Publicidade publicada!'**
  String get newsAdCreated;

  /// No description provided for @highlightTitleLabel.
  ///
  /// In pt, this message translates to:
  /// **'Título'**
  String get highlightTitleLabel;

  /// No description provided for @highlightLinkLabel.
  ///
  /// In pt, this message translates to:
  /// **'Link'**
  String get highlightLinkLabel;

  /// No description provided for @highlightVisibleLabel.
  ///
  /// In pt, this message translates to:
  /// **'Exibir no carrossel'**
  String get highlightVisibleLabel;

  /// No description provided for @highlightTitleRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe o título do destaque.'**
  String get highlightTitleRequired;

  /// No description provided for @highlightCreated.
  ///
  /// In pt, this message translates to:
  /// **'Destaque publicado!'**
  String get highlightCreated;

  /// No description provided for @teamsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Equipes ainda não registradas'**
  String get teamsEmpty;

  /// No description provided for @teamsLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os times.'**
  String get teamsLoadError;

  /// No description provided for @teamsFormTitle.
  ///
  /// In pt, this message translates to:
  /// **'Novo time'**
  String get teamsFormTitle;

  /// No description provided for @teamsNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome do time'**
  String get teamsNameLabel;

  /// No description provided for @teamsDescriptionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Descrição (opcional)'**
  String get teamsDescriptionLabel;

  /// No description provided for @teamsCreated.
  ///
  /// In pt, this message translates to:
  /// **'Time cadastrado!'**
  String get teamsCreated;

  /// No description provided for @teamsNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome do time (mínimo 3 letras).'**
  String get teamsNameRequired;

  /// No description provided for @teamsCrestAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar escudo'**
  String get teamsCrestAdd;

  /// No description provided for @teamsSectionData.
  ///
  /// In pt, this message translates to:
  /// **'Dados do time'**
  String get teamsSectionData;

  /// No description provided for @teamsDescriptionHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: bairro, fundação, apelido'**
  String get teamsDescriptionHint;

  /// No description provided for @teamsPreview.
  ///
  /// In pt, this message translates to:
  /// **'Prévia na aba Times'**
  String get teamsPreview;

  /// No description provided for @teamsInRegion.
  ///
  /// In pt, this message translates to:
  /// **'Times na região · {count}'**
  String teamsInRegion(int count);

  /// No description provided for @teamsDuplicate.
  ///
  /// In pt, this message translates to:
  /// **'Já existe um time \"{name}\" nesta região.'**
  String teamsDuplicate(String name);

  /// No description provided for @teamsSubmit.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar time'**
  String get teamsSubmit;

  /// No description provided for @playersEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Jogadores ainda não registrados!'**
  String get playersEmpty;

  /// No description provided for @playersLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os jogadores.'**
  String get playersLoadError;

  /// No description provided for @playersGoalsCount.
  ///
  /// In pt, this message translates to:
  /// **'Gols: {count}'**
  String playersGoalsCount(int count);

  /// No description provided for @playersAssistsCount.
  ///
  /// In pt, this message translates to:
  /// **'Assistências: {count}'**
  String playersAssistsCount(int count);

  /// No description provided for @playersNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome (mínimo 3 letras).'**
  String get playersNameRequired;

  /// No description provided for @playersTeamRequired.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o time do jogador.'**
  String get playersTeamRequired;

  /// No description provided for @playersFormTitle.
  ///
  /// In pt, this message translates to:
  /// **'Novo jogador'**
  String get playersFormTitle;

  /// No description provided for @playersNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome do jogador'**
  String get playersNameLabel;

  /// No description provided for @playersGoalsLabel.
  ///
  /// In pt, this message translates to:
  /// **'Gols'**
  String get playersGoalsLabel;

  /// No description provided for @playersAssistsLabel.
  ///
  /// In pt, this message translates to:
  /// **'Assistências'**
  String get playersAssistsLabel;

  /// No description provided for @playersCreated.
  ///
  /// In pt, this message translates to:
  /// **'Jogador cadastrado!'**
  String get playersCreated;

  /// No description provided for @playersPhotoAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar foto (opcional)'**
  String get playersPhotoAdd;

  /// No description provided for @playersSectionData.
  ///
  /// In pt, this message translates to:
  /// **'Dados do jogador'**
  String get playersSectionData;

  /// No description provided for @playersTeam.
  ///
  /// In pt, this message translates to:
  /// **'Time'**
  String get playersTeam;

  /// No description provided for @playersPreview.
  ///
  /// In pt, this message translates to:
  /// **'Prévia no elenco'**
  String get playersPreview;

  /// No description provided for @playersSquadOf.
  ///
  /// In pt, this message translates to:
  /// **'Elenco do {team} · {count}'**
  String playersSquadOf(String team, int count);

  /// No description provided for @playersDuplicate.
  ///
  /// In pt, this message translates to:
  /// **'Já existe \"{name}\" no {team}.'**
  String playersDuplicate(String name, String team);

  /// No description provided for @playersSubmit.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar jogador'**
  String get playersSubmit;

  /// No description provided for @playersPhotoBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get playersPhotoBack;

  /// No description provided for @playersPhotoSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get playersPhotoSave;

  /// No description provided for @playersPhotoHeader.
  ///
  /// In pt, this message translates to:
  /// **'Foto do atleta'**
  String get playersPhotoHeader;

  /// No description provided for @playersPhotoCurrent.
  ///
  /// In pt, this message translates to:
  /// **'Foto atual'**
  String get playersPhotoCurrent;

  /// No description provided for @playersPhotoNew.
  ///
  /// In pt, this message translates to:
  /// **'Nova foto'**
  String get playersPhotoNew;

  /// No description provided for @playersPhotoCamera.
  ///
  /// In pt, this message translates to:
  /// **'Câmera'**
  String get playersPhotoCamera;

  /// No description provided for @playersPhotoSaveCta.
  ///
  /// In pt, this message translates to:
  /// **'Salvar foto'**
  String get playersPhotoSaveCta;

  /// No description provided for @statsEmptyGoals.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum gol marcado ainda'**
  String get statsEmptyGoals;

  /// No description provided for @statsEmptyAssists.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma assistência ainda'**
  String get statsEmptyAssists;

  /// No description provided for @statsUnitGoals.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{gol} other{gols}}'**
  String statsUnitGoals(int count);

  /// No description provided for @statsUnitAssists.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{assist.} other{assist.}}'**
  String statsUnitAssists(int count);

  /// No description provided for @statsGeneral.
  ///
  /// In pt, this message translates to:
  /// **'Geral'**
  String get statsGeneral;

  /// No description provided for @statsLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar o ranking.'**
  String get statsLoadError;

  /// No description provided for @matchesNoChampionship.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum registro no momento'**
  String get matchesNoChampionship;

  /// No description provided for @matchesEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma partida cadastrada'**
  String get matchesEmpty;

  /// No description provided for @matchesLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar as partidas.'**
  String get matchesLoadError;

  /// No description provided for @matchesAllChampionships.
  ///
  /// In pt, this message translates to:
  /// **'Todas as competições'**
  String get matchesAllChampionships;

  /// No description provided for @matchesChampionshipFilter.
  ///
  /// In pt, this message translates to:
  /// **'Competição'**
  String get matchesChampionshipFilter;

  /// No description provided for @matchesFriendly.
  ///
  /// In pt, this message translates to:
  /// **'Amistoso'**
  String get matchesFriendly;

  /// No description provided for @matchesAllGames.
  ///
  /// In pt, this message translates to:
  /// **'Todos os jogos'**
  String get matchesAllGames;

  /// No description provided for @matchesGroups.
  ///
  /// In pt, this message translates to:
  /// **'Grupos'**
  String get matchesGroups;

  /// No description provided for @matchesTopScorers.
  ///
  /// In pt, this message translates to:
  /// **'Artilharia'**
  String get matchesTopScorers;

  /// No description provided for @matchesAssists.
  ///
  /// In pt, this message translates to:
  /// **'Assistências'**
  String get matchesAssists;

  /// No description provided for @matchesAllGamesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Todos os jogos'**
  String get matchesAllGamesTitle;

  /// No description provided for @matchesSummaryGames.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{jogo} other{jogos}}'**
  String matchesSummaryGames(int count);

  /// No description provided for @matchesSummaryGoals.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{gol} other{gols}}'**
  String matchesSummaryGoals(int count);

  /// No description provided for @matchesSummaryAverage.
  ///
  /// In pt, this message translates to:
  /// **'gols por jogo'**
  String get matchesSummaryAverage;

  /// No description provided for @matchesDayCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 jogo} other{{count} jogos}}'**
  String matchesDayCount(int count);

  /// No description provided for @matchesNoDate.
  ///
  /// In pt, this message translates to:
  /// **'Data a definir'**
  String get matchesNoDate;

  /// No description provided for @matchesFilterAll.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get matchesFilterAll;

  /// No description provided for @matchesEmptyForTeam.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma partida deste time'**
  String get matchesEmptyForTeam;

  /// No description provided for @matchesVersus.
  ///
  /// In pt, this message translates to:
  /// **'X'**
  String get matchesVersus;

  /// No description provided for @matchGoalsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gols da partida'**
  String get matchGoalsTitle;

  /// No description provided for @matchGoalsAdd.
  ///
  /// In pt, this message translates to:
  /// **'Gol'**
  String get matchGoalsAdd;

  /// No description provided for @matchGoalsNone.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum gol.'**
  String get matchGoalsNone;

  /// No description provided for @matchGoalsNoScorer.
  ///
  /// In pt, this message translates to:
  /// **'Gol sem autor'**
  String get matchGoalsNoScorer;

  /// No description provided for @matchGoalsRemove.
  ///
  /// In pt, this message translates to:
  /// **'Tirar gol'**
  String get matchGoalsRemove;

  /// No description provided for @matchGoalsSave.
  ///
  /// In pt, this message translates to:
  /// **'SALVAR PLACAR'**
  String get matchGoalsSave;

  /// No description provided for @matchGoalsSaved.
  ///
  /// In pt, this message translates to:
  /// **'Placar salvo.'**
  String get matchGoalsSaved;

  /// No description provided for @matchGoalsDiscardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Descartar as alterações do placar?'**
  String get matchGoalsDiscardTitle;

  /// No description provided for @matchGoalsDiscard.
  ///
  /// In pt, this message translates to:
  /// **'Descartar'**
  String get matchGoalsDiscard;

  /// No description provided for @matchGoalsAssist.
  ///
  /// In pt, this message translates to:
  /// **'assist. {name}'**
  String matchGoalsAssist(String name);

  /// No description provided for @matchCardGoals.
  ///
  /// In pt, this message translates to:
  /// **'Gols'**
  String get matchCardGoals;

  /// No description provided for @matchCardHideGoals.
  ///
  /// In pt, this message translates to:
  /// **'Ocultar gols'**
  String get matchCardHideGoals;

  /// No description provided for @matchCardToday.
  ///
  /// In pt, this message translates to:
  /// **'HOJE'**
  String get matchCardToday;

  /// No description provided for @matchCardTomorrow.
  ///
  /// In pt, this message translates to:
  /// **'AMANHÃ'**
  String get matchCardTomorrow;

  /// No description provided for @shareArtTemplateVibrant.
  ///
  /// In pt, this message translates to:
  /// **'Cores'**
  String get shareArtTemplateVibrant;

  /// No description provided for @playerArtAction.
  ///
  /// In pt, this message translates to:
  /// **'Gerar arte do atleta'**
  String get playerArtAction;

  /// No description provided for @playerArtTitle.
  ///
  /// In pt, this message translates to:
  /// **'Arte do atleta'**
  String get playerArtTitle;

  /// No description provided for @playerArtTemplateSigning.
  ///
  /// In pt, this message translates to:
  /// **'Reforço'**
  String get playerArtTemplateSigning;

  /// No description provided for @playerArtTemplateDeal.
  ///
  /// In pt, this message translates to:
  /// **'Fechado!'**
  String get playerArtTemplateDeal;

  /// No description provided for @playerArtTemplatePoster.
  ///
  /// In pt, this message translates to:
  /// **'Pôster'**
  String get playerArtTemplatePoster;

  /// No description provided for @playerArtHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Reforço'**
  String get playerArtHeadline;

  /// No description provided for @playerArtWelcome.
  ///
  /// In pt, this message translates to:
  /// **'{team} anuncia'**
  String playerArtWelcome(String team);

  /// No description provided for @playerArtDeal.
  ///
  /// In pt, this message translates to:
  /// **'Agora é {team}!'**
  String playerArtDeal(String team);

  /// No description provided for @playerArtOfficial.
  ///
  /// In pt, this message translates to:
  /// **'Anúncio oficial'**
  String get playerArtOfficial;

  /// No description provided for @playerChangeOwnPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Trocar minha foto'**
  String get playerChangeOwnPhoto;

  /// No description provided for @playerPhotoUpdated.
  ///
  /// In pt, this message translates to:
  /// **'Foto atualizada!'**
  String get playerPhotoUpdated;

  /// No description provided for @shareArtFramingHint.
  ///
  /// In pt, this message translates to:
  /// **'Arraste a foto para enquadrar · pinça para zoom'**
  String get shareArtFramingHint;

  /// No description provided for @shareArtFramingReset.
  ///
  /// In pt, this message translates to:
  /// **'Centralizar'**
  String get shareArtFramingReset;

  /// No description provided for @shareArtUseGalleryPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Usar foto da galeria'**
  String get shareArtUseGalleryPhoto;

  /// No description provided for @shareArtCutout.
  ///
  /// In pt, this message translates to:
  /// **'Sem fundo'**
  String get shareArtCutout;

  /// No description provided for @shareArtCutoutBusy.
  ///
  /// In pt, this message translates to:
  /// **'Recortando…'**
  String get shareArtCutoutBusy;

  /// No description provided for @shareArtCutoutHint.
  ///
  /// In pt, this message translates to:
  /// **'Atleta recortado da foto'**
  String get shareArtCutoutHint;

  /// No description provided for @shareArtCutoutUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para recortar: a arte usa a foto normal'**
  String get shareArtCutoutUnavailable;

  /// No description provided for @shareArtCutoutUnavailableDevice.
  ///
  /// In pt, this message translates to:
  /// **'Recorte indisponível neste aparelho'**
  String get shareArtCutoutUnavailableDevice;

  /// No description provided for @shareArtUseAthletePhoto.
  ///
  /// In pt, this message translates to:
  /// **'Voltar à foto do atleta'**
  String get shareArtUseAthletePhoto;

  /// No description provided for @shareArtNoPhotoHint.
  ///
  /// In pt, this message translates to:
  /// **'Atleta sem foto: use uma da galeria só nesta arte'**
  String get shareArtNoPhotoHint;

  /// No description provided for @playerMatchArtAction.
  ///
  /// In pt, this message translates to:
  /// **'Arte do atleta'**
  String get playerMatchArtAction;

  /// No description provided for @playerMatchArtSheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gerar arte'**
  String get playerMatchArtSheetTitle;

  /// No description provided for @playerMatchArtPick.
  ///
  /// In pt, this message translates to:
  /// **'Escolher atleta'**
  String get playerMatchArtPick;

  /// No description provided for @playerMatchArtSearch.
  ///
  /// In pt, this message translates to:
  /// **'Buscar atleta'**
  String get playerMatchArtSearch;

  /// No description provided for @playerMatchArtEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum atleta nos elencos desta partida'**
  String get playerMatchArtEmpty;

  /// No description provided for @playerMatchArtTeamEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum atleta no elenco deste time'**
  String get playerMatchArtTeamEmpty;

  /// No description provided for @playerMatchArtTitle.
  ///
  /// In pt, this message translates to:
  /// **'Atleta na partida'**
  String get playerMatchArtTitle;

  /// No description provided for @playerMatchArtTemplateCover.
  ///
  /// In pt, this message translates to:
  /// **'Capa'**
  String get playerMatchArtTemplateCover;

  /// No description provided for @playerMatchArtTemplateCountdown.
  ///
  /// In pt, this message translates to:
  /// **'Contagem'**
  String get playerMatchArtTemplateCountdown;

  /// No description provided for @playerMatchArtTemplateAgenda.
  ///
  /// In pt, this message translates to:
  /// **'Agenda'**
  String get playerMatchArtTemplateAgenda;

  /// No description provided for @playerMatchArtTemplateDuel.
  ///
  /// In pt, this message translates to:
  /// **'Duelo'**
  String get playerMatchArtTemplateDuel;

  /// No description provided for @playerMatchArtTemplateLineup.
  ///
  /// In pt, this message translates to:
  /// **'Escalação'**
  String get playerMatchArtTemplateLineup;

  /// No description provided for @playerMatchArtTemplateSpotlight.
  ///
  /// In pt, this message translates to:
  /// **'Holofote'**
  String get playerMatchArtTemplateSpotlight;

  /// No description provided for @playerMatchArtTemplateCrest.
  ///
  /// In pt, this message translates to:
  /// **'Escudo'**
  String get playerMatchArtTemplateCrest;

  /// No description provided for @playerMatchArtTemplateCrowd.
  ///
  /// In pt, this message translates to:
  /// **'Matchday'**
  String get playerMatchArtTemplateCrowd;

  /// No description provided for @playerMatchArtLineup.
  ///
  /// In pt, this message translates to:
  /// **'Na escalação!'**
  String get playerMatchArtLineup;

  /// No description provided for @playerMatchArtMatchday.
  ///
  /// In pt, this message translates to:
  /// **'Dia de jogo'**
  String get playerMatchArtMatchday;

  /// No description provided for @playerMatchArtDaysToGo.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{dia para o jogo} other{dias para o jogo}}'**
  String playerMatchArtDaysToGo(int count);

  /// No description provided for @playerMatchArtWaiting.
  ///
  /// In pt, this message translates to:
  /// **'{name} te espera'**
  String playerMatchArtWaiting(String name);

  /// No description provided for @playerMatchArtComeWatch.
  ///
  /// In pt, this message translates to:
  /// **'Vem pro jogo!'**
  String get playerMatchArtComeWatch;

  /// No description provided for @playerMatchArtShareText.
  ///
  /// In pt, this message translates to:
  /// **'{name} em campo: {home} x {away} · {when} {link}'**
  String playerMatchArtShareText(
      String name, String home, String away, String when, String link);

  /// No description provided for @playerArtTemplateImpact.
  ///
  /// In pt, this message translates to:
  /// **'Impacto'**
  String get playerArtTemplateImpact;

  /// No description provided for @playerArtTemplateCard.
  ///
  /// In pt, this message translates to:
  /// **'Carta'**
  String get playerArtTemplateCard;

  /// No description provided for @playerArtPresents.
  ///
  /// In pt, this message translates to:
  /// **'{team} apresenta'**
  String playerArtPresents(String team);

  /// No description provided for @playerArtNewSigning.
  ///
  /// In pt, this message translates to:
  /// **'Novo reforço'**
  String get playerArtNewSigning;

  /// No description provided for @playerArtDebut.
  ///
  /// In pt, this message translates to:
  /// **'Estreia'**
  String get playerArtDebut;

  /// No description provided for @playerArtAbbrGoalkeeper.
  ///
  /// In pt, this message translates to:
  /// **'GOL'**
  String get playerArtAbbrGoalkeeper;

  /// No description provided for @playerArtAbbrDefender.
  ///
  /// In pt, this message translates to:
  /// **'ZAG'**
  String get playerArtAbbrDefender;

  /// No description provided for @playerArtAbbrFullBack.
  ///
  /// In pt, this message translates to:
  /// **'LAT'**
  String get playerArtAbbrFullBack;

  /// No description provided for @playerArtAbbrDefensiveMidfielder.
  ///
  /// In pt, this message translates to:
  /// **'VOL'**
  String get playerArtAbbrDefensiveMidfielder;

  /// No description provided for @playerArtAbbrMidfielder.
  ///
  /// In pt, this message translates to:
  /// **'MEI'**
  String get playerArtAbbrMidfielder;

  /// No description provided for @playerArtAbbrForward.
  ///
  /// In pt, this message translates to:
  /// **'ATA'**
  String get playerArtAbbrForward;

  /// No description provided for @playerArtShareText.
  ///
  /// In pt, this message translates to:
  /// **'{name} agora é {team}! {link}'**
  String playerArtShareText(String name, String team, String link);

  /// No description provided for @shareArtPreviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Divulgar partida'**
  String get shareArtPreviewTitle;

  /// No description provided for @shareArtTemplateMatchday.
  ///
  /// In pt, this message translates to:
  /// **'Dia de jogo'**
  String get shareArtTemplateMatchday;

  /// No description provided for @shareArtTemplateVersus.
  ///
  /// In pt, this message translates to:
  /// **'Duelo'**
  String get shareArtTemplateVersus;

  /// No description provided for @shareArtTemplateCalendar.
  ///
  /// In pt, this message translates to:
  /// **'Agenda'**
  String get shareArtTemplateCalendar;

  /// No description provided for @shareArtTemplateChampionship.
  ///
  /// In pt, this message translates to:
  /// **'Campeonato'**
  String get shareArtTemplateChampionship;

  /// No description provided for @shareArtTemplateTicket.
  ///
  /// In pt, this message translates to:
  /// **'Ingresso'**
  String get shareArtTemplateTicket;

  /// No description provided for @shareArtTemplateScoreboard.
  ///
  /// In pt, this message translates to:
  /// **'Placar'**
  String get shareArtTemplateScoreboard;

  /// No description provided for @shareArtToday2.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get shareArtToday2;

  /// No description provided for @shareArtTicketLabel.
  ///
  /// In pt, this message translates to:
  /// **'Ingresso oficial'**
  String get shareArtTicketLabel;

  /// No description provided for @shareArtColors.
  ///
  /// In pt, this message translates to:
  /// **'Cores'**
  String get shareArtColors;

  /// No description provided for @shareArtPaletteTeams.
  ///
  /// In pt, this message translates to:
  /// **'Times'**
  String get shareArtPaletteTeams;

  /// No description provided for @shareArtPaletteArena.
  ///
  /// In pt, this message translates to:
  /// **'Arena'**
  String get shareArtPaletteArena;

  /// No description provided for @shareArtPaletteNight.
  ///
  /// In pt, this message translates to:
  /// **'Noite'**
  String get shareArtPaletteNight;

  /// No description provided for @shareArtPaletteCrimson.
  ///
  /// In pt, this message translates to:
  /// **'Rubro'**
  String get shareArtPaletteCrimson;

  /// No description provided for @shareArtPaletteOcean.
  ///
  /// In pt, this message translates to:
  /// **'Oceano'**
  String get shareArtPaletteOcean;

  /// No description provided for @shareArtPaletteGraphite.
  ///
  /// In pt, this message translates to:
  /// **'Grafite'**
  String get shareArtPaletteGraphite;

  /// No description provided for @shareArtDateLabel.
  ///
  /// In pt, this message translates to:
  /// **'Data'**
  String get shareArtDateLabel;

  /// No description provided for @shareArtTimeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Horário'**
  String get shareArtTimeLabel;

  /// No description provided for @shareArtVenueLabel.
  ///
  /// In pt, this message translates to:
  /// **'Local'**
  String get shareArtVenueLabel;

  /// No description provided for @shareArtDaysLeft.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Hoje} =1{Falta 1 dia} other{Faltam {count} dias}}'**
  String shareArtDaysLeft(int count);

  /// No description provided for @shareArtToday.
  ///
  /// In pt, this message translates to:
  /// **'É hoje!'**
  String get shareArtToday;

  /// No description provided for @shareArtNextMatch.
  ///
  /// In pt, this message translates to:
  /// **'Próximo jogo'**
  String get shareArtNextMatch;

  /// No description provided for @shareArtVenueTbd.
  ///
  /// In pt, this message translates to:
  /// **'Local a definir'**
  String get shareArtVenueTbd;

  /// No description provided for @shareArtMissingTime.
  ///
  /// In pt, this message translates to:
  /// **'horário'**
  String get shareArtMissingTime;

  /// No description provided for @shareArtWeekday.
  ///
  /// In pt, this message translates to:
  /// **'{day, select, 1{Segunda} 2{Terça} 3{Quarta} 4{Quinta} 5{Sexta} 6{Sábado} 7{Domingo} other{}}'**
  String shareArtWeekday(String day);

  /// No description provided for @shareArtWeekdayShort.
  ///
  /// In pt, this message translates to:
  /// **'{day, select, 1{Seg} 2{Ter} 3{Qua} 4{Qui} 5{Sex} 6{Sáb} 7{Dom} other{}}'**
  String shareArtWeekdayShort(String day);

  /// No description provided for @shareArtMonth.
  ///
  /// In pt, this message translates to:
  /// **'{month, select, 1{Jan} 2{Fev} 3{Mar} 4{Abr} 5{Mai} 6{Jun} 7{Jul} 8{Ago} 9{Set} 10{Out} 11{Nov} 12{Dez} other{}}'**
  String shareArtMonth(String month);

  /// No description provided for @shareArtTemplatePoster.
  ///
  /// In pt, this message translates to:
  /// **'Fim de jogo'**
  String get shareArtTemplatePoster;

  /// No description provided for @shareArtTemplateFaceOff.
  ///
  /// In pt, this message translates to:
  /// **'Confronto'**
  String get shareArtTemplateFaceOff;

  /// No description provided for @shareArtTemplateEditorial.
  ///
  /// In pt, this message translates to:
  /// **'Editorial'**
  String get shareArtTemplateEditorial;

  /// No description provided for @shareArtTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gerar arte'**
  String get shareArtTitle;

  /// No description provided for @shareArtTemplate.
  ///
  /// In pt, this message translates to:
  /// **'Modelo'**
  String get shareArtTemplate;

  /// No description provided for @shareArtFormat.
  ///
  /// In pt, this message translates to:
  /// **'Formato'**
  String get shareArtFormat;

  /// No description provided for @shareArtFormatFeed.
  ///
  /// In pt, this message translates to:
  /// **'Feed 4:5'**
  String get shareArtFormatFeed;

  /// No description provided for @shareArtFormatStory.
  ///
  /// In pt, this message translates to:
  /// **'Story 9:16'**
  String get shareArtFormatStory;

  /// No description provided for @shareArtFormatSquare.
  ///
  /// In pt, this message translates to:
  /// **'Quadrado'**
  String get shareArtFormatSquare;

  /// No description provided for @shareArtFormatLandscape.
  ///
  /// In pt, this message translates to:
  /// **'Paisagem'**
  String get shareArtFormatLandscape;

  /// No description provided for @shareArtQr.
  ///
  /// In pt, this message translates to:
  /// **'Incluir QR Code'**
  String get shareArtQr;

  /// No description provided for @shareArtSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get shareArtSave;

  /// No description provided for @shareArtInstagram.
  ///
  /// In pt, this message translates to:
  /// **'Instagram'**
  String get shareArtInstagram;

  /// No description provided for @shareArtSaved.
  ///
  /// In pt, this message translates to:
  /// **'Arte salva na galeria.'**
  String get shareArtSaved;

  /// No description provided for @shareArtSaveError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar na galeria.'**
  String get shareArtSaveError;

  /// No description provided for @shareArtError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível gerar a arte.'**
  String get shareArtError;

  /// No description provided for @shareArtCallToAction.
  ///
  /// In pt, this message translates to:
  /// **'Confira mais no Arena Football'**
  String get shareArtCallToAction;

  /// No description provided for @shareArtHalfTime.
  ///
  /// In pt, this message translates to:
  /// **'1º tempo {score}'**
  String shareArtHalfTime(String score);

  /// No description provided for @shareArtMissing.
  ///
  /// In pt, this message translates to:
  /// **'Sem cadastro: {items}. A arte sai sem esses dados.'**
  String shareArtMissing(String items);

  /// No description provided for @shareArtMissingCrest.
  ///
  /// In pt, this message translates to:
  /// **'escudo do {team}'**
  String shareArtMissingCrest(String team);

  /// No description provided for @shareArtMissingVenue.
  ///
  /// In pt, this message translates to:
  /// **'local'**
  String get shareArtMissingVenue;

  /// No description provided for @shareArtMissingDate.
  ///
  /// In pt, this message translates to:
  /// **'data'**
  String get shareArtMissingDate;

  /// No description provided for @shareArtShareText.
  ///
  /// In pt, this message translates to:
  /// **'{home} x {away} no Arena Football: {link}'**
  String shareArtShareText(String home, String away, String link);

  /// No description provided for @pdfTitle.
  ///
  /// In pt, this message translates to:
  /// **'SÚMULA DA PARTIDA'**
  String get pdfTitle;

  /// No description provided for @pdfDraft.
  ///
  /// In pt, this message translates to:
  /// **'RASCUNHO - alterações não salvas'**
  String get pdfDraft;

  /// No description provided for @pdfMatchInfo.
  ///
  /// In pt, this message translates to:
  /// **'Dados do jogo'**
  String get pdfMatchInfo;

  /// No description provided for @pdfDate.
  ///
  /// In pt, this message translates to:
  /// **'Data'**
  String get pdfDate;

  /// No description provided for @pdfTime.
  ///
  /// In pt, this message translates to:
  /// **'Horário'**
  String get pdfTime;

  /// No description provided for @pdfVenue.
  ///
  /// In pt, this message translates to:
  /// **'Local'**
  String get pdfVenue;

  /// No description provided for @pdfRegion.
  ///
  /// In pt, this message translates to:
  /// **'Região'**
  String get pdfRegion;

  /// No description provided for @pdfDuration.
  ///
  /// In pt, this message translates to:
  /// **'Duração'**
  String get pdfDuration;

  /// No description provided for @pdfStatus.
  ///
  /// In pt, this message translates to:
  /// **'Situação'**
  String get pdfStatus;

  /// No description provided for @pdfLineups.
  ///
  /// In pt, this message translates to:
  /// **'Escalações'**
  String get pdfLineups;

  /// No description provided for @pdfStarters.
  ///
  /// In pt, this message translates to:
  /// **'Titulares'**
  String get pdfStarters;

  /// No description provided for @pdfReserves.
  ///
  /// In pt, this message translates to:
  /// **'Reservas'**
  String get pdfReserves;

  /// No description provided for @pdfGoals.
  ///
  /// In pt, this message translates to:
  /// **'Gols'**
  String get pdfGoals;

  /// No description provided for @pdfBookings.
  ///
  /// In pt, this message translates to:
  /// **'Cartões'**
  String get pdfBookings;

  /// No description provided for @pdfSubstitutions.
  ///
  /// In pt, this message translates to:
  /// **'Substituições'**
  String get pdfSubstitutions;

  /// No description provided for @pdfMinute.
  ///
  /// In pt, this message translates to:
  /// **'Min.'**
  String get pdfMinute;

  /// No description provided for @pdfTeam.
  ///
  /// In pt, this message translates to:
  /// **'Time'**
  String get pdfTeam;

  /// No description provided for @pdfPlayer.
  ///
  /// In pt, this message translates to:
  /// **'Atleta'**
  String get pdfPlayer;

  /// No description provided for @pdfScorer.
  ///
  /// In pt, this message translates to:
  /// **'Autor'**
  String get pdfScorer;

  /// No description provided for @pdfAssist.
  ///
  /// In pt, this message translates to:
  /// **'Assistência'**
  String get pdfAssist;

  /// No description provided for @pdfType.
  ///
  /// In pt, this message translates to:
  /// **'Tipo'**
  String get pdfType;

  /// No description provided for @pdfIn.
  ///
  /// In pt, this message translates to:
  /// **'Entra'**
  String get pdfIn;

  /// No description provided for @pdfOut.
  ///
  /// In pt, this message translates to:
  /// **'Sai'**
  String get pdfOut;

  /// No description provided for @pdfYellow.
  ///
  /// In pt, this message translates to:
  /// **'Amarelo'**
  String get pdfYellow;

  /// No description provided for @pdfRed.
  ///
  /// In pt, this message translates to:
  /// **'Vermelho'**
  String get pdfRed;

  /// No description provided for @pdfBestPlayer.
  ///
  /// In pt, this message translates to:
  /// **'Craque da partida'**
  String get pdfBestPlayer;

  /// No description provided for @pdfNotes.
  ///
  /// In pt, this message translates to:
  /// **'Observações'**
  String get pdfNotes;

  /// No description provided for @pdfSignatures.
  ///
  /// In pt, this message translates to:
  /// **'Assinaturas'**
  String get pdfSignatures;

  /// No description provided for @pdfSignReferee.
  ///
  /// In pt, this message translates to:
  /// **'Árbitro'**
  String get pdfSignReferee;

  /// No description provided for @pdfSignOrganizer.
  ///
  /// In pt, this message translates to:
  /// **'Organizador'**
  String get pdfSignOrganizer;

  /// No description provided for @pdfSignCaptain.
  ///
  /// In pt, this message translates to:
  /// **'Capitão - {team}'**
  String pdfSignCaptain(String team);

  /// No description provided for @pdfNone.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum registro'**
  String get pdfNone;

  /// No description provided for @pdfChampionship.
  ///
  /// In pt, this message translates to:
  /// **'Competição'**
  String get pdfChampionship;

  /// No description provided for @pdfGeneratedAt.
  ///
  /// In pt, this message translates to:
  /// **'Gerado pelo Arena Football em {date}'**
  String pdfGeneratedAt(String date);

  /// No description provided for @pdfPage.
  ///
  /// In pt, this message translates to:
  /// **'página {page}/{total}'**
  String pdfPage(int page, int total);

  /// No description provided for @pdfMinutes.
  ///
  /// In pt, this message translates to:
  /// **'{minutes} min'**
  String pdfMinutes(int minutes);

  /// No description provided for @pdfCameIn.
  ///
  /// In pt, this message translates to:
  /// **'entrou{minute}'**
  String pdfCameIn(String minute);

  /// No description provided for @pdfWentOut.
  ///
  /// In pt, this message translates to:
  /// **'saiu{minute}'**
  String pdfWentOut(String minute);

  /// No description provided for @matchReportExportPdf.
  ///
  /// In pt, this message translates to:
  /// **'Exportar PDF'**
  String get matchReportExportPdf;

  /// No description provided for @matchReportExport.
  ///
  /// In pt, this message translates to:
  /// **'Exportar súmula'**
  String get matchReportExport;

  /// No description provided for @matchReportExportError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível gerar o PDF da súmula.'**
  String get matchReportExportError;

  /// No description provided for @votingOnlyParticipants.
  ///
  /// In pt, this message translates to:
  /// **'Só aparecem os jogadores que participaram da partida.'**
  String get votingOnlyParticipants;

  /// No description provided for @liveFullTime.
  ///
  /// In pt, this message translates to:
  /// **'Fim de jogo'**
  String get liveFullTime;

  /// No description provided for @liveEventsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Lances da partida'**
  String get liveEventsTitle;

  /// No description provided for @liveSeeMatch.
  ///
  /// In pt, this message translates to:
  /// **'Ver partida'**
  String get liveSeeMatch;

  /// No description provided for @liveYellowCard.
  ///
  /// In pt, this message translates to:
  /// **'Cartão amarelo'**
  String get liveYellowCard;

  /// No description provided for @liveLabel.
  ///
  /// In pt, this message translates to:
  /// **'Ao vivo'**
  String get liveLabel;

  /// No description provided for @liveNoEvents.
  ///
  /// In pt, this message translates to:
  /// **'Sem lances ainda.'**
  String get liveNoEvents;

  /// No description provided for @liveScoresBarLabel.
  ///
  /// In pt, this message translates to:
  /// **'Jogos ao vivo'**
  String get liveScoresBarLabel;

  /// No description provided for @liveSentOff.
  ///
  /// In pt, this message translates to:
  /// **'Expulso'**
  String get liveSentOff;

  /// No description provided for @pushActionRedCard.
  ///
  /// In pt, this message translates to:
  /// **'Cartão vermelho'**
  String get pushActionRedCard;

  /// No description provided for @pushActionRedCardHint.
  ///
  /// In pt, this message translates to:
  /// **'Expulsão lançada na súmula (\"Expulso!\")'**
  String get pushActionRedCardHint;

  /// No description provided for @reportSubstitution.
  ///
  /// In pt, this message translates to:
  /// **'Substituição'**
  String get reportSubstitution;

  /// No description provided for @reportPenalty.
  ///
  /// In pt, this message translates to:
  /// **'Pênalti'**
  String get reportPenalty;

  /// No description provided for @reportPenaltyScored.
  ///
  /// In pt, this message translates to:
  /// **'Convertido (gol)'**
  String get reportPenaltyScored;

  /// No description provided for @reportPenaltySavedOption.
  ///
  /// In pt, this message translates to:
  /// **'Perdido · defendido'**
  String get reportPenaltySavedOption;

  /// No description provided for @reportPenaltyWideOption.
  ///
  /// In pt, this message translates to:
  /// **'Perdido · para fora/trave'**
  String get reportPenaltyWideOption;

  /// No description provided for @reportPenaltyTaker.
  ///
  /// In pt, this message translates to:
  /// **'Quem cobrou'**
  String get reportPenaltyTaker;

  /// No description provided for @reportPenaltyWhoSaved.
  ///
  /// In pt, this message translates to:
  /// **'Quem defendeu? (opcional)'**
  String get reportPenaltyWhoSaved;

  /// No description provided for @reportPenaltyNoKeeper.
  ///
  /// In pt, this message translates to:
  /// **'Sem goleiro'**
  String get reportPenaltyNoKeeper;

  /// No description provided for @reportPenaltyGoal.
  ///
  /// In pt, this message translates to:
  /// **'De pênalti'**
  String get reportPenaltyGoal;

  /// No description provided for @reportPenaltyShort.
  ///
  /// In pt, this message translates to:
  /// **'pên.'**
  String get reportPenaltyShort;

  /// No description provided for @reportPenaltyMissed.
  ///
  /// In pt, this message translates to:
  /// **'Pênalti perdido'**
  String get reportPenaltyMissed;

  /// No description provided for @reportPenaltySaved.
  ///
  /// In pt, this message translates to:
  /// **'defendido'**
  String get reportPenaltySaved;

  /// No description provided for @reportPenaltySavedBy.
  ///
  /// In pt, this message translates to:
  /// **'defendido por {name}'**
  String reportPenaltySavedBy(String name);

  /// No description provided for @reportPenaltyWide.
  ///
  /// In pt, this message translates to:
  /// **'para fora'**
  String get reportPenaltyWide;

  /// No description provided for @reportPenaltiesMissed.
  ///
  /// In pt, this message translates to:
  /// **'Pênaltis perdidos'**
  String get reportPenaltiesMissed;

  /// No description provided for @reportWhoLeaves.
  ///
  /// In pt, this message translates to:
  /// **'Quem sai?'**
  String get reportWhoLeaves;

  /// No description provided for @reportWhoEnters.
  ///
  /// In pt, this message translates to:
  /// **'Quem entra?'**
  String get reportWhoEnters;

  /// No description provided for @reportLeaving.
  ///
  /// In pt, this message translates to:
  /// **'Sai {name}'**
  String reportLeaving(String name);

  /// No description provided for @reportEntering.
  ///
  /// In pt, this message translates to:
  /// **'Entra {name}'**
  String reportEntering(String name);

  /// No description provided for @reportLineupNeeded.
  ///
  /// In pt, this message translates to:
  /// **'Sem escalação: aparecem todos do elenco. Monte a escalação para ver só quem está em campo.'**
  String get reportLineupNeeded;

  /// No description provided for @reportNobodyToPick.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém disponível neste passo.'**
  String get reportNobodyToPick;

  /// No description provided for @organizerMatchTeamNotEnrolled.
  ///
  /// In pt, this message translates to:
  /// **'{team} não está inscrito nesta competição. Inscreva o time pela aba Times.'**
  String organizerMatchTeamNotEnrolled(String team);

  /// No description provided for @organizerPermissionDenied.
  ///
  /// In pt, this message translates to:
  /// **'Sem permissão para gravar nesta competição. Peça ao admin para abrir o painel \"Organizadores de campeonato\" e tente de novo.'**
  String get organizerPermissionDenied;

  /// No description provided for @organizerNewMatch.
  ///
  /// In pt, this message translates to:
  /// **'Nova partida'**
  String get organizerNewMatch;

  /// No description provided for @organizerMatchNeedsTeams.
  ///
  /// In pt, this message translates to:
  /// **'Inscreva ao menos 2 times na competição (aba Times) para cadastrar partidas.'**
  String get organizerMatchNeedsTeams;

  /// No description provided for @squadGoalkeepers.
  ///
  /// In pt, this message translates to:
  /// **'Goleiros'**
  String get squadGoalkeepers;

  /// No description provided for @squadDefenders.
  ///
  /// In pt, this message translates to:
  /// **'Zagueiros'**
  String get squadDefenders;

  /// No description provided for @squadFullBacks.
  ///
  /// In pt, this message translates to:
  /// **'Laterais'**
  String get squadFullBacks;

  /// No description provided for @squadDefensiveMidfielders.
  ///
  /// In pt, this message translates to:
  /// **'Volantes'**
  String get squadDefensiveMidfielders;

  /// No description provided for @squadMidfielders.
  ///
  /// In pt, this message translates to:
  /// **'Meias'**
  String get squadMidfielders;

  /// No description provided for @squadForwards.
  ///
  /// In pt, this message translates to:
  /// **'Atacantes'**
  String get squadForwards;

  /// No description provided for @squadNoPosition.
  ///
  /// In pt, this message translates to:
  /// **'Sem posição'**
  String get squadNoPosition;

  /// No description provided for @squadAllPlayers.
  ///
  /// In pt, this message translates to:
  /// **'Atletas'**
  String get squadAllPlayers;

  /// No description provided for @squadTopScorer.
  ///
  /// In pt, this message translates to:
  /// **'Artilheiro'**
  String get squadTopScorer;

  /// No description provided for @squadTopAssister.
  ///
  /// In pt, this message translates to:
  /// **'Garçom'**
  String get squadTopAssister;

  /// No description provided for @squadSortBy.
  ///
  /// In pt, this message translates to:
  /// **'Ordenar por'**
  String get squadSortBy;

  /// No description provided for @squadSortPosition.
  ///
  /// In pt, this message translates to:
  /// **'Posição'**
  String get squadSortPosition;

  /// No description provided for @squadGoalsShort.
  ///
  /// In pt, this message translates to:
  /// **'G'**
  String get squadGoalsShort;

  /// No description provided for @squadAssistsShort.
  ///
  /// In pt, this message translates to:
  /// **'A'**
  String get squadAssistsShort;

  /// No description provided for @squadSearch.
  ///
  /// In pt, this message translates to:
  /// **'Buscar atleta'**
  String get squadSearch;

  /// No description provided for @squadPlayerActions.
  ///
  /// In pt, this message translates to:
  /// **'Ações do atleta'**
  String get squadPlayerActions;

  /// No description provided for @organizerSquadPermission.
  ///
  /// In pt, this message translates to:
  /// **'Sem permissão para mudar este elenco. Peça ao admin para abrir o painel \"Organizadores de campeonato\" e tente de novo.'**
  String get organizerSquadPermission;

  /// No description provided for @organizerSquadAdd.
  ///
  /// In pt, this message translates to:
  /// **'Do elenco geral'**
  String get organizerSquadAdd;

  /// No description provided for @organizerSquadNew.
  ///
  /// In pt, this message translates to:
  /// **'Novo atleta'**
  String get organizerSquadNew;

  /// No description provided for @organizerSquadAddTitle.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar à competição'**
  String get organizerSquadAddTitle;

  /// No description provided for @organizerSquadAddHint.
  ///
  /// In pt, this message translates to:
  /// **'Atletas do elenco geral do time que ainda não estão em {championship}.'**
  String organizerSquadAddHint(String championship);

  /// No description provided for @organizerSquadAddConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar ({count})'**
  String organizerSquadAddConfirm(int count);

  /// No description provided for @organizerSquadNone.
  ///
  /// In pt, this message translates to:
  /// **'Todos os atletas do elenco geral já estão na competição.'**
  String get organizerSquadNone;

  /// No description provided for @organizerSquadAdded.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 atleta adicionado} other{{count} atletas adicionados}}.'**
  String organizerSquadAdded(int count);

  /// No description provided for @organizerSquadNewHint.
  ///
  /// In pt, this message translates to:
  /// **'Entra no time e já inscrito só em {championship}.'**
  String organizerSquadNewHint(String championship);

  /// No description provided for @organizerSquadCreated.
  ///
  /// In pt, this message translates to:
  /// **'{name} inscrito na competição.'**
  String organizerSquadCreated(String name);

  /// No description provided for @organizerSquadRemove.
  ///
  /// In pt, this message translates to:
  /// **'Tirar da competição'**
  String get organizerSquadRemove;

  /// No description provided for @organizerSquadRemoveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tirar {name} da competição?'**
  String organizerSquadRemoveTitle(String name);

  /// No description provided for @organizerSquadRemoveMessage.
  ///
  /// In pt, this message translates to:
  /// **'Continua no elenco geral do time. Os números já marcados nesta competição ficam fora dela.'**
  String get organizerSquadRemoveMessage;

  /// No description provided for @organizerSquadRemoved.
  ///
  /// In pt, this message translates to:
  /// **'{name} saiu da competição.'**
  String organizerSquadRemoved(String name);

  /// No description provided for @organizerSquadLegacy.
  ///
  /// In pt, this message translates to:
  /// **'Atleta antigo: o admin ou o dono do time ajustam as competições dele.'**
  String get organizerSquadLegacy;

  /// No description provided for @organizerSquadOtherTeam.
  ///
  /// In pt, this message translates to:
  /// **'Joga por {team} nesta competição.'**
  String organizerSquadOtherTeam(String team);

  /// No description provided for @organizerSquadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar. Tente de novo.'**
  String get organizerSquadError;

  /// No description provided for @organizerEnrollTeam.
  ///
  /// In pt, this message translates to:
  /// **'Inscrever time'**
  String get organizerEnrollTeam;

  /// No description provided for @organizerFormGroups.
  ///
  /// In pt, this message translates to:
  /// **'Formar grupos'**
  String get organizerFormGroups;

  /// No description provided for @organizerEditChampionship.
  ///
  /// In pt, this message translates to:
  /// **'Editar campeonato'**
  String get organizerEditChampionship;

  /// No description provided for @organizerPickChampionship.
  ///
  /// In pt, this message translates to:
  /// **'Qual campeonato?'**
  String get organizerPickChampionship;

  /// No description provided for @organizerEnrollNoCandidates.
  ///
  /// In pt, this message translates to:
  /// **'Todos os times disponíveis já estão inscritos.'**
  String get organizerEnrollNoCandidates;

  /// No description provided for @organizerEnrolled.
  ///
  /// In pt, this message translates to:
  /// **'{team} inscrito em {championship}.'**
  String organizerEnrolled(String team, String championship);

  /// No description provided for @organizerOutsideRegion.
  ///
  /// In pt, this message translates to:
  /// **'Campeonato municipal só aceita times da própria região.'**
  String get organizerOutsideRegion;

  /// No description provided for @organizerRemoveTeam.
  ///
  /// In pt, this message translates to:
  /// **'Tirar do campeonato'**
  String get organizerRemoveTeam;

  /// No description provided for @organizerRemoveTeamTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tirar {team}?'**
  String organizerRemoveTeamTitle(String team);

  /// No description provided for @organizerRemoveTeamMessage.
  ///
  /// In pt, this message translates to:
  /// **'O time sai de {championship}. As partidas já cadastradas continuam.'**
  String organizerRemoveTeamMessage(String championship);

  /// No description provided for @organizerRemoved.
  ///
  /// In pt, this message translates to:
  /// **'{team} saiu do campeonato.'**
  String organizerRemoved(String team);

  /// No description provided for @organizerGroupsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Grupos · {championship}'**
  String organizerGroupsTitle(String championship);

  /// No description provided for @organizerGroupsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum grupo ainda. Crie um grupo ou sorteie.'**
  String get organizerGroupsEmpty;

  /// No description provided for @organizerGroupsLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os grupos.'**
  String get organizerGroupsLoadError;

  /// No description provided for @organizerGroupNew.
  ///
  /// In pt, this message translates to:
  /// **'Novo grupo'**
  String get organizerGroupNew;

  /// No description provided for @organizerGroupEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar grupo'**
  String get organizerGroupEdit;

  /// No description provided for @groupRulesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Regras do grupo'**
  String get groupRulesTitle;

  /// No description provided for @groupRulesQualified.
  ///
  /// In pt, this message translates to:
  /// **'Classificados'**
  String get groupRulesQualified;

  /// No description provided for @groupRulesQualifiedHint.
  ///
  /// In pt, this message translates to:
  /// **'Os primeiros colocados que avançam'**
  String get groupRulesQualifiedHint;

  /// No description provided for @groupRulesNextPhase.
  ///
  /// In pt, this message translates to:
  /// **'Nome da próxima fase (opcional)'**
  String get groupRulesNextPhase;

  /// No description provided for @groupRulesPlayoff.
  ///
  /// In pt, this message translates to:
  /// **'Repescagem'**
  String get groupRulesPlayoff;

  /// No description provided for @groupRulesPlayoffHint.
  ///
  /// In pt, this message translates to:
  /// **'Os seguintes, que disputam a repescagem'**
  String get groupRulesPlayoffHint;

  /// No description provided for @groupRulesEliminated.
  ///
  /// In pt, this message translates to:
  /// **'Eliminados'**
  String get groupRulesEliminated;

  /// No description provided for @groupRulesEliminatedHint.
  ///
  /// In pt, this message translates to:
  /// **'Os últimos colocados'**
  String get groupRulesEliminatedHint;

  /// No description provided for @groupRulesHomeAndAway.
  ///
  /// In pt, this message translates to:
  /// **'Ida e volta'**
  String get groupRulesHomeAndAway;

  /// No description provided for @groupRulesHomeAndAwayHint.
  ///
  /// In pt, this message translates to:
  /// **'Cada time enfrenta o outro duas vezes'**
  String get groupRulesHomeAndAwayHint;

  /// No description provided for @groupRulesApplyAll.
  ///
  /// In pt, this message translates to:
  /// **'Aplicar a todos os grupos'**
  String get groupRulesApplyAll;

  /// No description provided for @groupRulesExceeds.
  ///
  /// In pt, this message translates to:
  /// **'A soma das faixas passa do total de times do grupo ({total}).'**
  String groupRulesExceeds(int total);

  /// No description provided for @groupRulesSaved.
  ///
  /// In pt, this message translates to:
  /// **'Regras salvas'**
  String get groupRulesSaved;

  /// No description provided for @groupRulesSummaryQualified.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 classifica} other{{count} classificam}}'**
  String groupRulesSummaryQualified(int count);

  /// No description provided for @groupRulesSummaryPlayoff.
  ///
  /// In pt, this message translates to:
  /// **'{count} na repescagem'**
  String groupRulesSummaryPlayoff(int count);

  /// No description provided for @groupRulesSummaryEliminated.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 eliminado} other{{count} eliminados}}'**
  String groupRulesSummaryEliminated(int count);

  /// No description provided for @standingsQualifiedFor.
  ///
  /// In pt, this message translates to:
  /// **'Classificados para a {phase}'**
  String standingsQualifiedFor(String phase);

  /// No description provided for @standingsPlayoffLegend.
  ///
  /// In pt, this message translates to:
  /// **'Repescagem'**
  String get standingsPlayoffLegend;

  /// No description provided for @standingsEliminatedLegend.
  ///
  /// In pt, this message translates to:
  /// **'Eliminados'**
  String get standingsEliminatedLegend;

  /// No description provided for @organizerGroupName.
  ///
  /// In pt, this message translates to:
  /// **'Nome do grupo'**
  String get organizerGroupName;

  /// No description provided for @organizerGroupNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome do grupo.'**
  String get organizerGroupNameRequired;

  /// No description provided for @organizerGroupLabel.
  ///
  /// In pt, this message translates to:
  /// **'Grupo {name}'**
  String organizerGroupLabel(String name);

  /// No description provided for @organizerGroupAddTeam.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar time'**
  String get organizerGroupAddTeam;

  /// No description provided for @organizerGroupFull.
  ///
  /// In pt, this message translates to:
  /// **'O grupo já tem 4 times.'**
  String get organizerGroupFull;

  /// No description provided for @organizerGroupNoTeamsLeft.
  ///
  /// In pt, this message translates to:
  /// **'Todos os times inscritos já estão em grupos.'**
  String get organizerGroupNoTeamsLeft;

  /// No description provided for @organizerGroupSaved.
  ///
  /// In pt, this message translates to:
  /// **'Grupo salvo.'**
  String get organizerGroupSaved;

  /// No description provided for @organizerGroupDelete.
  ///
  /// In pt, this message translates to:
  /// **'Apagar grupo'**
  String get organizerGroupDelete;

  /// No description provided for @organizerGroupDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Apagar o grupo {name}?'**
  String organizerGroupDeleteTitle(String name);

  /// No description provided for @organizerGroupDeleteMessage.
  ///
  /// In pt, this message translates to:
  /// **'Os times voltam a ficar sem grupo e a classificação do grupo é refeita.'**
  String get organizerGroupDeleteMessage;

  /// No description provided for @organizerGroupsDraw.
  ///
  /// In pt, this message translates to:
  /// **'Sortear grupos'**
  String get organizerGroupsDraw;

  /// No description provided for @organizerGroupsDrawCount.
  ///
  /// In pt, this message translates to:
  /// **'Quantos grupos?'**
  String get organizerGroupsDrawCount;

  /// No description provided for @organizerGroupsDrawOption.
  ///
  /// In pt, this message translates to:
  /// **'{count} grupos · até {perGroup} times cada'**
  String organizerGroupsDrawOption(int count, int perGroup);

  /// No description provided for @organizerGroupsDrawNeedTeams.
  ///
  /// In pt, this message translates to:
  /// **'Inscreva ao menos 2 times para sortear.'**
  String get organizerGroupsDrawNeedTeams;

  /// No description provided for @organizerGroupsDrawConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sortear {count} grupos?'**
  String organizerGroupsDrawConfirmTitle(int count);

  /// No description provided for @organizerGroupsDrawConfirmMessage.
  ///
  /// In pt, this message translates to:
  /// **'Os grupos atuais são apagados e os times inscritos são distribuídos ao acaso.'**
  String get organizerGroupsDrawConfirmMessage;

  /// No description provided for @organizerGroupsDrawn.
  ///
  /// In pt, this message translates to:
  /// **'Grupos sorteados.'**
  String get organizerGroupsDrawn;

  /// No description provided for @organizerModeFan.
  ///
  /// In pt, this message translates to:
  /// **'Modo torcedor'**
  String get organizerModeFan;

  /// No description provided for @organizerModeOrganizer.
  ///
  /// In pt, this message translates to:
  /// **'Modo organizador'**
  String get organizerModeOrganizer;

  /// No description provided for @homeModeAdmin.
  ///
  /// In pt, this message translates to:
  /// **'Modo admin'**
  String get homeModeAdmin;

  /// No description provided for @homeModePlayer.
  ///
  /// In pt, this message translates to:
  /// **'Modo jogador'**
  String get homeModePlayer;

  /// No description provided for @homeModePlayerBanner.
  ///
  /// In pt, this message translates to:
  /// **'Modo jogador: você vê o app como um jogador'**
  String get homeModePlayerBanner;

  /// No description provided for @homeModePlayerExit.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get homeModePlayerExit;

  /// No description provided for @organizerModeToggle.
  ///
  /// In pt, this message translates to:
  /// **'Trocar entre torcedor e organizador'**
  String get organizerModeToggle;

  /// No description provided for @homeTabMyChampionships.
  ///
  /// In pt, this message translates to:
  /// **'Meus camp.'**
  String get homeTabMyChampionships;

  /// No description provided for @organizerModeSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Modo organizador · seus campeonatos'**
  String get organizerModeSubtitle;

  /// No description provided for @organizerNoChampionships.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum campeonato organizado por você.'**
  String get organizerNoChampionships;

  /// No description provided for @organizerTeamsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum time inscrito neste campeonato.'**
  String get organizerTeamsEmpty;

  /// No description provided for @organizerRequestMenu.
  ///
  /// In pt, this message translates to:
  /// **'Sou organizador de campeonato'**
  String get organizerRequestMenu;

  /// No description provided for @organizerRequestTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sou organizador de campeonato'**
  String get organizerRequestTitle;

  /// No description provided for @organizerRequestIntro.
  ///
  /// In pt, this message translates to:
  /// **'Organiza uma competição? Peça para cadastrá-la no Arena. Aprovado, o campeonato é criado e você cuida dos detalhes (descrição, regulamento, prêmios e times).'**
  String get organizerRequestIntro;

  /// No description provided for @organizerRequestLogoAdd.
  ///
  /// In pt, this message translates to:
  /// **'Logo (opcional)'**
  String get organizerRequestLogoAdd;

  /// No description provided for @organizerRequestSectionCompetition.
  ///
  /// In pt, this message translates to:
  /// **'Competição'**
  String get organizerRequestSectionCompetition;

  /// No description provided for @organizerRequestNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome da competição'**
  String get organizerRequestNameLabel;

  /// No description provided for @organizerRequestNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome da competição (mínimo 3 letras).'**
  String get organizerRequestNameRequired;

  /// No description provided for @organizerRequestScopeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get organizerRequestScopeLabel;

  /// No description provided for @organizerRequestDescriptionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Sobre a competição (datas, formato, número de times)'**
  String get organizerRequestDescriptionLabel;

  /// No description provided for @organizerRequestSubmit.
  ///
  /// In pt, this message translates to:
  /// **'Enviar pedido'**
  String get organizerRequestSubmit;

  /// No description provided for @organizerRequestSent.
  ///
  /// In pt, this message translates to:
  /// **'Pedido enviado! O administrador vai analisar.'**
  String get organizerRequestSent;

  /// No description provided for @organizerRequestCancelled.
  ///
  /// In pt, this message translates to:
  /// **'Pedido cancelado.'**
  String get organizerRequestCancelled;

  /// No description provided for @organizerRequestLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar o seu pedido.'**
  String get organizerRequestLoadError;

  /// No description provided for @organizerRequestPendingInfo.
  ///
  /// In pt, this message translates to:
  /// **'Seu pedido está com o administrador. Você recebe um aviso quando ele responder.'**
  String get organizerRequestPendingInfo;

  /// No description provided for @organizerRequestRejectedInfo.
  ///
  /// In pt, this message translates to:
  /// **'Seu pedido não foi aprovado. Corrija os dados e envie de novo.'**
  String get organizerRequestRejectedInfo;

  /// No description provided for @organizerRequestApprovedInfo.
  ///
  /// In pt, this message translates to:
  /// **'Seu campeonato foi criado! Edite os detalhes em \"Meus campeonatos\".'**
  String get organizerRequestApprovedInfo;

  /// No description provided for @organizerRequestEdit.
  ///
  /// In pt, this message translates to:
  /// **'Corrigir pedido'**
  String get organizerRequestEdit;

  /// No description provided for @organizerRequestCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar pedido'**
  String get organizerRequestCancel;

  /// No description provided for @organizerRequestCancelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar o pedido?'**
  String get organizerRequestCancelTitle;

  /// No description provided for @organizerRequestCancelMessage.
  ///
  /// In pt, this message translates to:
  /// **'O pedido de {name} será apagado.'**
  String organizerRequestCancelMessage(String name);

  /// No description provided for @organizerRequestResubmit.
  ///
  /// In pt, this message translates to:
  /// **'Enviar de novo'**
  String get organizerRequestResubmit;

  /// No description provided for @organizerRequestNew.
  ///
  /// In pt, this message translates to:
  /// **'Pedir outro campeonato'**
  String get organizerRequestNew;

  /// No description provided for @organizerMyChampionships.
  ///
  /// In pt, this message translates to:
  /// **'Meus campeonatos'**
  String get organizerMyChampionships;

  /// No description provided for @organizerRequestsPanelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Organizadores de campeonato'**
  String get organizerRequestsPanelTitle;

  /// No description provided for @organizerRequestsEmptyPending.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum pedido de organizador esperando resposta.'**
  String get organizerRequestsEmptyPending;

  /// No description provided for @organizerRequestsEmptyAnswered.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum pedido respondido ainda.'**
  String get organizerRequestsEmptyAnswered;

  /// No description provided for @organizerRequestsLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os pedidos de organizador.'**
  String get organizerRequestsLoadError;

  /// No description provided for @organizerRequestsApproveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aprovar {name}?'**
  String organizerRequestsApproveTitle(String name);

  /// No description provided for @organizerRequestsApproveMessage.
  ///
  /// In pt, this message translates to:
  /// **'Cria o campeonato em {region} ({scope}) na temporada atual, organizado por {user}.'**
  String organizerRequestsApproveMessage(
      String region, String scope, String user);

  /// No description provided for @organizerRequestsApproved.
  ///
  /// In pt, this message translates to:
  /// **'Campeonato {name} criado.'**
  String organizerRequestsApproved(String name);

  /// No description provided for @organizerRequestsRejectTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rejeitar {name}?'**
  String organizerRequestsRejectTitle(String name);

  /// No description provided for @organizerRequestsOrganizer.
  ///
  /// In pt, this message translates to:
  /// **'Organizador: {user}'**
  String organizerRequestsOrganizer(String user);

  /// No description provided for @championshipFormOrganizerLocked.
  ///
  /// In pt, this message translates to:
  /// **'Nome, região, categoria e temporada foram definidos na aprovação. Para mudar, fale com o administrador.'**
  String get championshipFormOrganizerLocked;

  /// No description provided for @pushActionOrganizerRequest.
  ///
  /// In pt, this message translates to:
  /// **'Pedido de organizador'**
  String get pushActionOrganizerRequest;

  /// No description provided for @pushActionOrganizerRequestHint.
  ///
  /// In pt, this message translates to:
  /// **'Para os admins · alguém quer cadastrar um campeonato'**
  String get pushActionOrganizerRequestHint;

  /// No description provided for @pushActionOrganizerAnswer.
  ///
  /// In pt, this message translates to:
  /// **'Resposta ao organizador'**
  String get pushActionOrganizerAnswer;

  /// No description provided for @pushActionOrganizerAnswerHint.
  ///
  /// In pt, this message translates to:
  /// **'Para quem pediu · campeonato aprovado ou recusado'**
  String get pushActionOrganizerAnswerHint;

  /// No description provided for @pushActionChampion.
  ///
  /// In pt, this message translates to:
  /// **'Campeão'**
  String get pushActionChampion;

  /// No description provided for @pushActionChampionHint.
  ///
  /// In pt, this message translates to:
  /// **'Região e torcida · competição encerrada com o campeão'**
  String get pushActionChampionHint;

  /// No description provided for @referralTitle.
  ///
  /// In pt, this message translates to:
  /// **'Indique amigos'**
  String get referralTitle;

  /// No description provided for @referralPaused.
  ///
  /// In pt, this message translates to:
  /// **'As indicações estão pausadas no momento.'**
  String get referralPaused;

  /// No description provided for @referralSettingsSwitch.
  ///
  /// In pt, this message translates to:
  /// **'Indicações ligadas'**
  String get referralSettingsSwitch;

  /// No description provided for @referralSettingsOn.
  ///
  /// In pt, this message translates to:
  /// **'O \"Indique amigos\" aparece no menu e no álbum, e as indicações valem.'**
  String get referralSettingsOn;

  /// No description provided for @referralSettingsOff.
  ///
  /// In pt, this message translates to:
  /// **'Desligado: o item some do menu e do álbum. Indicações feitas agora ficam guardadas e valem quando você religar (se a conta do amigo ainda tiver até 7 dias). Os pacotinhos extras já ganhos continuam abrindo.'**
  String get referralSettingsOff;

  /// No description provided for @referralSettingsRules.
  ///
  /// In pt, this message translates to:
  /// **'Regras: o amigo cria a conta, informa o código (até 7 dias) e escolhe o time do coração; os dois ganham 1 pacotinho extra (até {max} guardados) e quem indicou soma na conquista \"Amigos indicados\".'**
  String referralSettingsRules(int max);

  /// No description provided for @referralSettingsSaved.
  ///
  /// In pt, this message translates to:
  /// **'Configuração salva'**
  String get referralSettingsSaved;

  /// No description provided for @referralHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Convide amigos e ganhem figurinhas'**
  String get referralHeadline;

  /// No description provided for @referralSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Cada amigo que entrar pelo seu convite e escolher o time dá 1 pacotinho extra para você e outro para ele.'**
  String get referralSubtitle;

  /// No description provided for @referralYourCode.
  ///
  /// In pt, this message translates to:
  /// **'SEU CÓDIGO'**
  String get referralYourCode;

  /// No description provided for @referralShare.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar convite'**
  String get referralShare;

  /// No description provided for @referralShareText.
  ///
  /// In pt, this message translates to:
  /// **'Bora acompanhar o futebol da nossa região no Arena Football! Entra com o meu código {code} e a gente ganha pacotinhos de figurinhas: {link}'**
  String referralShareText(String code, String link);

  /// No description provided for @referralCodeCopied.
  ///
  /// In pt, this message translates to:
  /// **'Código copiado'**
  String get referralCodeCopied;

  /// No description provided for @referralStatInvited.
  ///
  /// In pt, this message translates to:
  /// **'Amigos indicados'**
  String get referralStatInvited;

  /// No description provided for @referralStatExtraPacks.
  ///
  /// In pt, this message translates to:
  /// **'Pacotinhos guardados'**
  String get referralStatExtraPacks;

  /// No description provided for @referralStatEarned.
  ///
  /// In pt, this message translates to:
  /// **'Pacotinhos ganhos'**
  String get referralStatEarned;

  /// No description provided for @referralHowTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como funciona'**
  String get referralHowTitle;

  /// No description provided for @referralHowStep1.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhe o seu convite (ou o código) com os amigos.'**
  String get referralHowStep1;

  /// No description provided for @referralHowStep2.
  ///
  /// In pt, this message translates to:
  /// **'O amigo cria a conta, informa o seu código e escolhe o time do coração.'**
  String get referralHowStep2;

  /// No description provided for @referralHowStep3.
  ///
  /// In pt, this message translates to:
  /// **'Vocês dois ganham 1 pacotinho extra para abrir no álbum na hora, fora da espera de 24 h (guarda até {max}).'**
  String referralHowStep3(int max);

  /// No description provided for @referralFriendsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seus indicados'**
  String get referralFriendsTitle;

  /// No description provided for @referralFriendsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém entrou pelo seu convite ainda.'**
  String get referralFriendsEmpty;

  /// No description provided for @referralFriendNoName.
  ///
  /// In pt, this message translates to:
  /// **'Amigo'**
  String get referralFriendNoName;

  /// No description provided for @referralClaimTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fui indicado'**
  String get referralClaimTitle;

  /// No description provided for @referralClaimHint.
  ///
  /// In pt, this message translates to:
  /// **'Conta nova? Informe o código de quem te convidou (vale nos primeiros 7 dias).'**
  String get referralClaimHint;

  /// No description provided for @referralClaimField.
  ///
  /// In pt, this message translates to:
  /// **'Código do amigo'**
  String get referralClaimField;

  /// No description provided for @referralClaimButton.
  ///
  /// In pt, this message translates to:
  /// **'Usar código'**
  String get referralClaimButton;

  /// No description provided for @referralClaimSaved.
  ///
  /// In pt, this message translates to:
  /// **'Código salvo! O pacotinho chega quando você tiver o time do coração.'**
  String get referralClaimSaved;

  /// No description provided for @referralClaimInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Código inválido: são 8 ou 10 letras e números.'**
  String get referralClaimInvalid;

  /// No description provided for @referralClaimOwn.
  ///
  /// In pt, this message translates to:
  /// **'Esse código é o seu.'**
  String get referralClaimOwn;

  /// No description provided for @referralClaimOldAccount.
  ///
  /// In pt, this message translates to:
  /// **'O código de convite vale só nos primeiros 7 dias da conta.'**
  String get referralClaimOldAccount;

  /// No description provided for @referralClaimAlready.
  ///
  /// In pt, this message translates to:
  /// **'A sua conta já usou um código.'**
  String get referralClaimAlready;

  /// No description provided for @referralClaimUsed.
  ///
  /// In pt, this message translates to:
  /// **'Você entrou com o código {code}'**
  String referralClaimUsed(String code);

  /// No description provided for @referralClaimValid.
  ///
  /// In pt, this message translates to:
  /// **'Indicação confirmada: o pacotinho extra é seu!'**
  String get referralClaimValid;

  /// No description provided for @referralClaimPending.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o seu time do coração para confirmar.'**
  String get referralClaimPending;

  /// No description provided for @referralRefusedCode.
  ///
  /// In pt, this message translates to:
  /// **'Esse código não existe.'**
  String get referralRefusedCode;

  /// No description provided for @albumExtraPacks.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{+1 pacotinho extra guardado} other{+{count} pacotinhos extras guardados}}'**
  String albumExtraPacks(int count);

  /// No description provided for @albumOpenExtraPack.
  ///
  /// In pt, this message translates to:
  /// **'Abrir pacotinho extra'**
  String get albumOpenExtraPack;

  /// No description provided for @albumInviteForPacks.
  ///
  /// In pt, this message translates to:
  /// **'Ganhe pacotinhos indicando amigos'**
  String get albumInviteForPacks;

  /// No description provided for @pushActionReferral.
  ///
  /// In pt, this message translates to:
  /// **'Indicação confirmada'**
  String get pushActionReferral;

  /// No description provided for @pushActionReferralHint.
  ///
  /// In pt, this message translates to:
  /// **'Para quem indicou · o amigo entrou e o pacotinho extra chegou'**
  String get pushActionReferralHint;

  /// No description provided for @achievementMetricReferrals.
  ///
  /// In pt, this message translates to:
  /// **'Amigos indicados'**
  String get achievementMetricReferrals;

  /// No description provided for @teamPickerOtherRegion.
  ///
  /// In pt, this message translates to:
  /// **'Outras regiões'**
  String get teamPickerOtherRegion;

  /// No description provided for @matchFormRegionFilter.
  ///
  /// In pt, this message translates to:
  /// **'Procurar campeonatos e times em'**
  String get matchFormRegionFilter;

  /// No description provided for @matchFormRegionFilterHint.
  ///
  /// In pt, this message translates to:
  /// **'Campeonatos intermunicipais aparecem em todas as regiões.'**
  String get matchFormRegionFilterHint;

  /// No description provided for @matchVenueRegion.
  ///
  /// In pt, this message translates to:
  /// **'Região do jogo'**
  String get matchVenueRegion;

  /// No description provided for @matchVenueRegionHint.
  ///
  /// In pt, this message translates to:
  /// **'No amistoso, a partida aparece nesta região e nas regiões dos dois times.'**
  String get matchVenueRegionHint;

  /// No description provided for @matchFormAppearsIn.
  ///
  /// In pt, this message translates to:
  /// **'Aparece em {regions}'**
  String matchFormAppearsIn(String regions);

  /// No description provided for @matchFormAppearsHostTeams.
  ///
  /// In pt, this message translates to:
  /// **'Sede do {championship} e região dos times'**
  String matchFormAppearsHostTeams(String championship);

  /// No description provided for @matchFormAppearsHost.
  ///
  /// In pt, this message translates to:
  /// **'Sede do {championship}'**
  String matchFormAppearsHost(String championship);

  /// No description provided for @matchFormAppearsTeams.
  ///
  /// In pt, this message translates to:
  /// **'Região dos times'**
  String get matchFormAppearsTeams;

  /// No description provided for @matchFormAppearsFilter.
  ///
  /// In pt, this message translates to:
  /// **'Região selecionada acima'**
  String get matchFormAppearsFilter;

  /// No description provided for @matchFormAnd.
  ///
  /// In pt, this message translates to:
  /// **'e'**
  String get matchFormAnd;

  /// No description provided for @matchDelay.
  ///
  /// In pt, this message translates to:
  /// **'Atrasou'**
  String get matchDelay;

  /// No description provided for @matchDelayTitle.
  ///
  /// In pt, this message translates to:
  /// **'Novo horário'**
  String get matchDelayTitle;

  /// No description provided for @matchDelayCurrent.
  ///
  /// In pt, this message translates to:
  /// **'Marcada para {time}'**
  String matchDelayCurrent(String time);

  /// No description provided for @matchDelayPlus.
  ///
  /// In pt, this message translates to:
  /// **'+{minutes} min'**
  String matchDelayPlus(int minutes);

  /// No description provided for @matchDelayHint.
  ///
  /// In pt, this message translates to:
  /// **'O card mostra a partida como atrasada e o relógio, o bolão e a votação passam a contar do novo horário.'**
  String get matchDelayHint;

  /// No description provided for @matchDelayStartedNow.
  ///
  /// In pt, this message translates to:
  /// **'Começou agora'**
  String get matchDelayStartedNow;

  /// No description provided for @matchDelayedTo.
  ///
  /// In pt, this message translates to:
  /// **'Horário alterado para {time}'**
  String matchDelayedTo(String time);

  /// No description provided for @matchStartNow.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar agora'**
  String get matchStartNow;

  /// No description provided for @matchCardDelayed.
  ///
  /// In pt, this message translates to:
  /// **'ATRASADA'**
  String get matchCardDelayed;

  /// No description provided for @matchCardWaiting.
  ///
  /// In pt, this message translates to:
  /// **'AGUARDANDO'**
  String get matchCardWaiting;

  /// No description provided for @matchDelayPause.
  ///
  /// In pt, this message translates to:
  /// **'Pausar até começar'**
  String get matchDelayPause;

  /// No description provided for @matchPausedNotice.
  ///
  /// In pt, this message translates to:
  /// **'Partida pausada até o início'**
  String get matchPausedNotice;

  /// No description provided for @matchCardWas.
  ///
  /// In pt, this message translates to:
  /// **'era {time}'**
  String matchCardWas(String time);

  /// No description provided for @reportLive.
  ///
  /// In pt, this message translates to:
  /// **'Ao vivo'**
  String get reportLive;

  /// No description provided for @reportHalfTime.
  ///
  /// In pt, this message translates to:
  /// **'Intervalo'**
  String get reportHalfTime;

  /// No description provided for @reportFinished.
  ///
  /// In pt, this message translates to:
  /// **'Encerrado'**
  String get reportFinished;

  /// No description provided for @reportNotStarted.
  ///
  /// In pt, this message translates to:
  /// **'Não iniciado'**
  String get reportNotStarted;

  /// No description provided for @reportStageBefore.
  ///
  /// In pt, this message translates to:
  /// **'Antes'**
  String get reportStageBefore;

  /// No description provided for @reportStageFirstHalf.
  ///
  /// In pt, this message translates to:
  /// **'1º T'**
  String get reportStageFirstHalf;

  /// No description provided for @reportStageHalfTime.
  ///
  /// In pt, this message translates to:
  /// **'Intervalo'**
  String get reportStageHalfTime;

  /// No description provided for @reportStageSecondHalf.
  ///
  /// In pt, this message translates to:
  /// **'2º T'**
  String get reportStageSecondHalf;

  /// No description provided for @reportStageEnd.
  ///
  /// In pt, this message translates to:
  /// **'Fim'**
  String get reportStageEnd;

  /// No description provided for @reportGoal.
  ///
  /// In pt, this message translates to:
  /// **'Gol'**
  String get reportGoal;

  /// No description provided for @reportGoalOf.
  ///
  /// In pt, this message translates to:
  /// **'Gol do {team}'**
  String reportGoalOf(String team);

  /// No description provided for @reportGoalBy.
  ///
  /// In pt, this message translates to:
  /// **'Gol de {name}'**
  String reportGoalBy(String name);

  /// No description provided for @reportWhoAssisted.
  ///
  /// In pt, this message translates to:
  /// **'Quem deu o passe?'**
  String get reportWhoAssisted;

  /// No description provided for @reportNoAssist.
  ///
  /// In pt, this message translates to:
  /// **'Sem assistência'**
  String get reportNoAssist;

  /// No description provided for @reportGoalNoScorer.
  ///
  /// In pt, this message translates to:
  /// **'Sem autor'**
  String get reportGoalNoScorer;

  /// No description provided for @reportNoEvents.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum lance ainda. Use os botões acima para lançar gols e cartões.'**
  String get reportNoEvents;

  /// No description provided for @reportNoMinute.
  ///
  /// In pt, this message translates to:
  /// **'Sem minuto'**
  String get reportNoMinute;

  /// No description provided for @reportFirstHalf.
  ///
  /// In pt, this message translates to:
  /// **'1º tempo'**
  String get reportFirstHalf;

  /// No description provided for @reportSecondHalf.
  ///
  /// In pt, this message translates to:
  /// **'2º tempo'**
  String get reportSecondHalf;

  /// No description provided for @reportEditEvent.
  ///
  /// In pt, this message translates to:
  /// **'Editar lance'**
  String get reportEditEvent;

  /// No description provided for @reportDeleteEvent.
  ///
  /// In pt, this message translates to:
  /// **'Apagar lance'**
  String get reportDeleteEvent;

  /// No description provided for @reportUndo.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get reportUndo;

  /// No description provided for @reportNotRelated.
  ///
  /// In pt, this message translates to:
  /// **'Não relacionados'**
  String get reportNotRelated;

  /// No description provided for @reportLineGoalkeeper.
  ///
  /// In pt, this message translates to:
  /// **'GOL'**
  String get reportLineGoalkeeper;

  /// No description provided for @reportLineDefense.
  ///
  /// In pt, this message translates to:
  /// **'DEF'**
  String get reportLineDefense;

  /// No description provided for @reportLineMidfield.
  ///
  /// In pt, this message translates to:
  /// **'MEI'**
  String get reportLineMidfield;

  /// No description provided for @reportLineAttack.
  ///
  /// In pt, this message translates to:
  /// **'ATA'**
  String get reportLineAttack;

  /// No description provided for @reportNoGoalkeeper.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum goleiro entre os titulares.'**
  String get reportNoGoalkeeper;

  /// No description provided for @reportSearchPlayer.
  ///
  /// In pt, this message translates to:
  /// **'Buscar atleta'**
  String get reportSearchPlayer;

  /// No description provided for @reportPitchPreviewSlot.
  ///
  /// In pt, this message translates to:
  /// **'Vaga: {slot}'**
  String reportPitchPreviewSlot(String slot);

  /// No description provided for @reportPitchPreviewHide.
  ///
  /// In pt, this message translates to:
  /// **'Ocultar campo'**
  String get reportPitchPreviewHide;

  /// No description provided for @reportFormationGroup.
  ///
  /// In pt, this message translates to:
  /// **'{count} jogadores'**
  String reportFormationGroup(int count);

  /// No description provided for @reportSlotFromSquad.
  ///
  /// In pt, this message translates to:
  /// **'Do elenco'**
  String get reportSlotFromSquad;

  /// No description provided for @reportPitchTapSlot.
  ///
  /// In pt, this message translates to:
  /// **'Toque numa vaga para escalar'**
  String get reportPitchTapSlot;

  /// No description provided for @reportStarters.
  ///
  /// In pt, this message translates to:
  /// **'Titulares {count}/11'**
  String reportStarters(int count);

  /// No description provided for @reportSubs.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhum reserva} =1{1 reserva} other{{count} reservas}}'**
  String reportSubs(int count);

  /// No description provided for @reportStarter.
  ///
  /// In pt, this message translates to:
  /// **'Titular'**
  String get reportStarter;

  /// No description provided for @reportSub.
  ///
  /// In pt, this message translates to:
  /// **'Reserva'**
  String get reportSub;

  /// No description provided for @reportSquadTitle.
  ///
  /// In pt, this message translates to:
  /// **'Elenco'**
  String get reportSquadTitle;

  /// No description provided for @reportStarterShort.
  ///
  /// In pt, this message translates to:
  /// **'TIT'**
  String get reportStarterShort;

  /// No description provided for @reportSubShort.
  ///
  /// In pt, this message translates to:
  /// **'RES'**
  String get reportSubShort;

  /// No description provided for @reportWhen.
  ///
  /// In pt, this message translates to:
  /// **'Quando'**
  String get reportWhen;

  /// No description provided for @reportWhere.
  ///
  /// In pt, this message translates to:
  /// **'Onde'**
  String get reportWhere;

  /// No description provided for @matchEditInfo.
  ///
  /// In pt, this message translates to:
  /// **'Editar partida'**
  String get matchEditInfo;

  /// No description provided for @matchEditInfoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar partida'**
  String get matchEditInfoTitle;

  /// No description provided for @matchEditInfoSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Data, horário, duração e local'**
  String get matchEditInfoSubtitle;

  /// No description provided for @matchEditInfoSaved.
  ///
  /// In pt, this message translates to:
  /// **'Partida atualizada'**
  String get matchEditInfoSaved;

  /// No description provided for @reportRefereeing.
  ///
  /// In pt, this message translates to:
  /// **'Arbitragem'**
  String get reportRefereeing;

  /// No description provided for @reportVoting.
  ///
  /// In pt, this message translates to:
  /// **'Votação do craque'**
  String get reportVoting;

  /// No description provided for @reportVotingOpen.
  ///
  /// In pt, this message translates to:
  /// **'Aberta agora'**
  String get reportVotingOpen;

  /// No description provided for @reportVotingClosed.
  ///
  /// In pt, this message translates to:
  /// **'Fechada'**
  String get reportVotingClosed;

  /// No description provided for @reportNotesHint.
  ///
  /// In pt, this message translates to:
  /// **'Ocorrências, expulsões, atrasos, W.O....'**
  String get reportNotesHint;

  /// No description provided for @reportChanges.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 mudança} other{{count} mudanças}}'**
  String reportChanges(int count);

  /// No description provided for @reportPublishCards.
  ///
  /// In pt, this message translates to:
  /// **'Publicar no feed (card ao vivo da partida)'**
  String get reportPublishCards;

  /// No description provided for @reportSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get reportSave;

  /// No description provided for @athleteBookings.
  ///
  /// In pt, this message translates to:
  /// **'Cartões na temporada'**
  String get athleteBookings;

  /// No description provided for @matchDetailsStarters.
  ///
  /// In pt, this message translates to:
  /// **'Titulares'**
  String get matchDetailsStarters;

  /// No description provided for @matchDetailsSubs.
  ///
  /// In pt, this message translates to:
  /// **'Reservas'**
  String get matchDetailsSubs;

  /// No description provided for @matchDetailsReferee.
  ///
  /// In pt, this message translates to:
  /// **'Árbitro: {name}'**
  String matchDetailsReferee(String name);

  /// No description provided for @matchReportManage.
  ///
  /// In pt, this message translates to:
  /// **'Gerenciar partida'**
  String get matchReportManage;

  /// No description provided for @matchReportTitle.
  ///
  /// In pt, this message translates to:
  /// **'Súmula'**
  String get matchReportTitle;

  /// No description provided for @matchReportTabEvents.
  ///
  /// In pt, this message translates to:
  /// **'Lances'**
  String get matchReportTabEvents;

  /// No description provided for @matchReportTabLineup.
  ///
  /// In pt, this message translates to:
  /// **'Escalação'**
  String get matchReportTabLineup;

  /// No description provided for @matchReportTabGame.
  ///
  /// In pt, this message translates to:
  /// **'Jogo'**
  String get matchReportTabGame;

  /// No description provided for @matchReportSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar súmula'**
  String get matchReportSave;

  /// No description provided for @matchReportSaved.
  ///
  /// In pt, this message translates to:
  /// **'Súmula salva.'**
  String get matchReportSaved;

  /// No description provided for @matchReportSavedWithCards.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Súmula salva · 1 card de gol publicado} other{Súmula salva · {count} cards de gol publicados}}'**
  String matchReportSavedWithCards(int count);

  /// No description provided for @matchReportDiscardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair sem salvar?'**
  String get matchReportDiscardTitle;

  /// No description provided for @matchReportDiscardMessage.
  ///
  /// In pt, this message translates to:
  /// **'As mudanças da súmula (lances, escalação e dados do jogo) serão perdidas.'**
  String get matchReportDiscardMessage;

  /// No description provided for @matchReportDiscard.
  ///
  /// In pt, this message translates to:
  /// **'Sair sem salvar'**
  String get matchReportDiscard;

  /// No description provided for @matchReportAddGoal.
  ///
  /// In pt, this message translates to:
  /// **'+ Gol'**
  String get matchReportAddGoal;

  /// No description provided for @matchReportAddBooking.
  ///
  /// In pt, this message translates to:
  /// **'+ Cartão'**
  String get matchReportAddBooking;

  /// No description provided for @matchReportNoEvents.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum lance ainda. Lance os gols e os cartões aqui.'**
  String get matchReportNoEvents;

  /// No description provided for @matchReportSwipeHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque num gol para editar; arraste um lance para o lado para apagar.'**
  String get matchReportSwipeHint;

  /// No description provided for @matchReportGoalNoScorer.
  ///
  /// In pt, this message translates to:
  /// **'Gol (sem autor)'**
  String get matchReportGoalNoScorer;

  /// No description provided for @matchReportAssist.
  ///
  /// In pt, this message translates to:
  /// **'assist. {name}'**
  String matchReportAssist(String name);

  /// No description provided for @matchReportSecondYellow.
  ///
  /// In pt, this message translates to:
  /// **'2º amarelo'**
  String get matchReportSecondYellow;

  /// No description provided for @matchReportGoalTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gol'**
  String get matchReportGoalTitle;

  /// No description provided for @matchReportBookingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cartão'**
  String get matchReportBookingTitle;

  /// No description provided for @matchReportScorer.
  ///
  /// In pt, this message translates to:
  /// **'Autor do gol'**
  String get matchReportScorer;

  /// No description provided for @matchReportPlayer.
  ///
  /// In pt, this message translates to:
  /// **'Atleta'**
  String get matchReportPlayer;

  /// No description provided for @matchReportAssistant.
  ///
  /// In pt, this message translates to:
  /// **'Assistência (opcional)'**
  String get matchReportAssistant;

  /// No description provided for @matchReportNone.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum'**
  String get matchReportNone;

  /// No description provided for @matchReportYellow.
  ///
  /// In pt, this message translates to:
  /// **'Amarelo'**
  String get matchReportYellow;

  /// No description provided for @matchReportRed.
  ///
  /// In pt, this message translates to:
  /// **'Vermelho'**
  String get matchReportRed;

  /// No description provided for @matchReportMinute.
  ///
  /// In pt, this message translates to:
  /// **'Minuto'**
  String get matchReportMinute;

  /// No description provided for @matchReportAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get matchReportAdd;

  /// No description provided for @matchReportNoSquad.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum atleta no elenco deste time nesta competição. Adicione pela aba Escalação.'**
  String get matchReportNoSquad;

  /// No description provided for @matchReportLineupCount.
  ///
  /// In pt, this message translates to:
  /// **'{starters} titulares · {subs} reservas'**
  String matchReportLineupCount(int starters, int subs);

  /// No description provided for @matchReportLineupHint.
  ///
  /// In pt, this message translates to:
  /// **'Marque T (titular) ou R (reserva); toque no número para trocar a camisa.'**
  String get matchReportLineupHint;

  /// No description provided for @matchReportStarterShort.
  ///
  /// In pt, this message translates to:
  /// **'T'**
  String get matchReportStarterShort;

  /// No description provided for @matchReportSubShort.
  ///
  /// In pt, this message translates to:
  /// **'R'**
  String get matchReportSubShort;

  /// No description provided for @matchReportAddPlayer.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar atleta'**
  String get matchReportAddPlayer;

  /// No description provided for @matchReportAddPlayerHint.
  ///
  /// In pt, this message translates to:
  /// **'Ele entra no elenco do time nesta competição e na escalação.'**
  String get matchReportAddPlayerHint;

  /// No description provided for @matchReportPlayerAdded.
  ///
  /// In pt, this message translates to:
  /// **'Atleta cadastrado e escalado.'**
  String get matchReportPlayerAdded;

  /// No description provided for @matchReportPlayerName.
  ///
  /// In pt, this message translates to:
  /// **'Nome do atleta'**
  String get matchReportPlayerName;

  /// No description provided for @matchReportPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Foto'**
  String get matchReportPhoto;

  /// No description provided for @matchReportShirtNumber.
  ///
  /// In pt, this message translates to:
  /// **'Número da camisa de {name}'**
  String matchReportShirtNumber(String name);

  /// No description provided for @matchReportDate.
  ///
  /// In pt, this message translates to:
  /// **'Data'**
  String get matchReportDate;

  /// No description provided for @matchReportTime.
  ///
  /// In pt, this message translates to:
  /// **'Horário'**
  String get matchReportTime;

  /// No description provided for @matchReportDuration.
  ///
  /// In pt, this message translates to:
  /// **'Duração (minutos)'**
  String get matchReportDuration;

  /// No description provided for @matchReportVenue.
  ///
  /// In pt, this message translates to:
  /// **'Local'**
  String get matchReportVenue;

  /// No description provided for @matchReportReferee.
  ///
  /// In pt, this message translates to:
  /// **'Árbitro'**
  String get matchReportReferee;

  /// No description provided for @matchReportNotes.
  ///
  /// In pt, this message translates to:
  /// **'Observações da súmula'**
  String get matchReportNotes;

  /// No description provided for @matchReportVoting.
  ///
  /// In pt, this message translates to:
  /// **'Votação do craque aberta'**
  String get matchReportVoting;

  /// No description provided for @matchReportVotingHint.
  ///
  /// In pt, this message translates to:
  /// **'Abre ou fecha na hora para todos.'**
  String get matchReportVotingHint;

  /// No description provided for @commonCardSettings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get commonCardSettings;

  /// No description provided for @matchGoalsPublishCards.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Publicar card do gol novo} other{Publicar cards dos {count} gols novos}}'**
  String matchGoalsPublishCards(int count);

  /// No description provided for @matchGoalsPublishCardsHint.
  ///
  /// In pt, this message translates to:
  /// **'Aparece no feed e manda o push \"GOL!\". Desligue para lançar o placar de um jogo antigo em silêncio.'**
  String get matchGoalsPublishCardsHint;

  /// No description provided for @matchGoalsSavedWithCards.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Placar salvo · 1 card de gol publicado} other{Placar salvo · {count} cards de gol publicados}}'**
  String matchGoalsSavedWithCards(int count);

  /// No description provided for @matchGoalsSavedCardsFailed.
  ///
  /// In pt, this message translates to:
  /// **'Placar salvo, mas não deu para publicar o card de gol.'**
  String get matchGoalsSavedCardsFailed;

  /// No description provided for @tourSkip.
  ///
  /// In pt, this message translates to:
  /// **'Pular'**
  String get tourSkip;

  /// No description provided for @tourNext.
  ///
  /// In pt, this message translates to:
  /// **'Próximo'**
  String get tourNext;

  /// No description provided for @tourDone.
  ///
  /// In pt, this message translates to:
  /// **'Entendi'**
  String get tourDone;

  /// No description provided for @tourWelcomeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo à Arena, {name}! ⚽'**
  String tourWelcomeTitle(String name);

  /// No description provided for @tourWelcomeSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'O futebol da sua região, num lugar só.'**
  String get tourWelcomeSubtitle;

  /// No description provided for @tourWelcomeItemNews.
  ///
  /// In pt, this message translates to:
  /// **'Notícias, jogos e placares da sua região'**
  String get tourWelcomeItemNews;

  /// No description provided for @tourWelcomeItemPlay.
  ///
  /// In pt, this message translates to:
  /// **'Palpites, votação do craque e conquistas'**
  String get tourWelcomeItemPlay;

  /// No description provided for @tourWelcomeItemAlbum.
  ///
  /// In pt, this message translates to:
  /// **'Álbum de figurinhas com pacotinho grátis'**
  String get tourWelcomeItemAlbum;

  /// No description provided for @tourWelcomeStart.
  ///
  /// In pt, this message translates to:
  /// **'Fazer tour rápido (30 s)'**
  String get tourWelcomeStart;

  /// No description provided for @tourWelcomeLater.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get tourWelcomeLater;

  /// No description provided for @tourHomeRegionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua região'**
  String get tourHomeRegionTitle;

  /// No description provided for @tourHomeRegionBody.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a cidade aqui. Notícias, jogos, times e campeonatos mostram só o que é de lá.'**
  String get tourHomeRegionBody;

  /// No description provided for @tourHomeTabsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tudo em 4 abas'**
  String get tourHomeTabsTitle;

  /// No description provided for @tourHomeTabsBody.
  ///
  /// In pt, this message translates to:
  /// **'Notícias, campeonatos, times com os elencos, a tabela de jogos com os placares e o seu perfil.'**
  String get tourHomeTabsBody;

  /// No description provided for @tourHomeMenuTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu menu'**
  String get tourHomeMenuTitle;

  /// No description provided for @tourHomeMenuBody.
  ///
  /// In pt, this message translates to:
  /// **'Carteirinha, conquistas, bolão, ranking de torcidas e o \"Sou jogador\" para entrar no elenco do seu time.'**
  String get tourHomeMenuBody;

  /// No description provided for @tourHomeAlbumTitle.
  ///
  /// In pt, this message translates to:
  /// **'Álbum de figurinhas'**
  String get tourHomeAlbumTitle;

  /// No description provided for @tourHomeAlbumBody.
  ///
  /// In pt, this message translates to:
  /// **'Um pacotinho grátis a cada 24 h. Arraste o selo para onde preferir.'**
  String get tourHomeAlbumBody;

  /// No description provided for @tourDrawerProfileTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu perfil'**
  String get tourDrawerProfileTitle;

  /// No description provided for @tourDrawerProfileBody.
  ///
  /// In pt, this message translates to:
  /// **'Seu time do coração e a sua carteirinha de torcedor.'**
  String get tourDrawerProfileBody;

  /// No description provided for @tourDrawerPredictionsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bolão'**
  String get tourDrawerPredictionsTitle;

  /// No description provided for @tourDrawerPredictionsBody.
  ///
  /// In pt, this message translates to:
  /// **'Dê palpites grátis nos jogos e dispute o ranking da região.'**
  String get tourDrawerPredictionsBody;

  /// No description provided for @tourDrawerAchievementsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Conquistas'**
  String get tourDrawerAchievementsTitle;

  /// No description provided for @tourDrawerAchievementsBody.
  ///
  /// In pt, this message translates to:
  /// **'Ganhe medalhas e XP usando o app.'**
  String get tourDrawerAchievementsBody;

  /// No description provided for @tourDrawerPlayerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sou jogador'**
  String get tourDrawerPlayerTitle;

  /// No description provided for @tourDrawerPlayerBody.
  ///
  /// In pt, this message translates to:
  /// **'Joga num time da região? Peça para entrar no elenco e tenha seu perfil de atleta.'**
  String get tourDrawerPlayerBody;

  /// No description provided for @tourTablesFilterTitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a competição'**
  String get tourTablesFilterTitle;

  /// No description provided for @tourTablesFilterBody.
  ///
  /// In pt, this message translates to:
  /// **'Veja os jogos de uma competição ou de todas de uma vez.'**
  String get tourTablesFilterBody;

  /// No description provided for @tourTablesShortcutsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Atalhos'**
  String get tourTablesShortcutsTitle;

  /// No description provided for @tourTablesShortcutsBody.
  ///
  /// In pt, this message translates to:
  /// **'Todos os jogos, os grupos com a classificação e a artilharia.'**
  String get tourTablesShortcutsBody;

  /// No description provided for @tourTablesDayTitle.
  ///
  /// In pt, this message translates to:
  /// **'Jogos do dia'**
  String get tourTablesDayTitle;

  /// No description provided for @tourTablesDayBody.
  ///
  /// In pt, this message translates to:
  /// **'Ontem, hoje e amanhã. Toque num jogo para ver os gols, votar no craque e dar seu palpite.'**
  String get tourTablesDayBody;

  /// No description provided for @tourTeamsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Os times da região'**
  String get tourTeamsTitle;

  /// No description provided for @tourTeamsBody.
  ///
  /// In pt, this message translates to:
  /// **'Toque num time para ver o elenco, os atletas e os números de cada competição.'**
  String get tourTeamsBody;

  /// No description provided for @tourChampionshipsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Campeonatos'**
  String get tourChampionshipsTitle;

  /// No description provided for @tourChampionshipsBody.
  ///
  /// In pt, this message translates to:
  /// **'Toque para ver regulamento, premiação, grupos e a classificação, que se atualiza sozinha.'**
  String get tourChampionshipsBody;

  /// No description provided for @tourChampionshipsShortcutsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Atalhos da competição'**
  String get tourChampionshipsShortcutsTitle;

  /// No description provided for @tourChampionshipsShortcutsBody.
  ///
  /// In pt, this message translates to:
  /// **'Grupos, artilharia e regulamento do campeonato em destaque.'**
  String get tourChampionshipsShortcutsBody;

  /// No description provided for @tourAlbumPackTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pacotinho grátis'**
  String get tourAlbumPackTitle;

  /// No description provided for @tourAlbumPackBody.
  ///
  /// In pt, this message translates to:
  /// **'Um a cada 24 h, com figurinhas novas. A gente avisa quando o próximo chegar.'**
  String get tourAlbumPackBody;

  /// No description provided for @tourAlbumPagesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Páginas dos times'**
  String get tourAlbumPagesTitle;

  /// No description provided for @tourAlbumPagesBody.
  ///
  /// In pt, this message translates to:
  /// **'Toque num time para ver as figurinhas coladas e o que falta para completar a página.'**
  String get tourAlbumPagesBody;

  /// No description provided for @tourAlbumTabsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Repetidas e ranking'**
  String get tourAlbumTabsTitle;

  /// No description provided for @tourAlbumTabsBody.
  ///
  /// In pt, this message translates to:
  /// **'Veja suas repetidas e dispute o ranking de colecionadores.'**
  String get tourAlbumTabsBody;

  /// No description provided for @tourPredictionsHeroTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu bolão'**
  String get tourPredictionsHeroTitle;

  /// No description provided for @tourPredictionsHeroBody.
  ///
  /// In pt, this message translates to:
  /// **'Sua posição, pontos e quantos faltam para passar o próximo. Exato vale 10, vencedor e saldo 7, só o vencedor 5.'**
  String get tourPredictionsHeroBody;

  /// No description provided for @tourPredictionsMatchTitle.
  ///
  /// In pt, this message translates to:
  /// **'Palpite antes do jogo'**
  String get tourPredictionsMatchTitle;

  /// No description provided for @tourPredictionsMatchBody.
  ///
  /// In pt, this message translates to:
  /// **'Toque em \"Palpitar\" e escolha o placar. Dá para mudar até a partida começar.'**
  String get tourPredictionsMatchBody;

  /// No description provided for @tourPredictionsTabsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Palpitar e ranking'**
  String get tourPredictionsTabsTitle;

  /// No description provided for @tourPredictionsTabsBody.
  ///
  /// In pt, this message translates to:
  /// **'Troque de aba para ver o ranking da região e desafiar os amigos.'**
  String get tourPredictionsTabsBody;

  /// No description provided for @tourFanCardCardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua carteirinha'**
  String get tourFanCardCardTitle;

  /// No description provided for @tourFanCardCardBody.
  ///
  /// In pt, this message translates to:
  /// **'Incline o celular para ver o brilho e toque para virar o cartão.'**
  String get tourFanCardCardBody;

  /// No description provided for @tourFanCardActionsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar, foto e time'**
  String get tourFanCardActionsTitle;

  /// No description provided for @tourFanCardActionsBody.
  ///
  /// In pt, this message translates to:
  /// **'Mande a carteirinha para os amigos, troque a foto ou o time do coração.'**
  String get tourFanCardActionsBody;

  /// No description provided for @tourFanCardLevelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu nível de torcedor'**
  String get tourFanCardLevelTitle;

  /// No description provided for @tourFanCardLevelBody.
  ///
  /// In pt, this message translates to:
  /// **'Suba de nível ganhando conquistas no app.'**
  String get tourFanCardLevelBody;

  /// No description provided for @tourFanRankingScopeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Região ou geral'**
  String get tourFanRankingScopeTitle;

  /// No description provided for @tourFanRankingScopeBody.
  ///
  /// In pt, this message translates to:
  /// **'Veja as maiores torcidas da sua região ou do app inteiro.'**
  String get tourFanRankingScopeBody;

  /// No description provided for @tourFanRankingLeaderTitle.
  ///
  /// In pt, this message translates to:
  /// **'A maior torcida'**
  String get tourFanRankingLeaderTitle;

  /// No description provided for @tourFanRankingLeaderBody.
  ///
  /// In pt, this message translates to:
  /// **'Quem lidera, com quantos torcedores e a fatia de cada time.'**
  String get tourFanRankingLeaderBody;

  /// No description provided for @tourFanRankingMineTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua torcida'**
  String get tourFanRankingMineTitle;

  /// No description provided for @tourFanRankingMineBody.
  ///
  /// In pt, this message translates to:
  /// **'Veja a posição do seu time e convoque mais torcedores para subir.'**
  String get tourFanRankingMineBody;

  /// No description provided for @tourAchievementsLevelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nível e XP'**
  String get tourAchievementsLevelTitle;

  /// No description provided for @tourAchievementsLevelBody.
  ///
  /// In pt, this message translates to:
  /// **'Cada conquista dá XP e sobe o seu nível de torcedor.'**
  String get tourAchievementsLevelBody;

  /// No description provided for @tourAchievementsAlmostTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quase lá'**
  String get tourAchievementsAlmostTitle;

  /// No description provided for @tourAchievementsAlmostBody.
  ///
  /// In pt, this message translates to:
  /// **'A próxima medalha que você está perto de ganhar.'**
  String get tourAchievementsAlmostBody;

  /// No description provided for @tourAchievementsShelfTitle.
  ///
  /// In pt, this message translates to:
  /// **'Medalhas por categoria'**
  String get tourAchievementsShelfTitle;

  /// No description provided for @tourAchievementsShelfBody.
  ///
  /// In pt, this message translates to:
  /// **'Toque numa medalha para ver como ganhar.'**
  String get tourAchievementsShelfBody;

  /// No description provided for @tourMatchArtTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gerar arte'**
  String get tourMatchArtTitle;

  /// No description provided for @tourMatchArtBody.
  ///
  /// In pt, this message translates to:
  /// **'Monte uma arte do jogo para postar no Instagram ou mandar no WhatsApp.'**
  String get tourMatchArtBody;

  /// No description provided for @tourMatchBestPlayerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Craque da partida'**
  String get tourMatchBestPlayerTitle;

  /// No description provided for @tourMatchBestPlayerBody.
  ///
  /// In pt, this message translates to:
  /// **'Quando a votação abrir, vote aqui no melhor jogador do jogo.'**
  String get tourMatchBestPlayerBody;

  /// No description provided for @tourMatchPredictionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu palpite'**
  String get tourMatchPredictionTitle;

  /// No description provided for @tourMatchPredictionBody.
  ///
  /// In pt, this message translates to:
  /// **'Palpite o placar antes do jogo e ganhe pontos no bolão.'**
  String get tourMatchPredictionBody;

  /// No description provided for @tourMatchPitchTitle.
  ///
  /// In pt, this message translates to:
  /// **'Escalações em campo'**
  String get tourMatchPitchTitle;

  /// No description provided for @tourMatchPitchBody.
  ///
  /// In pt, this message translates to:
  /// **'Quem está em campo agora, com o número, os gols e os cartões. Toque num jogador para ver o perfil.'**
  String get tourMatchPitchBody;

  /// No description provided for @tourEventPollHeaderTitle.
  ///
  /// In pt, this message translates to:
  /// **'Evento de votação'**
  String get tourEventPollHeaderTitle;

  /// No description provided for @tourEventPollHeaderBody.
  ///
  /// In pt, this message translates to:
  /// **'Fica aberto até o prazo. O resultado sai no encerramento.'**
  String get tourEventPollHeaderBody;

  /// No description provided for @tourEventPollOptionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a sua'**
  String get tourEventPollOptionTitle;

  /// No description provided for @tourEventPollOptionBody.
  ///
  /// In pt, this message translates to:
  /// **'Toque numa opção e confirme. Você vota uma vez só; o botão do vídeo abre o lance na rede.'**
  String get tourEventPollOptionBody;

  /// No description provided for @tourArtPreviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua arte'**
  String get tourArtPreviewTitle;

  /// No description provided for @tourArtPreviewBody.
  ///
  /// In pt, this message translates to:
  /// **'A prévia mostra a arte do jeito que vai ser salva.'**
  String get tourArtPreviewBody;

  /// No description provided for @tourArtFramingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ajuste a foto'**
  String get tourArtFramingTitle;

  /// No description provided for @tourArtFramingBody.
  ///
  /// In pt, this message translates to:
  /// **'Arraste para mover e use a pinça para dar zoom. Também dá para usar uma foto da galeria.'**
  String get tourArtFramingBody;

  /// No description provided for @tourArtTemplatesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Modelos'**
  String get tourArtTemplatesTitle;

  /// No description provided for @tourArtTemplatesBody.
  ///
  /// In pt, this message translates to:
  /// **'Troque o modelo para mudar o visual da arte.'**
  String get tourArtTemplatesBody;

  /// No description provided for @tourArtFormatTitle.
  ///
  /// In pt, this message translates to:
  /// **'Formato'**
  String get tourArtFormatTitle;

  /// No description provided for @tourArtFormatBody.
  ///
  /// In pt, this message translates to:
  /// **'Feed, story, quadrado ou paisagem: no tamanho certo de cada rede.'**
  String get tourArtFormatBody;

  /// No description provided for @tourArtShareTitle.
  ///
  /// In pt, this message translates to:
  /// **'Salvar e compartilhar'**
  String get tourArtShareTitle;

  /// No description provided for @tourArtShareBody.
  ///
  /// In pt, this message translates to:
  /// **'Salve na galeria ou mande direto no Instagram e no WhatsApp.'**
  String get tourArtShareBody;

  /// No description provided for @tourReferralInviteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu convite'**
  String get tourReferralInviteTitle;

  /// No description provided for @tourReferralInviteBody.
  ///
  /// In pt, this message translates to:
  /// **'Mande o seu link. Quando o amigo entrar e escolher o time, os dois ganham um pacotinho extra.'**
  String get tourReferralInviteBody;

  /// No description provided for @tourReferralStatsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Suas indicações'**
  String get tourReferralStatsTitle;

  /// No description provided for @tourReferralStatsBody.
  ///
  /// In pt, this message translates to:
  /// **'Quantos amigos entraram e os pacotinhos extras guardados.'**
  String get tourReferralStatsBody;

  /// No description provided for @tourReferralClaimTitle.
  ///
  /// In pt, this message translates to:
  /// **'Foi indicado?'**
  String get tourReferralClaimTitle;

  /// No description provided for @tourReferralClaimBody.
  ///
  /// In pt, this message translates to:
  /// **'Coloque aqui o código de quem te convidou.'**
  String get tourReferralClaimBody;

  /// No description provided for @tourPlayerClaimTitle.
  ///
  /// In pt, this message translates to:
  /// **'É você?'**
  String get tourPlayerClaimTitle;

  /// No description provided for @tourPlayerClaimBody.
  ///
  /// In pt, this message translates to:
  /// **'Se esse atleta é você, peça para vincular à sua conta e tenha o seu perfil.'**
  String get tourPlayerClaimBody;

  /// No description provided for @tourProfilePhotoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua foto'**
  String get tourProfilePhotoTitle;

  /// No description provided for @tourProfilePhotoBody.
  ///
  /// In pt, this message translates to:
  /// **'Toque para trocar a foto da conta. Ela aparece na carteirinha.'**
  String get tourProfilePhotoBody;

  /// No description provided for @tourProfileNameTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu nome'**
  String get tourProfileNameTitle;

  /// No description provided for @tourProfileNameBody.
  ///
  /// In pt, this message translates to:
  /// **'O nome que aparece nos rankings e votações.'**
  String get tourProfileNameBody;

  /// No description provided for @tourProfileTeamTitle.
  ///
  /// In pt, this message translates to:
  /// **'Time do coração'**
  String get tourProfileTeamTitle;

  /// No description provided for @tourProfileTeamBody.
  ///
  /// In pt, this message translates to:
  /// **'Dá para trocar uma vez a cada 15 dias.'**
  String get tourProfileTeamBody;

  /// No description provided for @tourDrawerFanCardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Minha carteirinha'**
  String get tourDrawerFanCardTitle;

  /// No description provided for @tourDrawerFanCardBody.
  ///
  /// In pt, this message translates to:
  /// **'Seu cartão de torcedor nas cores do seu time.'**
  String get tourDrawerFanCardBody;

  /// No description provided for @tourDrawerFanRankingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Guerra das torcidas'**
  String get tourDrawerFanRankingTitle;

  /// No description provided for @tourDrawerFanRankingBody.
  ///
  /// In pt, this message translates to:
  /// **'Qual time tem mais torcedores no app.'**
  String get tourDrawerFanRankingBody;

  /// No description provided for @tourDrawerReferralTitle.
  ///
  /// In pt, this message translates to:
  /// **'Indique amigos'**
  String get tourDrawerReferralTitle;

  /// No description provided for @tourDrawerReferralBody.
  ///
  /// In pt, this message translates to:
  /// **'Convide amigos e ganhe pacotinhos extras do álbum.'**
  String get tourDrawerReferralBody;

  /// No description provided for @tourFantasyRoundTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua rodada'**
  String get tourFantasyRoundTitle;

  /// No description provided for @tourFantasyRoundBody.
  ///
  /// In pt, this message translates to:
  /// **'Cada campeonato com Fantasy tem a rodada, o prazo para escalar e os seus pontos.'**
  String get tourFantasyRoundBody;

  /// No description provided for @tourFantasyPlayTitle.
  ///
  /// In pt, this message translates to:
  /// **'Monte seu time'**
  String get tourFantasyPlayTitle;

  /// No description provided for @tourFantasyPlayBody.
  ///
  /// In pt, this message translates to:
  /// **'Escolha seus atletas do campeonato e um capitão. Eles pontuam pelo que fazem nos jogos de verdade.'**
  String get tourFantasyPlayBody;

  /// No description provided for @tourFantasyRankingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ranking'**
  String get tourFantasyRankingTitle;

  /// No description provided for @tourFantasyRankingBody.
  ///
  /// In pt, this message translates to:
  /// **'Veja quem está na frente na rodada e no geral.'**
  String get tourFantasyRankingBody;

  /// No description provided for @tourFantasyLineupDeadlineTitle.
  ///
  /// In pt, this message translates to:
  /// **'Prazo da rodada'**
  String get tourFantasyLineupDeadlineTitle;

  /// No description provided for @tourFantasyLineupDeadlineBody.
  ///
  /// In pt, this message translates to:
  /// **'Dá para mudar até o 1º jogo da rodada começar. Depois, a escalação trava.'**
  String get tourFantasyLineupDeadlineBody;

  /// No description provided for @tourFantasyLineupPitchTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu campo'**
  String get tourFantasyLineupPitchTitle;

  /// No description provided for @tourFantasyLineupPitchBody.
  ///
  /// In pt, this message translates to:
  /// **'Toque num espaço para escolher o atleta da posição. A vaga livre aceita qualquer posição.'**
  String get tourFantasyLineupPitchBody;

  /// No description provided for @tourFantasyLineupCaptainTitle.
  ///
  /// In pt, this message translates to:
  /// **'Capitão'**
  String get tourFantasyLineupCaptainTitle;

  /// No description provided for @tourFantasyLineupCaptainBody.
  ///
  /// In pt, this message translates to:
  /// **'Toque no \"C\" de um atleta para torná-lo capitão: ele pontua {mult}.'**
  String tourFantasyLineupCaptainBody(String mult);

  /// No description provided for @tourFantasyLineupSaveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Confirme a escalação'**
  String get tourFantasyLineupSaveTitle;

  /// No description provided for @tourFantasyLineupSaveBody.
  ///
  /// In pt, this message translates to:
  /// **'Salve antes do prazo. Se não mudar nada, a escalação anterior vale para a próxima rodada.'**
  String get tourFantasyLineupSaveBody;

  /// No description provided for @tourFantasyRankTabsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quatro rankings'**
  String get tourFantasyRankTabsTitle;

  /// No description provided for @tourFantasyRankTabsBody.
  ///
  /// In pt, this message translates to:
  /// **'Rodada, os atletas que mais pontuaram, o geral e o histórico das suas escalações.'**
  String get tourFantasyRankTabsBody;

  /// No description provided for @tourFantasyRankRoundTitle.
  ///
  /// In pt, this message translates to:
  /// **'Troque de rodada'**
  String get tourFantasyRankRoundTitle;

  /// No description provided for @tourFantasyRankRoundBody.
  ///
  /// In pt, this message translates to:
  /// **'Use as setas para ver as rodadas anteriores.'**
  String get tourFantasyRankRoundBody;

  /// No description provided for @tourFantasyRankMineTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua posição'**
  String get tourFantasyRankMineTitle;

  /// No description provided for @tourFantasyRankMineBody.
  ///
  /// In pt, this message translates to:
  /// **'Onde você está e quantos pontos fez.'**
  String get tourFantasyRankMineBody;

  /// No description provided for @tourDrawerFantasyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Arena Fantasy'**
  String get tourDrawerFantasyTitle;

  /// No description provided for @tourDrawerFantasyBody.
  ///
  /// In pt, this message translates to:
  /// **'Monte seu time com os atletas do campeonato e dispute com a região.'**
  String get tourDrawerFantasyBody;

  /// No description provided for @settingsHelpSection.
  ///
  /// In pt, this message translates to:
  /// **'Ajuda'**
  String get settingsHelpSection;

  /// No description provided for @settingsReplayTours.
  ///
  /// In pt, this message translates to:
  /// **'Rever tutoriais'**
  String get settingsReplayTours;

  /// No description provided for @settingsReplayToursHint.
  ///
  /// In pt, this message translates to:
  /// **'As dicas de cada tela aparecem de novo'**
  String get settingsReplayToursHint;

  /// No description provided for @settingsReplayToursDone.
  ///
  /// In pt, this message translates to:
  /// **'Pronto! As dicas vão aparecer de novo.'**
  String get settingsReplayToursDone;

  /// No description provided for @albumTabRanking.
  ///
  /// In pt, this message translates to:
  /// **'Ranking'**
  String get albumTabRanking;

  /// No description provided for @albumRankingHint.
  ///
  /// In pt, this message translates to:
  /// **'Quem tem mais figurinhas diferentes coladas. Empate: quem chegou primeiro.'**
  String get albumRankingHint;

  /// No description provided for @albumRankingRefresh.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar'**
  String get albumRankingRefresh;

  /// No description provided for @albumRankingEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém abriu pacotinho ainda. Seja o primeiro!'**
  String get albumRankingEmpty;

  /// No description provided for @albumRankingYou.
  ///
  /// In pt, this message translates to:
  /// **'Você'**
  String get albumRankingYou;

  /// No description provided for @albumRankingComplete.
  ///
  /// In pt, this message translates to:
  /// **'Completo ✓'**
  String get albumRankingComplete;

  /// No description provided for @albumRankingMyPosition.
  ///
  /// In pt, this message translates to:
  /// **'Sua posição'**
  String get albumRankingMyPosition;

  /// No description provided for @albumRankingNotYet.
  ///
  /// In pt, this message translates to:
  /// **'Abra seu primeiro pacotinho para entrar no ranking.'**
  String get albumRankingNotYet;

  /// No description provided for @albumRareTag.
  ///
  /// In pt, this message translates to:
  /// **'RARA'**
  String get albumRareTag;

  /// No description provided for @albumRareLabel.
  ///
  /// In pt, this message translates to:
  /// **'Rara'**
  String get albumRareLabel;

  /// No description provided for @albumStickerRareNew.
  ///
  /// In pt, this message translates to:
  /// **'RARA!'**
  String get albumStickerRareNew;

  /// No description provided for @albumStatRares.
  ///
  /// In pt, this message translates to:
  /// **'raras de {total}'**
  String albumStatRares(int total);

  /// No description provided for @albumAdminStickerRare.
  ///
  /// In pt, this message translates to:
  /// **'Figurinha rara'**
  String get albumAdminStickerRare;

  /// No description provided for @albumAdminStickerRareHint.
  ///
  /// In pt, this message translates to:
  /// **'Sai bem menos no pacotinho e tem a moldura dourada.'**
  String get albumAdminStickerRareHint;

  /// No description provided for @regionPickerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a região'**
  String get regionPickerTitle;

  /// No description provided for @regionPickerSearch.
  ///
  /// In pt, this message translates to:
  /// **'Buscar região'**
  String get regionPickerSearch;

  /// No description provided for @regionPickerRecent.
  ///
  /// In pt, this message translates to:
  /// **'Recentes'**
  String get regionPickerRecent;

  /// No description provided for @regionPickerAll.
  ///
  /// In pt, this message translates to:
  /// **'Todas as regiões'**
  String get regionPickerAll;

  /// No description provided for @regionPickerChange.
  ///
  /// In pt, this message translates to:
  /// **'Trocar'**
  String get regionPickerChange;

  /// No description provided for @regionPickerEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma região com esse nome'**
  String get regionPickerEmpty;

  /// No description provided for @albumAdminGenerateTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gerar figurinhas do {team}'**
  String albumAdminGenerateTitle(String team);

  /// No description provided for @albumAdminGenerateWhich.
  ///
  /// In pt, this message translates to:
  /// **'De qual elenco? Quem já tem figurinha não é repetido.'**
  String get albumAdminGenerateWhich;

  /// No description provided for @albumAdminGenerateAll.
  ///
  /// In pt, this message translates to:
  /// **'Elenco geral'**
  String get albumAdminGenerateAll;

  /// No description provided for @albumAdminGenerateConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Gerar'**
  String get albumAdminGenerateConfirm;

  /// No description provided for @playerRequestAlreadyInChampionship.
  ///
  /// In pt, this message translates to:
  /// **'Você já está no elenco do {team} na {championship}. Na mesma competição só dá para jogar por um time; escolha outra competição.'**
  String playerRequestAlreadyInChampionship(String team, String championship);

  /// No description provided for @playerRequestsMergeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Juntar os cadastros?'**
  String get playerRequestsMergeTitle;

  /// No description provided for @playerRequestsMergeMessage.
  ///
  /// In pt, this message translates to:
  /// **'Esta conta já é do atleta {current} ({team} · {goals, plural, =1{1 gol} other{{goals} gols}}). Juntar com {claimed} ({claimedTeam})? Fica um atleta só, com o time e os números de cada competição; o cadastro de {current} some.'**
  String playerRequestsMergeMessage(String current, String team, int goals,
      String claimed, String claimedTeam);

  /// No description provided for @playerRequestsMergeConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Juntar'**
  String get playerRequestsMergeConfirm;

  /// No description provided for @playerRequestsMerged.
  ///
  /// In pt, this message translates to:
  /// **'Cadastros juntados: {name} agora está ligado à conta.'**
  String playerRequestsMerged(String name);

  /// No description provided for @albumPickerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o álbum'**
  String get albumPickerTitle;

  /// No description provided for @albumPickerProgress.
  ///
  /// In pt, this message translates to:
  /// **'{collected} de {total} figurinhas'**
  String albumPickerProgress(int collected, int total);

  /// No description provided for @albumPickerMore.
  ///
  /// In pt, this message translates to:
  /// **'Ver mais álbuns ({count})'**
  String albumPickerMore(int count);

  /// No description provided for @albumPickerLess.
  ///
  /// In pt, this message translates to:
  /// **'Ver menos'**
  String get albumPickerLess;

  /// No description provided for @albumPickerHiddenPacks.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 com pacotinho para abrir} other{{count} com pacotinho para abrir}}'**
  String albumPickerHiddenPacks(int count);

  /// No description provided for @albumAdminKindTeams.
  ///
  /// In pt, this message translates to:
  /// **'Por times'**
  String get albumAdminKindTeams;

  /// No description provided for @albumAdminKindChampionship.
  ///
  /// In pt, this message translates to:
  /// **'Por campeonato'**
  String get albumAdminKindChampionship;

  /// No description provided for @albumAdminKindTeamsHint.
  ///
  /// In pt, this message translates to:
  /// **'Uma página por time, com as figurinhas geradas do elenco.'**
  String get albumAdminKindTeamsHint;

  /// No description provided for @albumAdminKindChampionshipHint.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um campeonato, defina as páginas e envie as fotos que viram figurinhas.'**
  String get albumAdminKindChampionshipHint;

  /// No description provided for @albumAdminEventTitleChampionshipHint.
  ///
  /// In pt, this message translates to:
  /// **'Vazio = o nome do campeonato'**
  String get albumAdminEventTitleChampionshipHint;

  /// No description provided for @albumAdminNoChampionships.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum campeonato na temporada atual.'**
  String get albumAdminNoChampionships;

  /// No description provided for @albumAdminChampionshipSetup.
  ///
  /// In pt, this message translates to:
  /// **'Campeonato e páginas'**
  String get albumAdminChampionshipSetup;

  /// No description provided for @albumAdminChampionship.
  ///
  /// In pt, this message translates to:
  /// **'Campeonato'**
  String get albumAdminChampionship;

  /// No description provided for @albumAdminPagesCount.
  ///
  /// In pt, this message translates to:
  /// **'Páginas'**
  String get albumAdminPagesCount;

  /// No description provided for @albumAdminPagesCountHint.
  ///
  /// In pt, this message translates to:
  /// **'Até 30. Só dá para tirar página vazia.'**
  String get albumAdminPagesCountHint;

  /// No description provided for @albumAdminPerPage.
  ///
  /// In pt, this message translates to:
  /// **'Figurinhas por página'**
  String get albumAdminPerPage;

  /// No description provided for @albumAdminPerPageHint.
  ///
  /// In pt, this message translates to:
  /// **'De 1 a 20 vagas em cada página.'**
  String get albumAdminPerPageHint;

  /// No description provided for @albumAdminPageRename.
  ///
  /// In pt, this message translates to:
  /// **'Renomear página'**
  String get albumAdminPageRename;

  /// No description provided for @albumAdminPageTitle.
  ///
  /// In pt, this message translates to:
  /// **'Título da página'**
  String get albumAdminPageTitle;

  /// No description provided for @albumAdminAddPhotos.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar várias fotos'**
  String get albumAdminAddPhotos;

  /// No description provided for @albumAdminStickerCaption.
  ///
  /// In pt, this message translates to:
  /// **'Legenda (opcional)'**
  String get albumAdminStickerCaption;

  /// No description provided for @albumAdminPhotoRequired.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a foto: vaga sem foto não vira figurinha.'**
  String get albumAdminPhotoRequired;

  /// No description provided for @albumAdminPageDefault.
  ///
  /// In pt, this message translates to:
  /// **'Página {number}'**
  String albumAdminPageDefault(int number);

  /// No description provided for @albumAdminSlotName.
  ///
  /// In pt, this message translates to:
  /// **'Figurinha {slot}'**
  String albumAdminSlotName(int slot);

  /// No description provided for @albumAdminPhotosAdded.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 foto adicionada} other{{count} fotos adicionadas}}'**
  String albumAdminPhotosAdded(int count);

  /// No description provided for @albumAdminPhotosOverflow.
  ///
  /// In pt, this message translates to:
  /// **'Só cabem {free} nesta página: as outras ficaram de fora.'**
  String albumAdminPhotosOverflow(int free);

  /// No description provided for @albumAdminPagesBlocked.
  ///
  /// In pt, this message translates to:
  /// **'A página \"{page}\" tem figurinhas: tire-as antes de reduzir.'**
  String albumAdminPagesBlocked(String page);

  /// No description provided for @albumAdminChampionshipInfo.
  ///
  /// In pt, this message translates to:
  /// **'{championship} · {pages} páginas · {total} figurinhas'**
  String albumAdminChampionshipInfo(String championship, int pages, int total);

  /// No description provided for @albumAdminPageStickers.
  ///
  /// In pt, this message translates to:
  /// **'{page} · {count}/{slots}'**
  String albumAdminPageStickers(String page, int count, int slots);

  /// No description provided for @albumBadgeOpen.
  ///
  /// In pt, this message translates to:
  /// **'Abrir!'**
  String get albumBadgeOpen;

  /// No description provided for @albumAdminModeOff.
  ///
  /// In pt, this message translates to:
  /// **'Desligado'**
  String get albumAdminModeOff;

  /// No description provided for @albumAdminModeTest.
  ///
  /// In pt, this message translates to:
  /// **'Teste (só admin)'**
  String get albumAdminModeTest;

  /// No description provided for @albumAdminModeAll.
  ///
  /// In pt, this message translates to:
  /// **'Para todos'**
  String get albumAdminModeAll;

  /// No description provided for @albumAdminTesting.
  ///
  /// In pt, this message translates to:
  /// **'Álbum em teste: só você (admin) vê.'**
  String get albumAdminTesting;

  /// No description provided for @albumAdminTestTag.
  ///
  /// In pt, this message translates to:
  /// **'TESTE'**
  String get albumAdminTestTag;

  /// No description provided for @albumPackTapToOpen.
  ///
  /// In pt, this message translates to:
  /// **'Toque ou arraste para abrir'**
  String get albumPackTapToOpen;

  /// No description provided for @albumPackTapNext.
  ///
  /// In pt, this message translates to:
  /// **'Toque para continuar'**
  String get albumPackTapNext;

  /// No description provided for @albumPackSkipAll.
  ///
  /// In pt, this message translates to:
  /// **'Pular'**
  String get albumPackSkipAll;

  /// No description provided for @albumPackCounter.
  ///
  /// In pt, this message translates to:
  /// **'{index} de {total}'**
  String albumPackCounter(int index, int total);

  /// No description provided for @albumPackStickers.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 figurinha} other{{count} figurinhas}}'**
  String albumPackStickers(int count);

  /// No description provided for @albumPackNewCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 nova} other{{count} novas}}'**
  String albumPackNewCount(int count);

  /// No description provided for @albumPackRepeatedCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 repetida} other{{count} repetidas}}'**
  String albumPackRepeatedCount(int count);

  /// No description provided for @albumDetailPosition.
  ///
  /// In pt, this message translates to:
  /// **'{index} de {total} coladas'**
  String albumDetailPosition(int index, int total);

  /// No description provided for @albumDetailPage.
  ///
  /// In pt, this message translates to:
  /// **'Página {page} de {total}'**
  String albumDetailPage(int page, int total);

  /// No description provided for @albumDetailCrest.
  ///
  /// In pt, this message translates to:
  /// **'Escudo'**
  String get albumDetailCrest;

  /// No description provided for @albumDetailAthlete.
  ///
  /// In pt, this message translates to:
  /// **'Atleta'**
  String get albumDetailAthlete;

  /// No description provided for @albumDetailYouHave.
  ///
  /// In pt, this message translates to:
  /// **'Você tem ×{count}'**
  String albumDetailYouHave(int count);

  /// No description provided for @albumDetailSeeAthlete.
  ///
  /// In pt, this message translates to:
  /// **'Ver atleta'**
  String get albumDetailSeeAthlete;

  /// No description provided for @albumDetailShare.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get albumDetailShare;

  /// No description provided for @albumDetailShareText.
  ///
  /// In pt, this message translates to:
  /// **'Tirei a figurinha Nº {number} – {name} no álbum {event}!'**
  String albumDetailShareText(int number, String name, String event);

  /// No description provided for @albumPackReady.
  ///
  /// In pt, this message translates to:
  /// **'Seu pacotinho chegou!'**
  String get albumPackReady;

  /// No description provided for @albumPackReadyHint.
  ///
  /// In pt, this message translates to:
  /// **'5 figurinhas grátis, todo dia.'**
  String get albumPackReadyHint;

  /// No description provided for @albumPackDone.
  ///
  /// In pt, this message translates to:
  /// **'Pacotinho de hoje aberto'**
  String get albumPackDone;

  /// No description provided for @albumNextPackIn.
  ///
  /// In pt, this message translates to:
  /// **'Próximo pacote em {time}'**
  String albumNextPackIn(String time);

  /// No description provided for @albumTabPages.
  ///
  /// In pt, this message translates to:
  /// **'Páginas'**
  String get albumTabPages;

  /// No description provided for @albumTabTeams.
  ///
  /// In pt, this message translates to:
  /// **'Times'**
  String get albumTabTeams;

  /// No description provided for @albumTabDuplicates.
  ///
  /// In pt, this message translates to:
  /// **'Repetidas ({count})'**
  String albumTabDuplicates(int count);

  /// No description provided for @albumNoDuplicates.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma repetida ainda.'**
  String get albumNoDuplicates;

  /// No description provided for @albumCompleted.
  ///
  /// In pt, this message translates to:
  /// **'completo'**
  String get albumCompleted;

  /// No description provided for @albumStatCollected.
  ///
  /// In pt, this message translates to:
  /// **'coladas'**
  String get albumStatCollected;

  /// No description provided for @albumStatMissing.
  ///
  /// In pt, this message translates to:
  /// **'faltam'**
  String get albumStatMissing;

  /// No description provided for @albumStatDuplicates.
  ///
  /// In pt, this message translates to:
  /// **'repetidas'**
  String get albumStatDuplicates;

  /// No description provided for @albumPageCompleteStamp.
  ///
  /// In pt, this message translates to:
  /// **'PÁGINA COMPLETA'**
  String get albumPageCompleteStamp;

  /// No description provided for @albumStickerCaption.
  ///
  /// In pt, this message translates to:
  /// **'Nº {number} · {team}'**
  String albumStickerCaption(int number, String team);

  /// No description provided for @albumAdminNewEventMessage.
  ///
  /// In pt, this message translates to:
  /// **'Dê um nome ao álbum. Depois você escolhe os times e gera as figurinhas.'**
  String get albumAdminNewEventMessage;

  /// No description provided for @albumAdminEventTitleShort.
  ///
  /// In pt, this message translates to:
  /// **'O nome precisa de pelo menos 3 letras.'**
  String get albumAdminEventTitleShort;

  /// No description provided for @albumTitle.
  ///
  /// In pt, this message translates to:
  /// **'Álbum de figurinhas'**
  String get albumTitle;

  /// No description provided for @albumNoEvent.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum álbum ativo no momento.'**
  String get albumNoEvent;

  /// No description provided for @albumEmpty.
  ///
  /// In pt, this message translates to:
  /// **'O álbum ainda não tem figurinhas.'**
  String get albumEmpty;

  /// No description provided for @albumProgress.
  ///
  /// In pt, this message translates to:
  /// **'{collected} de {total} figurinhas'**
  String albumProgress(int collected, int total);

  /// No description provided for @albumDuplicates.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 repetida} other{{count} repetidas}}'**
  String albumDuplicates(int count);

  /// No description provided for @albumOpenPack.
  ///
  /// In pt, this message translates to:
  /// **'Abrir pacotinho do dia'**
  String get albumOpenPack;

  /// No description provided for @albumComeBackTomorrow.
  ///
  /// In pt, this message translates to:
  /// **'Novo pacotinho amanhã'**
  String get albumComeBackTomorrow;

  /// No description provided for @albumPackOpeningShort.
  ///
  /// In pt, this message translates to:
  /// **'Abrindo…'**
  String get albumPackOpeningShort;

  /// No description provided for @albumPackBadge.
  ///
  /// In pt, this message translates to:
  /// **'1 pacote!'**
  String get albumPackBadge;

  /// No description provided for @albumPackLabel.
  ///
  /// In pt, this message translates to:
  /// **'Pacotinho\nArena'**
  String get albumPackLabel;

  /// No description provided for @albumPackOpening.
  ///
  /// In pt, this message translates to:
  /// **'Abrindo o pacotinho…'**
  String get albumPackOpening;

  /// No description provided for @albumPackResult.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Só repetidas desta vez!} =1{1 figurinha nova!} other{{count} figurinhas novas!}}'**
  String albumPackResult(int count);

  /// No description provided for @albumPackStick.
  ///
  /// In pt, this message translates to:
  /// **'Colar no álbum'**
  String get albumPackStick;

  /// No description provided for @albumPackSkip.
  ///
  /// In pt, this message translates to:
  /// **'Toque para ver todas'**
  String get albumPackSkip;

  /// No description provided for @albumPackFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o pacotinho. Tente de novo.'**
  String get albumPackFailed;

  /// No description provided for @albumStickerNew.
  ///
  /// In pt, this message translates to:
  /// **'NOVA!'**
  String get albumStickerNew;

  /// No description provided for @albumStickerRepeated.
  ///
  /// In pt, this message translates to:
  /// **'Repetida'**
  String get albumStickerRepeated;

  /// No description provided for @albumPageProgress.
  ///
  /// In pt, this message translates to:
  /// **'{collected} de {total}'**
  String albumPageProgress(int collected, int total);

  /// No description provided for @albumPageComplete.
  ///
  /// In pt, this message translates to:
  /// **'Completa'**
  String get albumPageComplete;

  /// No description provided for @albumAdminTitle.
  ///
  /// In pt, this message translates to:
  /// **'Álbum de figurinhas'**
  String get albumAdminTitle;

  /// No description provided for @albumAdminIntro.
  ///
  /// In pt, this message translates to:
  /// **'Crie o evento, escolha os times e gere as figurinhas do elenco. Ligado, aparece para todos com o pacotinho grátis do dia. Dá para ter vários álbuns ativos ao mesmo tempo: o torcedor escolhe qual abrir.'**
  String get albumAdminIntro;

  /// No description provided for @albumAdminEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum evento criado.'**
  String get albumAdminEmpty;

  /// No description provided for @albumAdminNewEvent.
  ///
  /// In pt, this message translates to:
  /// **'Novo evento'**
  String get albumAdminNewEvent;

  /// No description provided for @albumAdminCreate.
  ///
  /// In pt, this message translates to:
  /// **'Criar'**
  String get albumAdminCreate;

  /// No description provided for @albumAdminEventTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nome do evento'**
  String get albumAdminEventTitle;

  /// No description provided for @albumAdminEventTitleHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Copa Floresta 2026'**
  String get albumAdminEventTitleHint;

  /// No description provided for @albumAdminEventDescription.
  ///
  /// In pt, this message translates to:
  /// **'Descrição (opcional)'**
  String get albumAdminEventDescription;

  /// No description provided for @albumAdminEventData.
  ///
  /// In pt, this message translates to:
  /// **'Evento'**
  String get albumAdminEventData;

  /// No description provided for @albumAdminEventInfo.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhum time} =1{1 time} other{{count} times}}'**
  String albumAdminEventInfo(int count);

  /// No description provided for @albumAdminTeams.
  ///
  /// In pt, this message translates to:
  /// **'Times do álbum (páginas)'**
  String get albumAdminTeams;

  /// No description provided for @albumAdminTeamStickers.
  ///
  /// In pt, this message translates to:
  /// **'{team} · {count} figurinhas'**
  String albumAdminTeamStickers(String team, int count);

  /// No description provided for @albumAdminGenerate.
  ///
  /// In pt, this message translates to:
  /// **'Gerar do elenco'**
  String get albumAdminGenerate;

  /// No description provided for @albumAdminAddSticker.
  ///
  /// In pt, this message translates to:
  /// **'Nova figurinha'**
  String get albumAdminAddSticker;

  /// No description provided for @albumAdminEditSticker.
  ///
  /// In pt, this message translates to:
  /// **'Figurinha {number}'**
  String albumAdminEditSticker(int number);

  /// No description provided for @albumAdminPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Foto'**
  String get albumAdminPhoto;

  /// No description provided for @albumAdminStickerName.
  ///
  /// In pt, this message translates to:
  /// **'Nome na figurinha'**
  String get albumAdminStickerName;

  /// No description provided for @albumAdminStickerOrder.
  ///
  /// In pt, this message translates to:
  /// **'Ordem na página'**
  String get albumAdminStickerOrder;

  /// No description provided for @albumAdminSaved.
  ///
  /// In pt, this message translates to:
  /// **'Evento salvo.'**
  String get albumAdminSaved;

  /// No description provided for @albumAdminActivated.
  ///
  /// In pt, this message translates to:
  /// **'Álbum ligado: já aparece para todos.'**
  String get albumAdminActivated;

  /// No description provided for @albumAdminDeactivated.
  ///
  /// In pt, this message translates to:
  /// **'Álbum desligado.'**
  String get albumAdminDeactivated;

  /// No description provided for @albumAdminDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Evento apagado.'**
  String get albumAdminDeleted;

  /// No description provided for @albumAdminGenerated.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhuma figurinha nova (o elenco já está no álbum).} =1{1 figurinha criada.} other{{count} figurinhas criadas.}}'**
  String albumAdminGenerated(int count);

  /// No description provided for @albumAdminStickerSaved.
  ///
  /// In pt, this message translates to:
  /// **'Figurinha salva.'**
  String get albumAdminStickerSaved;

  /// No description provided for @albumAdminStickerDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Figurinha apagada.'**
  String get albumAdminStickerDeleted;

  /// No description provided for @albumAdminSelectAll.
  ///
  /// In pt, this message translates to:
  /// **'Selecionar todas'**
  String get albumAdminSelectAll;

  /// No description provided for @albumAdminUnselectAll.
  ///
  /// In pt, this message translates to:
  /// **'Desmarcar todas'**
  String get albumAdminUnselectAll;

  /// No description provided for @albumAdminSelected.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 selecionada} other{{count} selecionadas}}'**
  String albumAdminSelected(int count);

  /// No description provided for @albumAdminDeleteStickersTitle.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Excluir 1 figurinha?} other{Excluir {count} figurinhas?}}'**
  String albumAdminDeleteStickersTitle(int count);

  /// No description provided for @albumAdminDeleteStickersMessage.
  ///
  /// In pt, this message translates to:
  /// **'Quem já colou essas figurinhas deixa de vê-las no álbum. Os números são refeitos em sequência.'**
  String get albumAdminDeleteStickersMessage;

  /// No description provided for @albumAdminStickersDeleted.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 figurinha excluída.} other{{count} figurinhas excluídas.}}'**
  String albumAdminStickersDeleted(int count);

  /// No description provided for @albumAdminSyncPhotos.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar fotos dos atletas'**
  String get albumAdminSyncPhotos;

  /// No description provided for @albumAdminSyncPhotosMessage.
  ///
  /// In pt, this message translates to:
  /// **'Copia a foto atual de cada atleta para as figurinhas dele. Fotos enviadas só para a figurinha serão substituídas.'**
  String get albumAdminSyncPhotosMessage;

  /// No description provided for @albumAdminPhotosSynced.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{As fotos já estão em dia.} =1{1 figurinha atualizada.} other{{count} figurinhas atualizadas.}}'**
  String albumAdminPhotosSynced(int count);

  /// No description provided for @albumAdminDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Apagar o evento {title}?'**
  String albumAdminDeleteTitle(String title);

  /// No description provided for @albumAdminDeleteMessage.
  ///
  /// In pt, this message translates to:
  /// **'O evento e as figurinhas somem do app. As coleções dos torcedores ficam guardadas, mas sem o álbum.'**
  String get albumAdminDeleteMessage;

  /// No description provided for @achievementMetricAlbumStickers.
  ///
  /// In pt, this message translates to:
  /// **'Figurinhas diferentes coladas no álbum'**
  String get achievementMetricAlbumStickers;

  /// No description provided for @achievementMetricAlbumPages.
  ///
  /// In pt, this message translates to:
  /// **'Páginas de time completas no álbum'**
  String get achievementMetricAlbumPages;

  /// No description provided for @achievementMetricAlbumComplete.
  ///
  /// In pt, this message translates to:
  /// **'Álbum completo'**
  String get achievementMetricAlbumComplete;

  /// No description provided for @recompressTitle.
  ///
  /// In pt, this message translates to:
  /// **'Recomprimir imagens'**
  String get recompressTitle;

  /// No description provided for @recompressIntro.
  ///
  /// In pt, this message translates to:
  /// **'Recomprime as imagens enviadas antes da otimização (notícias, destaques, escudos, atletas, campeonatos e fotos de conta), no mesmo padrão do upload atual. Os links continuam valendo. Roda no servidor, em lotes: pode fechar a tela.'**
  String get recompressIntro;

  /// No description provided for @recompressIdle.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não rodou.'**
  String get recompressIdle;

  /// No description provided for @recompressRequested.
  ///
  /// In pt, this message translates to:
  /// **'Pedido enviado, começando…'**
  String get recompressRequested;

  /// No description provided for @recompressRunning.
  ///
  /// In pt, this message translates to:
  /// **'Recomprimindo a pasta {folder}…'**
  String recompressRunning(String folder);

  /// No description provided for @recompressDone.
  ///
  /// In pt, this message translates to:
  /// **'Concluído.'**
  String get recompressDone;

  /// No description provided for @recompressError.
  ///
  /// In pt, this message translates to:
  /// **'Parou com erro: {error}'**
  String recompressError(String error);

  /// No description provided for @recompressStats.
  ///
  /// In pt, this message translates to:
  /// **'{seen} arquivos vistos · {rewritten} regravados'**
  String recompressStats(int seen, int rewritten);

  /// No description provided for @recompressSaved.
  ///
  /// In pt, this message translates to:
  /// **'{saved} MB economizados (de {before} MB)'**
  String recompressSaved(String saved, String before);

  /// No description provided for @recompressStart.
  ///
  /// In pt, this message translates to:
  /// **'Recomprimir'**
  String get recompressStart;

  /// No description provided for @recompressAgain.
  ///
  /// In pt, this message translates to:
  /// **'Rodar de novo'**
  String get recompressAgain;

  /// No description provided for @recompressConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Recomprimir as imagens antigas?'**
  String get recompressConfirmTitle;

  /// No description provided for @recompressConfirmMessage.
  ///
  /// In pt, this message translates to:
  /// **'O servidor percorre o Storage e regrava menores as imagens grandes, no mesmo endereço. Pode levar alguns minutos.'**
  String get recompressConfirmMessage;

  /// No description provided for @athleteRecentMatches.
  ///
  /// In pt, this message translates to:
  /// **'Últimas partidas'**
  String get athleteRecentMatches;

  /// No description provided for @athleteChartTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Contra {opponent}: {goals} gols, {assists} assist.'**
  String athleteChartTooltip(String opponent, int goals, int assists);

  /// No description provided for @athleteAwardsTitle.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Craque da partida · 1 vez} other{Craque da partida · {count} vezes}}'**
  String athleteAwardsTitle(int count);

  /// No description provided for @athleteAwardLabel.
  ///
  /// In pt, this message translates to:
  /// **'Craque da partida'**
  String get athleteAwardLabel;

  /// No description provided for @athleteHistory.
  ///
  /// In pt, this message translates to:
  /// **'Histórico'**
  String get athleteHistory;

  /// No description provided for @athleteHistorySeason.
  ///
  /// In pt, this message translates to:
  /// **'Temporada {season} · {team}'**
  String athleteHistorySeason(String season, String team);

  /// No description provided for @athleteHistoryStats.
  ///
  /// In pt, this message translates to:
  /// **'{goals} gols · {assists} assist. · {awards, plural, =0{nenhum troféu} =1{1 troféu} other{{awards} troféus}}'**
  String athleteHistoryStats(int goals, int assists, int awards);

  /// No description provided for @athleteStatsUnassigned.
  ///
  /// In pt, this message translates to:
  /// **'Sem competição'**
  String get athleteStatsUnassigned;

  /// No description provided for @athleteStatsUnassignedHint.
  ///
  /// In pt, this message translates to:
  /// **'Registrados antes das competições'**
  String get athleteStatsUnassignedHint;

  /// No description provided for @athleteUnassignedSummary.
  ///
  /// In pt, this message translates to:
  /// **'{goals, plural, =1{1 gol} other{{goals} gols}} e {assists, plural, =1{1 assistência} other{{assists} assistências}} sem competição'**
  String athleteUnassignedSummary(int goals, int assists);

  /// No description provided for @athleteAssign.
  ///
  /// In pt, this message translates to:
  /// **'Atribuir'**
  String get athleteAssign;

  /// No description provided for @athleteAssignTitle.
  ///
  /// In pt, this message translates to:
  /// **'Atribuir os números sem competição'**
  String get athleteAssignTitle;

  /// No description provided for @athleteAssignNoEnrollment.
  ///
  /// In pt, this message translates to:
  /// **'O atleta não está inscrito em competição. Para atribuir a uma, inscreva-o pelo troféu no \"Elenco geral\".'**
  String get athleteAssignNoEnrollment;

  /// No description provided for @partnerNewsLimitTitle.
  ///
  /// In pt, this message translates to:
  /// **'Limite de notícias de hoje'**
  String get partnerNewsLimitTitle;

  /// No description provided for @partnerNewsLimitMessage.
  ///
  /// In pt, this message translates to:
  /// **'{limit, plural, =1{Você já publicou a notícia de hoje.} other{Você já publicou as {limit} notícias de hoje.}} Enviar esta para o admin aprovar?'**
  String partnerNewsLimitMessage(int limit);

  /// No description provided for @partnerNewsSendForApproval.
  ///
  /// In pt, this message translates to:
  /// **'Enviar para aprovação'**
  String get partnerNewsSendForApproval;

  /// No description provided for @partnerNewsSentForApproval.
  ///
  /// In pt, this message translates to:
  /// **'Notícia enviada para o admin aprovar.'**
  String get partnerNewsSentForApproval;

  /// No description provided for @partnerUsageNews.
  ///
  /// In pt, this message translates to:
  /// **'{used} de {limit} notícias hoje'**
  String partnerUsageNews(int used, int limit);

  /// No description provided for @partnerLimitNews.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 notícia por dia} other{{count} notícias por dia}}'**
  String partnerLimitNews(int count);

  /// No description provided for @partnerPendingNewsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando o admin'**
  String get partnerPendingNewsTitle;

  /// No description provided for @partnerPendingNewsWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Esperando aprovação'**
  String get partnerPendingNewsWaiting;

  /// No description provided for @partnerPendingNewsRejected.
  ///
  /// In pt, this message translates to:
  /// **'Não aprovada'**
  String get partnerPendingNewsRejected;

  /// No description provided for @partnerPendingNewsDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Notícia apagada.'**
  String get partnerPendingNewsDeleted;

  /// No description provided for @partnerTabNews.
  ///
  /// In pt, this message translates to:
  /// **'Notícias'**
  String get partnerTabNews;

  /// No description provided for @partnerPanelEmptyNews.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma notícia esperando aprovação.'**
  String get partnerPanelEmptyNews;

  /// No description provided for @partnerNewsPublish.
  ///
  /// In pt, this message translates to:
  /// **'Publicar'**
  String get partnerNewsPublish;

  /// No description provided for @partnerNewsApproved.
  ///
  /// In pt, this message translates to:
  /// **'Notícia publicada no feed.'**
  String get partnerNewsApproved;

  /// No description provided for @partnerNewsRejected.
  ///
  /// In pt, this message translates to:
  /// **'Notícia rejeitada.'**
  String get partnerNewsRejected;

  /// No description provided for @partnerNewsRejectTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rejeitar a notícia?'**
  String get partnerNewsRejectTitle;

  /// No description provided for @partnerNewsPerDayLabel.
  ///
  /// In pt, this message translates to:
  /// **'Notícias por dia (as demais passam por você)'**
  String get partnerNewsPerDayLabel;

  /// No description provided for @pushActionPartnerNews.
  ///
  /// In pt, this message translates to:
  /// **'Notícia de parceiro para aprovar'**
  String get pushActionPartnerNews;

  /// No description provided for @pushActionPartnerNewsHint.
  ///
  /// In pt, this message translates to:
  /// **'Para os admins · parceiro passou do limite de notícias do dia'**
  String get pushActionPartnerNewsHint;

  /// No description provided for @pushActionPartnerNewsAnswer.
  ///
  /// In pt, this message translates to:
  /// **'Resposta da notícia do parceiro'**
  String get pushActionPartnerNewsAnswer;

  /// No description provided for @pushActionPartnerNewsAnswerHint.
  ///
  /// In pt, this message translates to:
  /// **'Para o parceiro · notícia publicada ou rejeitada'**
  String get pushActionPartnerNewsAnswerHint;

  /// No description provided for @partnerClaimTitle.
  ///
  /// In pt, this message translates to:
  /// **'Algum destes destaques é seu?'**
  String get partnerClaimTitle;

  /// No description provided for @partnerClaimHint.
  ///
  /// In pt, this message translates to:
  /// **'São destaques sem dono no app. Marque os seus: o admin confirma e eles passam a ser seus, na sua região.'**
  String get partnerClaimHint;

  /// No description provided for @partnerClaimPending.
  ///
  /// In pt, this message translates to:
  /// **'Vínculo pedido · aguardando o admin'**
  String get partnerClaimPending;

  /// No description provided for @partnerUnlinkedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Destaques sem dono'**
  String get partnerUnlinkedTitle;

  /// No description provided for @partnerLinkRequested.
  ///
  /// In pt, this message translates to:
  /// **'Pedido de vínculo enviado ao admin.'**
  String get partnerLinkRequested;

  /// No description provided for @partnerLinked.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhum destaque vinculado (já tinham dono).} =1{1 destaque vinculado.} other{{count} destaques vinculados.}}'**
  String partnerLinked(int count);

  /// No description provided for @partnerLinksCleared.
  ///
  /// In pt, this message translates to:
  /// **'Pedido de vínculo recusado.'**
  String get partnerLinksCleared;

  /// No description provided for @partnerLinkTitle.
  ///
  /// In pt, this message translates to:
  /// **'Vincular os destaques a {name}?'**
  String partnerLinkTitle(String name);

  /// No description provided for @partnerLinkMessage.
  ///
  /// In pt, this message translates to:
  /// **'Eles passam a ser do parceiro, só na região {region}, e contam no limite dele (o limite sobe se faltar vaga). Links compartilhados antigos desses destaques deixam de abrir.'**
  String partnerLinkMessage(String region);

  /// No description provided for @partnerLinkConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Vincular'**
  String get partnerLinkConfirm;

  /// No description provided for @partnerLinkRefuse.
  ///
  /// In pt, this message translates to:
  /// **'Recusar'**
  String get partnerLinkRefuse;

  /// No description provided for @partnerClaimedList.
  ///
  /// In pt, this message translates to:
  /// **'Pediu vínculo: {titles}'**
  String partnerClaimedList(String titles);

  /// No description provided for @partnerClaimedCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Pediu vínculo de 1 destaque} other{Pediu vínculo de {count} destaques}}'**
  String partnerClaimedCount(int count);

  /// No description provided for @partnerClaimOnApprove.
  ///
  /// In pt, this message translates to:
  /// **'Aprovar também vincula.'**
  String get partnerClaimOnApprove;

  /// No description provided for @partnerClaimActiveHint.
  ///
  /// In pt, this message translates to:
  /// **'Confirme se os destaques são mesmo dele.'**
  String get partnerClaimActiveHint;

  /// No description provided for @partnerMenu.
  ///
  /// In pt, this message translates to:
  /// **'Sou parceiro'**
  String get partnerMenu;

  /// No description provided for @partnerMenuApproved.
  ///
  /// In pt, this message translates to:
  /// **'Área do parceiro'**
  String get partnerMenuApproved;

  /// No description provided for @partnerRequestTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sou parceiro'**
  String get partnerRequestTitle;

  /// No description provided for @partnerRequestIntro.
  ///
  /// In pt, this message translates to:
  /// **'Tem uma página, loja ou veículo de esporte na região? Peça para ser parceiro e publique notícias, destaques e publicidade no app.'**
  String get partnerRequestIntro;

  /// No description provided for @partnerNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome do parceiro (página, loja, veículo)'**
  String get partnerNameLabel;

  /// No description provided for @partnerNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome (mínimo de 3 letras)'**
  String get partnerNameRequired;

  /// No description provided for @partnerContactInfo.
  ///
  /// In pt, this message translates to:
  /// **'Só o admin vê o seu WhatsApp, para combinar a parceria.'**
  String get partnerContactInfo;

  /// No description provided for @partnerRequestSubmit.
  ///
  /// In pt, this message translates to:
  /// **'Enviar pedido'**
  String get partnerRequestSubmit;

  /// No description provided for @partnerRequestSent.
  ///
  /// In pt, this message translates to:
  /// **'Pedido enviado! O admin vai analisar.'**
  String get partnerRequestSent;

  /// No description provided for @partnerRequestCancelled.
  ///
  /// In pt, this message translates to:
  /// **'Pedido cancelado.'**
  String get partnerRequestCancelled;

  /// No description provided for @partnerPendingInfo.
  ///
  /// In pt, this message translates to:
  /// **'Seu pedido está com o admin. Você recebe um aviso quando ele responder.'**
  String get partnerPendingInfo;

  /// No description provided for @partnerRejectedInfo.
  ///
  /// In pt, this message translates to:
  /// **'O admin não aprovou o pedido. Você pode corrigir e enviar de novo.'**
  String get partnerRejectedInfo;

  /// No description provided for @partnerRemovedInfo.
  ///
  /// In pt, this message translates to:
  /// **'O admin encerrou a sua parceria. Você pode pedir de novo.'**
  String get partnerRemovedInfo;

  /// No description provided for @partnerResubmit.
  ///
  /// In pt, this message translates to:
  /// **'Enviar de novo'**
  String get partnerResubmit;

  /// No description provided for @partnerEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar pedido'**
  String get partnerEdit;

  /// No description provided for @partnerCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar pedido'**
  String get partnerCancel;

  /// No description provided for @partnerCancelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar o pedido?'**
  String get partnerCancelTitle;

  /// No description provided for @partnerCancelMessage.
  ///
  /// In pt, this message translates to:
  /// **'O pedido de {name} será apagado.'**
  String partnerCancelMessage(String name);

  /// No description provided for @partnerLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os pedidos de parceiro.'**
  String get partnerLoadError;

  /// No description provided for @partnerApprovedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Parceiro em {region}'**
  String partnerApprovedTitle(String region);

  /// No description provided for @partnerCanPublish.
  ///
  /// In pt, this message translates to:
  /// **'Você pode publicar'**
  String get partnerCanPublish;

  /// No description provided for @partnerNothingAllowed.
  ///
  /// In pt, this message translates to:
  /// **'No momento o admin não liberou publicações para você.'**
  String get partnerNothingAllowed;

  /// No description provided for @partnerNothingAllowedShort.
  ///
  /// In pt, this message translates to:
  /// **'Nada liberado'**
  String get partnerNothingAllowedShort;

  /// No description provided for @partnerNewsDetail.
  ///
  /// In pt, this message translates to:
  /// **'Notícias no feed de {region}'**
  String partnerNewsDetail(String region);

  /// No description provided for @partnerLimitHighlights.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 destaque} other{{count} destaques}}'**
  String partnerLimitHighlights(int count);

  /// No description provided for @partnerLimitAds.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 publicidade por dia} other{{count} publicidades por dia}}'**
  String partnerLimitAds(int count);

  /// No description provided for @partnerUsageHighlights.
  ///
  /// In pt, this message translates to:
  /// **'{used} de {limit} destaques em uso'**
  String partnerUsageHighlights(int used, int limit);

  /// No description provided for @partnerUsageAds.
  ///
  /// In pt, this message translates to:
  /// **'{used} de {limit} publicidades hoje'**
  String partnerUsageAds(int used, int limit);

  /// No description provided for @partnerMyHighlights.
  ///
  /// In pt, this message translates to:
  /// **'Meus destaques'**
  String get partnerMyHighlights;

  /// No description provided for @partnerNoHighlights.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não publicou destaques.'**
  String get partnerNoHighlights;

  /// No description provided for @partnerHighlightHidden.
  ///
  /// In pt, this message translates to:
  /// **'Oculto'**
  String get partnerHighlightHidden;

  /// No description provided for @highlightHiddenOwnerHint.
  ///
  /// In pt, this message translates to:
  /// **'Oculto: só você vê. Ative \"Exibir no carrossel\" para publicar.'**
  String get highlightHiddenOwnerHint;

  /// No description provided for @partnerHighlightDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Apagar o destaque {title}?'**
  String partnerHighlightDeleteTitle(String title);

  /// No description provided for @partnerHighlightDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Destaque apagado.'**
  String get partnerHighlightDeleted;

  /// No description provided for @newsHiddenBadge.
  ///
  /// In pt, this message translates to:
  /// **'Oculta'**
  String get newsHiddenBadge;

  /// No description provided for @partnerMyNewsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Minhas publicações'**
  String get partnerMyNewsTitle;

  /// No description provided for @partnerMyNewsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma publicação ainda.'**
  String get partnerMyNewsEmpty;

  /// No description provided for @partnerNewsKindNews.
  ///
  /// In pt, this message translates to:
  /// **'Notícia'**
  String get partnerNewsKindNews;

  /// No description provided for @partnerNewsKindAd.
  ///
  /// In pt, this message translates to:
  /// **'Publicidade'**
  String get partnerNewsKindAd;

  /// No description provided for @partnerNewsDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Apagar a publicação {title}?'**
  String partnerNewsDeleteTitle(String title);

  /// No description provided for @partnerNewsDeleteMessage.
  ///
  /// In pt, this message translates to:
  /// **'Ela some do app. A vaga do dia já usada não volta.'**
  String get partnerNewsDeleteMessage;

  /// No description provided for @partnerNewsDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Publicação apagada.'**
  String get partnerNewsDeleted;

  /// No description provided for @partnerHighlightLimit.
  ///
  /// In pt, this message translates to:
  /// **'Você já usa todos os seus destaques. Apague um para publicar outro.'**
  String get partnerHighlightLimit;

  /// No description provided for @partnerAdLimit.
  ///
  /// In pt, this message translates to:
  /// **'Você já publicou a publicidade de hoje.'**
  String get partnerAdLimit;

  /// No description provided for @partnerPanelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Parceiros'**
  String get partnerPanelTitle;

  /// No description provided for @partnerTabActive.
  ///
  /// In pt, this message translates to:
  /// **'Ativos'**
  String get partnerTabActive;

  /// No description provided for @partnerPanelEmptyPending.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum pedido de parceiro pendente.'**
  String get partnerPanelEmptyPending;

  /// No description provided for @partnerPanelEmptyActive.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum parceiro ativo.'**
  String get partnerPanelEmptyActive;

  /// No description provided for @partnerPanelEmptyAnswered.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum pedido respondido.'**
  String get partnerPanelEmptyAnswered;

  /// No description provided for @partnerApproveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aprovar {name}?'**
  String partnerApproveTitle(String name);

  /// No description provided for @partnerApproveMessage.
  ///
  /// In pt, this message translates to:
  /// **'Vai publicar em {region}: 3 notícias por dia (as demais passam por você), até 2 destaques e 1 publicidade por dia. Você ajusta depois em Permissões.'**
  String partnerApproveMessage(String region);

  /// No description provided for @partnerApproved.
  ///
  /// In pt, this message translates to:
  /// **'{name} agora é parceiro.'**
  String partnerApproved(String name);

  /// No description provided for @partnerRejectTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rejeitar {name}?'**
  String partnerRejectTitle(String name);

  /// No description provided for @partnerRevoke.
  ///
  /// In pt, this message translates to:
  /// **'Remover parceiro'**
  String get partnerRevoke;

  /// No description provided for @partnerRevokeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Remover {name} dos parceiros?'**
  String partnerRevokeTitle(String name);

  /// No description provided for @partnerRevoked.
  ///
  /// In pt, this message translates to:
  /// **'Parceria encerrada.'**
  String get partnerRevoked;

  /// No description provided for @partnerRequestedBy.
  ///
  /// In pt, this message translates to:
  /// **'Pedido de {name}'**
  String partnerRequestedBy(String name);

  /// No description provided for @partnerPermissions.
  ///
  /// In pt, this message translates to:
  /// **'Permissões'**
  String get partnerPermissions;

  /// No description provided for @partnerPermNews.
  ///
  /// In pt, this message translates to:
  /// **'Notícias'**
  String get partnerPermNews;

  /// No description provided for @partnerPermHighlights.
  ///
  /// In pt, this message translates to:
  /// **'Destaques'**
  String get partnerPermHighlights;

  /// No description provided for @partnerPermAds.
  ///
  /// In pt, this message translates to:
  /// **'Publicidade'**
  String get partnerPermAds;

  /// No description provided for @partnerHighlightLimitLabel.
  ///
  /// In pt, this message translates to:
  /// **'Destaques ao mesmo tempo'**
  String get partnerHighlightLimitLabel;

  /// No description provided for @partnerAdsPerDayLabel.
  ///
  /// In pt, this message translates to:
  /// **'Publicidades por dia'**
  String get partnerAdsPerDayLabel;

  /// No description provided for @partnerPermissionsSaved.
  ///
  /// In pt, this message translates to:
  /// **'Permissões salvas.'**
  String get partnerPermissionsSaved;

  /// No description provided for @standingsAutomaticLegend.
  ///
  /// In pt, this message translates to:
  /// **'Atualizada sozinha ao fim de cada partida. Desempate: {criteria}.'**
  String standingsAutomaticLegend(String criteria);

  /// No description provided for @standingsCriterionWins.
  ///
  /// In pt, this message translates to:
  /// **'vitórias'**
  String get standingsCriterionWins;

  /// No description provided for @standingsCriterionGoalDifference.
  ///
  /// In pt, this message translates to:
  /// **'saldo de gols'**
  String get standingsCriterionGoalDifference;

  /// No description provided for @standingsCriterionGoalsFor.
  ///
  /// In pt, this message translates to:
  /// **'gols pró'**
  String get standingsCriterionGoalsFor;

  /// No description provided for @standingsCriterionHeadToHead.
  ///
  /// In pt, this message translates to:
  /// **'confronto direto'**
  String get standingsCriterionHeadToHead;

  /// No description provided for @standingsCriterionFewestGoalsAgainst.
  ///
  /// In pt, this message translates to:
  /// **'menos gols sofridos'**
  String get standingsCriterionFewestGoalsAgainst;

  /// No description provided for @championshipTiebreakTitle.
  ///
  /// In pt, this message translates to:
  /// **'Desempate'**
  String get championshipTiebreakTitle;

  /// No description provided for @championshipTiebreakHint.
  ///
  /// In pt, this message translates to:
  /// **'Depois dos pontos, nesta ordem. Arraste para reordenar e desmarque o que não vale.'**
  String get championshipTiebreakHint;

  /// No description provided for @championshipTiebreakReset.
  ///
  /// In pt, this message translates to:
  /// **'Usar o padrão'**
  String get championshipTiebreakReset;

  /// No description provided for @championshipRecomputeTables.
  ///
  /// In pt, this message translates to:
  /// **'Recalcular tabelas'**
  String get championshipRecomputeTables;

  /// No description provided for @championshipRecomputeRequested.
  ///
  /// In pt, this message translates to:
  /// **'Recálculo pedido: as tabelas atualizam em instantes.'**
  String get championshipRecomputeRequested;

  /// No description provided for @achievementCategoryPredictions.
  ///
  /// In pt, this message translates to:
  /// **'Bolão'**
  String get achievementCategoryPredictions;

  /// No description provided for @achievementMetricPredictions.
  ///
  /// In pt, this message translates to:
  /// **'Palpites pontuados'**
  String get achievementMetricPredictions;

  /// No description provided for @achievementMetricExactPredictions.
  ///
  /// In pt, this message translates to:
  /// **'Placares exatos'**
  String get achievementMetricExactPredictions;

  /// No description provided for @drawerPredictions.
  ///
  /// In pt, this message translates to:
  /// **'Bolão'**
  String get drawerPredictions;

  /// No description provided for @predictionAction.
  ///
  /// In pt, this message translates to:
  /// **'Palpitar'**
  String get predictionAction;

  /// No description provided for @predictionSheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu palpite'**
  String get predictionSheetTitle;

  /// No description provided for @predictionRules.
  ///
  /// In pt, this message translates to:
  /// **'Placar exato: {exact} pts · vencedor e saldo: {diff} · vencedor e gols de um time: {winnerGoals} · vencedor: {winner} · gols de um time: {oneTeam}'**
  String predictionRules(
      int exact, int diff, int winnerGoals, int winner, int oneTeam);

  /// No description provided for @predictionDeadline.
  ///
  /// In pt, this message translates to:
  /// **'Vale até o início da partida.'**
  String get predictionDeadline;

  /// No description provided for @predictionSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar palpite'**
  String get predictionSave;

  /// No description provided for @predictionSaved.
  ///
  /// In pt, this message translates to:
  /// **'Palpite salvo!'**
  String get predictionSaved;

  /// No description provided for @predictionClosed.
  ///
  /// In pt, this message translates to:
  /// **'Palpites encerrados: a partida já começou.'**
  String get predictionClosed;

  /// No description provided for @predictionLoginRequired.
  ///
  /// In pt, this message translates to:
  /// **'Entre na sua conta para palpitar.'**
  String get predictionLoginRequired;

  /// No description provided for @predictionLogin.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get predictionLogin;

  /// No description provided for @predictionSectionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Palpite'**
  String get predictionSectionTitle;

  /// No description provided for @predictionNone.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não palpitou nesta partida.'**
  String get predictionNone;

  /// No description provided for @predictionMissed.
  ///
  /// In pt, this message translates to:
  /// **'Você não palpitou nesta partida.'**
  String get predictionMissed;

  /// No description provided for @predictionEdit.
  ///
  /// In pt, this message translates to:
  /// **'Alterar palpite'**
  String get predictionEdit;

  /// No description provided for @predictionLocked.
  ///
  /// In pt, this message translates to:
  /// **'Travado: a partida começou.'**
  String get predictionLocked;

  /// No description provided for @predictionPending.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando a pontuação.'**
  String get predictionPending;

  /// No description provided for @predictionPoints.
  ///
  /// In pt, this message translates to:
  /// **'+{points} pts'**
  String predictionPoints(int points);

  /// No description provided for @predictionExact.
  ///
  /// In pt, this message translates to:
  /// **'Placar exato!'**
  String get predictionExact;

  /// No description provided for @predictionMiss.
  ///
  /// In pt, this message translates to:
  /// **'Não pontuou desta vez.'**
  String get predictionMiss;

  /// No description provided for @predictionTierWinnerDiff.
  ///
  /// In pt, this message translates to:
  /// **'Acertou o vencedor e o saldo!'**
  String get predictionTierWinnerDiff;

  /// No description provided for @predictionTierWinnerGoals.
  ///
  /// In pt, this message translates to:
  /// **'Acertou o vencedor e os gols de um time!'**
  String get predictionTierWinnerGoals;

  /// No description provided for @predictionTierWinner.
  ///
  /// In pt, this message translates to:
  /// **'Acertou o vencedor!'**
  String get predictionTierWinner;

  /// No description provided for @predictionTierOneTeam.
  ///
  /// In pt, this message translates to:
  /// **'Acertou os gols de um time.'**
  String get predictionTierOneTeam;

  /// No description provided for @predictionLate.
  ///
  /// In pt, this message translates to:
  /// **'Feito depois do prazo: não vale pontos.'**
  String get predictionLate;

  /// No description provided for @predictionCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Ninguém palpitou} =1{1 palpite nesta partida} other{{count} palpites nesta partida}}'**
  String predictionCount(int count);

  /// No description provided for @predictionRankingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bolão'**
  String get predictionRankingTitle;

  /// No description provided for @predictionHubHeroTitle.
  ///
  /// In pt, this message translates to:
  /// **'SEU BOLÃO'**
  String get predictionHubHeroTitle;

  /// No description provided for @predictionHubStatPoints.
  ///
  /// In pt, this message translates to:
  /// **'pts'**
  String get predictionHubStatPoints;

  /// No description provided for @predictionHubStatExact.
  ///
  /// In pt, this message translates to:
  /// **'exatos'**
  String get predictionHubStatExact;

  /// No description provided for @predictionHubStatPicks.
  ///
  /// In pt, this message translates to:
  /// **'palpites'**
  String get predictionHubStatPicks;

  /// No description provided for @predictionHubPlace.
  ///
  /// In pt, this message translates to:
  /// **'lugar em {region}'**
  String predictionHubPlace(String region);

  /// No description provided for @predictionHubChase.
  ///
  /// In pt, this message translates to:
  /// **'Faltam {points} pts para passar {name}'**
  String predictionHubChase(int points, String name);

  /// No description provided for @predictionHubLeader.
  ///
  /// In pt, this message translates to:
  /// **'Você lidera o bolão!'**
  String get predictionHubLeader;

  /// No description provided for @predictionHubNoPoints.
  ///
  /// In pt, this message translates to:
  /// **'Palpite nos jogos e dispute com a sua região!'**
  String get predictionHubNoPoints;

  /// No description provided for @predictionHubGuest.
  ///
  /// In pt, this message translates to:
  /// **'Entre para palpitar e disputar o ranking da sua região.'**
  String get predictionHubGuest;

  /// No description provided for @predictionHubSignIn.
  ///
  /// In pt, this message translates to:
  /// **'ENTRAR'**
  String get predictionHubSignIn;

  /// No description provided for @predictionHubHowTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como pontua'**
  String get predictionHubHowTitle;

  /// No description provided for @predictionHubExact.
  ///
  /// In pt, this message translates to:
  /// **'Exato'**
  String get predictionHubExact;

  /// No description provided for @predictionHubWinnerDiff.
  ///
  /// In pt, this message translates to:
  /// **'Vencedor e saldo'**
  String get predictionHubWinnerDiff;

  /// No description provided for @predictionHubWinnerGoals.
  ///
  /// In pt, this message translates to:
  /// **'Vencedor e gols de um time'**
  String get predictionHubWinnerGoals;

  /// No description provided for @predictionHubWinner.
  ///
  /// In pt, this message translates to:
  /// **'Vencedor'**
  String get predictionHubWinner;

  /// No description provided for @predictionHubOneTeam.
  ///
  /// In pt, this message translates to:
  /// **'Gols de um time'**
  String get predictionHubOneTeam;

  /// No description provided for @predictionHubTabPlay.
  ///
  /// In pt, this message translates to:
  /// **'Palpitar'**
  String get predictionHubTabPlay;

  /// No description provided for @predictionHubTabRanking.
  ///
  /// In pt, this message translates to:
  /// **'Ranking'**
  String get predictionHubTabRanking;

  /// No description provided for @predictionHubUpcoming.
  ///
  /// In pt, this message translates to:
  /// **'Próximos jogos'**
  String get predictionHubUpcoming;

  /// No description provided for @predictionHubNoUpcoming.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum jogo aberto para palpite na região agora.'**
  String get predictionHubNoUpcoming;

  /// No description provided for @predictionHubClosesIn.
  ///
  /// In pt, this message translates to:
  /// **'Fecha em {time}'**
  String predictionHubClosesIn(String time);

  /// No description provided for @predictionHubPredict.
  ///
  /// In pt, this message translates to:
  /// **'PALPITAR'**
  String get predictionHubPredict;

  /// No description provided for @predictionHubYourPick.
  ///
  /// In pt, this message translates to:
  /// **'Seu palpite'**
  String get predictionHubYourPick;

  /// No description provided for @predictionHubChange.
  ///
  /// In pt, this message translates to:
  /// **'Alterar'**
  String get predictionHubChange;

  /// No description provided for @predictionHubLive.
  ///
  /// In pt, this message translates to:
  /// **'AO VIVO'**
  String get predictionHubLive;

  /// No description provided for @predictionHubHalfTime.
  ///
  /// In pt, this message translates to:
  /// **'INTERVALO'**
  String get predictionHubHalfTime;

  /// No description provided for @predictionHubWaiting.
  ///
  /// In pt, this message translates to:
  /// **'AGUARDANDO'**
  String get predictionHubWaiting;

  /// No description provided for @predictionHubClosed.
  ///
  /// In pt, this message translates to:
  /// **'Palpites encerrados'**
  String get predictionHubClosed;

  /// No description provided for @predictionHubRecent.
  ///
  /// In pt, this message translates to:
  /// **'Seus últimos palpites'**
  String get predictionHubRecent;

  /// No description provided for @predictionHubRecentEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Os seus palpites dos jogos encerrados aparecem aqui.'**
  String get predictionHubRecentEmpty;

  /// No description provided for @predictionHubPending.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando apuração'**
  String get predictionHubPending;

  /// No description provided for @predictionHubExactChip.
  ///
  /// In pt, this message translates to:
  /// **'Exato'**
  String get predictionHubExactChip;

  /// No description provided for @predictionHubWinnerDiffChip.
  ///
  /// In pt, this message translates to:
  /// **'Saldo'**
  String get predictionHubWinnerDiffChip;

  /// No description provided for @predictionHubWinnerGoalsChip.
  ///
  /// In pt, this message translates to:
  /// **'Vencedor + gols'**
  String get predictionHubWinnerGoalsChip;

  /// No description provided for @predictionHubWinnerChip.
  ///
  /// In pt, this message translates to:
  /// **'Vencedor'**
  String get predictionHubWinnerChip;

  /// No description provided for @predictionHubOneTeamChip.
  ///
  /// In pt, this message translates to:
  /// **'Gols de um time'**
  String get predictionHubOneTeamChip;

  /// No description provided for @predictionHubYouSaid.
  ///
  /// In pt, this message translates to:
  /// **'Você: {home} × {away}'**
  String predictionHubYouSaid(int home, int away);

  /// No description provided for @predictionHubHitRate.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% de aproveitamento'**
  String predictionHubHitRate(int percent);

  /// No description provided for @predictionHubChallenge.
  ///
  /// In pt, this message translates to:
  /// **'Desafiar amigos'**
  String get predictionHubChallenge;

  /// No description provided for @predictionHubChallengeText.
  ///
  /// In pt, this message translates to:
  /// **'Tô em {position}º no bolão do Arena Football em {region}! Vem palpitar e tenta me passar ⚽\n{link}'**
  String predictionHubChallengeText(int position, String region, String link);

  /// No description provided for @predictionHubChallengeTextNoRank.
  ///
  /// In pt, this message translates to:
  /// **'Vem palpitar comigo no bolão do Arena Football em {region}! ⚽\n{link}'**
  String predictionHubChallengeTextNoRank(String region, String link);

  /// No description provided for @predictionHubPredictors.
  ///
  /// In pt, this message translates to:
  /// **'Palpiteiros'**
  String get predictionHubPredictors;

  /// No description provided for @predictionRankingEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém pontuou ainda nesta região. Palpite nas próximas partidas!'**
  String get predictionRankingEmpty;

  /// No description provided for @predictionRankingError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar o ranking do bolão.'**
  String get predictionRankingError;

  /// No description provided for @predictionRankingYou.
  ///
  /// In pt, this message translates to:
  /// **'Sua posição'**
  String get predictionRankingYou;

  /// No description provided for @predictionRankingNotRanked.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não pontuou. Palpite nas partidas!'**
  String get predictionRankingNotRanked;

  /// No description provided for @predictionRankingPoints.
  ///
  /// In pt, this message translates to:
  /// **'{points} pts'**
  String predictionRankingPoints(int points);

  /// No description provided for @predictionRankingStats.
  ///
  /// In pt, this message translates to:
  /// **'{exact} exatos · {count} palpites'**
  String predictionRankingStats(int exact, int count);

  /// No description provided for @drawerFanSection.
  ///
  /// In pt, this message translates to:
  /// **'Torcida'**
  String get drawerFanSection;

  /// No description provided for @drawerOnFieldSection.
  ///
  /// In pt, this message translates to:
  /// **'Em campo'**
  String get drawerOnFieldSection;

  /// No description provided for @drawerPlayerHint.
  ///
  /// In pt, this message translates to:
  /// **'Peça para jogar num time'**
  String get drawerPlayerHint;

  /// No description provided for @drawerPlayerHintApproved.
  ///
  /// In pt, this message translates to:
  /// **'Seu perfil e seus números'**
  String get drawerPlayerHintApproved;

  /// No description provided for @drawerOwnerHint.
  ///
  /// In pt, this message translates to:
  /// **'Cadastre e gerencie seu time'**
  String get drawerOwnerHint;

  /// No description provided for @drawerOwnerHintApproved.
  ///
  /// In pt, this message translates to:
  /// **'Elenco, pedidos e escudo'**
  String get drawerOwnerHintApproved;

  /// No description provided for @drawerPartnerHint.
  ///
  /// In pt, this message translates to:
  /// **'Publique na sua região'**
  String get drawerPartnerHint;

  /// No description provided for @drawerPartnerHintApproved.
  ///
  /// In pt, this message translates to:
  /// **'Suas publicações e vagas'**
  String get drawerPartnerHintApproved;

  /// No description provided for @drawerOrganizerHint.
  ///
  /// In pt, this message translates to:
  /// **'Monte o seu campeonato'**
  String get drawerOrganizerHint;

  /// No description provided for @pushActionAchievement.
  ///
  /// In pt, this message translates to:
  /// **'Conquista desbloqueada'**
  String get pushActionAchievement;

  /// No description provided for @pushActionAchievementHint.
  ///
  /// In pt, this message translates to:
  /// **'Para quem ganhou · medalha e XP'**
  String get pushActionAchievementHint;

  /// No description provided for @pushActionAlbumPack.
  ///
  /// In pt, this message translates to:
  /// **'Pacotinho liberado'**
  String get pushActionAlbumPack;

  /// No description provided for @pushActionAlbumPackHint.
  ///
  /// In pt, this message translates to:
  /// **'Para quem coleciona · 24 h depois do último pacote'**
  String get pushActionAlbumPackHint;

  /// No description provided for @achievementUnlockedTitle.
  ///
  /// In pt, this message translates to:
  /// **'CONQUISTA DESBLOQUEADA!'**
  String get achievementUnlockedTitle;

  /// No description provided for @achievementSeeAll.
  ///
  /// In pt, this message translates to:
  /// **'Ver conquistas'**
  String get achievementSeeAll;

  /// No description provided for @achievementCelebrationClose.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get achievementCelebrationClose;

  /// No description provided for @matchClockFirstHalf.
  ///
  /// In pt, this message translates to:
  /// **'1º TEMPO'**
  String get matchClockFirstHalf;

  /// No description provided for @matchClockSecondHalf.
  ///
  /// In pt, this message translates to:
  /// **'2º TEMPO'**
  String get matchClockSecondHalf;

  /// No description provided for @matchClockHalfTime.
  ///
  /// In pt, this message translates to:
  /// **'INTERVALO'**
  String get matchClockHalfTime;

  /// No description provided for @matchHalfTime.
  ///
  /// In pt, this message translates to:
  /// **'Intervalo'**
  String get matchHalfTime;

  /// No description provided for @matchStartSecondHalf.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar 2º tempo'**
  String get matchStartSecondHalf;

  /// No description provided for @voteCallBadge.
  ///
  /// In pt, this message translates to:
  /// **'VOTE NO CRAQUE'**
  String get voteCallBadge;

  /// No description provided for @voteCallClosedBadge.
  ///
  /// In pt, this message translates to:
  /// **'VOTAÇÃO ENCERRADA'**
  String get voteCallClosedBadge;

  /// No description provided for @voteCallAction.
  ///
  /// In pt, this message translates to:
  /// **'Votar agora'**
  String get voteCallAction;

  /// No description provided for @voteCallResult.
  ///
  /// In pt, this message translates to:
  /// **'Ver resultado'**
  String get voteCallResult;

  /// No description provided for @voteClosedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Resultado disponível'**
  String get voteClosedTitle;

  /// No description provided for @voteClosedText.
  ///
  /// In pt, this message translates to:
  /// **'Confira quem foi eleito o craque de {home} × {away}.'**
  String voteClosedText(String home, String away);

  /// No description provided for @voteClosedBestPlayer.
  ///
  /// In pt, this message translates to:
  /// **'CRAQUE DA PARTIDA'**
  String get voteClosedBestPlayer;

  /// No description provided for @voteClosedVotes.
  ///
  /// In pt, this message translates to:
  /// **'{votes} votos · {percent}%'**
  String voteClosedVotes(int votes, int percent);

  /// No description provided for @voteClosedNoWinner.
  ///
  /// In pt, this message translates to:
  /// **'Sem craque eleito'**
  String get voteClosedNoWinner;

  /// No description provided for @voteClosedNoWinnerText.
  ///
  /// In pt, this message translates to:
  /// **'A votação não atingiu o mínimo de votos para eleger o craque.'**
  String get voteClosedNoWinnerText;

  /// No description provided for @resultCardFullTime.
  ///
  /// In pt, this message translates to:
  /// **'FIM DE JOGO'**
  String get resultCardFullTime;

  /// No description provided for @resultCardFriendly.
  ///
  /// In pt, this message translates to:
  /// **'Amistoso'**
  String get resultCardFriendly;

  /// No description provided for @resultCardSeeMatch.
  ///
  /// In pt, this message translates to:
  /// **'Ver partida'**
  String get resultCardSeeMatch;

  /// No description provided for @athleteStatsFriendly.
  ///
  /// In pt, this message translates to:
  /// **'Amistosos'**
  String get athleteStatsFriendly;

  /// No description provided for @athleteStatsFriendlyHint.
  ///
  /// In pt, this message translates to:
  /// **'Ajusta os amistosos (contagem à parte, fora do geral).'**
  String get athleteStatsFriendlyHint;

  /// No description provided for @athleteStatsTotalSumHint.
  ///
  /// In pt, this message translates to:
  /// **'O geral é a soma das competições: ajuste na aba da competição.'**
  String get athleteStatsTotalSumHint;

  /// No description provided for @teamPlayersFriendly.
  ///
  /// In pt, this message translates to:
  /// **'Amistosos'**
  String get teamPlayersFriendly;

  /// No description provided for @seasonsRepairTotals.
  ///
  /// In pt, this message translates to:
  /// **'Corrigir números dos atletas'**
  String get seasonsRepairTotals;

  /// No description provided for @seasonsRepairTotalsHint.
  ///
  /// In pt, this message translates to:
  /// **'O geral de cada atleta volta a ser a soma das competições, e os gols de amistosos (partidas sem competição) passam a ser contados à parte. Pode rodar de novo.'**
  String get seasonsRepairTotalsHint;

  /// No description provided for @seasonsRepairTotalsDone.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhum atleta precisou de correção} =1{1 atleta corrigido} other{{count} atletas corrigidos}}'**
  String seasonsRepairTotalsDone(int count);

  /// No description provided for @matchCardFinished.
  ///
  /// In pt, this message translates to:
  /// **'ENCERRADA'**
  String get matchCardFinished;

  /// No description provided for @matchCardLiveShort.
  ///
  /// In pt, this message translates to:
  /// **'AO VIVO'**
  String get matchCardLiveShort;

  /// No description provided for @matchCardHalfTimeShort.
  ///
  /// In pt, this message translates to:
  /// **'INT'**
  String get matchCardHalfTimeShort;

  /// No description provided for @matchCardFinishedShort.
  ///
  /// In pt, this message translates to:
  /// **'FIM'**
  String get matchCardFinishedShort;

  /// No description provided for @achievementsAlmostThere.
  ///
  /// In pt, this message translates to:
  /// **'QUASE LÁ'**
  String get achievementsAlmostThere;

  /// No description provided for @achievementsSeeAll.
  ///
  /// In pt, this message translates to:
  /// **'Ver todas'**
  String get achievementsSeeAll;

  /// No description provided for @achievementsStatMedals.
  ///
  /// In pt, this message translates to:
  /// **'medalhas'**
  String get achievementsStatMedals;

  /// No description provided for @achievementsStatXp.
  ///
  /// In pt, this message translates to:
  /// **'XP'**
  String get achievementsStatXp;

  /// No description provided for @achievementsStatStreak.
  ///
  /// In pt, this message translates to:
  /// **'dias seguidos'**
  String get achievementsStatStreak;

  /// No description provided for @drawerAchievements.
  ///
  /// In pt, this message translates to:
  /// **'Minhas conquistas'**
  String get drawerAchievements;

  /// No description provided for @achievementsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Minhas conquistas'**
  String get achievementsTitle;

  /// No description provided for @achievementsXp.
  ///
  /// In pt, this message translates to:
  /// **'{xp} XP'**
  String achievementsXp(int xp);

  /// No description provided for @achievementsNextLevel.
  ///
  /// In pt, this message translates to:
  /// **'Faltam {left} XP para {level}'**
  String achievementsNextLevel(int left, String level);

  /// No description provided for @achievementsMaxLevel.
  ///
  /// In pt, this message translates to:
  /// **'Nível máximo alcançado!'**
  String get achievementsMaxLevel;

  /// No description provided for @achievementsCount.
  ///
  /// In pt, this message translates to:
  /// **'{unlocked} de {total} conquistas'**
  String achievementsCount(int unlocked, int total);

  /// No description provided for @achievementsRecent.
  ///
  /// In pt, this message translates to:
  /// **'Recentes'**
  String get achievementsRecent;

  /// No description provided for @achievementsAll.
  ///
  /// In pt, this message translates to:
  /// **'Todas'**
  String get achievementsAll;

  /// No description provided for @achievementsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma conquista por aqui ainda'**
  String get achievementsEmpty;

  /// No description provided for @achievementsSecret.
  ///
  /// In pt, this message translates to:
  /// **'Conquista secreta'**
  String get achievementsSecret;

  /// No description provided for @achievementsSecretHint.
  ///
  /// In pt, this message translates to:
  /// **'Continue usando o app para descobrir.'**
  String get achievementsSecretHint;

  /// No description provided for @achievementsUnlockedOn.
  ///
  /// In pt, this message translates to:
  /// **'Conquistada em {date}'**
  String achievementsUnlockedOn(String date);

  /// No description provided for @achievementsUnlocked.
  ///
  /// In pt, this message translates to:
  /// **'Conquistada!'**
  String get achievementsUnlocked;

  /// No description provided for @achievementsProgress.
  ///
  /// In pt, this message translates to:
  /// **'{current} de {goal}'**
  String achievementsProgress(int current, int goal);

  /// No description provided for @achievementsPoints.
  ///
  /// In pt, this message translates to:
  /// **'+{points} XP'**
  String achievementsPoints(int points);

  /// No description provided for @achievementCategoryFan.
  ///
  /// In pt, this message translates to:
  /// **'Torcida'**
  String get achievementCategoryFan;

  /// No description provided for @achievementCategoryVoting.
  ///
  /// In pt, this message translates to:
  /// **'Votação'**
  String get achievementCategoryVoting;

  /// No description provided for @achievementCategorySharing.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get achievementCategorySharing;

  /// No description provided for @achievementCategoryNews.
  ///
  /// In pt, this message translates to:
  /// **'Notícias'**
  String get achievementCategoryNews;

  /// No description provided for @achievementCategoryAthlete.
  ///
  /// In pt, this message translates to:
  /// **'Atleta'**
  String get achievementCategoryAthlete;

  /// No description provided for @achievementTierBronze.
  ///
  /// In pt, this message translates to:
  /// **'Bronze'**
  String get achievementTierBronze;

  /// No description provided for @achievementTierSilver.
  ///
  /// In pt, this message translates to:
  /// **'Prata'**
  String get achievementTierSilver;

  /// No description provided for @achievementTierGold.
  ///
  /// In pt, this message translates to:
  /// **'Ouro'**
  String get achievementTierGold;

  /// No description provided for @achievementTierLegend.
  ///
  /// In pt, this message translates to:
  /// **'Lenda'**
  String get achievementTierLegend;

  /// No description provided for @fanLevelFan.
  ///
  /// In pt, this message translates to:
  /// **'Torcedor'**
  String get fanLevelFan;

  /// No description provided for @fanLevelLoyal.
  ///
  /// In pt, this message translates to:
  /// **'Fiel'**
  String get fanLevelLoyal;

  /// No description provided for @fanLevelRoots.
  ///
  /// In pt, this message translates to:
  /// **'Raiz'**
  String get fanLevelRoots;

  /// No description provided for @fanLevelUltra.
  ///
  /// In pt, this message translates to:
  /// **'Ultra'**
  String get fanLevelUltra;

  /// No description provided for @fanLevelLegend.
  ///
  /// In pt, this message translates to:
  /// **'Lenda'**
  String get fanLevelLegend;

  /// No description provided for @achievementMetricVotes.
  ///
  /// In pt, this message translates to:
  /// **'Votos em partidas'**
  String get achievementMetricVotes;

  /// No description provided for @achievementMetricShares.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhamentos'**
  String get achievementMetricShares;

  /// No description provided for @achievementMetricNewsRead.
  ///
  /// In pt, this message translates to:
  /// **'Notícias lidas'**
  String get achievementMetricNewsRead;

  /// No description provided for @achievementMetricActiveDays.
  ///
  /// In pt, this message translates to:
  /// **'Dias de uso'**
  String get achievementMetricActiveDays;

  /// No description provided for @achievementMetricBestStreak.
  ///
  /// In pt, this message translates to:
  /// **'Dias seguidos (maior sequência)'**
  String get achievementMetricBestStreak;

  /// No description provided for @achievementMetricFavoriteTeam.
  ///
  /// In pt, this message translates to:
  /// **'Escolheu o time do coração'**
  String get achievementMetricFavoriteTeam;

  /// No description provided for @achievementMetricCardPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Foto na carteirinha'**
  String get achievementMetricCardPhoto;

  /// No description provided for @achievementMetricAthlete.
  ///
  /// In pt, this message translates to:
  /// **'Conta ligada a atleta'**
  String get achievementMetricAthlete;

  /// No description provided for @achievementMetricAthleteGoals.
  ///
  /// In pt, this message translates to:
  /// **'Gols do atleta (temporada)'**
  String get achievementMetricAthleteGoals;

  /// No description provided for @achievementMetricAthleteAssists.
  ///
  /// In pt, this message translates to:
  /// **'Assistências do atleta (temporada)'**
  String get achievementMetricAthleteAssists;

  /// No description provided for @achievementMetricTeamOwner.
  ///
  /// In pt, this message translates to:
  /// **'Dono de time aprovado'**
  String get achievementMetricTeamOwner;

  /// No description provided for @achievementsManageTitle.
  ///
  /// In pt, this message translates to:
  /// **'Conquistas'**
  String get achievementsManageTitle;

  /// No description provided for @achievementsNew.
  ///
  /// In pt, this message translates to:
  /// **'Nova conquista'**
  String get achievementsNew;

  /// No description provided for @achievementsEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar conquista'**
  String get achievementsEdit;

  /// No description provided for @achievementsCreateSuggested.
  ///
  /// In pt, this message translates to:
  /// **'Criar conquistas sugeridas'**
  String get achievementsCreateSuggested;

  /// No description provided for @achievementsSuggestedCreated.
  ///
  /// In pt, this message translates to:
  /// **'Conquistas sugeridas criadas'**
  String get achievementsSuggestedCreated;

  /// No description provided for @achievementsManageEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma conquista cadastrada'**
  String get achievementsManageEmpty;

  /// No description provided for @achievementFieldTitle.
  ///
  /// In pt, this message translates to:
  /// **'Título'**
  String get achievementFieldTitle;

  /// No description provided for @achievementFieldDescription.
  ///
  /// In pt, this message translates to:
  /// **'Descrição (como ganhar)'**
  String get achievementFieldDescription;

  /// No description provided for @achievementFieldCategory.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get achievementFieldCategory;

  /// No description provided for @achievementFieldTier.
  ///
  /// In pt, this message translates to:
  /// **'Nível da medalha'**
  String get achievementFieldTier;

  /// No description provided for @achievementFieldIcon.
  ///
  /// In pt, this message translates to:
  /// **'Ícone'**
  String get achievementFieldIcon;

  /// No description provided for @achievementFieldMetric.
  ///
  /// In pt, this message translates to:
  /// **'O que conta'**
  String get achievementFieldMetric;

  /// No description provided for @achievementFieldGoal.
  ///
  /// In pt, this message translates to:
  /// **'Meta'**
  String get achievementFieldGoal;

  /// No description provided for @achievementFieldPoints.
  ///
  /// In pt, this message translates to:
  /// **'Pontos (XP)'**
  String get achievementFieldPoints;

  /// No description provided for @achievementFieldSecret.
  ///
  /// In pt, this message translates to:
  /// **'Secreta (bloqueada aparece como ?)'**
  String get achievementFieldSecret;

  /// No description provided for @achievementFieldActive.
  ///
  /// In pt, this message translates to:
  /// **'Ativa'**
  String get achievementFieldActive;

  /// No description provided for @achievementSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar conquista'**
  String get achievementSave;

  /// No description provided for @achievementSectionText.
  ///
  /// In pt, this message translates to:
  /// **'Texto'**
  String get achievementSectionText;

  /// No description provided for @achievementSectionMedal.
  ///
  /// In pt, this message translates to:
  /// **'Medalha'**
  String get achievementSectionMedal;

  /// No description provided for @achievementSectionRule.
  ///
  /// In pt, this message translates to:
  /// **'Como ganhar'**
  String get achievementSectionRule;

  /// No description provided for @achievementSectionPublish.
  ///
  /// In pt, this message translates to:
  /// **'Publicação'**
  String get achievementSectionPublish;

  /// No description provided for @achievementActiveOn.
  ///
  /// In pt, this message translates to:
  /// **'Aparece para os usuários e já pode ser ganha.'**
  String get achievementActiveOn;

  /// No description provided for @achievementActiveOff.
  ///
  /// In pt, this message translates to:
  /// **'Escondida: ninguém vê nem ganha enquanto estiver desligada.'**
  String get achievementActiveOff;

  /// No description provided for @achievementSecretTitle.
  ///
  /// In pt, this message translates to:
  /// **'Secreta'**
  String get achievementSecretTitle;

  /// No description provided for @achievementSecretHint.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueada, aparece como \"?\" sem revelar o que é.'**
  String get achievementSecretHint;

  /// No description provided for @achievementSecretPill.
  ///
  /// In pt, this message translates to:
  /// **'Secreta'**
  String get achievementSecretPill;

  /// No description provided for @achievementMetricSheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que conta para ganhar'**
  String get achievementMetricSheetTitle;

  /// No description provided for @achievementMetricBoolean.
  ///
  /// In pt, this message translates to:
  /// **'Sim/não (meta 1)'**
  String get achievementMetricBoolean;

  /// No description provided for @achievementSaved.
  ///
  /// In pt, this message translates to:
  /// **'Conquista salva'**
  String get achievementSaved;

  /// No description provided for @achievementDeleteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Excluir a conquista \"{title}\"?'**
  String achievementDeleteConfirm(String title);

  /// No description provided for @achievementDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Conquista excluída'**
  String get achievementDeleted;

  /// No description provided for @achievementTitleRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe o título'**
  String get achievementTitleRequired;

  /// No description provided for @achievementInactive.
  ///
  /// In pt, this message translates to:
  /// **'Inativa'**
  String get achievementInactive;

  /// No description provided for @achievementPreview.
  ///
  /// In pt, this message translates to:
  /// **'Prévia'**
  String get achievementPreview;

  /// No description provided for @matchDetailsVotingEnded.
  ///
  /// In pt, this message translates to:
  /// **'Votação encerrada'**
  String get matchDetailsVotingEnded;

  /// No description provided for @votingNoWinnerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sem melhor da partida'**
  String get votingNoWinnerTitle;

  /// No description provided for @votingNoWinnerNotEnough.
  ///
  /// In pt, this message translates to:
  /// **'Mínimo de {min} votos não atingido ({total} votos).'**
  String votingNoWinnerNotEnough(int min, int total);

  /// No description provided for @votingNoWinnerNoMajority.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém chegou a {percent}% dos votos (o mais votado teve {leader}%).'**
  String votingNoWinnerNoMajority(int percent, int leader);

  /// No description provided for @votingNoWinnerTie.
  ///
  /// In pt, this message translates to:
  /// **'Empate no primeiro lugar.'**
  String get votingNoWinnerTie;

  /// No description provided for @votingRulesHint.
  ///
  /// In pt, this message translates to:
  /// **'Para eleger o melhor da partida: no mínimo {min} votos e o mais votado com {percent}% ou mais, à frente do segundo.'**
  String votingRulesHint(int min, int percent);

  /// No description provided for @votingSelfBlocked.
  ///
  /// In pt, this message translates to:
  /// **'Você não pode votar em si'**
  String get votingSelfBlocked;

  /// No description provided for @votingSeeResult.
  ///
  /// In pt, this message translates to:
  /// **'Ver resultado'**
  String get votingSeeResult;

  /// No description provided for @votingRulesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Regras da votação'**
  String get votingRulesTitle;

  /// No description provided for @votingRulesSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Mínimo de votos e porcentagem do mais votado'**
  String get votingRulesSubtitle;

  /// No description provided for @votingRulesMinVotes.
  ///
  /// In pt, this message translates to:
  /// **'Mínimo de votos'**
  String get votingRulesMinVotes;

  /// No description provided for @votingRulesMinPercent.
  ///
  /// In pt, this message translates to:
  /// **'Porcentagem mínima do mais votado'**
  String get votingRulesMinPercent;

  /// No description provided for @votingRulesSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar regras'**
  String get votingRulesSave;

  /// No description provided for @votingRulesSaved.
  ///
  /// In pt, this message translates to:
  /// **'Regras da votação salvas'**
  String get votingRulesSaved;

  /// No description provided for @matchCardLive.
  ///
  /// In pt, this message translates to:
  /// **'EM ANDAMENTO'**
  String get matchCardLive;

  /// No description provided for @matchStart.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar partida'**
  String get matchStart;

  /// No description provided for @matchFinish.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar partida'**
  String get matchFinish;

  /// No description provided for @matchFormDuration.
  ///
  /// In pt, this message translates to:
  /// **'Duração'**
  String get matchFormDuration;

  /// No description provided for @matchFormDurationMinutes.
  ///
  /// In pt, this message translates to:
  /// **'{n} min'**
  String matchFormDurationMinutes(int n);

  /// No description provided for @matchDetailsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Partida'**
  String get matchDetailsTitle;

  /// No description provided for @matchDetailsFinished.
  ///
  /// In pt, this message translates to:
  /// **'ENCERRADO'**
  String get matchDetailsFinished;

  /// No description provided for @matchDetailsNoScorers.
  ///
  /// In pt, this message translates to:
  /// **'Autores dos gols não informados'**
  String get matchDetailsNoScorers;

  /// No description provided for @matchDetailsNotStarted.
  ///
  /// In pt, this message translates to:
  /// **'A bola ainda não rolou'**
  String get matchDetailsNotStarted;

  /// No description provided for @matchDetailsNoGoals.
  ///
  /// In pt, this message translates to:
  /// **'Sem gols'**
  String get matchDetailsNoGoals;

  /// No description provided for @matchDetailsUnknownScorer.
  ///
  /// In pt, this message translates to:
  /// **'Gol'**
  String get matchDetailsUnknownScorer;

  /// No description provided for @matchDetailsBestPlayer.
  ///
  /// In pt, this message translates to:
  /// **'Melhor da partida'**
  String get matchDetailsBestPlayer;

  /// No description provided for @matchDetailsVotes.
  ///
  /// In pt, this message translates to:
  /// **'{count} votos'**
  String matchDetailsVotes(String count);

  /// No description provided for @matchDetailsVotingOpen.
  ///
  /// In pt, this message translates to:
  /// **'Votação aberta: escolha o craque do jogo'**
  String get matchDetailsVotingOpen;

  /// No description provided for @matchDetailsVotingClosed.
  ///
  /// In pt, this message translates to:
  /// **'Votação ainda não aberta'**
  String get matchDetailsVotingClosed;

  /// No description provided for @matchDetailsSquads.
  ///
  /// In pt, this message translates to:
  /// **'Elencos'**
  String get matchDetailsSquads;

  /// No description provided for @matchPitchTitle.
  ///
  /// In pt, this message translates to:
  /// **'Escalações'**
  String get matchPitchTitle;

  /// No description provided for @matchPitchSubbedIn.
  ///
  /// In pt, this message translates to:
  /// **'Entrou'**
  String get matchPitchSubbedIn;

  /// No description provided for @matchDetailsNoSquad.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum atleta inscrito'**
  String get matchDetailsNoSquad;

  /// No description provided for @matchDetailsGoalCard.
  ///
  /// In pt, this message translates to:
  /// **'Lançar card de gol'**
  String get matchDetailsGoalCard;

  /// No description provided for @matchDetailsDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Esta partida foi excluída'**
  String get matchDetailsDeleted;

  /// No description provided for @matchesEditScore.
  ///
  /// In pt, this message translates to:
  /// **'Editar Placar'**
  String get matchesEditScore;

  /// No description provided for @matchesDeleteMatch.
  ///
  /// In pt, this message translates to:
  /// **'Excluir Partida'**
  String get matchesDeleteMatch;

  /// No description provided for @matchesDeleteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'DESEJA REALMENTE EXCLUIR ESSA PARTIDA ?'**
  String get matchesDeleteConfirm;

  /// No description provided for @matchesEditScoreTitle.
  ///
  /// In pt, this message translates to:
  /// **'Alterar Placar:'**
  String get matchesEditScoreTitle;

  /// No description provided for @matchesHomeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Casa'**
  String get matchesHomeLabel;

  /// No description provided for @matchesAwayLabel.
  ///
  /// In pt, this message translates to:
  /// **'Fora'**
  String get matchesAwayLabel;

  /// No description provided for @matchesFormTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nova partida'**
  String get matchesFormTitle;

  /// No description provided for @matchesCreated.
  ///
  /// In pt, this message translates to:
  /// **'Partida cadastrada!'**
  String get matchesCreated;

  /// No description provided for @matchFormMatchup.
  ///
  /// In pt, this message translates to:
  /// **'Confronto'**
  String get matchFormMatchup;

  /// No description provided for @matchFormSwap.
  ///
  /// In pt, this message translates to:
  /// **'Inverter mando'**
  String get matchFormSwap;

  /// No description provided for @matchFormWhen.
  ///
  /// In pt, this message translates to:
  /// **'Quando'**
  String get matchFormWhen;

  /// No description provided for @matchFormWhere.
  ///
  /// In pt, this message translates to:
  /// **'Onde'**
  String get matchFormWhere;

  /// No description provided for @matchFormToday.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get matchFormToday;

  /// No description provided for @matchFormTomorrow.
  ///
  /// In pt, this message translates to:
  /// **'Amanhã'**
  String get matchFormTomorrow;

  /// No description provided for @matchDateUndefined.
  ///
  /// In pt, this message translates to:
  /// **'A definir'**
  String get matchDateUndefined;

  /// No description provided for @matchDateUndefinedLong.
  ///
  /// In pt, this message translates to:
  /// **'Data a definir'**
  String get matchDateUndefinedLong;

  /// No description provided for @matchDurationMinus.
  ///
  /// In pt, this message translates to:
  /// **'Menos 5 minutos'**
  String get matchDurationMinus;

  /// No description provided for @matchDurationPlus.
  ///
  /// In pt, this message translates to:
  /// **'Mais 5 minutos'**
  String get matchDurationPlus;

  /// No description provided for @matchTimeSheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Horário da partida'**
  String get matchTimeSheetTitle;

  /// No description provided for @matchTimeConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar · {time}'**
  String matchTimeConfirm(String time);

  /// No description provided for @matchDateSheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Data da partida'**
  String get matchDateSheetTitle;

  /// No description provided for @matchDateNextSaturday.
  ///
  /// In pt, this message translates to:
  /// **'Próx. sáb {day}'**
  String matchDateNextSaturday(String day);

  /// No description provided for @matchDateInDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Em 1 dia} other{Em {count} dias}}'**
  String matchDateInDays(int count);

  /// No description provided for @matchDateDaysAgo.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Há 1 dia} other{Há {count} dias}}'**
  String matchDateDaysAgo(int count);

  /// No description provided for @matchDateConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar · {date}'**
  String matchDateConfirm(String date);

  /// No description provided for @matchDateLegendBusy.
  ///
  /// In pt, this message translates to:
  /// **'Jogos marcados'**
  String get matchDateLegendBusy;

  /// No description provided for @matchDateLegendClash.
  ///
  /// In pt, this message translates to:
  /// **'Um dos times já joga'**
  String get matchDateLegendClash;

  /// No description provided for @matchDateBackToday.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get matchDateBackToday;

  /// No description provided for @matchDatePrevMonth.
  ///
  /// In pt, this message translates to:
  /// **'Mês anterior'**
  String get matchDatePrevMonth;

  /// No description provided for @matchDateNextMonth.
  ///
  /// In pt, this message translates to:
  /// **'Próximo mês'**
  String get matchDateNextMonth;

  /// No description provided for @matchCardUndated.
  ///
  /// In pt, this message translates to:
  /// **'A DEFINIR'**
  String get matchCardUndated;

  /// No description provided for @matchFormOtherTime.
  ///
  /// In pt, this message translates to:
  /// **'Outro horário'**
  String get matchFormOtherTime;

  /// No description provided for @matchFormNewVenue.
  ///
  /// In pt, this message translates to:
  /// **'Novo local'**
  String get matchFormNewVenue;

  /// No description provided for @matchFormVenueHint.
  ///
  /// In pt, this message translates to:
  /// **'Nome do local'**
  String get matchFormVenueHint;

  /// No description provided for @matchFormPreview.
  ///
  /// In pt, this message translates to:
  /// **'Prévia'**
  String get matchFormPreview;

  /// No description provided for @matchFormSubmit.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar partida'**
  String get matchFormSubmit;

  /// No description provided for @matchFormMissingTeams.
  ///
  /// In pt, this message translates to:
  /// **'Escolha os dois times.'**
  String get matchFormMissingTeams;

  /// No description provided for @matchFormMissingDate.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a data da partida.'**
  String get matchFormMissingDate;

  /// No description provided for @matchFormMissingTime.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o horário da partida.'**
  String get matchFormMissingTime;

  /// No description provided for @matchFormConflictTeam.
  ///
  /// In pt, this message translates to:
  /// **'{team} já tem jogo nesta data ({times}).'**
  String matchFormConflictTeam(String team, String times);

  /// No description provided for @matchFormConflictVenue.
  ///
  /// In pt, this message translates to:
  /// **'{venue} já tem jogo nesta data às {time}.'**
  String matchFormConflictVenue(String venue, String time);

  /// No description provided for @matchFormSaved.
  ///
  /// In pt, this message translates to:
  /// **'Partida cadastrada! Escolha os times da próxima.'**
  String get matchFormSaved;

  /// No description provided for @matchFormSavedOffline.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão: a partida foi salva no aparelho e será enviada quando a internet voltar.'**
  String get matchFormSavedOffline;

  /// No description provided for @matchFormDuplicateTitle.
  ///
  /// In pt, this message translates to:
  /// **'Partida repetida?'**
  String get matchFormDuplicateTitle;

  /// No description provided for @matchFormDuplicateMessage.
  ///
  /// In pt, this message translates to:
  /// **'Já existe {home} × {away} em {date} às {time}. Cadastrar mesmo assim?'**
  String matchFormDuplicateMessage(
      String home, String away, String date, String time);

  /// No description provided for @matchFormDuplicateConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar mesmo assim'**
  String get matchFormDuplicateConfirm;

  /// No description provided for @championshipsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma competição registrada'**
  String get championshipsEmpty;

  /// No description provided for @championshipsLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar as competições.'**
  String get championshipsLoadError;

  /// No description provided for @championshipsDetailsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sobre a Competição:'**
  String get championshipsDetailsTitle;

  /// No description provided for @championshipsPrizes.
  ///
  /// In pt, this message translates to:
  /// **'PREMIAÇÃO:\n\n1º Lugar: {first}\n2º Lugar: {second}\n3º Lugar: {third}\n\nArtilheiro: {topScorer}\nMelhor Goleiro: {goalkeeper}'**
  String championshipsPrizes(String first, String second, String third,
      String topScorer, String goalkeeper);

  /// No description provided for @championshipsRules.
  ///
  /// In pt, this message translates to:
  /// **'REGRAS:\n\n{rules}'**
  String championshipsRules(String rules);

  /// No description provided for @championshipsGroupsButton.
  ///
  /// In pt, this message translates to:
  /// **'GRUPOS'**
  String get championshipsGroupsButton;

  /// No description provided for @championshipsGroupTitle.
  ///
  /// In pt, this message translates to:
  /// **'Grupo {name}'**
  String championshipsGroupTitle(String name);

  /// No description provided for @championshipsGroupsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum grupo cadastrado nesta temporada.'**
  String get championshipsGroupsEmpty;

  /// No description provided for @championshipsGroupsLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os grupos.'**
  String get championshipsGroupsLoadError;

  /// No description provided for @championshipsStandingsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Classificação ainda não disponível.'**
  String get championshipsStandingsEmpty;

  /// No description provided for @championshipsStandingsLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar a classificação.'**
  String get championshipsStandingsLoadError;

  /// No description provided for @championshipsStandingsWins.
  ///
  /// In pt, this message translates to:
  /// **'V'**
  String get championshipsStandingsWins;

  /// No description provided for @championshipsStandingsLosses.
  ///
  /// In pt, this message translates to:
  /// **'D'**
  String get championshipsStandingsLosses;

  /// No description provided for @championshipsStandingsDraws.
  ///
  /// In pt, this message translates to:
  /// **'E'**
  String get championshipsStandingsDraws;

  /// No description provided for @championshipsStandingsPoints.
  ///
  /// In pt, this message translates to:
  /// **'P'**
  String get championshipsStandingsPoints;

  /// No description provided for @championshipsStandingsGoalDifference.
  ///
  /// In pt, this message translates to:
  /// **'SG'**
  String get championshipsStandingsGoalDifference;

  /// No description provided for @votingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Melhor da Partida'**
  String get votingTitle;

  /// No description provided for @votingBlankVote.
  ///
  /// In pt, this message translates to:
  /// **'Voto em branco! Tente novamente.'**
  String get votingBlankVote;

  /// No description provided for @votingHint.
  ///
  /// In pt, this message translates to:
  /// **'Você pode trocar o voto quando quiser; só o último conta.'**
  String get votingHint;

  /// No description provided for @votingSearchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar jogador'**
  String get votingSearchHint;

  /// No description provided for @votingChoosePlayer.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um jogador'**
  String get votingChoosePlayer;

  /// No description provided for @votingVoteFor.
  ///
  /// In pt, this message translates to:
  /// **'Votar em {name}'**
  String votingVoteFor(String name);

  /// No description provided for @votingChangeVoteTo.
  ///
  /// In pt, this message translates to:
  /// **'Trocar voto para {name}'**
  String votingChangeVoteTo(String name);

  /// No description provided for @votingYouVotedFor.
  ///
  /// In pt, this message translates to:
  /// **'Você votou em {name}'**
  String votingYouVotedFor(String name);

  /// No description provided for @votingYourVote.
  ///
  /// In pt, this message translates to:
  /// **'Seu voto'**
  String get votingYourVote;

  /// No description provided for @votingGuestTitle.
  ///
  /// In pt, this message translates to:
  /// **'Entre na sua conta para votar no craque da partida'**
  String get votingGuestTitle;

  /// No description provided for @votingGuestAction.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get votingGuestAction;

  /// No description provided for @votingSuccessTitle.
  ///
  /// In pt, this message translates to:
  /// **'Voto registrado!'**
  String get votingSuccessTitle;

  /// No description provided for @votingEmptySquad.
  ///
  /// In pt, this message translates to:
  /// **'Elenco não cadastrado'**
  String get votingEmptySquad;

  /// No description provided for @votingNoSearchResults.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum jogador encontrado'**
  String get votingNoSearchResults;

  /// No description provided for @commonClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get commonClose;

  /// No description provided for @votingLoginRequired.
  ///
  /// In pt, this message translates to:
  /// **'Faça login para votar.'**
  String get votingLoginRequired;

  /// No description provided for @votingElectedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Craque da partida'**
  String get votingElectedTitle;

  /// No description provided for @votingMatchSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'{home} x {away}'**
  String votingMatchSubtitle(String home, String away);

  /// No description provided for @votingVotes.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 voto} other{{count} votos}}'**
  String votingVotes(int count);

  /// No description provided for @votingShareOfVotes.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% dos votos'**
  String votingShareOfVotes(int percent);

  /// No description provided for @votingRankingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Votação'**
  String get votingRankingTitle;

  /// No description provided for @votingNoVotesYet.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém votou nesta partida ainda'**
  String get votingNoVotesYet;

  /// No description provided for @votingPreviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Resultado da votação'**
  String get votingPreviewTitle;

  /// No description provided for @votingPreviewBadge.
  ///
  /// In pt, this message translates to:
  /// **'Prévia · só você vê'**
  String get votingPreviewBadge;

  /// No description provided for @votingPreviewPublish.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar e divulgar'**
  String get votingPreviewPublish;

  /// No description provided for @votingPreviewSetOther.
  ///
  /// In pt, this message translates to:
  /// **'Definir outro craque'**
  String get votingPreviewSetOther;

  /// No description provided for @votingPreviewKeepOpen.
  ///
  /// In pt, this message translates to:
  /// **'Manter aberta'**
  String get votingPreviewKeepOpen;

  /// No description provided for @votingPreviewPartial.
  ///
  /// In pt, this message translates to:
  /// **'Ver parcial'**
  String get votingPreviewPartial;

  /// No description provided for @votingShareTextManual.
  ///
  /// In pt, this message translates to:
  /// **'{player} é o craque de {match}! ⚽ via Arena Football'**
  String votingShareTextManual(String player, String match);

  /// No description provided for @votingShareText.
  ///
  /// In pt, this message translates to:
  /// **'{player} foi eleito o craque de {match} com {votes}! ⚽ via Arena Football'**
  String votingShareText(String player, String match, String votes);

  /// No description provided for @votingLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível apurar a votação.'**
  String get votingLoadError;

  /// No description provided for @globalResultsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Resultados pelo mundo'**
  String get globalResultsTitle;

  /// No description provided for @globalResultsYesterday.
  ///
  /// In pt, this message translates to:
  /// **'Ontem'**
  String get globalResultsYesterday;

  /// No description provided for @globalResultsToday.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get globalResultsToday;

  /// No description provided for @globalResultsTomorrow.
  ///
  /// In pt, this message translates to:
  /// **'Amanhã'**
  String get globalResultsTomorrow;

  /// No description provided for @globalResultsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Placares das principais ligas do mundo'**
  String get globalResultsSubtitle;

  /// No description provided for @globalResultsLive.
  ///
  /// In pt, this message translates to:
  /// **'Ao vivo'**
  String get globalResultsLive;

  /// No description provided for @globalResultsHalfTime.
  ///
  /// In pt, this message translates to:
  /// **'Intervalo'**
  String get globalResultsHalfTime;

  /// No description provided for @globalResultsFinished.
  ///
  /// In pt, this message translates to:
  /// **'Encerrado'**
  String get globalResultsFinished;

  /// No description provided for @globalResultsPostponed.
  ///
  /// In pt, this message translates to:
  /// **'Adiado'**
  String get globalResultsPostponed;

  /// No description provided for @globalResultsLiveFilter.
  ///
  /// In pt, this message translates to:
  /// **'Ao vivo ({count})'**
  String globalResultsLiveFilter(int count);

  /// No description provided for @globalResultsSearchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar time ou liga'**
  String get globalResultsSearchHint;

  /// No description provided for @globalResultsNoMatches.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum jogo encontrado'**
  String get globalResultsNoMatches;

  /// No description provided for @globalResultsPenalty.
  ///
  /// In pt, this message translates to:
  /// **'pênalti'**
  String get globalResultsPenalty;

  /// No description provided for @globalResultsOwnGoal.
  ///
  /// In pt, this message translates to:
  /// **'contra'**
  String get globalResultsOwnGoal;

  /// No description provided for @globalResultsGoalsError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os gols. Toque para tentar de novo.'**
  String get globalResultsGoalsError;

  /// No description provided for @globalResultsBlocked.
  ///
  /// In pt, this message translates to:
  /// **'O site de resultados está bloqueando o acesso agora. Tente de novo mais tarde.'**
  String get globalResultsBlocked;

  /// No description provided for @loginWelcomeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo de volta'**
  String get loginWelcomeTitle;

  /// No description provided for @loginWelcomeSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Entre para acompanhar seu time, os jogos e a tabela.'**
  String get loginWelcomeSubtitle;

  /// No description provided for @loginForgotPassword.
  ///
  /// In pt, this message translates to:
  /// **'Esqueci minha senha'**
  String get loginForgotPassword;

  /// No description provided for @loginOr.
  ///
  /// In pt, this message translates to:
  /// **'ou'**
  String get loginOr;

  /// No description provided for @loginWithGoogleButton.
  ///
  /// In pt, this message translates to:
  /// **'ENTRAR COM GOOGLE'**
  String get loginWithGoogleButton;

  /// No description provided for @loginWithAppleButton.
  ///
  /// In pt, this message translates to:
  /// **'ENTRAR COM APPLE'**
  String get loginWithAppleButton;

  /// No description provided for @loginContinueAsGuest.
  ///
  /// In pt, this message translates to:
  /// **'Continuar sem conta'**
  String get loginContinueAsGuest;

  /// No description provided for @loginShowPassword.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar senha'**
  String get loginShowPassword;

  /// No description provided for @loginHidePassword.
  ///
  /// In pt, this message translates to:
  /// **'Ocultar senha'**
  String get loginHidePassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In pt, this message translates to:
  /// **'Recuperar senha'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordDescription.
  ///
  /// In pt, this message translates to:
  /// **'Informe o e-mail da sua conta e enviaremos um link para você criar uma nova senha.'**
  String get forgotPasswordDescription;

  /// No description provided for @forgotPasswordSend.
  ///
  /// In pt, this message translates to:
  /// **'ENVIAR LINK'**
  String get forgotPasswordSend;

  /// No description provided for @forgotPasswordSent.
  ///
  /// In pt, this message translates to:
  /// **'Enviamos um link de recuperação para o seu e-mail.'**
  String get forgotPasswordSent;

  /// No description provided for @registerStepOne.
  ///
  /// In pt, this message translates to:
  /// **'Etapa 1 de 2 · seus dados de acesso'**
  String get registerStepOne;

  /// No description provided for @registerCreateAccountButton.
  ///
  /// In pt, this message translates to:
  /// **'CRIAR CONTA'**
  String get registerCreateAccountButton;

  /// No description provided for @registerConfirmPasswordLabel.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar senha'**
  String get registerConfirmPasswordLabel;

  /// No description provided for @registerPasswordMismatch.
  ///
  /// In pt, this message translates to:
  /// **'As senhas não coincidem'**
  String get registerPasswordMismatch;

  /// No description provided for @passwordStrengthWeak.
  ///
  /// In pt, this message translates to:
  /// **'Senha fraca'**
  String get passwordStrengthWeak;

  /// No description provided for @passwordStrengthMedium.
  ///
  /// In pt, this message translates to:
  /// **'Senha média'**
  String get passwordStrengthMedium;

  /// No description provided for @passwordStrengthStrong.
  ///
  /// In pt, this message translates to:
  /// **'Senha forte'**
  String get passwordStrengthStrong;

  /// No description provided for @chooseTeamTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu time do coração'**
  String get chooseTeamTitle;

  /// No description provided for @chooseTeamSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Etapa 2 de 2 · personalize o app'**
  String get chooseTeamSubtitle;

  /// No description provided for @chooseTeamDescription.
  ///
  /// In pt, this message translates to:
  /// **'Escolha sua região e o time que você acompanha. Dá para mudar depois.'**
  String get chooseTeamDescription;

  /// No description provided for @chooseTeamConfirm.
  ///
  /// In pt, this message translates to:
  /// **'CONCLUIR'**
  String get chooseTeamConfirm;

  /// No description provided for @chooseTeamKeepCurrent.
  ///
  /// In pt, this message translates to:
  /// **'Manter meu time atual'**
  String get chooseTeamKeepCurrent;

  /// No description provided for @chooseTeamSkip.
  ///
  /// In pt, this message translates to:
  /// **'Pular por agora'**
  String get chooseTeamSkip;

  /// No description provided for @chooseTeamLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar as regiões e os times.'**
  String get chooseTeamLoadError;

  /// No description provided for @chooseTeamEmptyTeams.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum time cadastrado nesta região.'**
  String get chooseTeamEmptyTeams;

  /// No description provided for @drawerNavigation.
  ///
  /// In pt, this message translates to:
  /// **'Navegação'**
  String get drawerNavigation;

  /// No description provided for @adminPanelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Painel do admin'**
  String get adminPanelTitle;

  /// No description provided for @adminPanelContent.
  ///
  /// In pt, this message translates to:
  /// **'Conteúdo'**
  String get adminPanelContent;

  /// No description provided for @adminPanelCompetition.
  ///
  /// In pt, this message translates to:
  /// **'Competição'**
  String get adminPanelCompetition;

  /// No description provided for @adminPanelSettings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get adminPanelSettings;

  /// No description provided for @drawerClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar menu'**
  String get drawerClose;

  /// No description provided for @settingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settingsTitle;

  /// No description provided for @settingsAccountSection.
  ///
  /// In pt, this message translates to:
  /// **'Conta'**
  String get settingsAccountSection;

  /// No description provided for @profileTitle.
  ///
  /// In pt, this message translates to:
  /// **'Minha conta'**
  String get profileTitle;

  /// No description provided for @profileMenu.
  ///
  /// In pt, this message translates to:
  /// **'Minha conta'**
  String get profileMenu;

  /// No description provided for @profileNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get profileNameLabel;

  /// No description provided for @profileNameTooLong.
  ///
  /// In pt, this message translates to:
  /// **'O nome pode ter no máximo {max} caracteres'**
  String profileNameTooLong(int max);

  /// No description provided for @profileNameSaved.
  ///
  /// In pt, this message translates to:
  /// **'Nome atualizado!'**
  String get profileNameSaved;

  /// No description provided for @profileEmailLabel.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get profileEmailLabel;

  /// No description provided for @profileFavoriteTeam.
  ///
  /// In pt, this message translates to:
  /// **'Time do coração'**
  String get profileFavoriteTeam;

  /// No description provided for @profileNoTeam.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum time escolhido'**
  String get profileNoTeam;

  /// No description provided for @profilePhotoHint.
  ///
  /// In pt, this message translates to:
  /// **'Sua foto aparece no menu e na carteirinha de torcedor.'**
  String get profilePhotoHint;

  /// No description provided for @profileAccountSection.
  ///
  /// In pt, this message translates to:
  /// **'Dados da conta'**
  String get profileAccountSection;

  /// No description provided for @profileEmailLocked.
  ///
  /// In pt, this message translates to:
  /// **'Não é possível alterar o e-mail'**
  String get profileEmailLocked;

  /// No description provided for @profileChangeTeam.
  ///
  /// In pt, this message translates to:
  /// **'Trocar'**
  String get profileChangeTeam;

  /// No description provided for @drawerAdmin.
  ///
  /// In pt, this message translates to:
  /// **'Administração'**
  String get drawerAdmin;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair da conta?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In pt, this message translates to:
  /// **'Para palpitar, votar e ver suas conquistas, você vai precisar entrar de novo.'**
  String get logoutConfirmMessage;

  /// No description provided for @logoutConfirmAction.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get logoutConfirmAction;

  /// No description provided for @logoutProgress.
  ///
  /// In pt, this message translates to:
  /// **'Saindo da conta…'**
  String get logoutProgress;

  /// No description provided for @logoutDone.
  ///
  /// In pt, this message translates to:
  /// **'Você saiu da conta'**
  String get logoutDone;

  /// No description provided for @drawerLogout.
  ///
  /// In pt, this message translates to:
  /// **'Sair da conta'**
  String get drawerLogout;

  /// No description provided for @drawerDeleteAccount.
  ///
  /// In pt, this message translates to:
  /// **'Excluir conta'**
  String get drawerDeleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir sua conta?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountMessage.
  ///
  /// In pt, this message translates to:
  /// **'Apagamos a sua conta de login, o seu perfil (nome, e-mail, foto e time do coração), os seus votos e os seus pedidos de jogador ou de dono de time. Se você joga num time, os seus gols e assistências continuam no elenco, sem vínculo com a conta. Não dá para desfazer.'**
  String get deleteAccountMessage;

  /// No description provided for @deleteAccountConfirmPassword.
  ///
  /// In pt, this message translates to:
  /// **'Digite a sua senha para confirmar.'**
  String get deleteAccountConfirmPassword;

  /// No description provided for @deleteAccountConfirmGoogle.
  ///
  /// In pt, this message translates to:
  /// **'Para confirmar, entre de novo com a sua conta Google.'**
  String get deleteAccountConfirmGoogle;

  /// No description provided for @deleteAccountConfirmApple.
  ///
  /// In pt, this message translates to:
  /// **'Para confirmar, entre de novo com a sua conta Apple.'**
  String get deleteAccountConfirmApple;

  /// No description provided for @deleteAccountPasswordRequired.
  ///
  /// In pt, this message translates to:
  /// **'Digite a sua senha.'**
  String get deleteAccountPasswordRequired;

  /// No description provided for @deleteAccountButton.
  ///
  /// In pt, this message translates to:
  /// **'EXCLUIR CONTA'**
  String get deleteAccountButton;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Sua conta foi excluída.'**
  String get deleteAccountSuccess;

  /// No description provided for @drawerChooseTeam.
  ///
  /// In pt, this message translates to:
  /// **'Escolher meu time'**
  String get drawerChooseTeam;

  /// No description provided for @drawerSignIn.
  ///
  /// In pt, this message translates to:
  /// **'Entrar ou criar conta'**
  String get drawerSignIn;

  /// No description provided for @drawerGuestSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Entre para salvar seu time e votar no melhor da partida.'**
  String get drawerGuestSubtitle;

  /// No description provided for @homeGreeting.
  ///
  /// In pt, this message translates to:
  /// **'Olá, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeGreetingGuest.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo ao Arena'**
  String get homeGreetingGuest;

  /// No description provided for @homeSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Futebol amador de {region}'**
  String homeSubtitle(String region);

  /// No description provided for @homeHighlights.
  ///
  /// In pt, this message translates to:
  /// **'Destaques'**
  String get homeHighlights;

  /// No description provided for @homeLatestNews.
  ///
  /// In pt, this message translates to:
  /// **'Últimas notícias'**
  String get homeLatestNews;

  /// No description provided for @homeTodayMatches.
  ///
  /// In pt, this message translates to:
  /// **'Jogos de hoje'**
  String get homeTodayMatches;

  /// No description provided for @homeSeasonChip.
  ///
  /// In pt, this message translates to:
  /// **'Temporada {season}'**
  String homeSeasonChip(String season);

  /// No description provided for @homePublishTitle.
  ///
  /// In pt, this message translates to:
  /// **'Publicar'**
  String get homePublishTitle;

  /// No description provided for @homePublishNews.
  ///
  /// In pt, this message translates to:
  /// **'Notícia'**
  String get homePublishNews;

  /// No description provided for @homePublishAd.
  ///
  /// In pt, this message translates to:
  /// **'Anúncio'**
  String get homePublishAd;

  /// No description provided for @homePublishHighlight.
  ///
  /// In pt, this message translates to:
  /// **'Destaque'**
  String get homePublishHighlight;

  /// No description provided for @homePublishMatch.
  ///
  /// In pt, this message translates to:
  /// **'Partida'**
  String get homePublishMatch;

  /// No description provided for @homePublishTeam.
  ///
  /// In pt, this message translates to:
  /// **'Time'**
  String get homePublishTeam;

  /// No description provided for @homePublishPlayer.
  ///
  /// In pt, this message translates to:
  /// **'Jogador'**
  String get homePublishPlayer;

  /// No description provided for @homeOpenMenu.
  ///
  /// In pt, this message translates to:
  /// **'Abrir menu'**
  String get homeOpenMenu;

  /// No description provided for @matchesVoteAction.
  ///
  /// In pt, this message translates to:
  /// **'Votar no melhor'**
  String get matchesVoteAction;

  /// No description provided for @matchesSeeElected.
  ///
  /// In pt, this message translates to:
  /// **'Ver eleito'**
  String get matchesSeeElected;

  /// No description provided for @matchesOpenVoting.
  ///
  /// In pt, this message translates to:
  /// **'Abrir votação'**
  String get matchesOpenVoting;

  /// No description provided for @matchesCloseVoting.
  ///
  /// In pt, this message translates to:
  /// **'Fechar votação'**
  String get matchesCloseVoting;

  /// No description provided for @matchesPauseVoting.
  ///
  /// In pt, this message translates to:
  /// **'Pausar votação'**
  String get matchesPauseVoting;

  /// No description provided for @matchesResumeVoting.
  ///
  /// In pt, this message translates to:
  /// **'Retomar votação'**
  String get matchesResumeVoting;

  /// No description provided for @matchesVotingPaused.
  ///
  /// In pt, this message translates to:
  /// **'Votação pausada'**
  String get matchesVotingPaused;

  /// No description provided for @matchesVotingPausedBanner.
  ///
  /// In pt, this message translates to:
  /// **'Votação pausada · volta em instantes'**
  String get matchesVotingPausedBanner;

  /// No description provided for @matchesVotingPausedChip.
  ///
  /// In pt, this message translates to:
  /// **'Pausada'**
  String get matchesVotingPausedChip;

  /// No description provided for @matchesVotingResumed.
  ///
  /// In pt, this message translates to:
  /// **'Votação retomada'**
  String get matchesVotingResumed;

  /// No description provided for @championshipsSeeDetails.
  ///
  /// In pt, this message translates to:
  /// **'Ver detalhes'**
  String get championshipsSeeDetails;

  /// No description provided for @newsAdLabel.
  ///
  /// In pt, this message translates to:
  /// **'Publicidade'**
  String get newsAdLabel;

  /// No description provided for @newsAdContactSwitch.
  ///
  /// In pt, this message translates to:
  /// **'Botão \"Entrar em contato\"'**
  String get newsAdContactSwitch;

  /// No description provided for @newsAdContactSwitchHint.
  ///
  /// In pt, this message translates to:
  /// **'Leva quem vê o anúncio direto a uma conversa no WhatsApp.'**
  String get newsAdContactSwitchHint;

  /// No description provided for @newsAdWhatsappLabel.
  ///
  /// In pt, this message translates to:
  /// **'WhatsApp com DDD'**
  String get newsAdWhatsappLabel;

  /// No description provided for @newsAdWhatsappInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Informe um WhatsApp com DDD (10 a 13 dígitos).'**
  String get newsAdWhatsappInvalid;

  /// No description provided for @newsAdWhatsappPreview.
  ///
  /// In pt, this message translates to:
  /// **'A conversa já começa com:'**
  String get newsAdWhatsappPreview;

  /// No description provided for @newsAdContactButton.
  ///
  /// In pt, this message translates to:
  /// **'Entrar em contato'**
  String get newsAdContactButton;

  /// No description provided for @newsAdWhatsappMessage.
  ///
  /// In pt, this message translates to:
  /// **'Olá! Vi o seu anúncio \"{title}\" no app Arena Football e gostaria de mais informações.'**
  String newsAdWhatsappMessage(String title);

  /// No description provided for @newsAdWhatsappMessageNoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Olá! Vi o seu anúncio no app Arena Football e gostaria de mais informações.'**
  String get newsAdWhatsappMessageNoTitle;

  /// No description provided for @newsContactSwitchHint.
  ///
  /// In pt, this message translates to:
  /// **'Leva quem lê a notícia direto a uma conversa no WhatsApp.'**
  String get newsContactSwitchHint;

  /// No description provided for @newsWhatsappMessage.
  ///
  /// In pt, this message translates to:
  /// **'Olá! Vi a sua publicação \"{title}\" no app Arena Football e gostaria de mais informações.'**
  String newsWhatsappMessage(String title);

  /// No description provided for @newsWhatsappMessageNoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Olá! Vi a sua publicação no app Arena Football e gostaria de mais informações.'**
  String get newsWhatsappMessageNoTitle;

  /// No description provided for @newsAdWhatsappOpenError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o WhatsApp.'**
  String get newsAdWhatsappOpenError;

  /// No description provided for @newsGoalLabel.
  ///
  /// In pt, this message translates to:
  /// **'GOL'**
  String get newsGoalLabel;

  /// No description provided for @commonMoreActions.
  ///
  /// In pt, this message translates to:
  /// **'Mais ações'**
  String get commonMoreActions;

  /// No description provided for @timeJustNow.
  ///
  /// In pt, this message translates to:
  /// **'agora'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In pt, this message translates to:
  /// **'há {minutes} min'**
  String timeMinutesAgo(int minutes);

  /// No description provided for @timeHoursAgo.
  ///
  /// In pt, this message translates to:
  /// **'há {hours} h'**
  String timeHoursAgo(int hours);

  /// No description provided for @timeYesterday.
  ///
  /// In pt, this message translates to:
  /// **'ontem'**
  String get timeYesterday;

  /// No description provided for @newsShare.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get newsShare;

  /// No description provided for @newsShareFooter.
  ///
  /// In pt, this message translates to:
  /// **'via Arena Football'**
  String get newsShareFooter;

  /// No description provided for @newsReadMore.
  ///
  /// In pt, this message translates to:
  /// **'Saiba mais'**
  String get newsReadMore;

  /// No description provided for @galleryClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get galleryClose;

  /// No description provided for @galleryCounter.
  ///
  /// In pt, this message translates to:
  /// **'{current}/{total}'**
  String galleryCounter(int current, int total);

  /// No description provided for @playersSummaryPlayers.
  ///
  /// In pt, this message translates to:
  /// **'Jogadores'**
  String get playersSummaryPlayers;

  /// No description provided for @playersSummaryGoals.
  ///
  /// In pt, this message translates to:
  /// **'Gols'**
  String get playersSummaryGoals;

  /// No description provided for @playersSummaryAssists.
  ///
  /// In pt, this message translates to:
  /// **'Assistências'**
  String get playersSummaryAssists;

  /// No description provided for @playersSortGoals.
  ///
  /// In pt, this message translates to:
  /// **'Gols'**
  String get playersSortGoals;

  /// No description provided for @playersSortAssists.
  ///
  /// In pt, this message translates to:
  /// **'Assistências'**
  String get playersSortAssists;

  /// No description provided for @enrollTeamMenu.
  ///
  /// In pt, this message translates to:
  /// **'Inscrever em competição'**
  String get enrollTeamMenu;

  /// No description provided for @enrollTeamTitle.
  ///
  /// In pt, this message translates to:
  /// **'Competições do time'**
  String get enrollTeamTitle;

  /// No description provided for @enrollTeamSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Marque as competições da temporada em que o {team} joga. Os atletas são inscritos um a um.'**
  String enrollTeamSubtitle(String team);

  /// No description provided for @enrollNoChampionships.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma competição na temporada.'**
  String get enrollNoChampionships;

  /// No description provided for @enrollSaved.
  ///
  /// In pt, this message translates to:
  /// **'Inscrições salvas.'**
  String get enrollSaved;

  /// No description provided for @enrollLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar as competições.'**
  String get enrollLoadError;

  /// No description provided for @enrollPlayerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Competições do atleta'**
  String get enrollPlayerTitle;

  /// No description provided for @linkPlayerMenu.
  ///
  /// In pt, this message translates to:
  /// **'Vincular atleta'**
  String get linkPlayerMenu;

  /// No description provided for @linkPlayerToTeamMenu.
  ///
  /// In pt, this message translates to:
  /// **'Vincular a time/competição'**
  String get linkPlayerToTeamMenu;

  /// No description provided for @linkPlayerSearchTitle.
  ///
  /// In pt, this message translates to:
  /// **'Vincular atleta ao {team}'**
  String linkPlayerSearchTitle(String team);

  /// No description provided for @linkPlayerSearchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar atleta pelo nome'**
  String get linkPlayerSearchHint;

  /// No description provided for @linkPlayerNoTeam.
  ///
  /// In pt, this message translates to:
  /// **'Sem time'**
  String get linkPlayerNoTeam;

  /// No description provided for @linkPlayerHasAccount.
  ///
  /// In pt, this message translates to:
  /// **'com conta'**
  String get linkPlayerHasAccount;

  /// No description provided for @linkPlayerEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum atleta encontrado.'**
  String get linkPlayerEmpty;

  /// No description provided for @linkPlayerFilterAll.
  ///
  /// In pt, this message translates to:
  /// **'Todos ({count})'**
  String linkPlayerFilterAll(int count);

  /// No description provided for @linkPlayerFilterAccount.
  ///
  /// In pt, this message translates to:
  /// **'Com conta ({count})'**
  String linkPlayerFilterAccount(int count);

  /// No description provided for @linkPlayerFilterNoAccount.
  ///
  /// In pt, this message translates to:
  /// **'Sem conta ({count})'**
  String linkPlayerFilterNoAccount(int count);

  /// No description provided for @linkPlayerShowing.
  ///
  /// In pt, this message translates to:
  /// **'Mostrando {shown} de {total}'**
  String linkPlayerShowing(int shown, int total);

  /// No description provided for @linkPlayerCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 atleta} other{{count} atletas}}'**
  String linkPlayerCount(int count);

  /// No description provided for @linkPlayerLoadMore.
  ///
  /// In pt, this message translates to:
  /// **'Carregar mais'**
  String get linkPlayerLoadMore;

  /// No description provided for @linkPlayerOptionsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Vincular {player} ao {team}'**
  String linkPlayerOptionsTitle(String player, String team);

  /// No description provided for @linkPlayerOptionsHint.
  ///
  /// In pt, this message translates to:
  /// **'Escolha as competições em que ele vai jogar pelo time. Sem nenhuma, ele entra no elenco geral com este como time principal.'**
  String get linkPlayerOptionsHint;

  /// No description provided for @linkPlayerMakeMain.
  ///
  /// In pt, this message translates to:
  /// **'Tornar time principal'**
  String get linkPlayerMakeMain;

  /// No description provided for @linkPlayerMakeMainHint.
  ///
  /// In pt, this message translates to:
  /// **'O time que aparece no perfil do atleta e no ranking geral.'**
  String get linkPlayerMakeMainHint;

  /// No description provided for @linkPlayerAlready.
  ///
  /// In pt, this message translates to:
  /// **'Já joga por este time'**
  String get linkPlayerAlready;

  /// No description provided for @linkPlayerTransfer.
  ///
  /// In pt, this message translates to:
  /// **'Transferir'**
  String get linkPlayerTransfer;

  /// No description provided for @linkPlayerTransferTitle.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar transferência?'**
  String get linkPlayerTransferTitle;

  /// No description provided for @linkPlayerTransferMessage.
  ///
  /// In pt, this message translates to:
  /// **'{player} deixa de jogar pelo time antigo em: {championships}. Os números dele nessas competições continuam.'**
  String linkPlayerTransferMessage(String player, String championships);

  /// No description provided for @linkPlayerSave.
  ///
  /// In pt, this message translates to:
  /// **'VINCULAR'**
  String get linkPlayerSave;

  /// No description provided for @linkPlayerDone.
  ///
  /// In pt, this message translates to:
  /// **'{player} vinculado ao {team}!'**
  String linkPlayerDone(String player, String team);

  /// No description provided for @linkPlayerPickTeam.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o time'**
  String get linkPlayerPickTeam;

  /// No description provided for @linkPlayerNoChampionships.
  ///
  /// In pt, this message translates to:
  /// **'O time não está inscrito em nenhuma competição da temporada: o atleta entra no elenco geral.'**
  String get linkPlayerNoChampionships;

  /// No description provided for @enrollPlayerSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Em quais competições {name} joga pelo {team}?'**
  String enrollPlayerSubtitle(String name, String team);

  /// No description provided for @enrollPlayerOtherTeam.
  ///
  /// In pt, this message translates to:
  /// **'Joga pelo {team} nesta competição'**
  String enrollPlayerOtherTeam(String team);

  /// No description provided for @enrollPlayerSaved.
  ///
  /// In pt, this message translates to:
  /// **'Inscrições de {name} salvas.'**
  String enrollPlayerSaved(String name);

  /// No description provided for @playersGeneralSquad.
  ///
  /// In pt, this message translates to:
  /// **'Elenco geral'**
  String get playersGeneralSquad;

  /// No description provided for @playersEmptyChampionship.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum atleta deste time nesta competição.'**
  String get playersEmptyChampionship;

  /// No description provided for @playersSortName.
  ///
  /// In pt, this message translates to:
  /// **'A–Z'**
  String get playersSortName;

  /// No description provided for @playersSearchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar jogador'**
  String get playersSearchHint;

  /// No description provided for @playersNoResults.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum jogador encontrado.'**
  String get playersNoResults;

  /// No description provided for @playersTopScorer.
  ///
  /// In pt, this message translates to:
  /// **'Artilheiro do time'**
  String get playersTopScorer;

  /// No description provided for @playersChangePhoto.
  ///
  /// In pt, this message translates to:
  /// **'Trocar foto'**
  String get playersChangePhoto;

  /// No description provided for @playersEditName.
  ///
  /// In pt, this message translates to:
  /// **'Editar nome'**
  String get playersEditName;

  /// No description provided for @playersSaveName.
  ///
  /// In pt, this message translates to:
  /// **'Salvar nome'**
  String get playersSaveName;

  /// No description provided for @commonClear.
  ///
  /// In pt, this message translates to:
  /// **'Limpar'**
  String get commonClear;

  /// No description provided for @groupsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Grupos'**
  String get groupsTitle;

  /// No description provided for @groupsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'{region} · Temporada {season}'**
  String groupsSubtitle(String region, String season);

  /// No description provided for @groupsSeeStandings.
  ///
  /// In pt, this message translates to:
  /// **'Ver classificação'**
  String get groupsSeeStandings;

  /// No description provided for @standingsColPosition.
  ///
  /// In pt, this message translates to:
  /// **'#'**
  String get standingsColPosition;

  /// No description provided for @standingsColTeam.
  ///
  /// In pt, this message translates to:
  /// **'Time'**
  String get standingsColTeam;

  /// No description provided for @standingsColGames.
  ///
  /// In pt, this message translates to:
  /// **'J'**
  String get standingsColGames;

  /// No description provided for @standingsColGoalDiff.
  ///
  /// In pt, this message translates to:
  /// **'SG'**
  String get standingsColGoalDiff;

  /// No description provided for @standingsColPoints.
  ///
  /// In pt, this message translates to:
  /// **'PTS'**
  String get standingsColPoints;

  /// No description provided for @groupsTeamsCount.
  ///
  /// In pt, this message translates to:
  /// **'{count} times'**
  String groupsTeamsCount(int count);

  /// No description provided for @groupsGamesCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{0 jogos} =1{1 jogo} other{{count} jogos}}'**
  String groupsGamesCount(int count);

  /// No description provided for @standingsQualifiedLegend.
  ///
  /// In pt, this message translates to:
  /// **'Classificados para a próxima fase'**
  String get standingsQualifiedLegend;

  /// No description provided for @standingsGoalsFor.
  ///
  /// In pt, this message translates to:
  /// **'Gols feitos'**
  String get standingsGoalsFor;

  /// No description provided for @standingsGoalsAgainst.
  ///
  /// In pt, this message translates to:
  /// **'Gols sofridos'**
  String get standingsGoalsAgainst;

  /// No description provided for @standingsPerformance.
  ///
  /// In pt, this message translates to:
  /// **'Aproveitamento'**
  String get standingsPerformance;

  /// No description provided for @standingsYourTeam.
  ///
  /// In pt, this message translates to:
  /// **'Seu time'**
  String get standingsYourTeam;

  /// No description provided for @standingsLeader.
  ///
  /// In pt, this message translates to:
  /// **'Líder'**
  String get standingsLeader;

  /// No description provided for @standingsNoGamesYet.
  ///
  /// In pt, this message translates to:
  /// **'A bola ainda não rolou neste grupo'**
  String get standingsNoGamesYet;

  /// No description provided for @standingsGoalsCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{0 gols} =1{1 gol} other{{count} gols}}'**
  String standingsGoalsCount(int count);

  /// No description provided for @standingsRecord.
  ///
  /// In pt, this message translates to:
  /// **'{wins}V {draws}E {losses}D'**
  String standingsRecord(int wins, int draws, int losses);

  /// No description provided for @athletePlaysFor.
  ///
  /// In pt, this message translates to:
  /// **'Atua por'**
  String get athletePlaysFor;

  /// No description provided for @athleteChampionshipFallback.
  ///
  /// In pt, this message translates to:
  /// **'Competição {id}'**
  String athleteChampionshipFallback(int id);

  /// No description provided for @athleteChampionshipDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Competição excluída'**
  String get athleteChampionshipDeleted;

  /// No description provided for @athleteEnrollmentRemove.
  ///
  /// In pt, this message translates to:
  /// **'Remover vínculo'**
  String get athleteEnrollmentRemove;

  /// No description provided for @athleteEnrollmentRemoveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Remover vínculo?'**
  String get athleteEnrollmentRemoveTitle;

  /// No description provided for @athleteEnrollmentRemoveMessage.
  ///
  /// In pt, this message translates to:
  /// **'Remover o vínculo de {name} com a competição excluída? Os {goals} gols e {assists} assistências dela saem do total do atleta.'**
  String athleteEnrollmentRemoveMessage(String name, int goals, int assists);

  /// No description provided for @athleteEnrollmentRemoved.
  ///
  /// In pt, this message translates to:
  /// **'Vínculo de {name} com a competição excluída removido.'**
  String athleteEnrollmentRemoved(String name);

  /// No description provided for @athleteEnrollmentStats.
  ///
  /// In pt, this message translates to:
  /// **'{goals} G · {assists} A'**
  String athleteEnrollmentStats(int goals, int assists);

  /// No description provided for @athleteStatsTotal.
  ///
  /// In pt, this message translates to:
  /// **'Total'**
  String get athleteStatsTotal;

  /// No description provided for @athleteStatsTotalHint.
  ///
  /// In pt, this message translates to:
  /// **'Ajusta só o total (números de antes das competições).'**
  String get athleteStatsTotalHint;

  /// No description provided for @athleteStatsChampionshipHint.
  ///
  /// In pt, this message translates to:
  /// **'Ajusta a competição; o total acompanha.'**
  String get athleteStatsChampionshipHint;

  /// No description provided for @athleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Atleta'**
  String get athleteTitle;

  /// No description provided for @athleteScored.
  ///
  /// In pt, this message translates to:
  /// **'Fez o gol'**
  String get athleteScored;

  /// No description provided for @athleteAssisted.
  ///
  /// In pt, this message translates to:
  /// **'Deu o passe'**
  String get athleteAssisted;

  /// No description provided for @athleteRankGoals.
  ///
  /// In pt, this message translates to:
  /// **'{position}º na artilharia'**
  String athleteRankGoals(int position);

  /// No description provided for @athleteRankAssists.
  ///
  /// In pt, this message translates to:
  /// **'{position}º em assistências'**
  String athleteRankAssists(int position);

  /// No description provided for @athleteNoRank.
  ///
  /// In pt, this message translates to:
  /// **'Fora do ranking'**
  String get athleteNoRank;

  /// No description provided for @athleteParticipations.
  ///
  /// In pt, this message translates to:
  /// **'Participações em gols'**
  String get athleteParticipations;

  /// No description provided for @athleteNoParticipations.
  ///
  /// In pt, this message translates to:
  /// **'Ainda sem gols registrados no feed.'**
  String get athleteNoParticipations;

  /// No description provided for @athleteNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Jogador não encontrado.'**
  String get athleteNotFound;

  /// No description provided for @athleteLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar o jogador.'**
  String get athleteLoadError;

  /// No description provided for @athleteEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar (admin)'**
  String get athleteEdit;

  /// No description provided for @athleteShare.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get athleteShare;

  /// No description provided for @athleteClaimTitle.
  ///
  /// In pt, this message translates to:
  /// **'É você, {name}?'**
  String athleteClaimTitle(String name);

  /// No description provided for @athleteClaimHint.
  ///
  /// In pt, this message translates to:
  /// **'Peça para vincular este cadastro à sua conta: os gols e as assistências dele passam a ser seus.'**
  String get athleteClaimHint;

  /// No description provided for @athleteClaimAction.
  ///
  /// In pt, this message translates to:
  /// **'Sou eu, pedir vínculo'**
  String get athleteClaimAction;

  /// No description provided for @athleteShareText.
  ///
  /// In pt, this message translates to:
  /// **'{name} ({team}): {goals} gols e {assists} assistências · via Arena Football'**
  String athleteShareText(String name, String team, int goals, int assists);

  /// No description provided for @athleteSeason.
  ///
  /// In pt, this message translates to:
  /// **'Temporada {season}'**
  String athleteSeason(String season);

  /// No description provided for @adCreateTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nova publicidade'**
  String get adCreateTitle;

  /// No description provided for @adEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar publicidade'**
  String get adEditTitle;

  /// No description provided for @adPublish.
  ///
  /// In pt, this message translates to:
  /// **'Publicar anúncio'**
  String get adPublish;

  /// No description provided for @adUpdated.
  ///
  /// In pt, this message translates to:
  /// **'Publicidade atualizada!'**
  String get adUpdated;

  /// No description provided for @adBannerAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar banner'**
  String get adBannerAdd;

  /// No description provided for @adBannerHint.
  ///
  /// In pt, this message translates to:
  /// **'Use uma imagem horizontal 2:1 (ex.: 1200×600). É assim que ela aparece no feed.'**
  String get adBannerHint;

  /// No description provided for @adSectionAd.
  ///
  /// In pt, this message translates to:
  /// **'Anúncio'**
  String get adSectionAd;

  /// No description provided for @adNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Anunciante (opcional)'**
  String get adNameLabel;

  /// No description provided for @adNameHint.
  ///
  /// In pt, this message translates to:
  /// **'Só para você identificar o anúncio'**
  String get adNameHint;

  /// No description provided for @adLinkHint.
  ///
  /// In pt, this message translates to:
  /// **'Site, Instagram ou WhatsApp do anunciante'**
  String get adLinkHint;

  /// No description provided for @adLinkInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Link inválido. Ex.: https://loja.com.br'**
  String get adLinkInvalid;

  /// No description provided for @adTestLink.
  ///
  /// In pt, this message translates to:
  /// **'Testar'**
  String get adTestLink;

  /// No description provided for @adImageRequired.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a imagem do anúncio.'**
  String get adImageRequired;

  /// No description provided for @highlightCreateTitle.
  ///
  /// In pt, this message translates to:
  /// **'Novo destaque'**
  String get highlightCreateTitle;

  /// No description provided for @highlightPhotoAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar foto'**
  String get highlightPhotoAdd;

  /// No description provided for @highlightPhotoHint.
  ///
  /// In pt, this message translates to:
  /// **'Aparece no círculo do carrossel. Prefira uma imagem quadrada.'**
  String get highlightPhotoHint;

  /// No description provided for @highlightPreview.
  ///
  /// In pt, this message translates to:
  /// **'Prévia no carrossel'**
  String get highlightPreview;

  /// No description provided for @highlightSection.
  ///
  /// In pt, this message translates to:
  /// **'Destaque'**
  String get highlightSection;

  /// No description provided for @highlightTitleHint.
  ///
  /// In pt, this message translates to:
  /// **'Notícias marcadas com este destaque aparecem nele'**
  String get highlightTitleHint;

  /// No description provided for @highlightTitleTooShort.
  ///
  /// In pt, this message translates to:
  /// **'Use pelo menos 3 letras.'**
  String get highlightTitleTooShort;

  /// No description provided for @highlightDuplicate.
  ///
  /// In pt, this message translates to:
  /// **'Já existe um destaque com esse nome.'**
  String get highlightDuplicate;

  /// No description provided for @highlightVisibleOnHint.
  ///
  /// In pt, this message translates to:
  /// **'Aparece no topo da home para todos.'**
  String get highlightVisibleOnHint;

  /// No description provided for @highlightVisibleHint.
  ///
  /// In pt, this message translates to:
  /// **'Fica oculto até você ativar.'**
  String get highlightVisibleHint;

  /// No description provided for @highlightPublish.
  ///
  /// In pt, this message translates to:
  /// **'Publicar destaque'**
  String get highlightPublish;

  /// No description provided for @highlightNewsCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhuma notícia} =1{1 notícia} other{{count} notícias}}'**
  String highlightNewsCount(int count);

  /// No description provided for @highlightOpenLink.
  ///
  /// In pt, this message translates to:
  /// **'Abrir link'**
  String get highlightOpenLink;

  /// No description provided for @highlightEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não há notícias neste destaque.'**
  String get highlightEmpty;

  /// No description provided for @highlightLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar as notícias.'**
  String get highlightLoadError;

  /// No description provided for @highlightAddNews.
  ///
  /// In pt, this message translates to:
  /// **'Notícia'**
  String get highlightAddNews;

  /// No description provided for @highlightShareText.
  ///
  /// In pt, this message translates to:
  /// **'{title} · Arena Football'**
  String highlightShareText(String title);

  /// No description provided for @highlightsManageTitle.
  ///
  /// In pt, this message translates to:
  /// **'Destaques'**
  String get highlightsManageTitle;

  /// No description provided for @highlightsReorderHint.
  ///
  /// In pt, this message translates to:
  /// **'Arraste pela alça para definir a ordem do carrossel.'**
  String get highlightsReorderHint;

  /// No description provided for @highlightsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum destaque cadastrado. Toque em + para criar.'**
  String get highlightsEmpty;

  /// No description provided for @highlightHidden.
  ///
  /// In pt, this message translates to:
  /// **'Oculto'**
  String get highlightHidden;

  /// No description provided for @highlightView.
  ///
  /// In pt, this message translates to:
  /// **'Ver'**
  String get highlightView;

  /// No description provided for @highlightEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar destaque'**
  String get highlightEditTitle;

  /// No description provided for @highlightUpdated.
  ///
  /// In pt, this message translates to:
  /// **'Destaque atualizado!'**
  String get highlightUpdated;

  /// No description provided for @highlightRenameHint.
  ///
  /// In pt, this message translates to:
  /// **'As notícias marcadas com \"{old}\" passam para o novo nome.'**
  String highlightRenameHint(String old);

  /// No description provided for @highlightDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir \"{title}\"?'**
  String highlightDeleteTitle(String title);

  /// No description provided for @highlightDeleteMessage.
  ///
  /// In pt, this message translates to:
  /// **'As notícias marcadas continuam no feed, só perdem a marcação deste destaque.'**
  String get highlightDeleteMessage;

  /// No description provided for @highlightDeleted.
  ///
  /// In pt, this message translates to:
  /// **'\"{title}\" excluído.'**
  String highlightDeleted(String title);

  /// No description provided for @pushPanelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Notificações'**
  String get pushPanelTitle;

  /// No description provided for @pushTabActions.
  ///
  /// In pt, this message translates to:
  /// **'Ações'**
  String get pushTabActions;

  /// No description provided for @pushTabHistory.
  ///
  /// In pt, this message translates to:
  /// **'Histórico'**
  String get pushTabHistory;

  /// No description provided for @pushTabSend.
  ///
  /// In pt, this message translates to:
  /// **'Enviar aviso'**
  String get pushTabSend;

  /// No description provided for @pushActionsIntro.
  ///
  /// In pt, this message translates to:
  /// **'Escolha quais ações enviam push. Cada usuário recebe da região escolhida no app; os jogos também chegam para quem torce pelos times.'**
  String get pushActionsIntro;

  /// No description provided for @pushActionGoal.
  ///
  /// In pt, this message translates to:
  /// **'Gol'**
  String get pushActionGoal;

  /// No description provided for @pushActionGoalHint.
  ///
  /// In pt, this message translates to:
  /// **'Card de gol publicado · \"⚽ GOL! Lava Jato 2 × 1 Volta\"'**
  String get pushActionGoalHint;

  /// No description provided for @pushActionNews.
  ///
  /// In pt, this message translates to:
  /// **'Notícia publicada'**
  String get pushActionNews;

  /// No description provided for @pushActionNewsHint.
  ///
  /// In pt, this message translates to:
  /// **'Notícia visível no feed (sem anúncios) · título da notícia'**
  String get pushActionNewsHint;

  /// No description provided for @pushActionMatch.
  ///
  /// In pt, this message translates to:
  /// **'Nova partida'**
  String get pushActionMatch;

  /// No description provided for @pushActionMatchHint.
  ///
  /// In pt, this message translates to:
  /// **'Partida cadastrada · data, horário e local'**
  String get pushActionMatchHint;

  /// No description provided for @pushActionVotingOpen.
  ///
  /// In pt, this message translates to:
  /// **'Votação aberta'**
  String get pushActionVotingOpen;

  /// No description provided for @pushActionVotingOpenHint.
  ///
  /// In pt, this message translates to:
  /// **'Votação do melhor da partida liberada'**
  String get pushActionVotingOpenHint;

  /// No description provided for @pushActionVotingClosed.
  ///
  /// In pt, this message translates to:
  /// **'Votação encerrada'**
  String get pushActionVotingClosed;

  /// No description provided for @pushActionVotingClosedHint.
  ///
  /// In pt, this message translates to:
  /// **'Votação fechada · convida a ver o eleito'**
  String get pushActionVotingClosedHint;

  /// No description provided for @pushActionDailyGame.
  ///
  /// In pt, this message translates to:
  /// **'Jogo do seu time'**
  String get pushActionDailyGame;

  /// No description provided for @pushActionDailyGameHint.
  ///
  /// In pt, this message translates to:
  /// **'Todo dia às 9h, para quem torce por um time que joga hoje'**
  String get pushActionDailyGameHint;

  /// No description provided for @pushActionNotice.
  ///
  /// In pt, this message translates to:
  /// **'Aviso manual'**
  String get pushActionNotice;

  /// No description provided for @pushActionNoticeHint.
  ///
  /// In pt, this message translates to:
  /// **'Avisos enviados pela aba \"Enviar aviso\"'**
  String get pushActionNoticeHint;

  /// No description provided for @pushHistoryEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma notificação enviada ainda.'**
  String get pushHistoryEmpty;

  /// No description provided for @pushStatusSent.
  ///
  /// In pt, this message translates to:
  /// **'Enviada'**
  String get pushStatusSent;

  /// No description provided for @pushStatusDisabled.
  ///
  /// In pt, this message translates to:
  /// **'Desligada'**
  String get pushStatusDisabled;

  /// No description provided for @pushStatusError.
  ///
  /// In pt, this message translates to:
  /// **'Erro'**
  String get pushStatusError;

  /// No description provided for @pushAllRegions.
  ///
  /// In pt, this message translates to:
  /// **'Todas as regiões'**
  String get pushAllRegions;

  /// No description provided for @pushAudienceTeams.
  ///
  /// In pt, this message translates to:
  /// **'Torcedores dos times'**
  String get pushAudienceTeams;

  /// No description provided for @pushNoticeSection.
  ///
  /// In pt, this message translates to:
  /// **'Aviso'**
  String get pushNoticeSection;

  /// No description provided for @pushNoticeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Título'**
  String get pushNoticeTitle;

  /// No description provided for @pushNoticeBody.
  ///
  /// In pt, this message translates to:
  /// **'Mensagem'**
  String get pushNoticeBody;

  /// No description provided for @pushNoticeAudience.
  ///
  /// In pt, this message translates to:
  /// **'Para quem'**
  String get pushNoticeAudience;

  /// No description provided for @pushNoticePreview.
  ///
  /// In pt, this message translates to:
  /// **'Prévia'**
  String get pushNoticePreview;

  /// No description provided for @pushNoticeHint.
  ///
  /// In pt, this message translates to:
  /// **'O envio leva alguns segundos e aparece no Histórico.'**
  String get pushNoticeHint;

  /// No description provided for @pushSend.
  ///
  /// In pt, this message translates to:
  /// **'Enviar'**
  String get pushSend;

  /// No description provided for @pushSendConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Enviar notificação?'**
  String get pushSendConfirmTitle;

  /// No description provided for @pushSendConfirmMessage.
  ///
  /// In pt, this message translates to:
  /// **'Todos os usuários de \"{audience}\" vão receber este aviso agora.'**
  String pushSendConfirmMessage(String audience);

  /// No description provided for @pushSent.
  ///
  /// In pt, this message translates to:
  /// **'Aviso enviado!'**
  String get pushSent;

  /// No description provided for @playerRequestMenu.
  ///
  /// In pt, this message translates to:
  /// **'Sou jogador'**
  String get playerRequestMenu;

  /// No description provided for @playerRequestTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sou jogador'**
  String get playerRequestTitle;

  /// No description provided for @playerRequestClaimTitle.
  ///
  /// In pt, this message translates to:
  /// **'Já está no elenco?'**
  String get playerRequestClaimTitle;

  /// No description provided for @playerRequestClaimHint.
  ///
  /// In pt, this message translates to:
  /// **'Estes atletas do time ainda não têm conta. Se um deles é você, toque nele para pedir o vínculo e ficar com os seus números.'**
  String get playerRequestClaimHint;

  /// No description provided for @playerRequestClaimNotListed.
  ///
  /// In pt, this message translates to:
  /// **'Não está na lista? Preencha abaixo como jogador novo.'**
  String get playerRequestClaimNotListed;

  /// No description provided for @playerRequestClaimSelected.
  ///
  /// In pt, this message translates to:
  /// **'Você vai pedir o vínculo com o atleta {name}.'**
  String playerRequestClaimSelected(String name);

  /// No description provided for @playerRequestClaimStatus.
  ///
  /// In pt, this message translates to:
  /// **'Pedido de vínculo com o atleta {name}'**
  String playerRequestClaimStatus(String name);

  /// No description provided for @playerRequestsClaimBadge.
  ///
  /// In pt, this message translates to:
  /// **'Diz ser o atleta {name} · {goals} gols'**
  String playerRequestsClaimBadge(String name, int goals);

  /// No description provided for @playerRequestsApproveClaimMessage.
  ///
  /// In pt, this message translates to:
  /// **'A conta será ligada ao atleta {name}, que mantém os gols e as assistências.'**
  String playerRequestsApproveClaimMessage(String name);

  /// No description provided for @playerRequestClaimPlaceholder.
  ///
  /// In pt, this message translates to:
  /// **'Sou um destes atletas (opcional)'**
  String get playerRequestClaimPlaceholder;

  /// No description provided for @playerRequestClaimSearch.
  ///
  /// In pt, this message translates to:
  /// **'Buscar pelo nome'**
  String get playerRequestClaimSearch;

  /// No description provided for @playerRequestClaimNoResults.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum atleta com esse nome'**
  String get playerRequestClaimNoResults;

  /// No description provided for @playerRequestClaimGoals.
  ///
  /// In pt, this message translates to:
  /// **'{goals} gols'**
  String playerRequestClaimGoals(int goals);

  /// No description provided for @playerRequestChampionshipLabel.
  ///
  /// In pt, this message translates to:
  /// **'Competição'**
  String get playerRequestChampionshipLabel;

  /// No description provided for @playerRequestChampionshipChoose.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a competição'**
  String get playerRequestChampionshipChoose;

  /// No description provided for @playerRequestChampionshipRequired.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a competição em que você joga por esse time.'**
  String get playerRequestChampionshipRequired;

  /// No description provided for @playerRequestAnotherChampionship.
  ///
  /// In pt, this message translates to:
  /// **'Jogar em outra competição'**
  String get playerRequestAnotherChampionship;

  /// No description provided for @playerRequestIntro.
  ///
  /// In pt, this message translates to:
  /// **'Jogue pelo seu time da região: envie a solicitação e um administrador vai analisar.'**
  String get playerRequestIntro;

  /// No description provided for @playerRequestTeamRequired.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o time em que você joga.'**
  String get playerRequestTeamRequired;

  /// No description provided for @playerRequestOwnPlayerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu cadastro de atleta'**
  String get playerRequestOwnPlayerTitle;

  /// No description provided for @playerRequestOwnPlayerMessage.
  ///
  /// In pt, this message translates to:
  /// **'O pedido usa o seu cadastro: seus números continuam.'**
  String get playerRequestOwnPlayerMessage;

  /// No description provided for @playerRequestSameNameHeader.
  ///
  /// In pt, this message translates to:
  /// **'Atleta encontrado'**
  String get playerRequestSameNameHeader;

  /// No description provided for @playerRequestSameNameTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você é o {name} do {team}?'**
  String playerRequestSameNameTitle(String name, String team);

  /// No description provided for @playerRequestSameNameMessage.
  ///
  /// In pt, this message translates to:
  /// **'Já existe um atleta com o seu nome neste elenco, ainda sem conta. Se for você, o pedido liga a sua conta a ele e os números dele continuam.'**
  String get playerRequestSameNameMessage;

  /// No description provided for @playerRequestSameNameMergeMessage.
  ///
  /// In pt, this message translates to:
  /// **'Já existe um atleta com o seu nome neste elenco, ainda sem conta. Se for você, o admin junta esse cadastro com o seu e os números somam.'**
  String get playerRequestSameNameMergeMessage;

  /// No description provided for @playerRequestOwnPlayerClaimed.
  ///
  /// In pt, this message translates to:
  /// **'Você disse ser o {name} do elenco: o admin junta os dois cadastros na aprovação.'**
  String playerRequestOwnPlayerClaimed(String name);

  /// No description provided for @playerRequestSameNameYes.
  ///
  /// In pt, this message translates to:
  /// **'Sou eu'**
  String get playerRequestSameNameYes;

  /// No description provided for @playerRequestSameNameNo.
  ///
  /// In pt, this message translates to:
  /// **'Não sou eu'**
  String get playerRequestSameNameNo;

  /// No description provided for @playerRequestPlayerNumbers.
  ///
  /// In pt, this message translates to:
  /// **'{goals} gols · {assists} assist.'**
  String playerRequestPlayerNumbers(int goals, int assists);

  /// No description provided for @playerRequestNameTooLong.
  ///
  /// In pt, this message translates to:
  /// **'Use até 40 letras no nome'**
  String get playerRequestNameTooLong;

  /// No description provided for @playerRequestNoTeams.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum time disponível nesta região para a competição escolhida'**
  String get playerRequestNoTeams;

  /// No description provided for @playerRequestChampionshipsError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar as competições da região'**
  String get playerRequestChampionshipsError;

  /// No description provided for @playerRequestNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome de jogador'**
  String get playerRequestNameLabel;

  /// No description provided for @playerRequestPositionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Posição'**
  String get playerRequestPositionLabel;

  /// No description provided for @playerRequestPositionRequired.
  ///
  /// In pt, this message translates to:
  /// **'Escolha sua posição.'**
  String get playerRequestPositionRequired;

  /// No description provided for @playerRequestMessageLabel.
  ///
  /// In pt, this message translates to:
  /// **'Mensagem para o admin (opcional)'**
  String get playerRequestMessageLabel;

  /// No description provided for @playerRequestMessageHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: jogo de lateral no time desde 2022'**
  String get playerRequestMessageHint;

  /// No description provided for @playerRequestSubmit.
  ///
  /// In pt, this message translates to:
  /// **'ENVIAR SOLICITAÇÃO'**
  String get playerRequestSubmit;

  /// No description provided for @playerRequestResubmit.
  ///
  /// In pt, this message translates to:
  /// **'Enviar nova solicitação'**
  String get playerRequestResubmit;

  /// No description provided for @playerRequestSent.
  ///
  /// In pt, this message translates to:
  /// **'Solicitação enviada! Você será avisado quando o admin responder.'**
  String get playerRequestSent;

  /// No description provided for @playerRequestCancelled.
  ///
  /// In pt, this message translates to:
  /// **'Solicitação cancelada.'**
  String get playerRequestCancelled;

  /// No description provided for @playerRequestStatusPending.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando aprovação'**
  String get playerRequestStatusPending;

  /// No description provided for @playerRequestStatusApproved.
  ///
  /// In pt, this message translates to:
  /// **'Aprovada'**
  String get playerRequestStatusApproved;

  /// No description provided for @playerRequestStatusRejected.
  ///
  /// In pt, this message translates to:
  /// **'Rejeitada'**
  String get playerRequestStatusRejected;

  /// No description provided for @playerRequestPendingInfo.
  ///
  /// In pt, this message translates to:
  /// **'Um administrador vai analisar seu pedido. Enquanto isso, você ainda pode corrigir os dados.'**
  String get playerRequestPendingInfo;

  /// No description provided for @playerRequestApprovedInfo.
  ///
  /// In pt, this message translates to:
  /// **'Você é jogador do {team}!'**
  String playerRequestApprovedInfo(String team);

  /// No description provided for @playerRequestRejectedInfo.
  ///
  /// In pt, this message translates to:
  /// **'Sua solicitação não foi aprovada. Você pode enviar uma nova.'**
  String get playerRequestRejectedInfo;

  /// No description provided for @playerRequestReason.
  ///
  /// In pt, this message translates to:
  /// **'Motivo: {reason}'**
  String playerRequestReason(String reason);

  /// No description provided for @playerRequestSentOn.
  ///
  /// In pt, this message translates to:
  /// **'Enviada em {date}'**
  String playerRequestSentOn(String date);

  /// No description provided for @playerRequestEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar solicitação'**
  String get playerRequestEdit;

  /// No description provided for @playerRequestCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar solicitação'**
  String get playerRequestCancel;

  /// No description provided for @playerRequestCancelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar solicitação?'**
  String get playerRequestCancelTitle;

  /// No description provided for @playerRequestCancelMessage.
  ///
  /// In pt, this message translates to:
  /// **'Seu pedido para entrar no {team} será apagado.'**
  String playerRequestCancelMessage(String team);

  /// No description provided for @playerRequestKeep.
  ///
  /// In pt, this message translates to:
  /// **'Manter'**
  String get playerRequestKeep;

  /// No description provided for @playerRequestDiscardEdit.
  ///
  /// In pt, this message translates to:
  /// **'Descartar alterações'**
  String get playerRequestDiscardEdit;

  /// No description provided for @playerRequestViewProfile.
  ///
  /// In pt, this message translates to:
  /// **'Ver meu perfil de jogador'**
  String get playerRequestViewProfile;

  /// No description provided for @playerRequestLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar sua solicitação.'**
  String get playerRequestLoadError;

  /// No description provided for @playerPositionGoalkeeper.
  ///
  /// In pt, this message translates to:
  /// **'Goleiro'**
  String get playerPositionGoalkeeper;

  /// No description provided for @playerPositionDefender.
  ///
  /// In pt, this message translates to:
  /// **'Zagueiro'**
  String get playerPositionDefender;

  /// No description provided for @playerPositionFullBack.
  ///
  /// In pt, this message translates to:
  /// **'Lateral'**
  String get playerPositionFullBack;

  /// No description provided for @playerPositionDefensiveMidfielder.
  ///
  /// In pt, this message translates to:
  /// **'Volante'**
  String get playerPositionDefensiveMidfielder;

  /// No description provided for @playerPositionMidfielder.
  ///
  /// In pt, this message translates to:
  /// **'Meia'**
  String get playerPositionMidfielder;

  /// No description provided for @playerPositionForward.
  ///
  /// In pt, this message translates to:
  /// **'Atacante'**
  String get playerPositionForward;

  /// No description provided for @playerRequestsPanelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Solicitações de jogadores'**
  String get playerRequestsPanelTitle;

  /// No description provided for @playerRequestsTabPending.
  ///
  /// In pt, this message translates to:
  /// **'Pendentes'**
  String get playerRequestsTabPending;

  /// No description provided for @playerRequestsTabAnswered.
  ///
  /// In pt, this message translates to:
  /// **'Respondidas'**
  String get playerRequestsTabAnswered;

  /// No description provided for @playerRequestsEmptyPending.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma solicitação pendente.'**
  String get playerRequestsEmptyPending;

  /// No description provided for @playerRequestsEmptyAnswered.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma solicitação respondida ainda.'**
  String get playerRequestsEmptyAnswered;

  /// No description provided for @playerRequestsLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar as solicitações.'**
  String get playerRequestsLoadError;

  /// No description provided for @playerRequestsApprove.
  ///
  /// In pt, this message translates to:
  /// **'Aprovar'**
  String get playerRequestsApprove;

  /// No description provided for @playerRequestsReject.
  ///
  /// In pt, this message translates to:
  /// **'Rejeitar'**
  String get playerRequestsReject;

  /// No description provided for @playerRequestsApproveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aprovar {name}?'**
  String playerRequestsApproveTitle(String name);

  /// No description provided for @playerRequestsApproveMessage.
  ///
  /// In pt, this message translates to:
  /// **'{name} entra no elenco do {team}.'**
  String playerRequestsApproveMessage(String name, String team);

  /// No description provided for @playerRequestsRejectTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rejeitar a solicitação de {name}?'**
  String playerRequestsRejectTitle(String name);

  /// No description provided for @playerRequestsRejectReason.
  ///
  /// In pt, this message translates to:
  /// **'Motivo (opcional)'**
  String get playerRequestsRejectReason;

  /// No description provided for @rejectReasonMessage.
  ///
  /// In pt, this message translates to:
  /// **'O motivo é opcional e aparece para quem fez o pedido.'**
  String get rejectReasonMessage;

  /// No description provided for @playerRequestsApproved.
  ///
  /// In pt, this message translates to:
  /// **'{name} agora é jogador do {team}.'**
  String playerRequestsApproved(String name, String team);

  /// No description provided for @playerRequestsRejected.
  ///
  /// In pt, this message translates to:
  /// **'Solicitação rejeitada.'**
  String get playerRequestsRejected;

  /// No description provided for @playerRequestsUpdated.
  ///
  /// In pt, this message translates to:
  /// **'Solicitação atualizada.'**
  String get playerRequestsUpdated;

  /// No description provided for @playerRequestsAccount.
  ///
  /// In pt, this message translates to:
  /// **'Conta: {name}'**
  String playerRequestsAccount(String name);

  /// No description provided for @pushActionPlayerRequest.
  ///
  /// In pt, this message translates to:
  /// **'Nova solicitação de jogador'**
  String get pushActionPlayerRequest;

  /// No description provided for @pushActionPlayerRequestHint.
  ///
  /// In pt, this message translates to:
  /// **'Para os admins · \"Fulano quer jogar no Lava Jato\"'**
  String get pushActionPlayerRequestHint;

  /// No description provided for @pushActionPlayerRequestAnswer.
  ///
  /// In pt, this message translates to:
  /// **'Resposta da solicitação'**
  String get pushActionPlayerRequestAnswer;

  /// No description provided for @pushActionPlayerRequestAnswerHint.
  ///
  /// In pt, this message translates to:
  /// **'Para quem pediu · aprovada ou rejeitada'**
  String get pushActionPlayerRequestAnswerHint;

  /// No description provided for @athleteDelete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir atleta'**
  String get athleteDelete;

  /// No description provided for @athleteDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir {name}?'**
  String athleteDeleteTitle(String name);

  /// No description provided for @athleteDeleteMessage.
  ///
  /// In pt, this message translates to:
  /// **'{name} sai do elenco do {team}. Gols e assistências dele deixam de contar no ranking. Essa ação não pode ser desfeita.'**
  String athleteDeleteMessage(String name, String team);

  /// No description provided for @athleteDeleted.
  ///
  /// In pt, this message translates to:
  /// **'{name} foi excluído do {team}.'**
  String athleteDeleted(String name, String team);

  /// No description provided for @athleteRemoveFromSquad.
  ///
  /// In pt, this message translates to:
  /// **'Remover do elenco'**
  String get athleteRemoveFromSquad;

  /// No description provided for @athleteRemoveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Remover {name} do elenco?'**
  String athleteRemoveTitle(String name);

  /// No description provided for @athleteRemoveMessage.
  ///
  /// In pt, this message translates to:
  /// **'{name} sai do elenco do {team}. Os gols e assistências continuam na conta dele, e ele pode pedir para entrar em outro time.'**
  String athleteRemoveMessage(String name, String team);

  /// No description provided for @athleteRemoved.
  ///
  /// In pt, this message translates to:
  /// **'{name} saiu do elenco do {team}.'**
  String athleteRemoved(String name, String team);

  /// No description provided for @playerRequestStatusRemoved.
  ///
  /// In pt, this message translates to:
  /// **'Fora do elenco'**
  String get playerRequestStatusRemoved;

  /// No description provided for @playerRequestRemovedInfo.
  ///
  /// In pt, this message translates to:
  /// **'Você saiu do elenco do {team}. Suas estatísticas continuam salvas e você pode pedir para entrar em outro time.'**
  String playerRequestRemovedInfo(String team);

  /// No description provided for @playerRequestJoinAnother.
  ///
  /// In pt, this message translates to:
  /// **'Pedir para entrar em outro time'**
  String get playerRequestJoinAnother;

  /// No description provided for @matchesYesterday.
  ///
  /// In pt, this message translates to:
  /// **'Ontem'**
  String get matchesYesterday;

  /// No description provided for @matchesToday.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get matchesToday;

  /// No description provided for @matchesTomorrow.
  ///
  /// In pt, this message translates to:
  /// **'Amanhã'**
  String get matchesTomorrow;

  /// No description provided for @matchesYesterdayTitle.
  ///
  /// In pt, this message translates to:
  /// **'Jogos de ontem'**
  String get matchesYesterdayTitle;

  /// No description provided for @matchesTomorrowTitle.
  ///
  /// In pt, this message translates to:
  /// **'Jogos de amanhã'**
  String get matchesTomorrowTitle;

  /// No description provided for @matchesNoGamesYesterday.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum jogo ontem'**
  String get matchesNoGamesYesterday;

  /// No description provided for @matchesViewList.
  ///
  /// In pt, this message translates to:
  /// **'Ver lista do dia'**
  String get matchesViewList;

  /// No description provided for @matchesViewCalendar.
  ///
  /// In pt, this message translates to:
  /// **'Ver calendário'**
  String get matchesViewCalendar;

  /// No description provided for @matchesCalendarNoGames.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum jogo neste dia'**
  String get matchesCalendarNoGames;

  /// No description provided for @matchesCalendarDayTitle.
  ///
  /// In pt, this message translates to:
  /// **'Jogos de {date}'**
  String matchesCalendarDayTitle(String date);

  /// No description provided for @matchesCalendarPrevMonth.
  ///
  /// In pt, this message translates to:
  /// **'Mês anterior'**
  String get matchesCalendarPrevMonth;

  /// No description provided for @matchesCalendarNextMonth.
  ///
  /// In pt, this message translates to:
  /// **'Próximo mês'**
  String get matchesCalendarNextMonth;

  /// No description provided for @matchesNoGamesToday.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum jogo hoje'**
  String get matchesNoGamesToday;

  /// No description provided for @matchesNoGamesTomorrow.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum jogo amanhã'**
  String get matchesNoGamesTomorrow;

  /// No description provided for @championshipsManageTitle.
  ///
  /// In pt, this message translates to:
  /// **'Campeonatos'**
  String get championshipsManageTitle;

  /// No description provided for @championshipsManageEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum campeonato cadastrado nesta região.'**
  String get championshipsManageEmpty;

  /// No description provided for @championshipsManageTeamsCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Sem times} =1{1 time} other{{count} times}}'**
  String championshipsManageTeamsCount(int count);

  /// No description provided for @championshipsManageDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir {title}?'**
  String championshipsManageDeleteTitle(String title);

  /// No description provided for @championshipsManageDeleteMessage.
  ///
  /// In pt, this message translates to:
  /// **'O campeonato sai da lista. Partidas, grupos e classificação continuam salvos.'**
  String get championshipsManageDeleteMessage;

  /// No description provided for @championshipsManageDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Campeonato excluído.'**
  String get championshipsManageDeleted;

  /// No description provided for @championshipsSeasonLabel.
  ///
  /// In pt, this message translates to:
  /// **'{region} · temporada {season}'**
  String championshipsSeasonLabel(String region, String season);

  /// No description provided for @championshipFormNewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Novo campeonato'**
  String get championshipFormNewTitle;

  /// No description provided for @championshipFormEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar campeonato'**
  String get championshipFormEditTitle;

  /// No description provided for @championshipFormSectionData.
  ///
  /// In pt, this message translates to:
  /// **'Dados'**
  String get championshipFormSectionData;

  /// No description provided for @championshipFormTitleLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome do campeonato'**
  String get championshipFormTitleLabel;

  /// No description provided for @championshipFormTitleRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome (mínimo 3 letras).'**
  String get championshipFormTitleRequired;

  /// No description provided for @championshipFormDescriptionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Descrição (opcional)'**
  String get championshipFormDescriptionLabel;

  /// No description provided for @championshipFormSeasonLabel.
  ///
  /// In pt, this message translates to:
  /// **'Temporada'**
  String get championshipFormSeasonLabel;

  /// No description provided for @championshipScopeMunicipal.
  ///
  /// In pt, this message translates to:
  /// **'Municipal'**
  String get championshipScopeMunicipal;

  /// No description provided for @championshipScopeIntermunicipal.
  ///
  /// In pt, this message translates to:
  /// **'Intermunicipal'**
  String get championshipScopeIntermunicipal;

  /// No description provided for @championshipScopeMunicipalHint.
  ///
  /// In pt, this message translates to:
  /// **'Só times de {region}.'**
  String championshipScopeMunicipalHint(String region);

  /// No description provided for @championshipScopeIntermunicipalHint.
  ///
  /// In pt, this message translates to:
  /// **'Times de qualquer região. O campeonato aparece em todas as regiões dos times.'**
  String get championshipScopeIntermunicipalHint;

  /// No description provided for @championshipScopeRemoved.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 time de fora de {region} saiu da seleção.} other{{count} times de fora de {region} saíram da seleção.}}'**
  String championshipScopeRemoved(int count, String region);

  /// No description provided for @championshipScopeOutsideError.
  ///
  /// In pt, this message translates to:
  /// **'Campeonato municipal só aceita times de {region}.'**
  String championshipScopeOutsideError(String region);

  /// No description provided for @championshipScopeNoRegion.
  ///
  /// In pt, this message translates to:
  /// **'Sem região'**
  String get championshipScopeNoRegion;

  /// No description provided for @championshipFormSectionTeams.
  ///
  /// In pt, this message translates to:
  /// **'Times participantes'**
  String get championshipFormSectionTeams;

  /// No description provided for @championshipFormTeamsAll.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get championshipFormTeamsAll;

  /// No description provided for @championshipFormTeamsClear.
  ///
  /// In pt, this message translates to:
  /// **'Limpar'**
  String get championshipFormTeamsClear;

  /// No description provided for @championshipFormTeamsRequired.
  ///
  /// In pt, this message translates to:
  /// **'Escolha ao menos um time.'**
  String get championshipFormTeamsRequired;

  /// No description provided for @championshipFormTeamsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum time cadastrado nesta região.'**
  String get championshipFormTeamsEmpty;

  /// No description provided for @championshipFormTeamsSelected.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhum selecionado} =1{1 selecionado} other{{count} selecionados}}'**
  String championshipFormTeamsSelected(int count);

  /// No description provided for @championshipFormSectionRules.
  ///
  /// In pt, this message translates to:
  /// **'Regulamento'**
  String get championshipFormSectionRules;

  /// No description provided for @championshipFormRulesHint.
  ///
  /// In pt, this message translates to:
  /// **'Anexe o regulamento em PDF: os usuários abrem na página do campeonato.'**
  String get championshipFormRulesHint;

  /// No description provided for @championshipFormRulesAttach.
  ///
  /// In pt, this message translates to:
  /// **'Anexar PDF'**
  String get championshipFormRulesAttach;

  /// No description provided for @championshipFormRulesReplace.
  ///
  /// In pt, this message translates to:
  /// **'Trocar'**
  String get championshipFormRulesReplace;

  /// No description provided for @championshipFormRulesRemove.
  ///
  /// In pt, this message translates to:
  /// **'Remover'**
  String get championshipFormRulesRemove;

  /// No description provided for @championshipFormRulesTooBig.
  ///
  /// In pt, this message translates to:
  /// **'O PDF passa de 10 MB.'**
  String get championshipFormRulesTooBig;

  /// No description provided for @championshipFormRulesSummary.
  ///
  /// In pt, this message translates to:
  /// **'Resumo das regras (opcional)'**
  String get championshipFormRulesSummary;

  /// No description provided for @championshipFormSectionPrizes.
  ///
  /// In pt, this message translates to:
  /// **'Premiação'**
  String get championshipFormSectionPrizes;

  /// No description provided for @championshipFormPrize1.
  ///
  /// In pt, this message translates to:
  /// **'1º lugar'**
  String get championshipFormPrize1;

  /// No description provided for @championshipFormPrize2.
  ///
  /// In pt, this message translates to:
  /// **'2º lugar'**
  String get championshipFormPrize2;

  /// No description provided for @championshipFormPrize3.
  ///
  /// In pt, this message translates to:
  /// **'3º lugar'**
  String get championshipFormPrize3;

  /// No description provided for @championshipFormPrizeTopScorer.
  ///
  /// In pt, this message translates to:
  /// **'Artilheiro'**
  String get championshipFormPrizeTopScorer;

  /// No description provided for @championshipFormPrizeGoalkeeper.
  ///
  /// In pt, this message translates to:
  /// **'Melhor goleiro'**
  String get championshipFormPrizeGoalkeeper;

  /// No description provided for @championshipFormSubmitCreate.
  ///
  /// In pt, this message translates to:
  /// **'CADASTRAR CAMPEONATO'**
  String get championshipFormSubmitCreate;

  /// No description provided for @championshipFormCreated.
  ///
  /// In pt, this message translates to:
  /// **'Campeonato cadastrado!'**
  String get championshipFormCreated;

  /// No description provided for @championshipFormSaved.
  ///
  /// In pt, this message translates to:
  /// **'Campeonato atualizado!'**
  String get championshipFormSaved;

  /// No description provided for @championshipFormLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar as regiões e os times.'**
  String get championshipFormLoadError;

  /// No description provided for @championshipRulesOpen.
  ///
  /// In pt, this message translates to:
  /// **'Abrir regulamento'**
  String get championshipRulesOpen;

  /// No description provided for @championshipRulesOpenError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o regulamento.'**
  String get championshipRulesOpenError;

  /// No description provided for @homePublishChampionship.
  ///
  /// In pt, this message translates to:
  /// **'Campeonato'**
  String get homePublishChampionship;

  /// No description provided for @championshipsCurrentBadge.
  ///
  /// In pt, this message translates to:
  /// **'EM ANDAMENTO'**
  String get championshipsCurrentBadge;

  /// No description provided for @championshipClosedBadge.
  ///
  /// In pt, this message translates to:
  /// **'ENCERRADA'**
  String get championshipClosedBadge;

  /// No description provided for @championshipClose.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar competição'**
  String get championshipClose;

  /// No description provided for @championshipReopen.
  ///
  /// In pt, this message translates to:
  /// **'Reabrir competição'**
  String get championshipReopen;

  /// No description provided for @championshipCloseTitle.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar {title}'**
  String championshipCloseTitle(String title);

  /// No description provided for @championshipCloseHint.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o campeão (e o vice, se quiser). Encerrada, ninguém cria partidas nem inscreve times ou atletas nela; as partidas que já existem continuam editáveis.'**
  String get championshipCloseHint;

  /// No description provided for @championshipCloseNoTeams.
  ///
  /// In pt, this message translates to:
  /// **'A competição não tem times inscritos.'**
  String get championshipCloseNoTeams;

  /// No description provided for @championshipChampionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Campeão'**
  String get championshipChampionLabel;

  /// No description provided for @championshipRunnerUpLabel.
  ///
  /// In pt, this message translates to:
  /// **'Vice'**
  String get championshipRunnerUpLabel;

  /// No description provided for @championshipCloseConfirm.
  ///
  /// In pt, this message translates to:
  /// **'ENCERRAR'**
  String get championshipCloseConfirm;

  /// No description provided for @championshipClosedDone.
  ///
  /// In pt, this message translates to:
  /// **'Competição encerrada! {team} é o campeão.'**
  String championshipClosedDone(String team);

  /// No description provided for @championshipReopenTitle.
  ///
  /// In pt, this message translates to:
  /// **'Reabrir a competição?'**
  String get championshipReopenTitle;

  /// No description provided for @championshipReopenMessage.
  ///
  /// In pt, this message translates to:
  /// **'O campeão sai e o card de campeão some do feed. Partidas e inscrições voltam a ser liberadas.'**
  String get championshipReopenMessage;

  /// No description provided for @championshipReopenDone.
  ///
  /// In pt, this message translates to:
  /// **'Competição reaberta.'**
  String get championshipReopenDone;

  /// No description provided for @championshipChampionTitle.
  ///
  /// In pt, this message translates to:
  /// **'CAMPEÃO'**
  String get championshipChampionTitle;

  /// No description provided for @championshipRunnerUp.
  ///
  /// In pt, this message translates to:
  /// **'Vice: {team}'**
  String championshipRunnerUp(String team);

  /// No description provided for @championshipClosedChip.
  ///
  /// In pt, this message translates to:
  /// **'Encerrada · {team}'**
  String championshipClosedChip(String team);

  /// No description provided for @championshipClosedShort.
  ///
  /// In pt, this message translates to:
  /// **'Encerrada'**
  String get championshipClosedShort;

  /// No description provided for @championCardSeason.
  ///
  /// In pt, this message translates to:
  /// **'Temporada {season}'**
  String championCardSeason(String season);

  /// No description provided for @championCardAction.
  ///
  /// In pt, this message translates to:
  /// **'Ver competição'**
  String get championCardAction;

  /// No description provided for @championCardShare.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get championCardShare;

  /// No description provided for @fantasyChampionArtTitle.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar campeão do Fantasy'**
  String get fantasyChampionArtTitle;

  /// No description provided for @fantasyChampionArtSeal.
  ///
  /// In pt, this message translates to:
  /// **'ARENA FANTASY'**
  String get fantasyChampionArtSeal;

  /// No description provided for @fantasyChampionArtAreChampions.
  ///
  /// In pt, this message translates to:
  /// **'SÃO CAMPEÕES!'**
  String get fantasyChampionArtAreChampions;

  /// No description provided for @fantasyChampionArtParticipants.
  ///
  /// In pt, this message translates to:
  /// **'entre {count} participantes'**
  String fantasyChampionArtParticipants(int count);

  /// No description provided for @fantasyChampionArtShareText.
  ///
  /// In pt, this message translates to:
  /// **'🏆 {names} é campeão do Arena Fantasy · {championship} com {points} pts! Monte seu time grátis e dispute o próximo: {link}'**
  String fantasyChampionArtShareText(
      String names, String championship, String points, String link);

  /// No description provided for @championArtTitle.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar campeão'**
  String get championArtTitle;

  /// No description provided for @championArtTemplateChampion.
  ///
  /// In pt, this message translates to:
  /// **'Campeão'**
  String get championArtTemplateChampion;

  /// No description provided for @championArtTemplateTrophy.
  ///
  /// In pt, this message translates to:
  /// **'Troféu'**
  String get championArtTemplateTrophy;

  /// No description provided for @championArtIsChampion.
  ///
  /// In pt, this message translates to:
  /// **'É CAMPEÃO!'**
  String get championArtIsChampion;

  /// No description provided for @championArtShareText.
  ///
  /// In pt, this message translates to:
  /// **'🏆 {team} é campeão! {championship}. Acompanhe o futebol da sua região no Arena Football:'**
  String championArtShareText(String team, String championship);

  /// No description provided for @championshipsPrevious.
  ///
  /// In pt, this message translates to:
  /// **'Anteriores'**
  String get championshipsPrevious;

  /// No description provided for @championshipTabOverview.
  ///
  /// In pt, this message translates to:
  /// **'Visão geral'**
  String get championshipTabOverview;

  /// No description provided for @championshipTabMatches.
  ///
  /// In pt, this message translates to:
  /// **'Jogos'**
  String get championshipTabMatches;

  /// No description provided for @championshipTabTeams.
  ///
  /// In pt, this message translates to:
  /// **'Times'**
  String get championshipTabTeams;

  /// No description provided for @championshipTabRules.
  ///
  /// In pt, this message translates to:
  /// **'Regulamento'**
  String get championshipTabRules;

  /// No description provided for @championshipRulesEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Regulamento ainda não publicado'**
  String get championshipRulesEmpty;

  /// No description provided for @championshipTeamsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Times ainda não definidos'**
  String get championshipTeamsEmpty;

  /// No description provided for @championshipGroupsAndStandings.
  ///
  /// In pt, this message translates to:
  /// **'Grupos e classificação'**
  String get championshipGroupsAndStandings;

  /// No description provided for @championshipSeasonShort.
  ///
  /// In pt, this message translates to:
  /// **'Temporada {season}'**
  String championshipSeasonShort(String season);

  /// No description provided for @championshipOverviewEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Premiação e informações ainda não publicadas'**
  String get championshipOverviewEmpty;

  /// No description provided for @championshipAbout.
  ///
  /// In pt, this message translates to:
  /// **'Sobre'**
  String get championshipAbout;

  /// No description provided for @seasonsPanelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Temporadas'**
  String get seasonsPanelTitle;

  /// No description provided for @seasonsCurrentLabel.
  ///
  /// In pt, this message translates to:
  /// **'Temporada atual'**
  String get seasonsCurrentLabel;

  /// No description provided for @seasonsCurrentInfo.
  ///
  /// In pt, this message translates to:
  /// **'Times, partidas, jogadores e campeonatos novos são gravados nesta temporada.'**
  String get seasonsCurrentInfo;

  /// No description provided for @seasonsAvailable.
  ///
  /// In pt, this message translates to:
  /// **'Temporadas disponíveis'**
  String get seasonsAvailable;

  /// No description provided for @seasonsCurrentTag.
  ///
  /// In pt, this message translates to:
  /// **'Atual'**
  String get seasonsCurrentTag;

  /// No description provided for @seasonsStartTitle.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar temporada {season}'**
  String seasonsStartTitle(String season);

  /// No description provided for @seasonsStartInfo.
  ///
  /// In pt, this message translates to:
  /// **'A temporada {current} fica guardada para consulta no seletor de temporada. Nada é apagado.'**
  String seasonsStartInfo(String current);

  /// No description provided for @seasonsCopyTeams.
  ///
  /// In pt, this message translates to:
  /// **'Copiar os times da temporada atual'**
  String get seasonsCopyTeams;

  /// No description provided for @seasonsCopyTeamsHint.
  ///
  /// In pt, this message translates to:
  /// **'Os times entram na nova temporada com a classificação zerada. Os elencos começam vazios.'**
  String get seasonsCopyTeamsHint;

  /// No description provided for @seasonsStartButton.
  ///
  /// In pt, this message translates to:
  /// **'INICIAR TEMPORADA {season}'**
  String seasonsStartButton(String season);

  /// No description provided for @seasonsConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar a temporada {season}?'**
  String seasonsConfirmTitle(String season);

  /// No description provided for @seasonsConfirmMessage.
  ///
  /// In pt, this message translates to:
  /// **'Todos os usuários passam a ver {season} como temporada atual e os novos cadastros vão para ela. Não dá para desfazer pelo app.'**
  String seasonsConfirmMessage(String season);

  /// No description provided for @seasonsConfirmAction.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar'**
  String get seasonsConfirmAction;

  /// No description provided for @seasonsStarted.
  ///
  /// In pt, this message translates to:
  /// **'Temporada {season} iniciada!'**
  String seasonsStarted(String season);

  /// No description provided for @matchFormNoChampionship.
  ///
  /// In pt, this message translates to:
  /// **'Sem campeonato (amistoso)'**
  String get matchFormNoChampionship;

  /// No description provided for @matchFormNoChampionshipHint.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum campeonato na região nesta temporada; cadastre em Painel do admin → Campeonatos.'**
  String get matchFormNoChampionshipHint;

  /// No description provided for @matchFormPickChampionship.
  ///
  /// In pt, this message translates to:
  /// **'Campeonato da partida'**
  String get matchFormPickChampionship;

  /// No description provided for @matchFormChampionshipSearch.
  ///
  /// In pt, this message translates to:
  /// **'Buscar campeonato'**
  String get matchFormChampionshipSearch;

  /// No description provided for @matchFormChampionshipNoResults.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum campeonato com esse nome'**
  String get matchFormChampionshipNoResults;

  /// No description provided for @matchFormChampionship.
  ///
  /// In pt, this message translates to:
  /// **'Campeonato'**
  String get matchFormChampionship;

  /// No description provided for @matchRoundTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fase'**
  String get matchRoundTitle;

  /// No description provided for @matchRoundPick.
  ///
  /// In pt, this message translates to:
  /// **'Fase da partida'**
  String get matchRoundPick;

  /// No description provided for @matchRoundNone.
  ///
  /// In pt, this message translates to:
  /// **'Sem fase definida'**
  String get matchRoundNone;

  /// No description provided for @matchRoundGroupsSection.
  ///
  /// In pt, this message translates to:
  /// **'Fase de grupos · conta na tabela do grupo'**
  String get matchRoundGroupsSection;

  /// No description provided for @matchRoundKnockoutSection.
  ///
  /// In pt, this message translates to:
  /// **'Mata-mata · não conta na tabela'**
  String get matchRoundKnockoutSection;

  /// No description provided for @matchRoundGroup.
  ///
  /// In pt, this message translates to:
  /// **'Grupo {name}'**
  String matchRoundGroup(String name);

  /// No description provided for @matchRoundSuggested.
  ///
  /// In pt, this message translates to:
  /// **'Sugerido pelos times: os dois estão nesse grupo.'**
  String get matchRoundSuggested;

  /// No description provided for @matchRoundMismatch.
  ///
  /// In pt, this message translates to:
  /// **'Os times não estão no {group}: a partida não vai contar na tabela.'**
  String matchRoundMismatch(String group);

  /// No description provided for @matchStageRoundOf16.
  ///
  /// In pt, this message translates to:
  /// **'Oitavas de final'**
  String get matchStageRoundOf16;

  /// No description provided for @matchStageQuarterFinal.
  ///
  /// In pt, this message translates to:
  /// **'Quartas de final'**
  String get matchStageQuarterFinal;

  /// No description provided for @matchStageSemiFinal.
  ///
  /// In pt, this message translates to:
  /// **'Semifinal'**
  String get matchStageSemiFinal;

  /// No description provided for @matchStageThirdPlace.
  ///
  /// In pt, this message translates to:
  /// **'Disputa de 3º lugar'**
  String get matchStageThirdPlace;

  /// No description provided for @matchStageFinal.
  ///
  /// In pt, this message translates to:
  /// **'Final'**
  String get matchStageFinal;

  /// No description provided for @matchStageOther.
  ///
  /// In pt, this message translates to:
  /// **'Outra fase (mata-mata)'**
  String get matchStageOther;

  /// No description provided for @matchStageBadgeRoundOf16.
  ///
  /// In pt, this message translates to:
  /// **'OITAVAS'**
  String get matchStageBadgeRoundOf16;

  /// No description provided for @matchStageBadgeQuarterFinal.
  ///
  /// In pt, this message translates to:
  /// **'QUARTAS'**
  String get matchStageBadgeQuarterFinal;

  /// No description provided for @matchStageBadgeSemiFinal.
  ///
  /// In pt, this message translates to:
  /// **'SEMIFINAL'**
  String get matchStageBadgeSemiFinal;

  /// No description provided for @matchStageBadgeThirdPlace.
  ///
  /// In pt, this message translates to:
  /// **'3º LUGAR'**
  String get matchStageBadgeThirdPlace;

  /// No description provided for @matchStageBadgeFinal.
  ///
  /// In pt, this message translates to:
  /// **'FINAL'**
  String get matchStageBadgeFinal;

  /// No description provided for @matchStageBadgeOther.
  ///
  /// In pt, this message translates to:
  /// **'MATA-MATA'**
  String get matchStageBadgeOther;

  /// No description provided for @matchdayTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rodada'**
  String get matchdayTitle;

  /// No description provided for @matchdayNone.
  ///
  /// In pt, this message translates to:
  /// **'Sem rodada'**
  String get matchdayNone;

  /// No description provided for @matchdayValue.
  ///
  /// In pt, this message translates to:
  /// **'{number}ª rodada'**
  String matchdayValue(int number);

  /// No description provided for @matchdayBadge.
  ///
  /// In pt, this message translates to:
  /// **'RODADA {number}'**
  String matchdayBadge(int number);

  /// No description provided for @matchdaySuggested.
  ///
  /// In pt, this message translates to:
  /// **'Rodada sugerida pelos jogos da competição perto dessa data.'**
  String get matchdaySuggested;

  /// No description provided for @matchdayLess.
  ///
  /// In pt, this message translates to:
  /// **'Rodada anterior'**
  String get matchdayLess;

  /// No description provided for @matchdayMore.
  ///
  /// In pt, this message translates to:
  /// **'Próxima rodada'**
  String get matchdayMore;

  /// No description provided for @fantasyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Arena Fantasy'**
  String get fantasyTitle;

  /// No description provided for @fantasyActive.
  ///
  /// In pt, this message translates to:
  /// **'Fantasy ativado'**
  String get fantasyActive;

  /// No description provided for @fantasyActiveOn.
  ///
  /// In pt, this message translates to:
  /// **'Torcedores podem entrar e montar o time nas rodadas abertas deste campeonato.'**
  String get fantasyActiveOn;

  /// No description provided for @fantasyActiveOff.
  ///
  /// In pt, this message translates to:
  /// **'Desligado: ninguém entra nem troca a escalação. Nada é apagado (histórico e pontos ficam).'**
  String get fantasyActiveOff;

  /// No description provided for @fantasyParticipants.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 participante} other{{count} participantes}}'**
  String fantasyParticipants(int count);

  /// No description provided for @fantasyParams.
  ///
  /// In pt, this message translates to:
  /// **'Pontuação'**
  String get fantasyParams;

  /// No description provided for @fantasyMinMinutes.
  ///
  /// In pt, this message translates to:
  /// **'Mínimo para pontuar'**
  String get fantasyMinMinutes;

  /// No description provided for @fantasyMinMinutesHint.
  ///
  /// In pt, this message translates to:
  /// **'Abaixo disso o atleta não pontua na rodada.'**
  String get fantasyMinMinutesHint;

  /// No description provided for @fantasyDefenseMinutes.
  ///
  /// In pt, this message translates to:
  /// **'Mínimo para o bônus defensivo'**
  String get fantasyDefenseMinutes;

  /// No description provided for @fantasyDefenseMinutesHint.
  ///
  /// In pt, this message translates to:
  /// **'Jogo sem sofrer gols só vale com esse tempo em campo.'**
  String get fantasyDefenseMinutesHint;

  /// No description provided for @fantasyCaptain.
  ///
  /// In pt, this message translates to:
  /// **'Multiplicador do capitão'**
  String get fantasyCaptain;

  /// No description provided for @fantasyCaptainHint.
  ///
  /// In pt, this message translates to:
  /// **'Vale também para pontuação negativa.'**
  String get fantasyCaptainHint;

  /// No description provided for @fantasyMinutesValue.
  ///
  /// In pt, this message translates to:
  /// **'{minutes} min'**
  String fantasyMinutesValue(int minutes);

  /// No description provided for @fantasyRestoreDefaults.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar padrões (20 min · 45 min · 1,5×)'**
  String get fantasyRestoreDefaults;

  /// No description provided for @fantasyParamsNote.
  ///
  /// In pt, this message translates to:
  /// **'Os parâmetros valem para as próximas rodadas: cada rodada guarda os seus ao fechar, e rodadas fechadas não mudam.'**
  String get fantasyParamsNote;

  /// No description provided for @fantasySave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get fantasySave;

  /// No description provided for @fantasySaved.
  ///
  /// In pt, this message translates to:
  /// **'Arena Fantasy salvo.'**
  String get fantasySaved;

  /// No description provided for @fantasySaveError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar o Arena Fantasy.'**
  String get fantasySaveError;

  /// No description provided for @fantasyErrorRange.
  ///
  /// In pt, this message translates to:
  /// **'Os minutos vão de 0 a 120.'**
  String get fantasyErrorRange;

  /// No description provided for @fantasyErrorDefenseBelowMin.
  ///
  /// In pt, this message translates to:
  /// **'O mínimo do bônus defensivo não pode ser menor que o mínimo para pontuar.'**
  String get fantasyErrorDefenseBelowMin;

  /// No description provided for @fantasyErrorCaptain.
  ///
  /// In pt, this message translates to:
  /// **'O capitão vai de 1× a 3×.'**
  String get fantasyErrorCaptain;

  /// No description provided for @fantasySlotGoalkeeper.
  ///
  /// In pt, this message translates to:
  /// **'GOL'**
  String get fantasySlotGoalkeeper;

  /// No description provided for @fantasySlotDefender.
  ///
  /// In pt, this message translates to:
  /// **'ZAG'**
  String get fantasySlotDefender;

  /// No description provided for @fantasySlotMidfielder.
  ///
  /// In pt, this message translates to:
  /// **'MEI'**
  String get fantasySlotMidfielder;

  /// No description provided for @fantasySlotForward.
  ///
  /// In pt, this message translates to:
  /// **'ATA'**
  String get fantasySlotForward;

  /// No description provided for @fantasySlotFlex.
  ///
  /// In pt, this message translates to:
  /// **'LIVRE'**
  String get fantasySlotFlex;

  /// No description provided for @fantasyPickGoalkeeper.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o goleiro'**
  String get fantasyPickGoalkeeper;

  /// No description provided for @fantasyPickDefender.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o zagueiro'**
  String get fantasyPickDefender;

  /// No description provided for @fantasyPickMidfielder.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o meio-campista'**
  String get fantasyPickMidfielder;

  /// No description provided for @fantasyPickForward.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o atacante'**
  String get fantasyPickForward;

  /// No description provided for @fantasyPickFlex.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o atleta da vaga livre'**
  String get fantasyPickFlex;

  /// No description provided for @fantasyRoundLocked.
  ///
  /// In pt, this message translates to:
  /// **'Travada'**
  String get fantasyRoundLocked;

  /// No description provided for @fantasyClosesIn.
  ///
  /// In pt, this message translates to:
  /// **'Fecha em {time}'**
  String fantasyClosesIn(String time);

  /// No description provided for @fantasyCaptainShort.
  ///
  /// In pt, this message translates to:
  /// **'C'**
  String get fantasyCaptainShort;

  /// No description provided for @fantasyFilterTeam.
  ///
  /// In pt, this message translates to:
  /// **'Filtrar por time'**
  String get fantasyFilterTeam;

  /// No description provided for @fantasySearchAthlete.
  ///
  /// In pt, this message translates to:
  /// **'Buscar atleta'**
  String get fantasySearchAthlete;

  /// No description provided for @fantasyFilterAll.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get fantasyFilterAll;

  /// No description provided for @fantasyFilterAllTeams.
  ///
  /// In pt, this message translates to:
  /// **'Todos os times'**
  String get fantasyFilterAllTeams;

  /// No description provided for @fantasyNoAthletes.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum atleta inscrito nessa posição.'**
  String get fantasyNoAthletes;

  /// No description provided for @fantasyInLineup.
  ///
  /// In pt, this message translates to:
  /// **'na escalação'**
  String get fantasyInLineup;

  /// No description provided for @fantasyAthleteStats.
  ///
  /// In pt, this message translates to:
  /// **'{goals} G · {assists} A'**
  String fantasyAthleteStats(int goals, int assists);

  /// No description provided for @fantasySwapAthlete.
  ///
  /// In pt, this message translates to:
  /// **'Trocar atleta'**
  String get fantasySwapAthlete;

  /// No description provided for @fantasyMakeCaptain.
  ///
  /// In pt, this message translates to:
  /// **'Tornar capitão'**
  String get fantasyMakeCaptain;

  /// No description provided for @fantasyRemoveAthlete.
  ///
  /// In pt, this message translates to:
  /// **'Tirar da escalação'**
  String get fantasyRemoveAthlete;

  /// No description provided for @fantasyErrorIncomplete.
  ///
  /// In pt, this message translates to:
  /// **'Preencha as {count} vagas.'**
  String fantasyErrorIncomplete(int count);

  /// No description provided for @fantasyErrorCaptainMissing.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o capitão: toque no \"C\" de um atleta.'**
  String get fantasyErrorCaptainMissing;

  /// No description provided for @fantasyErrorDuplicate.
  ///
  /// In pt, this message translates to:
  /// **'O mesmo atleta não pode ocupar duas vagas.'**
  String get fantasyErrorDuplicate;

  /// No description provided for @fantasyErrorPosition.
  ///
  /// In pt, this message translates to:
  /// **'Algum atleta está fora da posição da vaga.'**
  String get fantasyErrorPosition;

  /// No description provided for @fantasyJoined.
  ///
  /// In pt, this message translates to:
  /// **'Você entrou no Arena Fantasy!'**
  String get fantasyJoined;

  /// No description provided for @fantasyLineupSaved.
  ///
  /// In pt, this message translates to:
  /// **'Escalação confirmada.'**
  String get fantasyLineupSaved;

  /// No description provided for @fantasyLineupSaveError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar a escalação.'**
  String get fantasyLineupSaveError;

  /// No description provided for @fantasyConfirmLineup.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar escalação'**
  String get fantasyConfirmLineup;

  /// No description provided for @fantasyInactive.
  ///
  /// In pt, this message translates to:
  /// **'O Arena Fantasy deste campeonato está desligado.'**
  String get fantasyInactive;

  /// No description provided for @fantasyGuest.
  ///
  /// In pt, this message translates to:
  /// **'Entre na sua conta para jogar o Arena Fantasy.'**
  String get fantasyGuest;

  /// No description provided for @fantasyNoOpenRound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma rodada aberta agora. A próxima abre quando as partidas da rodada forem cadastradas.'**
  String get fantasyNoOpenRound;

  /// No description provided for @fantasyNoOpenRoundShort.
  ///
  /// In pt, this message translates to:
  /// **'Sem rodada'**
  String get fantasyNoOpenRoundShort;

  /// No description provided for @fantasyCopiedLineup.
  ///
  /// In pt, this message translates to:
  /// **'Escalação copiada da rodada anterior. Troque o que quiser até o prazo.'**
  String get fantasyCopiedLineup;

  /// No description provided for @fantasyLockedNotice.
  ///
  /// In pt, this message translates to:
  /// **'Prazo encerrado: a escalação desta rodada está travada.'**
  String get fantasyLockedNotice;

  /// No description provided for @fantasyCaptainTip.
  ///
  /// In pt, this message translates to:
  /// **'Toque no \"C\" para escolher o capitão: ele pontua {mult}.'**
  String fantasyCaptainTip(String mult);

  /// No description provided for @fantasyDiscard.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer alterações'**
  String get fantasyDiscard;

  /// No description provided for @fantasyRoundTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rodada {number}'**
  String fantasyRoundTitle(int number);

  /// No description provided for @fantasyJoinTitle.
  ///
  /// In pt, this message translates to:
  /// **'Monte seu time no Arena Fantasy'**
  String get fantasyJoinTitle;

  /// No description provided for @fantasyJoinText.
  ///
  /// In pt, this message translates to:
  /// **'Escolha {count} atletas do campeonato e um capitão. Eles pontuam pelo desempenho real nas partidas. Você joga a partir da próxima rodada aberta.'**
  String fantasyJoinText(int count);

  /// No description provided for @fantasyJoin.
  ///
  /// In pt, this message translates to:
  /// **'Entrar no Arena Fantasy'**
  String get fantasyJoin;

  /// No description provided for @fantasyEntrySubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Monte seu time com os atletas do campeonato'**
  String get fantasyEntrySubtitle;

  /// No description provided for @fantasyEntryRound.
  ///
  /// In pt, this message translates to:
  /// **'Rodada {number} aberta · monte seu time'**
  String fantasyEntryRound(int number);

  /// No description provided for @fantasyEntryAction.
  ///
  /// In pt, this message translates to:
  /// **'Jogar'**
  String get fantasyEntryAction;

  /// No description provided for @fantasyBadgePlay.
  ///
  /// In pt, this message translates to:
  /// **'Escalar!'**
  String get fantasyBadgePlay;

  /// No description provided for @fantasyBadgeIdle.
  ///
  /// In pt, this message translates to:
  /// **'Fantasy'**
  String get fantasyBadgeIdle;

  /// No description provided for @fantasyBadgeRoundOpen.
  ///
  /// In pt, this message translates to:
  /// **'Rodada {number} aberta'**
  String fantasyBadgeRoundOpen(int number);

  /// No description provided for @fantasyBadgeNoRound.
  ///
  /// In pt, this message translates to:
  /// **'Sem rodada aberta'**
  String get fantasyBadgeNoRound;

  /// No description provided for @fantasyRankingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ranking do Fantasy'**
  String get fantasyRankingTitle;

  /// No description provided for @fantasyTabRound.
  ///
  /// In pt, this message translates to:
  /// **'Rodada'**
  String get fantasyTabRound;

  /// No description provided for @fantasyTabOverall.
  ///
  /// In pt, this message translates to:
  /// **'Geral'**
  String get fantasyTabOverall;

  /// No description provided for @fantasyTabHistory.
  ///
  /// In pt, this message translates to:
  /// **'Histórico'**
  String get fantasyTabHistory;

  /// No description provided for @fantasyNoClosedRound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma rodada fechada ainda. O ranking da rodada aparece depois do prazo.'**
  String get fantasyNoClosedRound;

  /// No description provided for @fantasyRoundPartial.
  ///
  /// In pt, this message translates to:
  /// **'Parcial: ainda há partidas da rodada'**
  String get fantasyRoundPartial;

  /// No description provided for @fantasyAwaitingScore.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando apuração'**
  String get fantasyAwaitingScore;

  /// No description provided for @fantasyRankingEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém pontuou ainda.'**
  String get fantasyRankingEmpty;

  /// No description provided for @fantasyNotPlayedRound.
  ///
  /// In pt, this message translates to:
  /// **'Você não escalou nesta rodada.'**
  String get fantasyNotPlayedRound;

  /// No description provided for @fantasyNotJoined.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não entrou no Arena Fantasy deste campeonato.'**
  String get fantasyNotJoined;

  /// No description provided for @fantasyHistoryEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não jogou nenhuma rodada.'**
  String get fantasyHistoryEmpty;

  /// No description provided for @fantasyMyPosition.
  ///
  /// In pt, this message translates to:
  /// **'Sua posição'**
  String get fantasyMyPosition;

  /// No description provided for @fantasyChampionTitle.
  ///
  /// In pt, this message translates to:
  /// **'CAMPEÃO DO ARENA FANTASY'**
  String get fantasyChampionTitle;

  /// No description provided for @fantasyChampionsTitle.
  ///
  /// In pt, this message translates to:
  /// **'CAMPEÕES DO ARENA FANTASY'**
  String get fantasyChampionsTitle;

  /// No description provided for @fantasyPointsValue.
  ///
  /// In pt, this message translates to:
  /// **'{points} pts'**
  String fantasyPointsValue(String points);

  /// No description provided for @fantasyUnknownAthlete.
  ///
  /// In pt, this message translates to:
  /// **'Atleta'**
  String get fantasyUnknownAthlete;

  /// No description provided for @fantasyMyTotal.
  ///
  /// In pt, this message translates to:
  /// **'Seu total no Fantasy'**
  String get fantasyMyTotal;

  /// No description provided for @fantasySeeRanking.
  ///
  /// In pt, this message translates to:
  /// **'Ver ranking'**
  String get fantasySeeRanking;

  /// No description provided for @fantasyFollowTitle.
  ///
  /// In pt, this message translates to:
  /// **'Acompanhar'**
  String get fantasyFollowTitle;

  /// No description provided for @fantasyFollowRounds.
  ///
  /// In pt, this message translates to:
  /// **'Rodadas e apuração'**
  String get fantasyFollowRounds;

  /// No description provided for @fantasyFollowParticipants.
  ///
  /// In pt, this message translates to:
  /// **'Participantes'**
  String get fantasyFollowParticipants;

  /// No description provided for @fantasyAdminRounds.
  ///
  /// In pt, this message translates to:
  /// **'Rodadas'**
  String get fantasyAdminRounds;

  /// No description provided for @fantasyAdminParticipants.
  ///
  /// In pt, this message translates to:
  /// **'Participantes'**
  String get fantasyAdminParticipants;

  /// No description provided for @fantasyAdminNoRounds.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma rodada ainda. Marque a rodada nas partidas do campeonato.'**
  String get fantasyAdminNoRounds;

  /// No description provided for @fantasyAdminNoParticipants.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém entrou ainda.'**
  String get fantasyAdminNoParticipants;

  /// No description provided for @fantasyAdminNoLineups.
  ///
  /// In pt, this message translates to:
  /// **'Sem escalação em rodada fechada.'**
  String get fantasyAdminNoLineups;

  /// No description provided for @fantasyStatusOpen.
  ///
  /// In pt, this message translates to:
  /// **'ABERTA'**
  String get fantasyStatusOpen;

  /// No description provided for @fantasyStatusClosed.
  ///
  /// In pt, this message translates to:
  /// **'FECHADA'**
  String get fantasyStatusClosed;

  /// No description provided for @fantasyStatusEmpty.
  ///
  /// In pt, this message translates to:
  /// **'SEM PARTIDAS'**
  String get fantasyStatusEmpty;

  /// No description provided for @fantasyStatusFinished.
  ///
  /// In pt, this message translates to:
  /// **'FINALIZADA'**
  String get fantasyStatusFinished;

  /// No description provided for @fantasyAdminDeadline.
  ///
  /// In pt, this message translates to:
  /// **'Prazo: {when}'**
  String fantasyAdminDeadline(String when);

  /// No description provided for @fantasyAdminMatches.
  ///
  /// In pt, this message translates to:
  /// **'Partidas terminadas: {finished} de {total}'**
  String fantasyAdminMatches(int finished, int total);

  /// No description provided for @fantasyAdminLineups.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 escalação apurada} other{{count} escalações apuradas}}'**
  String fantasyAdminLineups(int count);

  /// No description provided for @fantasyAdminScoredAt.
  ///
  /// In pt, this message translates to:
  /// **'Apurada em {when}'**
  String fantasyAdminScoredAt(String when);

  /// No description provided for @fantasyAdminNotScored.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não apurada'**
  String get fantasyAdminNotScored;

  /// No description provided for @fantasyAdminParams.
  ///
  /// In pt, this message translates to:
  /// **'Parâmetros: {min} min · {defense} min · {captain}'**
  String fantasyAdminParams(int min, int defense, String captain);

  /// No description provided for @fantasyAdminSince.
  ///
  /// In pt, this message translates to:
  /// **'Desde a rodada {round}'**
  String fantasyAdminSince(int round);

  /// No description provided for @fantasyAdminSinceStart.
  ///
  /// In pt, this message translates to:
  /// **'Desde o início'**
  String get fantasyAdminSinceStart;

  /// No description provided for @fantasyLoadMore.
  ///
  /// In pt, this message translates to:
  /// **'Carregar mais'**
  String get fantasyLoadMore;

  /// No description provided for @fantasyRescore.
  ///
  /// In pt, this message translates to:
  /// **'Reapurar rodadas'**
  String get fantasyRescore;

  /// No description provided for @fantasyRescoreTitle.
  ///
  /// In pt, this message translates to:
  /// **'Reapurar as rodadas?'**
  String get fantasyRescoreTitle;

  /// No description provided for @fantasyRescoreText.
  ///
  /// In pt, this message translates to:
  /// **'Todas as rodadas fechadas são recalculadas pela súmula atual. Os pontos só mudam onde a súmula ou os cadastros mudaram; nada é somado duas vezes.'**
  String get fantasyRescoreText;

  /// No description provided for @fantasyRescoreRequested.
  ///
  /// In pt, this message translates to:
  /// **'Reapuração pedida. Pode levar alguns segundos.'**
  String get fantasyRescoreRequested;

  /// No description provided for @fantasyRescoreError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível pedir a reapuração.'**
  String get fantasyRescoreError;

  /// No description provided for @fantasyCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get fantasyCancel;

  /// No description provided for @fantasyRuleBase.
  ///
  /// In pt, this message translates to:
  /// **'Pontuação-base'**
  String get fantasyRuleBase;

  /// No description provided for @fantasyRuleGoal.
  ///
  /// In pt, this message translates to:
  /// **'Gols'**
  String get fantasyRuleGoal;

  /// No description provided for @fantasyRuleAssist.
  ///
  /// In pt, this message translates to:
  /// **'Assistências'**
  String get fantasyRuleAssist;

  /// No description provided for @fantasyRuleWin.
  ///
  /// In pt, this message translates to:
  /// **'Vitória'**
  String get fantasyRuleWin;

  /// No description provided for @fantasyRuleLoss.
  ///
  /// In pt, this message translates to:
  /// **'Derrota'**
  String get fantasyRuleLoss;

  /// No description provided for @fantasyRuleDraw.
  ///
  /// In pt, this message translates to:
  /// **'Empate'**
  String get fantasyRuleDraw;

  /// No description provided for @fantasyRuleYellow.
  ///
  /// In pt, this message translates to:
  /// **'Cartão amarelo'**
  String get fantasyRuleYellow;

  /// No description provided for @fantasyRuleRed.
  ///
  /// In pt, this message translates to:
  /// **'Cartão vermelho'**
  String get fantasyRuleRed;

  /// No description provided for @fantasyRulePenaltySaved.
  ///
  /// In pt, this message translates to:
  /// **'Pênalti defendido (goleiro)'**
  String get fantasyRulePenaltySaved;

  /// No description provided for @fantasyRulePenaltyMissed.
  ///
  /// In pt, this message translates to:
  /// **'Pênalti perdido'**
  String get fantasyRulePenaltyMissed;

  /// No description provided for @fantasyRuleConceded.
  ///
  /// In pt, this message translates to:
  /// **'Gols sofridos'**
  String get fantasyRuleConceded;

  /// No description provided for @fantasyRuleTeamGoals.
  ///
  /// In pt, this message translates to:
  /// **'Gols da equipe'**
  String get fantasyRuleTeamGoals;

  /// No description provided for @fantasyRuleCleanSheet.
  ///
  /// In pt, this message translates to:
  /// **'Sem sofrer gols'**
  String get fantasyRuleCleanSheet;

  /// No description provided for @fantasyRulesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Regras e pontuação'**
  String get fantasyRulesTitle;

  /// No description provided for @fantasyRulesSeeRules.
  ///
  /// In pt, this message translates to:
  /// **'Ver regras'**
  String get fantasyRulesSeeRules;

  /// No description provided for @fantasyRulesDefaultsNote.
  ///
  /// In pt, this message translates to:
  /// **'Os minutos e o multiplicador do capitão abaixo são os padrões e podem variar por campeonato.'**
  String get fantasyRulesDefaultsNote;

  /// No description provided for @fantasyRulesHowToPlay.
  ///
  /// In pt, this message translates to:
  /// **'Como jogar'**
  String get fantasyRulesHowToPlay;

  /// No description provided for @fantasyRulesHowToPlayText.
  ///
  /// In pt, this message translates to:
  /// **'Escale {count} atletas, um em cada vaga, e escolha 1 capitão. Só entram atletas inscritos no campeonato.'**
  String fantasyRulesHowToPlayText(int count);

  /// No description provided for @fantasyRulesSlotGoalkeeper.
  ///
  /// In pt, this message translates to:
  /// **'Goleiro'**
  String get fantasyRulesSlotGoalkeeper;

  /// No description provided for @fantasyRulesSlotDefender.
  ///
  /// In pt, this message translates to:
  /// **'Zagueiro ou lateral'**
  String get fantasyRulesSlotDefender;

  /// No description provided for @fantasyRulesSlotMidfielder.
  ///
  /// In pt, this message translates to:
  /// **'Volante ou meia'**
  String get fantasyRulesSlotMidfielder;

  /// No description provided for @fantasyRulesSlotForward.
  ///
  /// In pt, this message translates to:
  /// **'Atacante'**
  String get fantasyRulesSlotForward;

  /// No description provided for @fantasyRulesSlotFlex.
  ///
  /// In pt, this message translates to:
  /// **'Qualquer posição'**
  String get fantasyRulesSlotFlex;

  /// No description provided for @fantasyRulesFlexNote.
  ///
  /// In pt, this message translates to:
  /// **'Na vaga LIVRE, o atleta pontua pela posição dele no cadastro.'**
  String get fantasyRulesFlexNote;

  /// No description provided for @fantasyRulesRound.
  ///
  /// In pt, this message translates to:
  /// **'Rodada e prazo'**
  String get fantasyRulesRound;

  /// No description provided for @fantasyRulesRoundLock.
  ///
  /// In pt, this message translates to:
  /// **'A escalação trava quando começa o 1º jogo da rodada.'**
  String get fantasyRulesRoundLock;

  /// No description provided for @fantasyRulesRoundCopy.
  ///
  /// In pt, this message translates to:
  /// **'Não mexeu na escalação? Ela é copiada para a próxima rodada.'**
  String get fantasyRulesRoundCopy;

  /// No description provided for @fantasyRulesRoundPoints.
  ///
  /// In pt, this message translates to:
  /// **'Os pontos saem depois dos jogos, pela súmula oficial da partida.'**
  String get fantasyRulesRoundPoints;

  /// No description provided for @fantasyRulesScoring.
  ///
  /// In pt, this message translates to:
  /// **'Pontuação'**
  String get fantasyRulesScoring;

  /// No description provided for @fantasyRulesPlay.
  ///
  /// In pt, this message translates to:
  /// **'Lance'**
  String get fantasyRulesPlay;

  /// No description provided for @fantasyRulesPoints.
  ///
  /// In pt, this message translates to:
  /// **'Pontos'**
  String get fantasyRulesPoints;

  /// No description provided for @fantasyRulesScoringNote.
  ///
  /// In pt, this message translates to:
  /// **'Gols e assistências contam cada um. O 2º amarelo vira o vermelho e o amarelo não conta de novo.'**
  String get fantasyRulesScoringNote;

  /// No description provided for @fantasyRulesByPosition.
  ///
  /// In pt, this message translates to:
  /// **'Por posição'**
  String get fantasyRulesByPosition;

  /// No description provided for @fantasyRulesPosition.
  ///
  /// In pt, this message translates to:
  /// **'Posição'**
  String get fantasyRulesPosition;

  /// No description provided for @fantasyRulesConcededEach.
  ///
  /// In pt, this message translates to:
  /// **'Gols sofridos (por gol)'**
  String get fantasyRulesConcededEach;

  /// No description provided for @fantasyRulesPositionNote.
  ///
  /// In pt, this message translates to:
  /// **'Gols sofridos e gols da equipe contam só com o atleta em campo.'**
  String get fantasyRulesPositionNote;

  /// No description provided for @fantasyRulesMinutes.
  ///
  /// In pt, this message translates to:
  /// **'Minutos em campo'**
  String get fantasyRulesMinutes;

  /// No description provided for @fantasyRulesMinutesShort.
  ///
  /// In pt, this message translates to:
  /// **'Com menos de {min} min, contam só gols, assistências e cartões.'**
  String fantasyRulesMinutesShort(int min);

  /// No description provided for @fantasyRulesMinutesDefense.
  ///
  /// In pt, this message translates to:
  /// **'Sem sofrer gols só com {min} min ou mais em campo.'**
  String fantasyRulesMinutesDefense(int min);

  /// No description provided for @fantasyRulesCaptain.
  ///
  /// In pt, this message translates to:
  /// **'Capitão'**
  String get fantasyRulesCaptain;

  /// No description provided for @fantasyRulesCaptainText.
  ///
  /// In pt, this message translates to:
  /// **'O capitão pontua {mult}, inclusive na pontuação negativa.'**
  String fantasyRulesCaptainText(String mult);

  /// No description provided for @fantasyRulesRanking.
  ///
  /// In pt, this message translates to:
  /// **'Ranking'**
  String get fantasyRulesRanking;

  /// No description provided for @fantasyRulesRankingText.
  ///
  /// In pt, this message translates to:
  /// **'Há o ranking de cada rodada e o geral, com a soma das rodadas.'**
  String get fantasyRulesRankingText;

  /// No description provided for @fantasyRulesRankingTies.
  ///
  /// In pt, this message translates to:
  /// **'Mesmo total = mesma posição.'**
  String get fantasyRulesRankingTies;

  /// No description provided for @fantasyRulesRankingChampion.
  ///
  /// In pt, this message translates to:
  /// **'Campeão: o maior total geral ao fim da competição; empate = todos campeões.'**
  String get fantasyRulesRankingChampion;

  /// No description provided for @fantasyReasonShort.
  ///
  /// In pt, this message translates to:
  /// **'Não atingiu o mínimo de {min} minutos (jogou {played}): só valem gols, assistências e cartões.'**
  String fantasyReasonShort(int min, int played);

  /// No description provided for @fantasyReasonNoBonus.
  ///
  /// In pt, this message translates to:
  /// **'Menos de {min} minutos em campo: sem o bônus de não sofrer gols.'**
  String fantasyReasonNoBonus(int min);

  /// No description provided for @fantasyReasonNotOnField.
  ///
  /// In pt, this message translates to:
  /// **'Não entrou em campo.'**
  String get fantasyReasonNotOnField;

  /// No description provided for @fantasyReasonNoLineup.
  ///
  /// In pt, this message translates to:
  /// **'A súmula não tem a escalação do time.'**
  String get fantasyReasonNoLineup;

  /// No description provided for @fantasyReasonSubNoMinute.
  ///
  /// In pt, this message translates to:
  /// **'Substituição sem o minuto na súmula.'**
  String get fantasyReasonSubNoMinute;

  /// No description provided for @fantasyReasonEstimated.
  ///
  /// In pt, this message translates to:
  /// **'Minutos estimados pela súmula (jogo inteiro).'**
  String get fantasyReasonEstimated;

  /// No description provided for @fantasyReasonNoPosition.
  ///
  /// In pt, this message translates to:
  /// **'Atleta sem posição no cadastro.'**
  String get fantasyReasonNoPosition;

  /// No description provided for @fantasyReasonDidNotPlay.
  ///
  /// In pt, this message translates to:
  /// **'Não jogou nesta rodada.'**
  String get fantasyReasonDidNotPlay;

  /// No description provided for @fantasyReasonNoMatches.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma partida da rodada terminou ainda.'**
  String get fantasyReasonNoMatches;

  /// No description provided for @fantasyMinutesPlayed.
  ///
  /// In pt, this message translates to:
  /// **'{minutes} min em campo'**
  String fantasyMinutesPlayed(int minutes);

  /// No description provided for @fantasyMinutesEstimated.
  ///
  /// In pt, this message translates to:
  /// **'{minutes} min em campo (estimados)'**
  String fantasyMinutesEstimated(int minutes);

  /// No description provided for @fantasyScoreTotal.
  ///
  /// In pt, this message translates to:
  /// **'Total individual'**
  String get fantasyScoreTotal;

  /// No description provided for @fantasyScoreCaptain.
  ///
  /// In pt, this message translates to:
  /// **'Capitão ({mult})'**
  String fantasyScoreCaptain(String mult);

  /// No description provided for @fantasyScoreNotes.
  ///
  /// In pt, this message translates to:
  /// **'Observações'**
  String get fantasyScoreNotes;

  /// No description provided for @fantasyHomeEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum Arena Fantasy ativo na sua região.'**
  String get fantasyHomeEmpty;

  /// No description provided for @fantasyHomeIntro.
  ///
  /// In pt, this message translates to:
  /// **'Monte seu time com os atletas do campeonato e pontue pelo desempenho real nas partidas.'**
  String get fantasyHomeIntro;

  /// No description provided for @fantasyHomeJoin.
  ///
  /// In pt, this message translates to:
  /// **'Entre e monte seu time'**
  String get fantasyHomeJoin;

  /// No description provided for @fantasyHomePickTeam.
  ///
  /// In pt, this message translates to:
  /// **'Monte seu time desta rodada'**
  String get fantasyHomePickTeam;

  /// No description provided for @fantasyHomeCopied.
  ///
  /// In pt, this message translates to:
  /// **'Escalação copiada da rodada anterior'**
  String get fantasyHomeCopied;

  /// No description provided for @fantasyHomeConfirmed.
  ///
  /// In pt, this message translates to:
  /// **'Escalação confirmada'**
  String get fantasyHomeConfirmed;

  /// No description provided for @fantasyHomePosition.
  ///
  /// In pt, this message translates to:
  /// **'pts · {position}º'**
  String fantasyHomePosition(int position);

  /// No description provided for @fantasyHomePlay.
  ///
  /// In pt, this message translates to:
  /// **'Escalar'**
  String get fantasyHomePlay;

  /// No description provided for @fantasyHomeEnter.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get fantasyHomeEnter;

  /// No description provided for @teamRequestMenu.
  ///
  /// In pt, this message translates to:
  /// **'Sou dono de time'**
  String get teamRequestMenu;

  /// No description provided for @teamRequestTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sou dono de time'**
  String get teamRequestTitle;

  /// No description provided for @teamRequestIntro.
  ///
  /// In pt, this message translates to:
  /// **'Cadastre o seu time: um administrador analisa o pedido e, aprovado, você gerencia o elenco.'**
  String get teamRequestIntro;

  /// No description provided for @teamRequestNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome do time'**
  String get teamRequestNameLabel;

  /// No description provided for @teamRequestNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome do time (mínimo 3 letras).'**
  String get teamRequestNameRequired;

  /// No description provided for @teamRequestNameTaken.
  ///
  /// In pt, this message translates to:
  /// **'Já existe um time chamado {name} nesta região.'**
  String teamRequestNameTaken(String name);

  /// No description provided for @teamRequestCrestAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar escudo (opcional)'**
  String get teamRequestCrestAdd;

  /// No description provided for @teamRequestDescriptionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Descrição / história (opcional)'**
  String get teamRequestDescriptionLabel;

  /// No description provided for @teamRequestContactLabel.
  ///
  /// In pt, this message translates to:
  /// **'WhatsApp do responsável'**
  String get teamRequestContactLabel;

  /// No description provided for @teamRequestContactHint.
  ///
  /// In pt, this message translates to:
  /// **'(89) 99999-9999'**
  String get teamRequestContactHint;

  /// No description provided for @teamRequestContactRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe um WhatsApp com DDD.'**
  String get teamRequestContactRequired;

  /// No description provided for @teamRequestContactInfo.
  ///
  /// In pt, this message translates to:
  /// **'Só o administrador vê o seu contato.'**
  String get teamRequestContactInfo;

  /// No description provided for @teamRequestSubmit.
  ///
  /// In pt, this message translates to:
  /// **'ENVIAR PEDIDO'**
  String get teamRequestSubmit;

  /// No description provided for @teamRequestSent.
  ///
  /// In pt, this message translates to:
  /// **'Pedido enviado! Você será avisado quando o admin responder.'**
  String get teamRequestSent;

  /// No description provided for @teamRequestCancelled.
  ///
  /// In pt, this message translates to:
  /// **'Pedido cancelado.'**
  String get teamRequestCancelled;

  /// No description provided for @teamRequestPendingInfo.
  ///
  /// In pt, this message translates to:
  /// **'Um administrador vai analisar o seu time. Enquanto isso, você ainda pode corrigir os dados.'**
  String get teamRequestPendingInfo;

  /// No description provided for @teamRequestRejectedInfo.
  ///
  /// In pt, this message translates to:
  /// **'Seu pedido não foi aprovado. Você pode enviar um novo.'**
  String get teamRequestRejectedInfo;

  /// No description provided for @teamRequestEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar pedido'**
  String get teamRequestEdit;

  /// No description provided for @teamRequestCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar pedido'**
  String get teamRequestCancel;

  /// No description provided for @teamRequestCancelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar pedido?'**
  String get teamRequestCancelTitle;

  /// No description provided for @teamRequestCancelMessage.
  ///
  /// In pt, this message translates to:
  /// **'O pedido do time {team} será apagado.'**
  String teamRequestCancelMessage(String team);

  /// No description provided for @teamRequestResubmit.
  ///
  /// In pt, this message translates to:
  /// **'Enviar novo pedido'**
  String get teamRequestResubmit;

  /// No description provided for @teamRequestLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar o seu pedido.'**
  String get teamRequestLoadError;

  /// No description provided for @myTeamTitle.
  ///
  /// In pt, this message translates to:
  /// **'Meu time'**
  String get myTeamTitle;

  /// No description provided for @myTeamOwnerBadge.
  ///
  /// In pt, this message translates to:
  /// **'Você é o dono'**
  String get myTeamOwnerBadge;

  /// No description provided for @myTeamTabSquad.
  ///
  /// In pt, this message translates to:
  /// **'Elenco'**
  String get myTeamTabSquad;

  /// No description provided for @myTeamTabRequests.
  ///
  /// In pt, this message translates to:
  /// **'Pedidos'**
  String get myTeamTabRequests;

  /// No description provided for @myTeamTabEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get myTeamTabEdit;

  /// No description provided for @myTeamAddPlayer.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar jogador'**
  String get myTeamAddPlayer;

  /// No description provided for @myTeamSquadEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum jogador no elenco ainda.'**
  String get myTeamSquadEmpty;

  /// No description provided for @myTeamRequestsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum pedido para entrar no time.'**
  String get myTeamRequestsEmpty;

  /// No description provided for @myTeamPlayerAdded.
  ///
  /// In pt, this message translates to:
  /// **'{name} entrou no elenco.'**
  String myTeamPlayerAdded(String name);

  /// No description provided for @myTeamSaved.
  ///
  /// In pt, this message translates to:
  /// **'Time atualizado!'**
  String get myTeamSaved;

  /// No description provided for @myTeamNameLocked.
  ///
  /// In pt, this message translates to:
  /// **'Para trocar o nome do time, fale com o administrador.'**
  String get myTeamNameLocked;

  /// No description provided for @myTeamLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar o seu time.'**
  String get myTeamLoadError;

  /// No description provided for @teamRequestsPanelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Solicitações de times'**
  String get teamRequestsPanelTitle;

  /// No description provided for @teamRequestsEmptyPending.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum pedido de time pendente.'**
  String get teamRequestsEmptyPending;

  /// No description provided for @teamRequestsEmptyAnswered.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum pedido de time respondido ainda.'**
  String get teamRequestsEmptyAnswered;

  /// No description provided for @teamRequestsLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os pedidos de time.'**
  String get teamRequestsLoadError;

  /// No description provided for @teamRequestsApproveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aprovar o time {name}?'**
  String teamRequestsApproveTitle(String name);

  /// No description provided for @teamRequestsApproveMessage.
  ///
  /// In pt, this message translates to:
  /// **'O time entra em {region} na temporada atual, com {owner} como dono.'**
  String teamRequestsApproveMessage(String region, String owner);

  /// No description provided for @teamRequestsApproved.
  ///
  /// In pt, this message translates to:
  /// **'Time {name} criado!'**
  String teamRequestsApproved(String name);

  /// No description provided for @teamRequestsRejectTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rejeitar o time {name}?'**
  String teamRequestsRejectTitle(String name);

  /// No description provided for @teamRequestsOwner.
  ///
  /// In pt, this message translates to:
  /// **'Dono: {name}'**
  String teamRequestsOwner(String name);

  /// No description provided for @teamRequestsWhatsApp.
  ///
  /// In pt, this message translates to:
  /// **'Chamar no WhatsApp'**
  String get teamRequestsWhatsApp;

  /// No description provided for @teamRequestsWhatsAppError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o WhatsApp.'**
  String get teamRequestsWhatsAppError;

  /// No description provided for @pushActionTeamRequest.
  ///
  /// In pt, this message translates to:
  /// **'Novo pedido de time'**
  String get pushActionTeamRequest;

  /// No description provided for @pushActionTeamRequestHint.
  ///
  /// In pt, this message translates to:
  /// **'Para os admins · \"Fulano quer cadastrar o time X\"'**
  String get pushActionTeamRequestHint;

  /// No description provided for @pushActionTeamRequestAnswer.
  ///
  /// In pt, this message translates to:
  /// **'Resposta do pedido de time'**
  String get pushActionTeamRequestAnswer;

  /// No description provided for @pushActionTeamRequestAnswerHint.
  ///
  /// In pt, this message translates to:
  /// **'Para quem pediu · aprovado ou rejeitado'**
  String get pushActionTeamRequestAnswerHint;

  /// No description provided for @pushActionPartnerRequest.
  ///
  /// In pt, this message translates to:
  /// **'Novo pedido de parceiro'**
  String get pushActionPartnerRequest;

  /// No description provided for @pushActionPartnerRequestHint.
  ///
  /// In pt, this message translates to:
  /// **'Para os admins · \"Fulano quer ser parceiro: Loja X\"'**
  String get pushActionPartnerRequestHint;

  /// No description provided for @pushActionPartnerRequestAnswer.
  ///
  /// In pt, this message translates to:
  /// **'Resposta do pedido de parceiro'**
  String get pushActionPartnerRequestAnswer;

  /// No description provided for @pushActionPartnerRequestAnswerHint.
  ///
  /// In pt, this message translates to:
  /// **'Para quem pediu · aprovado, rejeitado ou parceria encerrada'**
  String get pushActionPartnerRequestAnswerHint;

  /// No description provided for @teamDelete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir time'**
  String get teamDelete;

  /// No description provided for @teamDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir {team}?'**
  String teamDeleteTitle(String team);

  /// No description provided for @teamDeleteMessage.
  ///
  /// In pt, this message translates to:
  /// **'O time sai da temporada {season}. Jogadores com conta no app ficam sem time e mantêm os números; os demais jogadores do elenco são excluídos. As partidas já cadastradas continuam no histórico. Não dá para desfazer.'**
  String teamDeleteMessage(String season);

  /// No description provided for @teamDeleted.
  ///
  /// In pt, this message translates to:
  /// **'{team} foi excluído.'**
  String teamDeleted(String team);

  /// No description provided for @drawerPlayerOf.
  ///
  /// In pt, this message translates to:
  /// **'Jogador do {team}'**
  String drawerPlayerOf(String team);

  /// No description provided for @drawerOwnerOf.
  ///
  /// In pt, this message translates to:
  /// **'Dono/treinador do {team}'**
  String drawerOwnerOf(String team);

  /// No description provided for @drawerMyPlayerProfile.
  ///
  /// In pt, this message translates to:
  /// **'Meu perfil de jogador'**
  String get drawerMyPlayerProfile;

  /// No description provided for @teamColorsSection.
  ///
  /// In pt, this message translates to:
  /// **'Cores do time'**
  String get teamColorsSection;

  /// No description provided for @teamColorPrimary.
  ///
  /// In pt, this message translates to:
  /// **'Cor principal'**
  String get teamColorPrimary;

  /// No description provided for @teamColorSecondary.
  ///
  /// In pt, this message translates to:
  /// **'Cor secundária'**
  String get teamColorSecondary;

  /// No description provided for @teamColorNone.
  ///
  /// In pt, this message translates to:
  /// **'Sem cor'**
  String get teamColorNone;

  /// No description provided for @teamColorPreview.
  ///
  /// In pt, this message translates to:
  /// **'Assim fica o uniforme'**
  String get teamColorPreview;

  /// No description provided for @colorWhite.
  ///
  /// In pt, this message translates to:
  /// **'Branco'**
  String get colorWhite;

  /// No description provided for @colorBlack.
  ///
  /// In pt, this message translates to:
  /// **'Preto'**
  String get colorBlack;

  /// No description provided for @colorGrey.
  ///
  /// In pt, this message translates to:
  /// **'Cinza'**
  String get colorGrey;

  /// No description provided for @colorRed.
  ///
  /// In pt, this message translates to:
  /// **'Vermelho'**
  String get colorRed;

  /// No description provided for @colorWine.
  ///
  /// In pt, this message translates to:
  /// **'Vinho'**
  String get colorWine;

  /// No description provided for @colorOrange.
  ///
  /// In pt, this message translates to:
  /// **'Laranja'**
  String get colorOrange;

  /// No description provided for @colorYellow.
  ///
  /// In pt, this message translates to:
  /// **'Amarelo'**
  String get colorYellow;

  /// No description provided for @colorGreen.
  ///
  /// In pt, this message translates to:
  /// **'Verde'**
  String get colorGreen;

  /// No description provided for @colorBlue.
  ///
  /// In pt, this message translates to:
  /// **'Azul'**
  String get colorBlue;

  /// No description provided for @colorNavy.
  ///
  /// In pt, this message translates to:
  /// **'Azul-marinho'**
  String get colorNavy;

  /// No description provided for @colorPurple.
  ///
  /// In pt, this message translates to:
  /// **'Roxo'**
  String get colorPurple;

  /// No description provided for @colorPink.
  ///
  /// In pt, this message translates to:
  /// **'Rosa'**
  String get colorPink;

  /// No description provided for @fanCardMenu.
  ///
  /// In pt, this message translates to:
  /// **'Minha carteirinha'**
  String get fanCardMenu;

  /// No description provided for @fanCardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Carteirinha de torcedor'**
  String get fanCardTitle;

  /// No description provided for @eventPollTag.
  ///
  /// In pt, this message translates to:
  /// **'EVENTO'**
  String get eventPollTag;

  /// No description provided for @eventPollMenu.
  ///
  /// In pt, this message translates to:
  /// **'Evento de votação'**
  String get eventPollMenu;

  /// No description provided for @eventPollFormTitleNew.
  ///
  /// In pt, this message translates to:
  /// **'Novo evento de votação'**
  String get eventPollFormTitleNew;

  /// No description provided for @eventPollFormTitleEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar evento'**
  String get eventPollFormTitleEdit;

  /// No description provided for @eventPollFormIntro.
  ///
  /// In pt, this message translates to:
  /// **'Crie uma votação para a torcida: gol mais bonito da rodada, defesa do mês, melhor torcida…'**
  String get eventPollFormIntro;

  /// No description provided for @eventPollSectionEvent.
  ///
  /// In pt, this message translates to:
  /// **'Evento'**
  String get eventPollSectionEvent;

  /// No description provided for @eventPollSectionVoting.
  ///
  /// In pt, this message translates to:
  /// **'Votação'**
  String get eventPollSectionVoting;

  /// No description provided for @eventPollSectionOptions.
  ///
  /// In pt, this message translates to:
  /// **'Opções'**
  String get eventPollSectionOptions;

  /// No description provided for @eventPollFieldTitle.
  ///
  /// In pt, this message translates to:
  /// **'Título do evento'**
  String get eventPollFieldTitle;

  /// No description provided for @eventPollFieldTitleHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Gol mais bonito da rodada'**
  String get eventPollFieldTitleHint;

  /// No description provided for @eventPollFieldDescription.
  ///
  /// In pt, this message translates to:
  /// **'Descrição (opcional)'**
  String get eventPollFieldDescription;

  /// No description provided for @eventPollCoverAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar capa (opcional)'**
  String get eventPollCoverAdd;

  /// No description provided for @eventPollCoverChange.
  ///
  /// In pt, this message translates to:
  /// **'Trocar capa'**
  String get eventPollCoverChange;

  /// No description provided for @eventPollCoverRemove.
  ///
  /// In pt, this message translates to:
  /// **'Remover capa'**
  String get eventPollCoverRemove;

  /// No description provided for @eventPollClosesDate.
  ///
  /// In pt, this message translates to:
  /// **'Data do encerramento'**
  String get eventPollClosesDate;

  /// No description provided for @eventPollClosesTime.
  ///
  /// In pt, this message translates to:
  /// **'Horário do encerramento'**
  String get eventPollClosesTime;

  /// No description provided for @eventPollShowPartial.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar resultado parcial'**
  String get eventPollShowPartial;

  /// No description provided for @eventPollShowPartialHint.
  ///
  /// In pt, this message translates to:
  /// **'Quem já votou vê a parcial. Desligado, o resultado só aparece no encerramento.'**
  String get eventPollShowPartialHint;

  /// No description provided for @eventPollOptionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Opção {number}'**
  String eventPollOptionLabel(int number);

  /// No description provided for @eventPollOptionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Título da opção'**
  String get eventPollOptionTitle;

  /// No description provided for @eventPollOptionTitleHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Gol do Dudu'**
  String get eventPollOptionTitleHint;

  /// No description provided for @eventPollOptionSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Detalhe (opcional)'**
  String get eventPollOptionSubtitle;

  /// No description provided for @eventPollOptionSubtitleHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Lava Jato x Volta, 2º tempo'**
  String get eventPollOptionSubtitleHint;

  /// No description provided for @eventPollOptionLink.
  ///
  /// In pt, this message translates to:
  /// **'Link do vídeo (opcional)'**
  String get eventPollOptionLink;

  /// No description provided for @eventPollOptionLinkHint.
  ///
  /// In pt, this message translates to:
  /// **'Instagram, YouTube, TikTok…'**
  String get eventPollOptionLinkHint;

  /// No description provided for @eventPollOptionPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Foto'**
  String get eventPollOptionPhoto;

  /// No description provided for @eventPollAddOption.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar opção'**
  String get eventPollAddOption;

  /// No description provided for @eventPollOptionsLocked.
  ///
  /// In pt, this message translates to:
  /// **'Já há votos: as opções não podem mais ser alteradas.'**
  String get eventPollOptionsLocked;

  /// No description provided for @eventPollErrorTitle.
  ///
  /// In pt, this message translates to:
  /// **'Informe o título do evento.'**
  String get eventPollErrorTitle;

  /// No description provided for @eventPollErrorRegion.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a região.'**
  String get eventPollErrorRegion;

  /// No description provided for @eventPollErrorClosesAt.
  ///
  /// In pt, this message translates to:
  /// **'O encerramento precisa ser no futuro.'**
  String get eventPollErrorClosesAt;

  /// No description provided for @eventPollErrorFewOptions.
  ///
  /// In pt, this message translates to:
  /// **'O evento precisa de pelo menos 2 opções.'**
  String get eventPollErrorFewOptions;

  /// No description provided for @eventPollErrorOptionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Dê um título à opção {number}.'**
  String eventPollErrorOptionTitle(int number);

  /// No description provided for @eventPollErrorOptionLink.
  ///
  /// In pt, this message translates to:
  /// **'O link da opção {number} não é válido.'**
  String eventPollErrorOptionLink(int number);

  /// No description provided for @eventPollPublish.
  ///
  /// In pt, this message translates to:
  /// **'PUBLICAR EVENTO'**
  String get eventPollPublish;

  /// No description provided for @eventPollSaveChanges.
  ///
  /// In pt, this message translates to:
  /// **'SALVAR ALTERAÇÕES'**
  String get eventPollSaveChanges;

  /// No description provided for @eventPollPublished.
  ///
  /// In pt, this message translates to:
  /// **'Evento publicado!'**
  String get eventPollPublished;

  /// No description provided for @eventPollSaved.
  ///
  /// In pt, this message translates to:
  /// **'Evento atualizado!'**
  String get eventPollSaved;

  /// No description provided for @eventPollEndsIn.
  ///
  /// In pt, this message translates to:
  /// **'Encerra em {time}'**
  String eventPollEndsIn(String time);

  /// No description provided for @eventPollEnded.
  ///
  /// In pt, this message translates to:
  /// **'Encerrado'**
  String get eventPollEnded;

  /// No description provided for @eventPollVoteNow.
  ///
  /// In pt, this message translates to:
  /// **'VOTAR'**
  String get eventPollVoteNow;

  /// No description provided for @eventPollSeeResult.
  ///
  /// In pt, this message translates to:
  /// **'VER RESULTADO'**
  String get eventPollSeeResult;

  /// No description provided for @eventPollSeeOptions.
  ///
  /// In pt, this message translates to:
  /// **'VER OPÇÕES'**
  String get eventPollSeeOptions;

  /// No description provided for @eventPollOptionsCount.
  ///
  /// In pt, this message translates to:
  /// **'{count} opções'**
  String eventPollOptionsCount(int count);

  /// No description provided for @eventPollVotesCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{nenhum voto} =1{1 voto} other{{count} votos}}'**
  String eventPollVotesCount(int count);

  /// No description provided for @eventPollWatchOn.
  ///
  /// In pt, this message translates to:
  /// **'Ver no {network}'**
  String eventPollWatchOn(String network);

  /// No description provided for @eventPollOpenLink.
  ///
  /// In pt, this message translates to:
  /// **'Ver vídeo'**
  String get eventPollOpenLink;

  /// No description provided for @eventPollVoteFor.
  ///
  /// In pt, this message translates to:
  /// **'VOTAR EM {option}'**
  String eventPollVoteFor(String option);

  /// No description provided for @eventPollConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Votar em {option}?'**
  String eventPollConfirmTitle(String option);

  /// No description provided for @eventPollConfirmMessage.
  ///
  /// In pt, this message translates to:
  /// **'O voto é único e não pode ser trocado depois.'**
  String get eventPollConfirmMessage;

  /// No description provided for @eventPollConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Votar'**
  String get eventPollConfirm;

  /// No description provided for @eventPollVoted.
  ///
  /// In pt, this message translates to:
  /// **'Voto registrado!'**
  String get eventPollVoted;

  /// No description provided for @eventPollYourVote.
  ///
  /// In pt, this message translates to:
  /// **'Seu voto'**
  String get eventPollYourVote;

  /// No description provided for @eventPollHiddenResult.
  ///
  /// In pt, this message translates to:
  /// **'Voto registrado. O resultado sai no encerramento.'**
  String get eventPollHiddenResult;

  /// No description provided for @eventPollWinner.
  ///
  /// In pt, this message translates to:
  /// **'VENCEDOR'**
  String get eventPollWinner;

  /// No description provided for @eventPollTie.
  ///
  /// In pt, this message translates to:
  /// **'EMPATE'**
  String get eventPollTie;

  /// No description provided for @eventPollNoVotes.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum voto registrado.'**
  String get eventPollNoVotes;

  /// No description provided for @eventPollSignIn.
  ///
  /// In pt, this message translates to:
  /// **'Entre na sua conta para votar.'**
  String get eventPollSignIn;

  /// No description provided for @eventPollTapToVote.
  ///
  /// In pt, this message translates to:
  /// **'Escolha uma opção e confirme o seu voto.'**
  String get eventPollTapToVote;

  /// No description provided for @eventPollClosedNotice.
  ///
  /// In pt, this message translates to:
  /// **'Votação encerrada.'**
  String get eventPollClosedNotice;

  /// No description provided for @eventPollCloseNow.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar agora'**
  String get eventPollCloseNow;

  /// No description provided for @eventPollCloseConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar a votação agora?'**
  String get eventPollCloseConfirm;

  /// No description provided for @eventPollCloseMessage.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém mais poderá votar e o resultado aparece para todos.'**
  String get eventPollCloseMessage;

  /// No description provided for @eventPollNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Este evento não está mais disponível.'**
  String get eventPollNotFound;

  /// No description provided for @eventPollPartial.
  ///
  /// In pt, this message translates to:
  /// **'Parcial'**
  String get eventPollPartial;

  /// No description provided for @eventPollFinal.
  ///
  /// In pt, this message translates to:
  /// **'Resultado final'**
  String get eventPollFinal;

  /// No description provided for @eventPollShareResult.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar resultado'**
  String get eventPollShareResult;

  /// No description provided for @eventArtTitle.
  ///
  /// In pt, this message translates to:
  /// **'Arte do resultado'**
  String get eventArtTitle;

  /// No description provided for @eventArtResultSeal.
  ///
  /// In pt, this message translates to:
  /// **'RESULTADO'**
  String get eventArtResultSeal;

  /// No description provided for @eventArtClosedOn.
  ///
  /// In pt, this message translates to:
  /// **'Encerrado em {date}'**
  String eventArtClosedOn(String date);

  /// No description provided for @eventArtTemplateChampion.
  ///
  /// In pt, this message translates to:
  /// **'Campeão'**
  String get eventArtTemplateChampion;

  /// No description provided for @eventArtTemplatePodium.
  ///
  /// In pt, this message translates to:
  /// **'Pódio'**
  String get eventArtTemplatePodium;

  /// No description provided for @eventArtTemplateRanking.
  ///
  /// In pt, this message translates to:
  /// **'Ranking'**
  String get eventArtTemplateRanking;

  /// No description provided for @eventArtShareText.
  ///
  /// In pt, this message translates to:
  /// **'🏆 Resultado: {event} — {winner} venceu com {percent}%!\n{link}'**
  String eventArtShareText(
      String event, String winner, int percent, String link);

  /// No description provided for @eventArtShareTie.
  ///
  /// In pt, this message translates to:
  /// **'🏆 Resultado: {event} — empate entre {names}!\n{link}'**
  String eventArtShareTie(String event, String names, String link);

  /// No description provided for @fanCardMember.
  ///
  /// In pt, this message translates to:
  /// **'SÓCIO TORCEDOR'**
  String get fanCardMember;

  /// No description provided for @fanCardFlipHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque no cartão para virar'**
  String get fanCardFlipHint;

  /// No description provided for @fanCardValidSeason.
  ///
  /// In pt, this message translates to:
  /// **'Válida na temporada {season}'**
  String fanCardValidSeason(String season);

  /// No description provided for @fanCardBackCta.
  ///
  /// In pt, this message translates to:
  /// **'Baixe o Arena e torça junto'**
  String get fanCardBackCta;

  /// No description provided for @fanCardSignature.
  ///
  /// In pt, this message translates to:
  /// **'Assinatura do torcedor'**
  String get fanCardSignature;

  /// No description provided for @fanCardLevelSection.
  ///
  /// In pt, this message translates to:
  /// **'Seu nível de torcedor'**
  String get fanCardLevelSection;

  /// No description provided for @fanCardSeeAchievements.
  ///
  /// In pt, this message translates to:
  /// **'Ver conquistas'**
  String get fanCardSeeAchievements;

  /// No description provided for @fanCardActionShare.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get fanCardActionShare;

  /// No description provided for @fanCardActionPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Foto'**
  String get fanCardActionPhoto;

  /// No description provided for @fanCardActionTeam.
  ///
  /// In pt, this message translates to:
  /// **'Time'**
  String get fanCardActionTeam;

  /// No description provided for @fanCardBackStats.
  ///
  /// In pt, this message translates to:
  /// **'{level} · {xp} XP · {count} conquistas'**
  String fanCardBackStats(String level, int xp, int count);

  /// No description provided for @fanCardMaxLevel.
  ///
  /// In pt, this message translates to:
  /// **'Nível máximo alcançado!'**
  String get fanCardMaxLevel;

  /// No description provided for @fanCardLabel.
  ///
  /// In pt, this message translates to:
  /// **'CARTEIRINHA DE TORCEDOR'**
  String get fanCardLabel;

  /// No description provided for @fanCardFanOf.
  ///
  /// In pt, this message translates to:
  /// **'Torcedor do {team}'**
  String fanCardFanOf(String team);

  /// No description provided for @fanCardNoTeam.
  ///
  /// In pt, this message translates to:
  /// **'Sem time do coração'**
  String get fanCardNoTeam;

  /// No description provided for @fanCardSince.
  ///
  /// In pt, this message translates to:
  /// **'Torcedor desde {year}'**
  String fanCardSince(String year);

  /// No description provided for @fanCardNumber.
  ///
  /// In pt, this message translates to:
  /// **'Nº {number}'**
  String fanCardNumber(String number);

  /// No description provided for @fanCardChangePhoto.
  ///
  /// In pt, this message translates to:
  /// **'Trocar foto'**
  String get fanCardChangePhoto;

  /// No description provided for @fanCardAddPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar foto'**
  String get fanCardAddPhoto;

  /// No description provided for @fanCardPhotoSaved.
  ///
  /// In pt, this message translates to:
  /// **'Foto atualizada!'**
  String get fanCardPhotoSaved;

  /// No description provided for @fanCardHint.
  ///
  /// In pt, this message translates to:
  /// **'Mostre a sua carteirinha nos jogos do seu time.'**
  String get fanCardHint;

  /// No description provided for @fanCardShare.
  ///
  /// In pt, this message translates to:
  /// **'COMPARTILHAR CARTEIRINHA'**
  String get fanCardShare;

  /// No description provided for @fanCardShareTitle.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar carteirinha'**
  String get fanCardShareTitle;

  /// No description provided for @shareInstagramStories.
  ///
  /// In pt, this message translates to:
  /// **'Instagram Stories'**
  String get shareInstagramStories;

  /// No description provided for @shareWhatsApp.
  ///
  /// In pt, this message translates to:
  /// **'WhatsApp'**
  String get shareWhatsApp;

  /// No description provided for @shareMoreOptions.
  ///
  /// In pt, this message translates to:
  /// **'Mais opções'**
  String get shareMoreOptions;

  /// No description provided for @fanCardShareText.
  ///
  /// In pt, this message translates to:
  /// **'Sou torcedor do {team} no Arena Football! ⚽'**
  String fanCardShareText(String team);

  /// No description provided for @fanCardShareTextNoTeam.
  ///
  /// In pt, this message translates to:
  /// **'Minha carteirinha de torcedor no Arena Football! ⚽'**
  String get fanCardShareTextNoTeam;

  /// No description provided for @fanCardChangeTeam.
  ///
  /// In pt, this message translates to:
  /// **'Trocar de time'**
  String get fanCardChangeTeam;

  /// No description provided for @fanCardChangeTeamNextAt.
  ///
  /// In pt, this message translates to:
  /// **'Próxima troca de time a partir de {date}'**
  String fanCardChangeTeamNextAt(String date);

  /// No description provided for @teamChangeLockedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Troca de time bloqueada'**
  String get teamChangeLockedTitle;

  /// No description provided for @teamChangeLockedMessage.
  ///
  /// In pt, this message translates to:
  /// **'Você só pode trocar de time a cada 15 dias. A próxima troca fica liberada em {date}.'**
  String teamChangeLockedMessage(String date);

  /// No description provided for @teamChangeLockedMessageNoDate.
  ///
  /// In pt, this message translates to:
  /// **'Você só pode trocar de time a cada 15 dias. Tente de novo mais tarde.'**
  String get teamChangeLockedMessageNoDate;

  /// No description provided for @chooseTeamConfirmChangeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Trocar para {team}?'**
  String chooseTeamConfirmChangeTitle(String team);

  /// No description provided for @chooseTeamConfirmChangeMessage.
  ///
  /// In pt, this message translates to:
  /// **'Depois de trocar, a próxima troca de time só fica liberada daqui a 15 dias.'**
  String get chooseTeamConfirmChangeMessage;

  /// No description provided for @chooseTeamConfirmChange.
  ///
  /// In pt, this message translates to:
  /// **'Trocar'**
  String get chooseTeamConfirmChange;

  /// No description provided for @shareFooter.
  ///
  /// In pt, this message translates to:
  /// **'Arena Football · o futebol amador da sua região'**
  String get shareFooter;

  /// No description provided for @athleteShareTitle.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar atleta'**
  String get athleteShareTitle;

  /// No description provided for @athleteCardLabel.
  ///
  /// In pt, this message translates to:
  /// **'ATLETA'**
  String get athleteCardLabel;

  /// No description provided for @athleteCardSeason.
  ///
  /// In pt, this message translates to:
  /// **'Temporada {season}'**
  String athleteCardSeason(String season);

  /// No description provided for @athleteCardParticipations.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhuma participação em gol} =1{1 participação em gol} other{{count} participações em gols}}'**
  String athleteCardParticipations(int count);

  /// No description provided for @teamEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar time'**
  String get teamEdit;

  /// No description provided for @teamEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar time'**
  String get teamEditTitle;

  /// No description provided for @teamEditSaved.
  ///
  /// In pt, this message translates to:
  /// **'Time atualizado.'**
  String get teamEditSaved;

  /// No description provided for @teamEditRegionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Região'**
  String get teamEditRegionLabel;

  /// No description provided for @teamEditRegionChangeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Trocar a região?'**
  String get teamEditRegionChangeTitle;

  /// No description provided for @teamEditRegionChangeMessage.
  ///
  /// In pt, this message translates to:
  /// **'{team} passa a aparecer na aba Times e na classificação de {region}. Os grupos da região antiga não mudam.'**
  String teamEditRegionChangeMessage(String team, String region);

  /// No description provided for @teamEditNameLocked.
  ///
  /// In pt, this message translates to:
  /// **'O nome do time não pode ser alterado (ele está nas partidas, no elenco e na votação).'**
  String get teamEditNameLocked;

  /// No description provided for @votingShareTitle.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar craque'**
  String get votingShareTitle;

  /// No description provided for @votingCardLabel.
  ///
  /// In pt, this message translates to:
  /// **'CRAQUE DA PARTIDA'**
  String get votingCardLabel;

  /// No description provided for @votingCardTopVotes.
  ///
  /// In pt, this message translates to:
  /// **'Mais votados'**
  String get votingCardTopVotes;

  /// No description provided for @votingCardSeasonStats.
  ///
  /// In pt, this message translates to:
  /// **'Na temporada'**
  String get votingCardSeasonStats;

  /// No description provided for @teamLinksTitle.
  ///
  /// In pt, this message translates to:
  /// **'Vincular times por id'**
  String get teamLinksTitle;

  /// No description provided for @teamLinksInfo.
  ///
  /// In pt, this message translates to:
  /// **'Grava o id do time ao lado do nome em jogadores, partidas, grupos, campeonatos, pedidos \"Sou jogador\" e cards de gol da temporada (na atual, também no time do coração das contas) e copia os votos antigos para as partidas. Só completa o que falta: pode rodar de novo.'**
  String get teamLinksInfo;

  /// No description provided for @teamLinksRun.
  ///
  /// In pt, this message translates to:
  /// **'Vincular {season}'**
  String teamLinksRun(String season);

  /// No description provided for @teamLinksDone.
  ///
  /// In pt, this message translates to:
  /// **'{season}: {count, plural, =0{nada a atualizar} =1{1 documento atualizado} other{{count} documentos atualizados}}'**
  String teamLinksDone(String season, int count);

  /// No description provided for @teamLinksVotes.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 voto copiado para a partida} other{{count} votos copiados para as partidas}}'**
  String teamLinksVotes(int count);

  /// No description provided for @teamLinksUnmatched.
  ///
  /// In pt, this message translates to:
  /// **'Nomes sem time na temporada (não vinculados):'**
  String get teamLinksUnmatched;

  /// No description provided for @teamLinksAmbiguous.
  ///
  /// In pt, this message translates to:
  /// **'Nomes usados por mais de um time (não vinculados):'**
  String get teamLinksAmbiguous;

  /// No description provided for @teamLinksSkippedVotes.
  ///
  /// In pt, this message translates to:
  /// **'Votos não copiados (confronto repetido na temporada):'**
  String get teamLinksSkippedVotes;

  /// No description provided for @teamLinksPlayers.
  ///
  /// In pt, this message translates to:
  /// **'Jogadores'**
  String get teamLinksPlayers;

  /// No description provided for @teamLinksMatches.
  ///
  /// In pt, this message translates to:
  /// **'Partidas'**
  String get teamLinksMatches;

  /// No description provided for @teamLinksGroups.
  ///
  /// In pt, this message translates to:
  /// **'Grupos'**
  String get teamLinksGroups;

  /// No description provided for @teamLinksChampionships.
  ///
  /// In pt, this message translates to:
  /// **'Campeonatos'**
  String get teamLinksChampionships;

  /// No description provided for @teamLinksPlayerRequests.
  ///
  /// In pt, this message translates to:
  /// **'Pedidos \"Sou jogador\"'**
  String get teamLinksPlayerRequests;

  /// No description provided for @teamLinksGoalCards.
  ///
  /// In pt, this message translates to:
  /// **'Cards de gol'**
  String get teamLinksGoalCards;

  /// No description provided for @teamLinksUsers.
  ///
  /// In pt, this message translates to:
  /// **'Time do coração'**
  String get teamLinksUsers;

  /// No description provided for @regionsManageTitle.
  ///
  /// In pt, this message translates to:
  /// **'Regiões'**
  String get regionsManageTitle;

  /// No description provided for @regionsTeamsCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhum time nesta temporada} =1{1 time nesta temporada} other{{count} times nesta temporada}}'**
  String regionsTeamsCount(int count);

  /// No description provided for @regionsCreate.
  ///
  /// In pt, this message translates to:
  /// **'Nova região'**
  String get regionsCreate;

  /// No description provided for @regionsNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome da região'**
  String get regionsNameLabel;

  /// No description provided for @regionsNameHint.
  ///
  /// In pt, this message translates to:
  /// **'A região aparece para todos na hora, na home e nos cadastros.'**
  String get regionsNameHint;

  /// No description provided for @regionsCreated.
  ///
  /// In pt, this message translates to:
  /// **'Região \"{name}\" criada!'**
  String regionsCreated(String name);

  /// No description provided for @regionsDuplicate.
  ///
  /// In pt, this message translates to:
  /// **'Já existe uma região com esse nome.'**
  String get regionsDuplicate;

  /// No description provided for @regionsNameTooShort.
  ///
  /// In pt, this message translates to:
  /// **'Use pelo menos 3 letras.'**
  String get regionsNameTooShort;

  /// No description provided for @regionsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma região cadastrada. Toque em + para criar.'**
  String get regionsEmpty;

  /// No description provided for @regionsLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar as regiões.'**
  String get regionsLoadError;

  /// No description provided for @commonOk.
  ///
  /// In pt, this message translates to:
  /// **'Ok'**
  String get commonOk;

  /// No description provided for @regionsRename.
  ///
  /// In pt, this message translates to:
  /// **'Renomear'**
  String get regionsRename;

  /// No description provided for @regionsRenameTitle.
  ///
  /// In pt, this message translates to:
  /// **'Renomear região'**
  String get regionsRenameTitle;

  /// No description provided for @regionsRenameHint.
  ///
  /// In pt, this message translates to:
  /// **'Times, partidas, notícias e campeonatos continuam na região e passam a mostrar o novo nome.'**
  String get regionsRenameHint;

  /// No description provided for @regionsRenamed.
  ///
  /// In pt, this message translates to:
  /// **'\"{previous}\" agora é \"{name}\".'**
  String regionsRenamed(String previous, String name);

  /// No description provided for @regionsDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir \"{name}\"?'**
  String regionsDeleteTitle(String name);

  /// No description provided for @regionsDeleteMessage.
  ///
  /// In pt, this message translates to:
  /// **'A região está vazia e sai da lista para todos.'**
  String get regionsDeleteMessage;

  /// No description provided for @regionsDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Região \"{name}\" excluída.'**
  String regionsDeleted(String name);

  /// No description provided for @regionsDeleteBlockedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Região com conteúdo'**
  String get regionsDeleteBlockedTitle;

  /// No description provided for @regionsDeleteBlockedMessage.
  ///
  /// In pt, this message translates to:
  /// **'\"{name}\" ainda tem {usage}. Só dá para excluir uma região vazia; se quiser mudar o nome, use \"Renomear\".'**
  String regionsDeleteBlockedMessage(String name, String usage);

  /// No description provided for @regionsLastRegion.
  ///
  /// In pt, this message translates to:
  /// **'Esta é a única região: não dá para excluir.'**
  String get regionsLastRegion;

  /// No description provided for @regionsUsageTeams.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 time} other{{count} times}}'**
  String regionsUsageTeams(int count);

  /// No description provided for @regionsUsageMatches.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 partida} other{{count} partidas}}'**
  String regionsUsageMatches(int count);

  /// No description provided for @regionsUsageNews.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 notícia} other{{count} notícias}}'**
  String regionsUsageNews(int count);

  /// No description provided for @regionsUsageChampionships.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 campeonato} other{{count} campeonatos}}'**
  String regionsUsageChampionships(int count);

  /// No description provided for @regionsUsageGroups.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 grupo} other{{count} grupos}}'**
  String regionsUsageGroups(int count);

  /// No description provided for @regionsLinkTitle.
  ///
  /// In pt, this message translates to:
  /// **'Vincular regiões por id'**
  String get regionsLinkTitle;

  /// No description provided for @regionsLinkHint.
  ///
  /// In pt, this message translates to:
  /// **'Grava o id da região nos times, partidas, notícias, campeonatos, grupos e pedidos antigos, de todas as temporadas. Rode uma vez depois de atualizar o app; pode rodar de novo, só completa o que falta.'**
  String get regionsLinkHint;

  /// No description provided for @regionsLinkRun.
  ///
  /// In pt, this message translates to:
  /// **'Vincular agora'**
  String get regionsLinkRun;

  /// No description provided for @regionsLinkConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Isso percorre a base inteira e pode levar alguns minutos. Continuar?'**
  String get regionsLinkConfirm;

  /// No description provided for @regionsLinkDone.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 documento vinculado.} other{{count} documentos vinculados.}}'**
  String regionsLinkDone(int count);

  /// No description provided for @regionsLinkNothing.
  ///
  /// In pt, this message translates to:
  /// **'Tudo já estava vinculado.'**
  String get regionsLinkNothing;

  /// No description provided for @regionsLinkUnmatched.
  ///
  /// In pt, this message translates to:
  /// **'Nomes que não batem com nenhuma região (ficaram sem id): {names}'**
  String regionsLinkUnmatched(String names);

  /// No description provided for @statsShortcut.
  ///
  /// In pt, this message translates to:
  /// **'Artilharia e assistências'**
  String get statsShortcut;

  /// No description provided for @statsShortcutGoalsHint.
  ///
  /// In pt, this message translates to:
  /// **'Quem mais marcou'**
  String get statsShortcutGoalsHint;

  /// No description provided for @statsShortcutAssistsHint.
  ///
  /// In pt, this message translates to:
  /// **'Quem mais serviu'**
  String get statsShortcutAssistsHint;

  /// No description provided for @alertHeaderConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmação'**
  String get alertHeaderConfirm;

  /// No description provided for @alertHeaderNotice.
  ///
  /// In pt, this message translates to:
  /// **'Aviso'**
  String get alertHeaderNotice;

  /// No description provided for @newsShareTitle.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar notícia'**
  String get newsShareTitle;

  /// No description provided for @newsShareCardFooter.
  ///
  /// In pt, this message translates to:
  /// **'Leia no app · arenasoccerflutter.web.app'**
  String get newsShareCardFooter;

  /// No description provided for @newsNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Esta notícia não está mais disponível.'**
  String get newsNotFound;

  /// No description provided for @deepLinkAlbumClosed.
  ///
  /// In pt, this message translates to:
  /// **'O álbum de figurinhas não está aberto agora.'**
  String get deepLinkAlbumClosed;

  /// No description provided for @deepLinkMatchNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Esta partida não está mais disponível.'**
  String get deepLinkMatchNotFound;

  /// No description provided for @deepLinkHighlightNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Este destaque não está mais disponível.'**
  String get deepLinkHighlightNotFound;

  /// No description provided for @fantasyTopAthletesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Craques da rodada {round}'**
  String fantasyTopAthletesTitle(int round);

  /// No description provided for @fantasyTopAthletesEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum atleta pontuou nesta rodada.'**
  String get fantasyTopAthletesEmpty;

  /// No description provided for @fantasySeeAll.
  ///
  /// In pt, this message translates to:
  /// **'Ver todos'**
  String get fantasySeeAll;

  /// No description provided for @fantasyTabAthletes.
  ///
  /// In pt, this message translates to:
  /// **'Atletas'**
  String get fantasyTabAthletes;

  /// No description provided for @fantasyCardBadge.
  ///
  /// In pt, this message translates to:
  /// **'ARENA FANTASY · RODADA {round}'**
  String fantasyCardBadge(int round);

  /// No description provided for @fantasyCardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Craques da rodada'**
  String get fantasyCardTitle;

  /// No description provided for @fantasyCardAction.
  ///
  /// In pt, this message translates to:
  /// **'Escalar meu time'**
  String get fantasyCardAction;

  /// No description provided for @fantasyCardPoints.
  ///
  /// In pt, this message translates to:
  /// **'{points} pts'**
  String fantasyCardPoints(String points);

  /// No description provided for @pushActionFantasyRound.
  ///
  /// In pt, this message translates to:
  /// **'Arena Fantasy'**
  String get pushActionFantasyRound;

  /// No description provided for @pushActionFantasyRoundHint.
  ///
  /// In pt, this message translates to:
  /// **'Região · craques da rodada quando ela é apurada'**
  String get pushActionFantasyRoundHint;

  /// No description provided for @reportStartersFull.
  ///
  /// In pt, this message translates to:
  /// **'Já há 11 titulares. Tire um titular para escalar outro.'**
  String get reportStartersFull;

  /// No description provided for @reportConfirmLineups.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar escalações'**
  String get reportConfirmLineups;

  /// No description provided for @reportLineupsConfirmed.
  ///
  /// In pt, this message translates to:
  /// **'Escalações confirmadas'**
  String get reportLineupsConfirmed;

  /// No description provided for @reportLineupCarried.
  ///
  /// In pt, this message translates to:
  /// **'Escalação copiada do jogo contra {opponent} ({date})'**
  String reportLineupCarried(String opponent, String date);

  /// No description provided for @reportLineupCarriedClear.
  ///
  /// In pt, this message translates to:
  /// **'Limpar'**
  String get reportLineupCarriedClear;

  /// No description provided for @reportConfirmLineupsNeedStarters.
  ///
  /// In pt, this message translates to:
  /// **'Confirme com pelo menos um titular em cada time'**
  String get reportConfirmLineupsNeedStarters;

  /// No description provided for @reportLineupsConfirmedSaveHint.
  ///
  /// In pt, this message translates to:
  /// **'Escalações confirmadas. Salve a súmula para mostrar o campinho.'**
  String get reportLineupsConfirmedSaveHint;

  /// No description provided for @reportFormation.
  ///
  /// In pt, this message translates to:
  /// **'Formação'**
  String get reportFormation;

  /// No description provided for @reportFormationFree.
  ///
  /// In pt, this message translates to:
  /// **'Livre'**
  String get reportFormationFree;

  /// No description provided for @reportFormationFreeHint.
  ///
  /// In pt, this message translates to:
  /// **'Sem formação: o campinho arruma pela posição do cadastro'**
  String get reportFormationFreeHint;

  /// No description provided for @reportFormationSuggest.
  ///
  /// In pt, this message translates to:
  /// **'Sugerir pela posição'**
  String get reportFormationSuggest;

  /// No description provided for @reportFormationNeedStarters.
  ///
  /// In pt, this message translates to:
  /// **'Escolha 11, 7 ou 5 titulares para usar uma formação'**
  String get reportFormationNeedStarters;

  /// No description provided for @reportFormationSheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Formação do {team}'**
  String reportFormationSheetTitle(String team);

  /// No description provided for @reportFormationEmptySlots.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 vaga vazia na formação} other{{count} vagas vazias na formação}}'**
  String reportFormationEmptySlots(int count);

  /// No description provided for @reportFormationUnplaced.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 titular sem vaga} other{{count} titulares sem vaga}}'**
  String reportFormationUnplaced(int count);

  /// No description provided for @reportSlotPickTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quem joga nesta vaga ({slot})?'**
  String reportSlotPickTitle(String slot);

  /// No description provided for @reportSlotEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Vaga livre'**
  String get reportSlotEmpty;

  /// No description provided for @reportSlotNone.
  ///
  /// In pt, this message translates to:
  /// **'Sem vaga'**
  String get reportSlotNone;

  /// No description provided for @formationSlotGoalkeeper.
  ///
  /// In pt, this message translates to:
  /// **'GOL'**
  String get formationSlotGoalkeeper;

  /// No description provided for @formationSlotFullBack.
  ///
  /// In pt, this message translates to:
  /// **'LAT'**
  String get formationSlotFullBack;

  /// No description provided for @formationSlotCenterBack.
  ///
  /// In pt, this message translates to:
  /// **'ZAG'**
  String get formationSlotCenterBack;

  /// No description provided for @formationSlotDefensiveMid.
  ///
  /// In pt, this message translates to:
  /// **'VOL'**
  String get formationSlotDefensiveMid;

  /// No description provided for @formationSlotMidfielder.
  ///
  /// In pt, this message translates to:
  /// **'MEI'**
  String get formationSlotMidfielder;

  /// No description provided for @formationSlotForward.
  ///
  /// In pt, this message translates to:
  /// **'ATA'**
  String get formationSlotForward;

  /// No description provided for @fantasyRoundInProgress.
  ///
  /// In pt, this message translates to:
  /// **'Rodada {round} em andamento. A próxima rodada abre quando todos os jogos terminarem.'**
  String fantasyRoundInProgress(int round);

  /// No description provided for @fantasyRoundInProgressShort.
  ///
  /// In pt, this message translates to:
  /// **'Em andamento'**
  String get fantasyRoundInProgressShort;

  /// No description provided for @fantasyRoundScoreTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua pontuação na rodada {round}'**
  String fantasyRoundScoreTitle(int round);

  /// No description provided for @fantasyRoundPartialCount.
  ///
  /// In pt, this message translates to:
  /// **'Parcial · {done} de {total} jogos'**
  String fantasyRoundPartialCount(int done, int total);

  /// No description provided for @fantasyRoundFinal.
  ///
  /// In pt, this message translates to:
  /// **'Final'**
  String get fantasyRoundFinal;

  /// No description provided for @fantasySwitchResult.
  ///
  /// In pt, this message translates to:
  /// **'Resultado'**
  String get fantasySwitchResult;

  /// No description provided for @fantasySwitchPick.
  ///
  /// In pt, this message translates to:
  /// **'Escalar'**
  String get fantasySwitchPick;

  /// No description provided for @fantasyResetMenu.
  ///
  /// In pt, this message translates to:
  /// **'Zerar pontuações (testes)'**
  String get fantasyResetMenu;

  /// No description provided for @fantasyResetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Zerar as pontuações deste Fantasy?'**
  String get fantasyResetTitle;

  /// No description provided for @fantasyResetText.
  ///
  /// In pt, this message translates to:
  /// **'Para a fase de testes: o total de todos os participantes volta a 0, as escalações perdem os pontos, a pontuação de cada atleta nas rodadas é apagada, o campeão sai e os cards \"Craques da rodada\" saem do feed. Participantes, escalações e rodadas continuam. Os pontos só voltam com \"Reapurar rodadas\" ou quando uma partida da rodada terminar de novo.'**
  String get fantasyResetText;

  /// No description provided for @fantasyResetContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get fantasyResetContinue;

  /// No description provided for @fantasyResetSureTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tem certeza?'**
  String get fantasyResetSureTitle;

  /// No description provided for @fantasyResetSureText.
  ///
  /// In pt, this message translates to:
  /// **'Não dá para desfazer.'**
  String get fantasyResetSureText;

  /// No description provided for @fantasyResetAction.
  ///
  /// In pt, this message translates to:
  /// **'Zerar pontuações'**
  String get fantasyResetAction;

  /// No description provided for @fantasyResetRequested.
  ///
  /// In pt, this message translates to:
  /// **'Pedido enviado: as pontuações serão zeradas em instantes.'**
  String get fantasyResetRequested;

  /// No description provided for @fantasyResetError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível pedir para zerar as pontuações.'**
  String get fantasyResetError;

  /// No description provided for @matchFormTest.
  ///
  /// In pt, this message translates to:
  /// **'Partida de teste'**
  String get matchFormTest;

  /// No description provided for @matchFormTestHint.
  ///
  /// In pt, this message translates to:
  /// **'Só o admin vê · pushes só para os admins · não conta na classificação nem nos números dos atletas'**
  String get matchFormTestHint;

  /// No description provided for @matchTestBadge.
  ///
  /// In pt, this message translates to:
  /// **'TESTE'**
  String get matchTestBadge;

  /// No description provided for @homeModeFan.
  ///
  /// In pt, this message translates to:
  /// **'Modo torcedor'**
  String get homeModeFan;

  /// No description provided for @homeModeFanBanner.
  ///
  /// In pt, this message translates to:
  /// **'Modo torcedor: você vê o app como um usuário comum'**
  String get homeModeFanBanner;

  /// No description provided for @homeModePartner.
  ///
  /// In pt, this message translates to:
  /// **'Modo parceiro'**
  String get homeModePartner;

  /// No description provided for @homeModePartnerBanner.
  ///
  /// In pt, this message translates to:
  /// **'Modo parceiro · só visualização'**
  String get homeModePartnerBanner;

  /// No description provided for @partnerPreviewReadOnly.
  ///
  /// In pt, this message translates to:
  /// **'Modo parceiro (prévia): nada é publicado'**
  String get partnerPreviewReadOnly;

  /// No description provided for @partnerPreviewFormNotice.
  ///
  /// In pt, this message translates to:
  /// **'Modo parceiro (prévia): você vê como o parceiro vê, mas nada é publicado'**
  String get partnerPreviewFormNotice;

  /// No description provided for @partnerPreviewName.
  ///
  /// In pt, this message translates to:
  /// **'Prévia de parceiro'**
  String get partnerPreviewName;

  /// No description provided for @fantasyRoundClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar agora'**
  String get fantasyRoundClose;

  /// No description provided for @fantasyRoundReopen.
  ///
  /// In pt, this message translates to:
  /// **'Reabrir'**
  String get fantasyRoundReopen;

  /// No description provided for @fantasyRoundCloseTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fechar a rodada {round} agora?'**
  String fantasyRoundCloseTitle(int round);

  /// No description provided for @fantasyRoundCloseText.
  ///
  /// In pt, this message translates to:
  /// **'As escalações travam na hora (os parâmetros desta rodada são congelados) e são copiadas para a próxima rodada. Para voltar, use \"Reabrir\".'**
  String get fantasyRoundCloseText;

  /// No description provided for @fantasyRoundCloseRequested.
  ///
  /// In pt, this message translates to:
  /// **'Pedido enviado: a rodada será fechada em instantes.'**
  String get fantasyRoundCloseRequested;

  /// No description provided for @fantasyRoundOpenRequested.
  ///
  /// In pt, this message translates to:
  /// **'Pedido enviado: a rodada será reaberta em instantes.'**
  String get fantasyRoundOpenRequested;

  /// No description provided for @fantasyRoundActionError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível mudar a rodada.'**
  String get fantasyRoundActionError;

  /// No description provided for @fantasyRoundDeadlinePast.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um prazo no futuro.'**
  String get fantasyRoundDeadlinePast;

  /// No description provided for @fantasyRoundManualDeadline.
  ///
  /// In pt, this message translates to:
  /// **'Prazo definido pelo admin'**
  String get fantasyRoundManualDeadline;

  /// No description provided for @fantasyRoundManualClosed.
  ///
  /// In pt, this message translates to:
  /// **'Fechada pelo admin'**
  String get fantasyRoundManualClosed;

  /// No description provided for @athleteInviteAction.
  ///
  /// In pt, this message translates to:
  /// **'Conheço esse jogador'**
  String get athleteInviteAction;

  /// No description provided for @athleteInviteTitle.
  ///
  /// In pt, this message translates to:
  /// **'⚽ {name}, você já está no Arena Football!'**
  String athleteInviteTitle(String name);

  /// No description provided for @athleteInviteTeam.
  ///
  /// In pt, this message translates to:
  /// **'do {team}'**
  String athleteInviteTeam(String team);

  /// No description provided for @athleteInviteTeamIn.
  ///
  /// In pt, this message translates to:
  /// **'do {team} na {championship}'**
  String athleteInviteTeamIn(String team, String championship);

  /// No description provided for @athleteInviteStats.
  ///
  /// In pt, this message translates to:
  /// **'e seus números já estão lá: {goals} gols e {assists} assistências. 🔥'**
  String athleteInviteStats(int goals, int assists);

  /// No description provided for @athleteInviteNoStats.
  ///
  /// In pt, this message translates to:
  /// **'e sua página de atleta já está esperando por você. 🔥'**
  String get athleteInviteNoStats;

  /// No description provided for @athleteInviteBody.
  ///
  /// In pt, this message translates to:
  /// **'O atleta {name} {where} parece ser você — {numbers}'**
  String athleteInviteBody(String name, String where, String numbers);

  /// No description provided for @athleteInviteBenefits.
  ///
  /// In pt, this message translates to:
  /// **'Crie sua conta grátis, diga \"Sou eu\" e tenha sua carreira na palma da mão:\n📊 seus gols e assistências em cada competição\n🏆 concorra a craque da partida\n🎴 sua figurinha no álbum\n🖼️ artes de atleta pra postar'**
  String get athleteInviteBenefits;

  /// No description provided for @athleteInviteCta.
  ///
  /// In pt, this message translates to:
  /// **'👉 Toque no link, baixe o app e confirme que é você:'**
  String get athleteInviteCta;

  /// No description provided for @athleteInviteCardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você está no Arena Football!'**
  String get athleteInviteCardTitle;

  /// No description provided for @athleteInviteCardGoals.
  ///
  /// In pt, this message translates to:
  /// **'GOLS'**
  String get athleteInviteCardGoals;

  /// No description provided for @athleteInviteCardAssists.
  ///
  /// In pt, this message translates to:
  /// **'ASSISTÊNCIAS'**
  String get athleteInviteCardAssists;

  /// No description provided for @athleteInviteCardCta.
  ///
  /// In pt, this message translates to:
  /// **'Crie sua conta e diga: \"Sou eu!\"'**
  String get athleteInviteCardCta;

  /// No description provided for @athleteInviteSheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Convidar atleta'**
  String get athleteInviteSheetTitle;

  /// No description provided for @fantasyStatusPartial.
  ///
  /// In pt, this message translates to:
  /// **'PARCIAL'**
  String get fantasyStatusPartial;

  /// No description provided for @fantasyStatusFinal.
  ///
  /// In pt, this message translates to:
  /// **'FINAL'**
  String get fantasyStatusFinal;

  /// No description provided for @fantasyStatusAwaiting.
  ///
  /// In pt, this message translates to:
  /// **'AGUARDANDO APURAÇÃO'**
  String get fantasyStatusAwaiting;

  /// No description provided for @fantasyYou.
  ///
  /// In pt, this message translates to:
  /// **'VOCÊ'**
  String get fantasyYou;

  /// No description provided for @fantasyChase.
  ///
  /// In pt, this message translates to:
  /// **'Faltam {points} pts para passar {name}'**
  String fantasyChase(String points, String name);

  /// No description provided for @fantasyLeading.
  ///
  /// In pt, this message translates to:
  /// **'Você lidera!'**
  String get fantasyLeading;

  /// No description provided for @fantasyHeroPoints.
  ///
  /// In pt, this message translates to:
  /// **'seus pts'**
  String get fantasyHeroPoints;

  /// No description provided for @fantasyHeroPosition.
  ///
  /// In pt, this message translates to:
  /// **'sua posição'**
  String get fantasyHeroPosition;

  /// No description provided for @fantasyHeroParticipants.
  ///
  /// In pt, this message translates to:
  /// **'participantes'**
  String get fantasyHeroParticipants;

  /// No description provided for @fantasyOverallTitle.
  ///
  /// In pt, this message translates to:
  /// **'CLASSIFICAÇÃO GERAL'**
  String get fantasyOverallTitle;

  /// No description provided for @fantasyTopAthletesHeader.
  ///
  /// In pt, this message translates to:
  /// **'Os que mais pontuaram'**
  String get fantasyTopAthletesHeader;

  /// No description provided for @fantasyTiedShort.
  ///
  /// In pt, this message translates to:
  /// **'empate'**
  String get fantasyTiedShort;

  /// No description provided for @fantasyGapBehind.
  ///
  /// In pt, this message translates to:
  /// **'{points} pts atrás do {position}º'**
  String fantasyGapBehind(String points, int position);

  /// No description provided for @appUpdateRequiredTitle.
  ///
  /// In pt, this message translates to:
  /// **'Atualize o Arena Football'**
  String get appUpdateRequiredTitle;

  /// No description provided for @appUpdateRequiredText.
  ///
  /// In pt, this message translates to:
  /// **'Esta versão do app não é mais suportada. Atualize para continuar usando.'**
  String get appUpdateRequiredText;

  /// No description provided for @appUpdateRecommendedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nova versão disponível!'**
  String get appUpdateRecommendedTitle;

  /// No description provided for @appUpdateRecommendedText.
  ///
  /// In pt, this message translates to:
  /// **'Atualize o app para ter as novidades e as correções mais recentes.'**
  String get appUpdateRecommendedText;

  /// No description provided for @appUpdateNow.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar agora'**
  String get appUpdateNow;

  /// No description provided for @appUpdateAction.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar'**
  String get appUpdateAction;

  /// No description provided for @appUpdateLater.
  ///
  /// In pt, this message translates to:
  /// **'Depois'**
  String get appUpdateLater;

  /// No description provided for @appVersionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Versão do app'**
  String get appVersionTitle;

  /// No description provided for @appVersionIntro.
  ///
  /// In pt, this message translates to:
  /// **'Quem estiver abaixo do build recomendado vê o aviso \"Nova versão disponível\" (pode adiar). Abaixo do mínimo, o app fica bloqueado até atualizar.'**
  String get appVersionIntro;

  /// No description provided for @appVersionUseInstalled.
  ///
  /// In pt, this message translates to:
  /// **'Usar como recomendado'**
  String get appVersionUseInstalled;

  /// No description provided for @appVersionRecommended.
  ///
  /// In pt, this message translates to:
  /// **'Build recomendado'**
  String get appVersionRecommended;

  /// No description provided for @appVersionRecommendedHint.
  ///
  /// In pt, this message translates to:
  /// **'Sugere atualizar (pode adiar)'**
  String get appVersionRecommendedHint;

  /// No description provided for @appVersionMinimum.
  ///
  /// In pt, this message translates to:
  /// **'Build mínimo'**
  String get appVersionMinimum;

  /// No description provided for @appVersionMinimumHint.
  ///
  /// In pt, this message translates to:
  /// **'Abaixo dele, o app fica bloqueado'**
  String get appVersionMinimumHint;

  /// No description provided for @appVersionMessage.
  ///
  /// In pt, this message translates to:
  /// **'Mensagem do aviso (opcional)'**
  String get appVersionMessage;

  /// No description provided for @appVersionMessageHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: chegou o Arena Fantasy!'**
  String get appVersionMessageHint;

  /// No description provided for @appVersionHelp.
  ///
  /// In pt, this message translates to:
  /// **'O build é o número depois do \"+\" no pubspec (2.0.18+43 → 43), o mesmo no Android e no iOS. Android: aparece na Play Console como 43 (2.0.18). iOS: no App Store Connect/TestFlight como 1.0.18 (43) — a App Store pública mostra só o nome. Publique a versão na loja antes de subir estes números.'**
  String get appVersionHelp;

  /// No description provided for @appVersionSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get appVersionSave;

  /// No description provided for @appVersionSaved.
  ///
  /// In pt, this message translates to:
  /// **'Versões salvas.'**
  String get appVersionSaved;

  /// No description provided for @appVersionSaveError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar as versões.'**
  String get appVersionSaveError;

  /// No description provided for @appVersionThisDevice.
  ///
  /// In pt, this message translates to:
  /// **'Este aparelho'**
  String get appVersionThisDevice;

  /// No description provided for @appVersionBuild.
  ///
  /// In pt, this message translates to:
  /// **'build {build}'**
  String appVersionBuild(int build);

  /// No description provided for @appVersionNoRequirement.
  ///
  /// In pt, this message translates to:
  /// **'Sem exigência'**
  String get appVersionNoRequirement;

  /// No description provided for @appVersionHowItWorks.
  ///
  /// In pt, this message translates to:
  /// **'Como funciona'**
  String get appVersionHowItWorks;

  /// No description provided for @appVersionPreview.
  ///
  /// In pt, this message translates to:
  /// **'Ver aviso'**
  String get appVersionPreview;

  /// No description provided for @appVersionRaiseConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Subir mínimo'**
  String get appVersionRaiseConfirm;

  /// No description provided for @appVersionRaiseRow.
  ///
  /// In pt, this message translates to:
  /// **'{from} → {to}'**
  String appVersionRaiseRow(String from, int to);

  /// No description provided for @appVersionRaiseWarning.
  ///
  /// In pt, this message translates to:
  /// **'Quem estiver abaixo do novo mínimo fica bloqueado até atualizar o app.'**
  String get appVersionRaiseWarning;

  /// No description provided for @appVersionRaiseTitle.
  ///
  /// In pt, this message translates to:
  /// **'Subir a versão mínima?'**
  String get appVersionRaiseTitle;

  /// No description provided for @achievementFieldPacks.
  ///
  /// In pt, this message translates to:
  /// **'Prêmio: pacotinhos de figurinhas'**
  String get achievementFieldPacks;

  /// No description provided for @achievementPacksPill.
  ///
  /// In pt, this message translates to:
  /// **'🎁 +{count}'**
  String achievementPacksPill(int count);

  /// No description provided for @achievementPacksWon.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{🎁 Você ganhou 1 pacotinho de figurinhas! Abra no álbum.} other{🎁 Você ganhou {count} pacotinhos de figurinhas! Abra no álbum.}}'**
  String achievementPacksWon(int count);

  /// No description provided for @achievementOpenAlbum.
  ///
  /// In pt, this message translates to:
  /// **'Abrir o álbum'**
  String get achievementOpenAlbum;

  /// No description provided for @fantasyResetTeamsMenu.
  ///
  /// In pt, this message translates to:
  /// **'Zerar pontos de times…'**
  String get fantasyResetTeamsMenu;

  /// No description provided for @fantasyResetTeamsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Zerar pontos de times'**
  String get fantasyResetTeamsTitle;

  /// No description provided for @fantasyResetTeamsText.
  ///
  /// In pt, this message translates to:
  /// **'Os atletas destes times perdem os pontos em todas as rodadas deste Fantasy, e o total de quem os escalou é recalculado. Se as partidas de teste continuarem existindo, os pontos voltam na próxima apuração da rodada: apague-as (ou tire a rodada delas) antes.'**
  String get fantasyResetTeamsText;

  /// No description provided for @fantasyResetTeamsPick.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o time'**
  String get fantasyResetTeamsPick;

  /// No description provided for @fantasyResetTeamsAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar time'**
  String get fantasyResetTeamsAdd;

  /// No description provided for @fantasyResetTeamsAction.
  ///
  /// In pt, this message translates to:
  /// **'Zerar pontos'**
  String get fantasyResetTeamsAction;

  /// No description provided for @scoringTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pontuações'**
  String get scoringTitle;

  /// No description provided for @scoringMenu.
  ///
  /// In pt, this message translates to:
  /// **'Pontuações (Fantasy e bolão)'**
  String get scoringMenu;

  /// No description provided for @scoringTabFantasy.
  ///
  /// In pt, this message translates to:
  /// **'Arena Fantasy'**
  String get scoringTabFantasy;

  /// No description provided for @scoringTabBolao.
  ///
  /// In pt, this message translates to:
  /// **'Bolão'**
  String get scoringTabBolao;

  /// No description provided for @scoringFantasyIntro.
  ///
  /// In pt, this message translates to:
  /// **'Tabela padrão do Arena Fantasy: vale para todo campeonato sem tabela própria (a própria fica na engrenagem do Fantasy de cada campeonato).'**
  String get scoringFantasyIntro;

  /// No description provided for @scoringFantasyNote.
  ///
  /// In pt, this message translates to:
  /// **'Vale para as rodadas que fecharem depois de salvar. As rodadas já fechadas guardam a tabela delas (o \"Reapurar\" usa a da rodada).'**
  String get scoringFantasyNote;

  /// No description provided for @scoringBolaoIntro.
  ///
  /// In pt, this message translates to:
  /// **'Pontos de cada palpite (vale só a maior faixa, sem somar): exato ≥ vencedor e saldo ≥ vencedor e gols de um time ≥ vencedor ≥ gols de um time.'**
  String get scoringBolaoIntro;

  /// No description provided for @scoringBolaoNote.
  ///
  /// In pt, this message translates to:
  /// **'Vale para as partidas que terminarem depois de salvar. Palpites já pontuados seguem com os pontos de quando foram contados.'**
  String get scoringBolaoNote;

  /// No description provided for @scoringBolaoExact.
  ///
  /// In pt, this message translates to:
  /// **'Placar exato'**
  String get scoringBolaoExact;

  /// No description provided for @scoringBolaoDiff.
  ///
  /// In pt, this message translates to:
  /// **'Vencedor e saldo (ou empate com outro placar)'**
  String get scoringBolaoDiff;

  /// No description provided for @scoringBolaoWinnerGoals.
  ///
  /// In pt, this message translates to:
  /// **'Vencedor e os gols exatos de um dos times'**
  String get scoringBolaoWinnerGoals;

  /// No description provided for @scoringBolaoWinner.
  ///
  /// In pt, this message translates to:
  /// **'Só o vencedor'**
  String get scoringBolaoWinner;

  /// No description provided for @scoringBolaoOneTeam.
  ///
  /// In pt, this message translates to:
  /// **'Só os gols de um time (sem acertar o vencedor)'**
  String get scoringBolaoOneTeam;

  /// No description provided for @scoringRestore.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar padrões'**
  String get scoringRestore;

  /// No description provided for @scoringSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get scoringSave;

  /// No description provided for @scoringSaved.
  ///
  /// In pt, this message translates to:
  /// **'Pontuação salva.'**
  String get scoringSaved;

  /// No description provided for @scoringSaveError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar a pontuação.'**
  String get scoringSaveError;

  /// No description provided for @fantasyScoringSection.
  ///
  /// In pt, this message translates to:
  /// **'Pontuação'**
  String get fantasyScoringSection;

  /// No description provided for @fantasyScoringOwn.
  ///
  /// In pt, this message translates to:
  /// **'Tabela própria deste campeonato'**
  String get fantasyScoringOwn;

  /// No description provided for @fantasyScoringOwnOn.
  ///
  /// In pt, this message translates to:
  /// **'Os valores abaixo valem só para este campeonato, nas rodadas que fecharem depois.'**
  String get fantasyScoringOwnOn;

  /// No description provided for @fantasyScoringOwnOff.
  ///
  /// In pt, this message translates to:
  /// **'Usa a tabela padrão (painel do admin → Pontuações).'**
  String get fantasyScoringOwnOff;

  /// No description provided for @fantasyFormationSection.
  ///
  /// In pt, this message translates to:
  /// **'Escalação'**
  String get fantasyFormationSection;

  /// No description provided for @fantasyFormationTotal.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 atleta} other{{count} atletas}}'**
  String fantasyFormationTotal(int count);

  /// No description provided for @fantasyFormationHint.
  ///
  /// In pt, this message translates to:
  /// **'Quantos atletas de cada posição o torcedor escala (de 3 a 7 no total). Vale para a rodada aberta e as próximas; as escalações e pontuações já feitas são mantidas.'**
  String get fantasyFormationHint;

  /// No description provided for @fantasyErrorFormationTotal.
  ///
  /// In pt, this message translates to:
  /// **'A escalação tem de 3 a 7 atletas.'**
  String get fantasyErrorFormationTotal;

  /// No description provided for @fantasyFormationConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mudar a escalação?'**
  String get fantasyFormationConfirmTitle;

  /// No description provided for @fantasyFormationConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'As escalações e pontuações já feitas são mantidas. O novo formato ({count} atletas) vale para as escalações a partir de agora.'**
  String fantasyFormationConfirmBody(int count);

  /// No description provided for @fantasyFormationConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Mudar'**
  String get fantasyFormationConfirm;

  /// No description provided for @fantasyFormationChanged.
  ///
  /// In pt, this message translates to:
  /// **'O formato da escalação mudou para {count} atletas. Sua escalação anterior continua valendo; ajuste o time e confirme para usar o novo formato.'**
  String fantasyFormationChanged(int count);

  /// No description provided for @albumTradeNoneLeft.
  ///
  /// In pt, this message translates to:
  /// **'Trocas de hoje usadas. Volte amanhã!'**
  String get albumTradeNoneLeft;

  /// No description provided for @albumTradeNeedMore.
  ///
  /// In pt, this message translates to:
  /// **'Você tem {have} de {need} repetidas diferentes.'**
  String albumTradeNeedMore(int have, int need);

  /// No description provided for @albumTradeAuto.
  ///
  /// In pt, this message translates to:
  /// **'Escolher automático'**
  String get albumTradeAuto;

  /// No description provided for @albumTradeSelected.
  ///
  /// In pt, this message translates to:
  /// **'{selected} de {size} escolhidas'**
  String albumTradeSelected(int selected, int size);

  /// No description provided for @albumTradeShort.
  ///
  /// In pt, this message translates to:
  /// **'Trocar repetidas'**
  String get albumTradeShort;

  /// No description provided for @albumTradeReadyShort.
  ///
  /// In pt, this message translates to:
  /// **'{count} repetidas por 1 pacotinho · {left} hoje'**
  String albumTradeReadyShort(int count, int left);

  /// No description provided for @albumTradeVideoShort.
  ///
  /// In pt, this message translates to:
  /// **'Assista a um vídeo e libere +1 · {count} hoje'**
  String albumTradeVideoShort(int count);

  /// No description provided for @albumTradeVideoAction.
  ///
  /// In pt, this message translates to:
  /// **'Vídeo'**
  String get albumTradeVideoAction;

  /// No description provided for @albumAdminSettings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações do álbum'**
  String get albumAdminSettings;

  /// No description provided for @albumTradeAction.
  ///
  /// In pt, this message translates to:
  /// **'Trocar'**
  String get albumTradeAction;

  /// No description provided for @albumTradeConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Trocar {count} repetidas?'**
  String albumTradeConfirmTitle(int count);

  /// No description provided for @albumTradeConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'Cada figurinha escolhida perde 1 cópia e continua colada no álbum. Você ganha 1 pacotinho.'**
  String get albumTradeConfirmBody;

  /// No description provided for @albumPackWaitingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Preparando seu pacotinho…'**
  String get albumPackWaitingTitle;

  /// No description provided for @albumPackWaitingTrade.
  ///
  /// In pt, this message translates to:
  /// **'Trocando {count} repetidas'**
  String albumPackWaitingTrade(int count);

  /// No description provided for @albumPackWaitingSlow.
  ///
  /// In pt, this message translates to:
  /// **'Está demorando mais que o normal. Pode sair: seu pacotinho fica guardado e abre quando você voltar ao álbum.'**
  String get albumPackWaitingSlow;

  /// No description provided for @albumPackArrived.
  ///
  /// In pt, this message translates to:
  /// **'Seu pacotinho chegou!'**
  String get albumPackArrived;

  /// No description provided for @albumTradePreparing.
  ///
  /// In pt, this message translates to:
  /// **'Preparando o pacotinho…'**
  String get albumTradePreparing;

  /// No description provided for @albumTradeFull.
  ///
  /// In pt, this message translates to:
  /// **'Você já escolheu {count} figurinhas.'**
  String albumTradeFull(int count);

  /// No description provided for @albumTradeRefusedLimit.
  ///
  /// In pt, this message translates to:
  /// **'Você já usou as trocas de hoje.'**
  String get albumTradeRefusedLimit;

  /// No description provided for @albumTradeRefusedOff.
  ///
  /// In pt, this message translates to:
  /// **'A troca de repetidas foi desligada.'**
  String get albumTradeRefusedOff;

  /// No description provided for @albumTradeRefused.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para trocar: confira as repetidas e tente de novo.'**
  String get albumTradeRefused;

  /// No description provided for @albumTradeSettings.
  ///
  /// In pt, this message translates to:
  /// **'Troca de repetidas'**
  String get albumTradeSettings;

  /// No description provided for @albumTradeSize.
  ///
  /// In pt, this message translates to:
  /// **'Repetidas por pacotinho'**
  String get albumTradeSize;

  /// No description provided for @albumTradeSizeHint.
  ///
  /// In pt, this message translates to:
  /// **'Repetidas diferentes que a pessoa entrega por 1 pacotinho (cada uma perde 1 cópia).'**
  String get albumTradeSizeHint;

  /// No description provided for @albumTradeOffValue.
  ///
  /// In pt, this message translates to:
  /// **'Desligada'**
  String get albumTradeOffValue;

  /// No description provided for @albumTradesPerDay.
  ///
  /// In pt, this message translates to:
  /// **'Trocas por dia'**
  String get albumTradesPerDay;

  /// No description provided for @albumTradesPerDayHint.
  ///
  /// In pt, this message translates to:
  /// **'Quantas trocas cada pessoa faz por dia.'**
  String get albumTradesPerDayHint;

  /// No description provided for @fantasyCardShare.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get fantasyCardShare;

  /// No description provided for @fantasyArtTitle.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar craques da rodada'**
  String get fantasyArtTitle;

  /// No description provided for @fantasyArtTemplateMvp.
  ///
  /// In pt, this message translates to:
  /// **'Craque'**
  String get fantasyArtTemplateMvp;

  /// No description provided for @fantasyArtCta.
  ///
  /// In pt, this message translates to:
  /// **'Monte seu time grátis no Arena Fantasy'**
  String get fantasyArtCta;

  /// No description provided for @fantasyArtPoints.
  ///
  /// In pt, this message translates to:
  /// **'{points} pts'**
  String fantasyArtPoints(String points);

  /// No description provided for @fantasyArtShareText.
  ///
  /// In pt, this message translates to:
  /// **'⚽ Craques da rodada {round} do Arena Fantasy · {championship}: {podium}. Monte seu time grátis e dispute o ranking: {link}'**
  String fantasyArtShareText(
      int round, String championship, String podium, String link);

  /// No description provided for @fantasyGuestLogin.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get fantasyGuestLogin;

  /// No description provided for @deepLinkFantasyClosed.
  ///
  /// In pt, this message translates to:
  /// **'Esse Arena Fantasy não está disponível agora.'**
  String get deepLinkFantasyClosed;

  /// No description provided for @championshipArtLogos.
  ///
  /// In pt, this message translates to:
  /// **'Logos das artes'**
  String get championshipArtLogos;

  /// No description provided for @championshipArtLogosHint.
  ///
  /// In pt, this message translates to:
  /// **'Até 2 logos do campeonato, em destaque nas artes dos jogos. Use PNG com fundo transparente. Sem logo, as artes usam a imagem do campeonato.'**
  String get championshipArtLogosHint;

  /// No description provided for @championshipArtLogoAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar logo'**
  String get championshipArtLogoAdd;

  /// No description provided for @matchSettingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Início das partidas'**
  String get matchSettingsTitle;

  /// No description provided for @matchSettingsAutoStart.
  ///
  /// In pt, this message translates to:
  /// **'Início automático das partidas'**
  String get matchSettingsAutoStart;

  /// No description provided for @matchSettingsAutoStartOn.
  ///
  /// In pt, this message translates to:
  /// **'Ligado: no horário marcado a partida fica AO VIVO sozinha.'**
  String get matchSettingsAutoStartOn;

  /// No description provided for @matchSettingsAutoStartOff.
  ///
  /// In pt, this message translates to:
  /// **'Desligado: a partida só fica AO VIVO quando você tocar em Iniciar.'**
  String get matchSettingsAutoStartOff;

  /// No description provided for @matchSettingsAutoStartInfo.
  ///
  /// In pt, this message translates to:
  /// **'Vale como padrão das partidas novas: no cadastro e em \"Editar partida\" dá para mudar cada uma. Com o início manual, passado o horário a partida mostra AGUARDANDO até alguém tocar em Iniciar; esquecida, no dia seguinte aparece encerrada sem resultado (sem card de resultado, pontos do bolão nem tabela). O palpite do bolão e a escalação do Fantasy continuam fechando no horário marcado.'**
  String get matchSettingsAutoStartInfo;

  /// No description provided for @matchSettingsSaved.
  ///
  /// In pt, this message translates to:
  /// **'Configuração salva'**
  String get matchSettingsSaved;

  /// No description provided for @matchSettingsSaveError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar a configuração.'**
  String get matchSettingsSaveError;

  /// No description provided for @adsSponsored.
  ///
  /// In pt, this message translates to:
  /// **'Patrocinado'**
  String get adsSponsored;

  /// No description provided for @adsSettingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Anúncios'**
  String get adsSettingsTitle;

  /// No description provided for @adsSettingsEnabled.
  ///
  /// In pt, this message translates to:
  /// **'Anúncios do Google (AdMob)'**
  String get adsSettingsEnabled;

  /// No description provided for @adsSettingsEnabledOn.
  ///
  /// In pt, this message translates to:
  /// **'Ligado: os torcedores veem anúncios no feed e no rodapé de algumas telas. Admin e parceiros não veem.'**
  String get adsSettingsEnabledOn;

  /// No description provided for @adsSettingsEnabledOff.
  ///
  /// In pt, this message translates to:
  /// **'Desligado: ninguém vê anúncio do Google.'**
  String get adsSettingsEnabledOff;

  /// No description provided for @adsSettingsFeedInterval.
  ///
  /// In pt, this message translates to:
  /// **'Intervalo no feed'**
  String get adsSettingsFeedInterval;

  /// No description provided for @adsSettingsFeedIntervalHint.
  ///
  /// In pt, this message translates to:
  /// **'Um anúncio a cada {count} notícias'**
  String adsSettingsFeedIntervalHint(int count);

  /// No description provided for @adsSettingsBanner.
  ///
  /// In pt, this message translates to:
  /// **'Banner no rodapé'**
  String get adsSettingsBanner;

  /// No description provided for @adsSettingsBannerHint.
  ///
  /// In pt, this message translates to:
  /// **'Resultados pelo mundo, artilharia e detalhe do campeonato'**
  String get adsSettingsBannerHint;

  /// No description provided for @adsSettingsInfo.
  ///
  /// In pt, this message translates to:
  /// **'A mudança chega aos aparelhos em até 1 hora. Nunca há anúncio na abertura do app; tela cheia só no vídeo premiado, quando o usuário escolhe assistir.'**
  String get adsSettingsInfo;

  /// No description provided for @adsSettingsVideoPack.
  ///
  /// In pt, this message translates to:
  /// **'Vídeo premiado no álbum'**
  String get adsSettingsVideoPack;

  /// No description provided for @adsSettingsVideoPackHint.
  ///
  /// In pt, this message translates to:
  /// **'Assistir um vídeo até o fim dá +1 pacotinho extra. Só quando o usuário escolhe.'**
  String get adsSettingsVideoPackHint;

  /// No description provided for @adsSettingsVideosPerDay.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 vídeo por dia} other{{count} vídeos por dia}}'**
  String adsSettingsVideosPerDay(int count);

  /// No description provided for @albumWatchVideo.
  ///
  /// In pt, this message translates to:
  /// **'Assistir vídeo · +1 pacotinho'**
  String get albumWatchVideo;

  /// No description provided for @albumVideosLeft.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 vídeo restante hoje} other{{count} vídeos restantes hoje}}'**
  String albumVideosLeft(int count);

  /// No description provided for @albumVideoWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Seu pacotinho está chegando…'**
  String get albumVideoWaiting;

  /// No description provided for @albumVideoSlow.
  ///
  /// In pt, this message translates to:
  /// **'Está demorando um pouco; o pacotinho aparece aqui sozinho.'**
  String get albumVideoSlow;

  /// No description provided for @albumVideoGranted.
  ///
  /// In pt, this message translates to:
  /// **'Você ganhou +1 pacotinho extra!'**
  String get albumVideoGranted;

  /// No description provided for @albumVideoIncomplete.
  ///
  /// In pt, this message translates to:
  /// **'Assista até o fim para ganhar o pacotinho.'**
  String get albumVideoIncomplete;

  /// No description provided for @albumVideoFailed.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum vídeo disponível agora. Tente de novo mais tarde.'**
  String get albumVideoFailed;

  /// No description provided for @adsSettingsVideoTrade.
  ///
  /// In pt, this message translates to:
  /// **'Vídeo libera troca'**
  String get adsSettingsVideoTrade;

  /// No description provided for @adsSettingsVideoTradeHint.
  ///
  /// In pt, this message translates to:
  /// **'Depois das trocas grátis do dia, assistir um vídeo até o fim libera mais uma troca de repetidas.'**
  String get adsSettingsVideoTradeHint;

  /// No description provided for @adsSettingsVideoPoints.
  ///
  /// In pt, this message translates to:
  /// **'Vídeo dá pontos de troca'**
  String get adsSettingsVideoPoints;

  /// No description provided for @adsSettingsVideoPointsHint.
  ///
  /// In pt, this message translates to:
  /// **'No álbum com os pontos de troca ligados, assistir um vídeo até o fim soma pontos no saldo (quantos, no editor de cada álbum).'**
  String get adsSettingsVideoPointsHint;

  /// No description provided for @adsSettingsPointsVideosPerDay.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 vídeo de pontos por dia} other{{count} vídeos de pontos por dia}}'**
  String adsSettingsPointsVideosPerDay(int count);

  /// No description provided for @adsSettingsTradeVideosPerDay.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 troca por vídeo por dia} other{{count} trocas por vídeo por dia}}'**
  String adsSettingsTradeVideosPerDay(int count);

  /// No description provided for @albumTradeVideoUnlocked.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 troca liberada pelo vídeo} other{{count} trocas liberadas pelo vídeo}}'**
  String albumTradeVideoUnlocked(int count);

  /// No description provided for @albumTradeVideoWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Liberando sua troca…'**
  String get albumTradeVideoWaiting;

  /// No description provided for @albumTradeVideoSlow.
  ///
  /// In pt, this message translates to:
  /// **'Está demorando um pouco; a troca é liberada aqui sozinha.'**
  String get albumTradeVideoSlow;

  /// No description provided for @albumTradeVideoIncomplete.
  ///
  /// In pt, this message translates to:
  /// **'Assista até o fim para liberar a troca.'**
  String get albumTradeVideoIncomplete;

  /// No description provided for @adsSettingsSaved.
  ///
  /// In pt, this message translates to:
  /// **'Configuração salva'**
  String get adsSettingsSaved;

  /// No description provided for @adsSettingsSaveError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar a configuração dos anúncios.'**
  String get adsSettingsSaveError;

  /// No description provided for @settingsAdsPrivacy.
  ///
  /// In pt, this message translates to:
  /// **'Privacidade dos anúncios'**
  String get settingsAdsPrivacy;

  /// No description provided for @settingsAdsPrivacyHint.
  ///
  /// In pt, this message translates to:
  /// **'Reveja o consentimento para anúncios personalizados'**
  String get settingsAdsPrivacyHint;

  /// No description provided for @matchAutoStart.
  ///
  /// In pt, this message translates to:
  /// **'Início automático'**
  String get matchAutoStart;

  /// No description provided for @matchAutoStartOnHint.
  ///
  /// In pt, this message translates to:
  /// **'No horário marcado a partida fica AO VIVO sozinha'**
  String get matchAutoStartOnHint;

  /// No description provided for @matchAutoStartOffHint.
  ///
  /// In pt, this message translates to:
  /// **'Desligado: a partida só fica AO VIVO quando alguém tocar em Iniciar'**
  String get matchAutoStartOffHint;

  /// No description provided for @matchManualStartBadge.
  ///
  /// In pt, this message translates to:
  /// **'Início manual: toque em Iniciar quando a bola rolar'**
  String get matchManualStartBadge;

  /// No description provided for @startSheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quando a bola rolou?'**
  String get startSheetTitle;

  /// No description provided for @startSheetSecondHalfTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quando começou o 2º tempo?'**
  String get startSheetSecondHalfTitle;

  /// No description provided for @startSheetHint.
  ///
  /// In pt, this message translates to:
  /// **'Esqueceu de iniciar? Diga quantos minutos já foram jogados: o relógio, o fim da partida e o bolão acertam a conta.'**
  String get startSheetHint;

  /// No description provided for @startSheetNow.
  ///
  /// In pt, this message translates to:
  /// **'Agora'**
  String get startSheetNow;

  /// No description provided for @startSheetOther.
  ///
  /// In pt, this message translates to:
  /// **'Outro'**
  String get startSheetOther;

  /// No description provided for @startSheetMinutes.
  ///
  /// In pt, this message translates to:
  /// **'{minutes} min'**
  String startSheetMinutes(int minutes);

  /// No description provided for @startSheetBySchedule.
  ///
  /// In pt, this message translates to:
  /// **'Pelo horário, ~{minutes} min'**
  String startSheetBySchedule(int minutes);

  /// No description provided for @startSheetPlayed.
  ///
  /// In pt, this message translates to:
  /// **'Minutos jogados'**
  String get startSheetPlayed;

  /// No description provided for @startSheetLess.
  ///
  /// In pt, this message translates to:
  /// **'Menos 1 minuto'**
  String get startSheetLess;

  /// No description provided for @startSheetMore.
  ///
  /// In pt, this message translates to:
  /// **'Mais 1 minuto'**
  String get startSheetMore;

  /// No description provided for @startSheetStartedAgo.
  ///
  /// In pt, this message translates to:
  /// **'Começou há {minutes} min'**
  String startSheetStartedAgo(int minutes);

  /// No description provided for @startSheetSecondHalfNow.
  ///
  /// In pt, this message translates to:
  /// **'2º tempo começou agora'**
  String get startSheetSecondHalfNow;

  /// No description provided for @startSheetSecondHalfAgo.
  ///
  /// In pt, this message translates to:
  /// **'2º tempo começou há {minutes} min'**
  String startSheetSecondHalfAgo(int minutes);

  /// No description provided for @reportLineupsConfirmedLate.
  ///
  /// In pt, this message translates to:
  /// **'Os titulares contam desde o início do jogo. Se já houve substituições, lance com o minuto em que aconteceram.'**
  String get reportLineupsConfirmedLate;

  /// No description provided for @setBestPlayerAction.
  ///
  /// In pt, this message translates to:
  /// **'Definir craque'**
  String get setBestPlayerAction;

  /// No description provided for @setBestPlayerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Definir craque da partida'**
  String get setBestPlayerTitle;

  /// No description provided for @setBestPlayerHint.
  ///
  /// In pt, this message translates to:
  /// **'Escolha entre quem participou da partida. Os votos de agora aparecem ao lado de cada atleta.'**
  String get setBestPlayerHint;

  /// No description provided for @setBestPlayerOpenVoting.
  ///
  /// In pt, this message translates to:
  /// **'A votação está aberta: escolher o craque encerra a votação.'**
  String get setBestPlayerOpenVoting;

  /// No description provided for @setBestPlayerManualBadge.
  ///
  /// In pt, this message translates to:
  /// **'Definido manualmente'**
  String get setBestPlayerManualBadge;

  /// No description provided for @setBestPlayerUndo.
  ///
  /// In pt, this message translates to:
  /// **'Voltar para a votação'**
  String get setBestPlayerUndo;

  /// No description provided for @setBestPlayerUndoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Voltar para a votação?'**
  String get setBestPlayerUndoTitle;

  /// No description provided for @setBestPlayerUndoMessage.
  ///
  /// In pt, this message translates to:
  /// **'O craque volta a ser o eleito pelos votos (ou nenhum, se a votação não eleger ninguém).'**
  String get setBestPlayerUndoMessage;

  /// No description provided for @setBestPlayerClosesVoting.
  ///
  /// In pt, this message translates to:
  /// **'Isso encerra a votação'**
  String get setBestPlayerClosesVoting;

  /// No description provided for @setBestPlayerClosesVotingMessage.
  ///
  /// In pt, this message translates to:
  /// **'A votação está aberta. Definir {player} como craque encerra a votação agora.'**
  String setBestPlayerClosesVotingMessage(String player);

  /// No description provided for @setBestPlayerCurrent.
  ///
  /// In pt, this message translates to:
  /// **'Craque atual'**
  String get setBestPlayerCurrent;

  /// No description provided for @setBestPlayerEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum atleta para escolher nesta partida'**
  String get setBestPlayerEmpty;

  /// No description provided for @setBestPlayerSaved.
  ///
  /// In pt, this message translates to:
  /// **'Craque definido'**
  String get setBestPlayerSaved;

  /// No description provided for @setBestPlayerUndone.
  ///
  /// In pt, this message translates to:
  /// **'O craque volta a ser o da votação'**
  String get setBestPlayerUndone;

  /// No description provided for @setBestPlayerNone.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum craque ainda'**
  String get setBestPlayerNone;

  /// No description provided for @standingsArtAction.
  ///
  /// In pt, this message translates to:
  /// **'Gerar arte da classificação'**
  String get standingsArtAction;

  /// No description provided for @standingsArtTitle.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar classificação'**
  String get standingsArtTitle;

  /// No description provided for @standingsArtSeal.
  ///
  /// In pt, this message translates to:
  /// **'Classificação'**
  String get standingsArtSeal;

  /// No description provided for @standingsArtTemplateTable.
  ///
  /// In pt, this message translates to:
  /// **'Tabela'**
  String get standingsArtTemplateTable;

  /// No description provided for @standingsArtTemplateLeader.
  ///
  /// In pt, this message translates to:
  /// **'Líder'**
  String get standingsArtTemplateLeader;

  /// No description provided for @standingsArtLeaderOf.
  ///
  /// In pt, this message translates to:
  /// **'Líder do {group}'**
  String standingsArtLeaderOf(String group);

  /// No description provided for @standingsArtMoreTeams.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{+1 time} other{+{count} times}}'**
  String standingsArtMoreTeams(int count);

  /// No description provided for @standingsArtPoints.
  ///
  /// In pt, this message translates to:
  /// **'pontos'**
  String get standingsArtPoints;

  /// No description provided for @standingsArtPointsValue.
  ///
  /// In pt, this message translates to:
  /// **'{points} pts'**
  String standingsArtPointsValue(int points);

  /// No description provided for @standingsArtShareText.
  ///
  /// In pt, this message translates to:
  /// **'Classificação do {group} · {championship}\nLíder: {leader} ({points} pts)\nConfira a tabela completa no Arena Football: {link}'**
  String standingsArtShareText(String group, String championship, String leader,
      int points, String link);

  /// No description provided for @fantasyRankingArtAction.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar ranking'**
  String get fantasyRankingArtAction;

  /// No description provided for @fantasyRankingArtTitle.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar ranking'**
  String get fantasyRankingArtTitle;

  /// No description provided for @fantasyRankingArtRoundTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ranking da rodada'**
  String get fantasyRankingArtRoundTitle;

  /// No description provided for @fantasyRankingArtOverallTitle.
  ///
  /// In pt, this message translates to:
  /// **'Classificação geral'**
  String get fantasyRankingArtOverallTitle;

  /// No description provided for @fantasyRankingArtAthletesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Craques da rodada'**
  String get fantasyRankingArtAthletesTitle;

  /// No description provided for @fantasyRankingArtSealOverall.
  ///
  /// In pt, this message translates to:
  /// **'ARENA FANTASY · GERAL'**
  String get fantasyRankingArtSealOverall;

  /// No description provided for @fantasyRankingArtTemplateTable.
  ///
  /// In pt, this message translates to:
  /// **'Tabela'**
  String get fantasyRankingArtTemplateTable;

  /// No description provided for @fantasyRankingArtTemplatePodium.
  ///
  /// In pt, this message translates to:
  /// **'Pódio'**
  String get fantasyRankingArtTemplatePodium;

  /// No description provided for @fantasyRankingArtTemplateLeader.
  ///
  /// In pt, this message translates to:
  /// **'Líder'**
  String get fantasyRankingArtTemplateLeader;

  /// No description provided for @fantasyRankingArtTemplateMine.
  ///
  /// In pt, this message translates to:
  /// **'Minha posição'**
  String get fantasyRankingArtTemplateMine;

  /// No description provided for @fantasyRankingArtYou.
  ///
  /// In pt, this message translates to:
  /// **'VOCÊ'**
  String get fantasyRankingArtYou;

  /// No description provided for @fantasyRankingArtChampion.
  ///
  /// In pt, this message translates to:
  /// **'CAMPEÃO'**
  String get fantasyRankingArtChampion;

  /// No description provided for @fantasyRankingArtLeader.
  ///
  /// In pt, this message translates to:
  /// **'LÍDER'**
  String get fantasyRankingArtLeader;

  /// No description provided for @fantasyRankingArtParticipants.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 participante} other{{count} participantes}}'**
  String fantasyRankingArtParticipants(int count);

  /// No description provided for @fantasyRankingArtAthletesCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 atleta pontuou} other{{count} atletas pontuaram}}'**
  String fantasyRankingArtAthletesCount(int count);

  /// No description provided for @fantasyRankingArtMineHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Estou em'**
  String get fantasyRankingArtMineHeadline;

  /// No description provided for @fantasyRankingArtMineRound.
  ///
  /// In pt, this message translates to:
  /// **'na rodada {round}'**
  String fantasyRankingArtMineRound(int round);

  /// No description provided for @fantasyRankingArtMineOverall.
  ///
  /// In pt, this message translates to:
  /// **'na classificação geral'**
  String get fantasyRankingArtMineOverall;

  /// No description provided for @fantasyRankingArtMineOf.
  ///
  /// In pt, this message translates to:
  /// **'de {count}'**
  String fantasyRankingArtMineOf(int count);

  /// No description provided for @fantasyRankingArtMineChase.
  ///
  /// In pt, this message translates to:
  /// **'Faltam {points} pts para passar {name}'**
  String fantasyRankingArtMineChase(String points, String name);

  /// No description provided for @fantasyRankingArtMineLeads.
  ///
  /// In pt, this message translates to:
  /// **'Liderando o ranking!'**
  String get fantasyRankingArtMineLeads;

  /// No description provided for @fantasyRankingArtShareRound.
  ///
  /// In pt, this message translates to:
  /// **'🏆 Ranking da rodada {round} do Arena Fantasy · {championship}: {podium}. Monte seu time grátis e dispute: {link}'**
  String fantasyRankingArtShareRound(
      int round, String championship, String podium, String link);

  /// No description provided for @fantasyRankingArtShareOverall.
  ///
  /// In pt, this message translates to:
  /// **'🏆 Classificação geral do Arena Fantasy · {championship}: {podium}. Monte seu time grátis e dispute: {link}'**
  String fantasyRankingArtShareOverall(
      String championship, String podium, String link);

  /// No description provided for @fantasyRankingArtShareMine.
  ///
  /// In pt, this message translates to:
  /// **'🏆 Estou em {position}º {where} do Arena Fantasy · {championship}, com {points} pts! Monte seu time grátis e venha me alcançar: {link}'**
  String fantasyRankingArtShareMine(int position, String where,
      String championship, String points, String link);

  /// No description provided for @fantasyLineupArtAction.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar escalação'**
  String get fantasyLineupArtAction;

  /// No description provided for @fantasyLineupArtTitle.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar escalação'**
  String get fantasyLineupArtTitle;

  /// No description provided for @fantasyLineupArtSaveFirst.
  ///
  /// In pt, this message translates to:
  /// **'Confirme a escalação antes de compartilhar.'**
  String get fantasyLineupArtSaveFirst;

  /// No description provided for @fantasyLineupArtIncomplete.
  ///
  /// In pt, this message translates to:
  /// **'Complete a escalação e escolha o capitão para compartilhar.'**
  String get fantasyLineupArtIncomplete;

  /// No description provided for @fantasyLineupArtPhrase.
  ///
  /// In pt, this message translates to:
  /// **'Frase'**
  String get fantasyLineupArtPhrase;

  /// No description provided for @fantasyLineupArtPhraseReady.
  ///
  /// In pt, this message translates to:
  /// **'Escalado pra ganhar'**
  String get fantasyLineupArtPhraseReady;

  /// No description provided for @fantasyLineupArtPhraseDare.
  ///
  /// In pt, this message translates to:
  /// **'Duvido você fazer mais pontos'**
  String get fantasyLineupArtPhraseDare;

  /// No description provided for @fantasyLineupArtPhraseCaptain.
  ///
  /// In pt, this message translates to:
  /// **'{name} é meu capitão'**
  String fantasyLineupArtPhraseCaptain(String name);

  /// No description provided for @fantasyLineupArtPhraseBest.
  ///
  /// In pt, this message translates to:
  /// **'O melhor time da rodada {round}'**
  String fantasyLineupArtPhraseBest(int round);

  /// No description provided for @fantasyLineupArtPhraseJoin.
  ///
  /// In pt, this message translates to:
  /// **'Monta o seu e vem me enfrentar'**
  String get fantasyLineupArtPhraseJoin;

  /// No description provided for @fantasyLineupArtPhraseScored.
  ///
  /// In pt, this message translates to:
  /// **'Fiz {points} pts na rodada {round}'**
  String fantasyLineupArtPhraseScored(String points, int round);

  /// No description provided for @fantasyLineupArtPhraseBeatMe.
  ///
  /// In pt, this message translates to:
  /// **'Bate essa se for capaz'**
  String get fantasyLineupArtPhraseBeatMe;

  /// No description provided for @fantasyLineupArtTeamOf.
  ///
  /// In pt, this message translates to:
  /// **'Time de {name}'**
  String fantasyLineupArtTeamOf(String name);

  /// No description provided for @fantasyLineupArtMyTeam.
  ///
  /// In pt, this message translates to:
  /// **'Meu time'**
  String get fantasyLineupArtMyTeam;

  /// No description provided for @fantasyLineupArtTotal.
  ///
  /// In pt, this message translates to:
  /// **'Total da rodada'**
  String get fantasyLineupArtTotal;

  /// No description provided for @fantasyLineupArtPartial.
  ///
  /// In pt, this message translates to:
  /// **'Parcial'**
  String get fantasyLineupArtPartial;

  /// No description provided for @fantasyLineupArtTemplatePitch.
  ///
  /// In pt, this message translates to:
  /// **'Campinho'**
  String get fantasyLineupArtTemplatePitch;

  /// No description provided for @fantasyLineupArtTemplateCaptain.
  ///
  /// In pt, this message translates to:
  /// **'Capitão'**
  String get fantasyLineupArtTemplateCaptain;

  /// No description provided for @fantasyLineupArtTemplateList.
  ///
  /// In pt, this message translates to:
  /// **'Lista'**
  String get fantasyLineupArtTemplateList;

  /// No description provided for @fantasyLineupArtCta.
  ///
  /// In pt, this message translates to:
  /// **'Monte o seu grátis no Arena Fantasy'**
  String get fantasyLineupArtCta;

  /// No description provided for @fantasyLineupArtShareText.
  ///
  /// In pt, this message translates to:
  /// **'⚽ {phrase}! Meu time no Arena Fantasy · {championship} (rodada {round}): {players}.{points} Monte o seu grátis e vem me enfrentar: {link}'**
  String fantasyLineupArtShareText(String phrase, String championship,
      int round, String players, String points, String link);

  /// No description provided for @fantasyLineupArtSharePoints.
  ///
  /// In pt, this message translates to:
  /// **' Fiz {points} pts!'**
  String fantasyLineupArtSharePoints(String points);

  /// No description provided for @albumRankingArtAction.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar ranking'**
  String get albumRankingArtAction;

  /// No description provided for @albumRankingArtTitle.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar ranking'**
  String get albumRankingArtTitle;

  /// No description provided for @albumRankingArtSeal.
  ///
  /// In pt, this message translates to:
  /// **'ÁLBUM DE FIGURINHAS'**
  String get albumRankingArtSeal;

  /// No description provided for @albumRankingArtHeading.
  ///
  /// In pt, this message translates to:
  /// **'Ranking de colecionadores'**
  String get albumRankingArtHeading;

  /// No description provided for @albumRankingArtCount.
  ///
  /// In pt, this message translates to:
  /// **'{collected}/{total}'**
  String albumRankingArtCount(int collected, int total);

  /// No description provided for @albumRankingArtComplete.
  ///
  /// In pt, this message translates to:
  /// **'COMPLETO'**
  String get albumRankingArtComplete;

  /// No description provided for @albumRankingArtYou.
  ///
  /// In pt, this message translates to:
  /// **'VOCÊ'**
  String get albumRankingArtYou;

  /// No description provided for @albumRankingArtLeader.
  ///
  /// In pt, this message translates to:
  /// **'MAIOR COLECIONADOR'**
  String get albumRankingArtLeader;

  /// No description provided for @albumRankingArtRares.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 rara} other{{count} raras}}'**
  String albumRankingArtRares(int count);

  /// No description provided for @albumRankingArtCollectors.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 colecionador} other{{count} colecionadores}}'**
  String albumRankingArtCollectors(int count);

  /// No description provided for @albumRankingArtCollectorsMore.
  ///
  /// In pt, this message translates to:
  /// **'+{count} colecionadores'**
  String albumRankingArtCollectorsMore(int count);

  /// No description provided for @albumRankingArtStickers.
  ///
  /// In pt, this message translates to:
  /// **'{collected} de {total} figurinhas'**
  String albumRankingArtStickers(int collected, int total);

  /// No description provided for @albumRankingArtMineHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Estou em'**
  String get albumRankingArtMineHeadline;

  /// No description provided for @albumRankingArtMineChase.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 figurinha para passar {name}} other{Faltam {count} figurinhas para passar {name}}}'**
  String albumRankingArtMineChase(int count, String name);

  /// No description provided for @albumRankingArtMineLeads.
  ///
  /// In pt, this message translates to:
  /// **'Liderando o ranking!'**
  String get albumRankingArtMineLeads;

  /// No description provided for @albumRankingArtMineComplete.
  ///
  /// In pt, this message translates to:
  /// **'Álbum completo!'**
  String get albumRankingArtMineComplete;

  /// No description provided for @albumRankingArtCta.
  ///
  /// In pt, this message translates to:
  /// **'Abra seu pacotinho grátis no Arena Football'**
  String get albumRankingArtCta;

  /// No description provided for @albumRankingArtTemplatePodium.
  ///
  /// In pt, this message translates to:
  /// **'Pódio'**
  String get albumRankingArtTemplatePodium;

  /// No description provided for @albumRankingArtTemplateTable.
  ///
  /// In pt, this message translates to:
  /// **'Tabela'**
  String get albumRankingArtTemplateTable;

  /// No description provided for @albumRankingArtTemplateLeader.
  ///
  /// In pt, this message translates to:
  /// **'Líder'**
  String get albumRankingArtTemplateLeader;

  /// No description provided for @albumRankingArtTemplateMine.
  ///
  /// In pt, this message translates to:
  /// **'Minha posição'**
  String get albumRankingArtTemplateMine;

  /// No description provided for @albumRankingArtShareTop.
  ///
  /// In pt, this message translates to:
  /// **'📒 Ranking de colecionadores do álbum {event}: {podium}. Abra seu pacotinho grátis e venha completar o seu: {link}'**
  String albumRankingArtShareTop(String event, String podium, String link);

  /// No description provided for @albumRankingArtShareMine.
  ///
  /// In pt, this message translates to:
  /// **'📒 Estou em {position}º no ranking de colecionadores do álbum {event}, com {collected} de {total} figurinhas! Abra seu pacotinho grátis e venha me alcançar: {link}'**
  String albumRankingArtShareMine(
      int position, String event, int collected, int total, String link);

  /// No description provided for @voteArtTitle.
  ///
  /// In pt, this message translates to:
  /// **'Divulgar votação'**
  String get voteArtTitle;

  /// No description provided for @voteArtTemplateCallout.
  ///
  /// In pt, this message translates to:
  /// **'Convocação'**
  String get voteArtTemplateCallout;

  /// No description provided for @voteArtTemplateSpotlight.
  ///
  /// In pt, this message translates to:
  /// **'Holofote'**
  String get voteArtTemplateSpotlight;

  /// No description provided for @voteArtTemplateBallot.
  ///
  /// In pt, this message translates to:
  /// **'Cédula'**
  String get voteArtTemplateBallot;

  /// No description provided for @voteArtHeadlineTop.
  ///
  /// In pt, this message translates to:
  /// **'Quem foi o'**
  String get voteArtHeadlineTop;

  /// No description provided for @voteArtHeadlineBottom.
  ///
  /// In pt, this message translates to:
  /// **'craque?'**
  String get voteArtHeadlineBottom;

  /// No description provided for @voteArtHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Quem foi o craque?'**
  String get voteArtHeadline;

  /// No description provided for @voteArtVoteNow.
  ///
  /// In pt, this message translates to:
  /// **'Vote agora'**
  String get voteArtVoteNow;

  /// No description provided for @voteArtScan.
  ///
  /// In pt, this message translates to:
  /// **'Aponte a câmera e vote'**
  String get voteArtScan;

  /// No description provided for @voteArtYouChooseTop.
  ///
  /// In pt, this message translates to:
  /// **'O craque é'**
  String get voteArtYouChooseTop;

  /// No description provided for @voteArtYouChooseBottom.
  ///
  /// In pt, this message translates to:
  /// **'você quem escolhe'**
  String get voteArtYouChooseBottom;

  /// No description provided for @voteArtBallot.
  ///
  /// In pt, this message translates to:
  /// **'Cédula de votação'**
  String get voteArtBallot;

  /// No description provided for @voteArtBallotHint.
  ///
  /// In pt, this message translates to:
  /// **'Marque o seu craque'**
  String get voteArtBallotHint;

  /// No description provided for @voteArtStamp.
  ///
  /// In pt, this message translates to:
  /// **'Vote no app'**
  String get voteArtStamp;

  /// No description provided for @voteArtNoQr.
  ///
  /// In pt, this message translates to:
  /// **'Vote no app Arena Football'**
  String get voteArtNoQr;

  /// No description provided for @voteArtOthers.
  ///
  /// In pt, this message translates to:
  /// **'+{count} na disputa'**
  String voteArtOthers(int count);

  /// No description provided for @voteArtShareText.
  ///
  /// In pt, this message translates to:
  /// **'⭐ Quem foi o craque de {home} {homeGoals} x {awayGoals} {away}? Vote no Arena Football: {link}'**
  String voteArtShareText(
      String home, int homeGoals, int awayGoals, String away, String link);

  /// No description provided for @achievementCategoryAlbum.
  ///
  /// In pt, this message translates to:
  /// **'Álbum'**
  String get achievementCategoryAlbum;

  /// No description provided for @completedAlbumsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Álbuns completos'**
  String get completedAlbumsTitle;

  /// No description provided for @completedAlbumStickers.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 figurinha} other{{count} figurinhas}}'**
  String completedAlbumStickers(int count);

  /// No description provided for @completedAlbumOn.
  ///
  /// In pt, this message translates to:
  /// **'completo em {date}'**
  String completedAlbumOn(String date);

  /// No description provided for @completedAlbumBadge.
  ///
  /// In pt, this message translates to:
  /// **'COMPLETO'**
  String get completedAlbumBadge;

  /// No description provided for @albumArchivedNotice.
  ///
  /// In pt, this message translates to:
  /// **'Evento encerrado: o álbum fica guardado nas suas conquistas.'**
  String get albumArchivedNotice;

  /// No description provided for @achievementsAddMissingSuggested.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Adicionar 1 sugerida que falta} other{Adicionar {count} sugeridas que faltam}}'**
  String achievementsAddMissingSuggested(int count);

  /// No description provided for @organizerGroupTeamsCount.
  ///
  /// In pt, this message translates to:
  /// **'Times · {count}/{limit}'**
  String organizerGroupTeamsCount(int count, int limit);

  /// No description provided for @organizerGroupNoTeams.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum time no grupo ainda'**
  String get organizerGroupNoTeams;

  /// No description provided for @organizerGroupRemoveTeam.
  ///
  /// In pt, this message translates to:
  /// **'Tirar do grupo'**
  String get organizerGroupRemoveTeam;

  /// No description provided for @organizerGroupAddTeams.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar times'**
  String get organizerGroupAddTeams;

  /// No description provided for @teamPickerAddCount.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar ({count})'**
  String teamPickerAddCount(int count);

  /// No description provided for @teamPickerSelected.
  ///
  /// In pt, this message translates to:
  /// **'{count} de {max} selecionados'**
  String teamPickerSelected(int count, int max);

  /// No description provided for @matchesArtAction.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar jogos'**
  String get matchesArtAction;

  /// No description provided for @matchesArtTitle.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar jogos'**
  String get matchesArtTitle;

  /// No description provided for @matchesArtScope.
  ///
  /// In pt, this message translates to:
  /// **'Jogos'**
  String get matchesArtScope;

  /// No description provided for @matchesArtScopeUpcoming.
  ///
  /// In pt, this message translates to:
  /// **'Próximos'**
  String get matchesArtScopeUpcoming;

  /// No description provided for @matchesArtScopeResults.
  ///
  /// In pt, this message translates to:
  /// **'Resultados'**
  String get matchesArtScopeResults;

  /// No description provided for @matchesArtScopeAll.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get matchesArtScopeAll;

  /// No description provided for @matchesArtTemplateList.
  ///
  /// In pt, this message translates to:
  /// **'Lista'**
  String get matchesArtTemplateList;

  /// No description provided for @matchesArtTemplateCards.
  ///
  /// In pt, this message translates to:
  /// **'Cartões'**
  String get matchesArtTemplateCards;

  /// No description provided for @matchesArtTemplateBoard.
  ///
  /// In pt, this message translates to:
  /// **'Painel'**
  String get matchesArtTemplateBoard;

  /// No description provided for @matchesArtSealUpcoming.
  ///
  /// In pt, this message translates to:
  /// **'Próximos jogos'**
  String get matchesArtSealUpcoming;

  /// No description provided for @matchesArtSealResults.
  ///
  /// In pt, this message translates to:
  /// **'Resultados'**
  String get matchesArtSealResults;

  /// No description provided for @matchesArtSealAll.
  ///
  /// In pt, this message translates to:
  /// **'Jogos'**
  String get matchesArtSealAll;

  /// No description provided for @matchesArtRegionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Jogos · {region}'**
  String matchesArtRegionTitle(String region);

  /// No description provided for @matchesArtMore.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{+1 jogo} other{+{count} jogos}}'**
  String matchesArtMore(int count);

  /// No description provided for @matchesArtUndated.
  ///
  /// In pt, this message translates to:
  /// **'A definir'**
  String get matchesArtUndated;

  /// No description provided for @matchesArtShareText.
  ///
  /// In pt, this message translates to:
  /// **'{title} · {where}\n{lines}\nVeja todos os jogos no Arena Football: {link}'**
  String matchesArtShareText(
      String title, String where, String lines, String link);

  /// No description provided for @matchesSelectAction.
  ///
  /// In pt, this message translates to:
  /// **'Selecionar partidas'**
  String get matchesSelectAction;

  /// No description provided for @matchesSelectedCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 selecionada} other{{count} selecionadas}}'**
  String matchesSelectedCount(int count);

  /// No description provided for @matchesSelectDay.
  ///
  /// In pt, this message translates to:
  /// **'Selecionar o dia'**
  String get matchesSelectDay;

  /// No description provided for @matchesUnselectDay.
  ///
  /// In pt, this message translates to:
  /// **'Desmarcar'**
  String get matchesUnselectDay;

  /// No description provided for @matchesBulkEditAction.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get matchesBulkEditAction;

  /// No description provided for @matchesSelectHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque nas partidas para marcar'**
  String get matchesSelectHint;

  /// No description provided for @bulkEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Editar 1 partida} other{Editar {count} partidas}}'**
  String bulkEditTitle(int count);

  /// No description provided for @bulkEditSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Ligue o que vai mudar; o resto fica como está em cada partida.'**
  String get bulkEditSubtitle;

  /// No description provided for @bulkEditMore.
  ///
  /// In pt, this message translates to:
  /// **'+{count}'**
  String bulkEditMore(int count);

  /// No description provided for @bulkEditChange.
  ///
  /// In pt, this message translates to:
  /// **'Alterar'**
  String get bulkEditChange;

  /// No description provided for @bulkEditKeep.
  ///
  /// In pt, this message translates to:
  /// **'Mantém o de cada partida'**
  String get bulkEditKeep;

  /// No description provided for @bulkEditDate.
  ///
  /// In pt, this message translates to:
  /// **'Data'**
  String get bulkEditDate;

  /// No description provided for @bulkEditDuration.
  ///
  /// In pt, this message translates to:
  /// **'Duração'**
  String get bulkEditDuration;

  /// No description provided for @bulkEditTime.
  ///
  /// In pt, this message translates to:
  /// **'Horário'**
  String get bulkEditTime;

  /// No description provided for @bulkEditVenueEmptyHint.
  ///
  /// In pt, this message translates to:
  /// **'Vazio apaga o local das partidas'**
  String get bulkEditVenueEmptyHint;

  /// No description provided for @bulkEditStartedWarning.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 partida já começou ou terminou: mudar a data ou o horário muda o relógio, o fechamento da votação e do bolão.} other{{count} partidas já começaram ou terminaram: mudar a data ou o horário muda o relógio, o fechamento da votação e do bolão.}}'**
  String bulkEditStartedWarning(int count);

  /// No description provided for @bulkEditConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Salvar as alterações?'**
  String get bulkEditConfirmTitle;

  /// No description provided for @bulkEditSummary.
  ///
  /// In pt, this message translates to:
  /// **'{changes} em {count, plural, =1{1 partida} other{{count} partidas}}'**
  String bulkEditSummary(String changes, int count);

  /// No description provided for @bulkEditMinutes.
  ///
  /// In pt, this message translates to:
  /// **'{minutes} min'**
  String bulkEditMinutes(int minutes);

  /// No description provided for @bulkEditNoVenue.
  ///
  /// In pt, this message translates to:
  /// **'sem local'**
  String get bulkEditNoVenue;

  /// No description provided for @bulkEditOn.
  ///
  /// In pt, this message translates to:
  /// **'ligado'**
  String get bulkEditOn;

  /// No description provided for @bulkEditOff.
  ///
  /// In pt, this message translates to:
  /// **'desligado'**
  String get bulkEditOff;

  /// No description provided for @bulkEditSaved.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 partida atualizada} other{{count} partidas atualizadas}}'**
  String bulkEditSaved(int count);

  /// No description provided for @bulkEditNothingChanged.
  ///
  /// In pt, this message translates to:
  /// **'Nada mudou'**
  String get bulkEditNothingChanged;

  /// No description provided for @registrationMenu.
  ///
  /// In pt, this message translates to:
  /// **'Inscrições em evento'**
  String get registrationMenu;

  /// No description provided for @registrationTitle.
  ///
  /// In pt, this message translates to:
  /// **'Inscrições'**
  String get registrationTitle;

  /// No description provided for @registrationTag.
  ///
  /// In pt, this message translates to:
  /// **'INSCRIÇÕES'**
  String get registrationTag;

  /// No description provided for @registrationClosedLabel.
  ///
  /// In pt, this message translates to:
  /// **'Inscrições encerradas'**
  String get registrationClosedLabel;

  /// No description provided for @registrationOpenLabel.
  ///
  /// In pt, this message translates to:
  /// **'Inscrições abertas'**
  String get registrationOpenLabel;

  /// No description provided for @registrationEntriesCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhum inscrito} =1{1 inscrito} other{{count} inscritos}}'**
  String registrationEntriesCount(int count);

  /// No description provided for @registrationWaitingList.
  ///
  /// In pt, this message translates to:
  /// **'Lista de espera'**
  String get registrationWaitingList;

  /// No description provided for @registrationSlotsTaken.
  ///
  /// In pt, this message translates to:
  /// **'{taken}/{slots} vagas'**
  String registrationSlotsTaken(int taken, int slots);

  /// No description provided for @registrationStatusPending.
  ///
  /// In pt, this message translates to:
  /// **'Em análise'**
  String get registrationStatusPending;

  /// No description provided for @registrationStatusWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Lista de espera'**
  String get registrationStatusWaiting;

  /// No description provided for @registrationStatusApproved.
  ///
  /// In pt, this message translates to:
  /// **'Aprovada'**
  String get registrationStatusApproved;

  /// No description provided for @registrationStatusRejected.
  ///
  /// In pt, this message translates to:
  /// **'Não aprovada'**
  String get registrationStatusRejected;

  /// No description provided for @registrationShareText.
  ///
  /// In pt, this message translates to:
  /// **'📝 Inscrições abertas: {title}!\nFaça a sua inscrição pelo app Arena Football: {link}\n\nBaixe o app:\nAndroid: {playStore}\niPhone: {appStore}'**
  String registrationShareText(
      String title, String link, String playStore, String appStore);

  /// No description provided for @registrationSeeMine.
  ///
  /// In pt, this message translates to:
  /// **'Minha inscrição'**
  String get registrationSeeMine;

  /// No description provided for @registrationSignUp.
  ///
  /// In pt, this message translates to:
  /// **'Inscrever-se'**
  String get registrationSignUp;

  /// No description provided for @registrationClosedShort.
  ///
  /// In pt, this message translates to:
  /// **'Encerradas'**
  String get registrationClosedShort;

  /// No description provided for @registrationShare.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get registrationShare;

  /// No description provided for @registrationNoRequirements.
  ///
  /// In pt, this message translates to:
  /// **'Inscrição livre: é só preencher o formulário'**
  String get registrationNoRequirements;

  /// No description provided for @registrationHasRequirements.
  ///
  /// In pt, this message translates to:
  /// **'Cumpra os requisitos e faça a sua inscrição'**
  String get registrationHasRequirements;

  /// No description provided for @tourRegistrationHeaderTitle.
  ///
  /// In pt, this message translates to:
  /// **'Inscrições do evento'**
  String get tourRegistrationHeaderTitle;

  /// No description provided for @tourRegistrationHeaderBody.
  ///
  /// In pt, this message translates to:
  /// **'Aqui estão o prazo, as vagas e a faixa etária do evento.'**
  String get tourRegistrationHeaderBody;

  /// No description provided for @tourRegistrationChecklistTitle.
  ///
  /// In pt, this message translates to:
  /// **'Requisitos'**
  String get tourRegistrationChecklistTitle;

  /// No description provided for @tourRegistrationChecklistBody.
  ///
  /// In pt, this message translates to:
  /// **'Cumpra cada requisito da lista para liberar o formulário de inscrição.'**
  String get tourRegistrationChecklistBody;

  /// No description provided for @registrationAdminTitle.
  ///
  /// In pt, this message translates to:
  /// **'Inscritos'**
  String get registrationAdminTitle;

  /// No description provided for @registrationEditorTitleNew.
  ///
  /// In pt, this message translates to:
  /// **'Novo evento com inscrição'**
  String get registrationEditorTitleNew;

  /// No description provided for @registrationEditorTitleEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar evento'**
  String get registrationEditorTitleEdit;

  /// No description provided for @registrationCloseNow.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar inscrições'**
  String get registrationCloseNow;

  /// No description provided for @registrationReopen.
  ///
  /// In pt, this message translates to:
  /// **'Reabrir inscrições'**
  String get registrationReopen;

  /// No description provided for @registrationCloseTitle.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar as inscrições?'**
  String get registrationCloseTitle;

  /// No description provided for @registrationCloseMessage.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém mais consegue se inscrever nem corrigir a inscrição. Você pode reabrir depois.'**
  String get registrationCloseMessage;

  /// No description provided for @registrationReopenTitle.
  ///
  /// In pt, this message translates to:
  /// **'Reabrir as inscrições?'**
  String get registrationReopenTitle;

  /// No description provided for @registrationReopenMessage.
  ///
  /// In pt, this message translates to:
  /// **'As inscrições voltam a valer até o prazo do evento.'**
  String get registrationReopenMessage;

  /// No description provided for @registrationCancelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar a inscrição?'**
  String get registrationCancelTitle;

  /// No description provided for @registrationCancelMessage.
  ///
  /// In pt, this message translates to:
  /// **'Os seus dados saem da lista. Você pode se inscrever de novo enquanto as inscrições estiverem abertas.'**
  String get registrationCancelMessage;

  /// No description provided for @registrationCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar inscrição'**
  String get registrationCancel;

  /// No description provided for @registrationCancelled.
  ///
  /// In pt, this message translates to:
  /// **'Inscrição cancelada'**
  String get registrationCancelled;

  /// No description provided for @registrationClosedNotice.
  ///
  /// In pt, this message translates to:
  /// **'Inscrições encerradas'**
  String get registrationClosedNotice;

  /// No description provided for @registrationReopenedNotice.
  ///
  /// In pt, this message translates to:
  /// **'Inscrições reabertas'**
  String get registrationReopenedNotice;

  /// No description provided for @registrationFill.
  ///
  /// In pt, this message translates to:
  /// **'Preencher inscrição'**
  String get registrationFill;

  /// No description provided for @registrationNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Este evento não está mais disponível.'**
  String get registrationNotFound;

  /// No description provided for @registrationClosedHint.
  ///
  /// In pt, this message translates to:
  /// **'As inscrições deste evento estão encerradas.'**
  String get registrationClosedHint;

  /// No description provided for @registrationFullHint.
  ///
  /// In pt, this message translates to:
  /// **'As vagas acabaram: quem se inscrever agora entra na lista de espera.'**
  String get registrationFullHint;

  /// No description provided for @registrationRulesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Regulamento'**
  String get registrationRulesTitle;

  /// No description provided for @registrationAdminOpen.
  ///
  /// In pt, this message translates to:
  /// **'Ver inscritos'**
  String get registrationAdminOpen;

  /// No description provided for @registrationAgeGroupHint.
  ///
  /// In pt, this message translates to:
  /// **'A faixa etária é informativa: a organização confere na aprovação.'**
  String get registrationAgeGroupHint;

  /// No description provided for @registrationFormAgeGroup.
  ///
  /// In pt, this message translates to:
  /// **'Faixa etária: {ageGroup}'**
  String registrationFormAgeGroup(String ageGroup);

  /// No description provided for @registrationVideoWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Confirmando o vídeo…'**
  String get registrationVideoWaiting;

  /// No description provided for @registrationVideoSlow.
  ///
  /// In pt, this message translates to:
  /// **'A confirmação está demorando. Ela aparece aqui assim que chegar.'**
  String get registrationVideoSlow;

  /// No description provided for @registrationVideoGranted.
  ///
  /// In pt, this message translates to:
  /// **'Vídeo confirmado!'**
  String get registrationVideoGranted;

  /// No description provided for @registrationVideoIncomplete.
  ///
  /// In pt, this message translates to:
  /// **'Assista ao vídeo até o fim para contar.'**
  String get registrationVideoIncomplete;

  /// No description provided for @registrationVideoFailed.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum vídeo disponível agora. Tente de novo em instantes.'**
  String get registrationVideoFailed;

  /// No description provided for @registrationRequirementsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Requisitos'**
  String get registrationRequirementsTitle;

  /// No description provided for @registrationReqVideos.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Assistir 1 vídeo} other{Assistir {count} vídeos}}'**
  String registrationReqVideos(int count);

  /// No description provided for @registrationWatchVideo.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Assistir vídeo · falta 1} other{Assistir vídeo · faltam {count}}}'**
  String registrationWatchVideo(int count);

  /// No description provided for @registrationVideoUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Os vídeos estão indisponíveis no momento.'**
  String get registrationVideoUnavailable;

  /// No description provided for @registrationReqProfile.
  ///
  /// In pt, this message translates to:
  /// **'Perfil completo'**
  String get registrationReqProfile;

  /// No description provided for @registrationReqProfileHint.
  ///
  /// In pt, this message translates to:
  /// **'Time do coração e foto no seu perfil'**
  String get registrationReqProfileHint;

  /// No description provided for @registrationCompleteProfile.
  ///
  /// In pt, this message translates to:
  /// **'Completar perfil'**
  String get registrationCompleteProfile;

  /// No description provided for @registrationAllMet.
  ///
  /// In pt, this message translates to:
  /// **'Tudo certo! Preencha a sua inscrição.'**
  String get registrationAllMet;

  /// No description provided for @registrationMissingRequirements.
  ///
  /// In pt, this message translates to:
  /// **'Cumpra os requisitos para liberar a inscrição.'**
  String get registrationMissingRequirements;

  /// No description provided for @registrationMinePending.
  ///
  /// In pt, this message translates to:
  /// **'Sua inscrição está em análise. Você recebe um aviso quando ela for respondida.'**
  String get registrationMinePending;

  /// No description provided for @registrationMineWaiting.
  ///
  /// In pt, this message translates to:
  /// **'As vagas acabaram e você está na lista de espera. Se abrir uma vaga, a sua inscrição volta para análise.'**
  String get registrationMineWaiting;

  /// No description provided for @registrationMineApproved.
  ///
  /// In pt, this message translates to:
  /// **'Inscrição aprovada! Você ganhou a conquista \"Inscrição feita\".'**
  String get registrationMineApproved;

  /// No description provided for @registrationMineRejected.
  ///
  /// In pt, this message translates to:
  /// **'Sua inscrição não foi aprovada.'**
  String get registrationMineRejected;

  /// No description provided for @registrationReason.
  ///
  /// In pt, this message translates to:
  /// **'Motivo: {reason}'**
  String registrationReason(String reason);

  /// No description provided for @registrationEdit.
  ///
  /// In pt, this message translates to:
  /// **'Corrigir inscrição'**
  String get registrationEdit;

  /// No description provided for @registrationSignInHint.
  ///
  /// In pt, this message translates to:
  /// **'Entre na sua conta para se inscrever.'**
  String get registrationSignInHint;

  /// No description provided for @registrationSignIn.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get registrationSignIn;

  /// No description provided for @registrationFormTitle.
  ///
  /// In pt, this message translates to:
  /// **'Inscrição'**
  String get registrationFormTitle;

  /// No description provided for @registrationFormTitleEdit.
  ///
  /// In pt, this message translates to:
  /// **'Corrigir inscrição'**
  String get registrationFormTitleEdit;

  /// No description provided for @registrationSaveChanges.
  ///
  /// In pt, this message translates to:
  /// **'Salvar alterações'**
  String get registrationSaveChanges;

  /// No description provided for @registrationSend.
  ///
  /// In pt, this message translates to:
  /// **'Enviar inscrição'**
  String get registrationSend;

  /// No description provided for @registrationSent.
  ///
  /// In pt, this message translates to:
  /// **'Inscrição enviada!'**
  String get registrationSent;

  /// No description provided for @registrationUpdated.
  ///
  /// In pt, this message translates to:
  /// **'Inscrição atualizada'**
  String get registrationUpdated;

  /// No description provided for @registrationSectionAthlete.
  ///
  /// In pt, this message translates to:
  /// **'Atleta'**
  String get registrationSectionAthlete;

  /// No description provided for @registrationSectionGuardian.
  ///
  /// In pt, this message translates to:
  /// **'Responsável'**
  String get registrationSectionGuardian;

  /// No description provided for @registrationSectionGame.
  ///
  /// In pt, this message translates to:
  /// **'Em campo'**
  String get registrationSectionGame;

  /// No description provided for @registrationSectionQuestions.
  ///
  /// In pt, this message translates to:
  /// **'Perguntas da organização'**
  String get registrationSectionQuestions;

  /// No description provided for @registrationPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Foto do atleta'**
  String get registrationPhoto;

  /// No description provided for @registrationFieldName.
  ///
  /// In pt, this message translates to:
  /// **'Nome completo'**
  String get registrationFieldName;

  /// No description provided for @registrationFieldBirthDate.
  ///
  /// In pt, this message translates to:
  /// **'Data de nascimento'**
  String get registrationFieldBirthDate;

  /// No description provided for @registrationAge.
  ///
  /// In pt, this message translates to:
  /// **'{age, plural, =1{1 ano} other{{age} anos}}'**
  String registrationAge(int age);

  /// No description provided for @registrationFieldWhatsapp.
  ///
  /// In pt, this message translates to:
  /// **'WhatsApp'**
  String get registrationFieldWhatsapp;

  /// No description provided for @registrationFieldWhatsappHint.
  ///
  /// In pt, this message translates to:
  /// **'(00) 00000-0000'**
  String get registrationFieldWhatsappHint;

  /// No description provided for @registrationFieldGuardianName.
  ///
  /// In pt, this message translates to:
  /// **'Nome do responsável'**
  String get registrationFieldGuardianName;

  /// No description provided for @registrationFieldGuardianWhatsapp.
  ///
  /// In pt, this message translates to:
  /// **'WhatsApp do responsável'**
  String get registrationFieldGuardianWhatsapp;

  /// No description provided for @registrationFieldPosition.
  ///
  /// In pt, this message translates to:
  /// **'Posição'**
  String get registrationFieldPosition;

  /// No description provided for @registrationFieldTeam.
  ///
  /// In pt, this message translates to:
  /// **'Time atual'**
  String get registrationFieldTeam;

  /// No description provided for @registrationFieldTeamHint.
  ///
  /// In pt, this message translates to:
  /// **'Deixe em branco se não joga em nenhum'**
  String get registrationFieldTeamHint;

  /// No description provided for @registrationOptional.
  ///
  /// In pt, this message translates to:
  /// **'Opcional'**
  String get registrationOptional;

  /// No description provided for @registrationAuthorization.
  ///
  /// In pt, this message translates to:
  /// **'Meu responsável sabe e autoriza esta inscrição.'**
  String get registrationAuthorization;

  /// No description provided for @registrationPrivacyHint.
  ///
  /// In pt, this message translates to:
  /// **'Os dados da inscrição só são vistos pela organização do evento.'**
  String get registrationPrivacyHint;

  /// No description provided for @registrationErrorName.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome completo (3 a 80 letras).'**
  String get registrationErrorName;

  /// No description provided for @registrationErrorBirthDate.
  ///
  /// In pt, this message translates to:
  /// **'Escolha uma data de nascimento válida.'**
  String get registrationErrorBirthDate;

  /// No description provided for @registrationErrorWhatsapp.
  ///
  /// In pt, this message translates to:
  /// **'Informe um WhatsApp com DDD.'**
  String get registrationErrorWhatsapp;

  /// No description provided for @registrationErrorGuardianName.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome do responsável.'**
  String get registrationErrorGuardianName;

  /// No description provided for @registrationErrorPosition.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a posição.'**
  String get registrationErrorPosition;

  /// No description provided for @registrationErrorPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Adicione uma foto do atleta.'**
  String get registrationErrorPhoto;

  /// No description provided for @registrationErrorAnswer.
  ///
  /// In pt, this message translates to:
  /// **'Responda esta pergunta.'**
  String get registrationErrorAnswer;

  /// No description provided for @registrationErrorAuthorization.
  ///
  /// In pt, this message translates to:
  /// **'Confirme a autorização do responsável.'**
  String get registrationErrorAuthorization;

  /// No description provided for @registrationEditorIntro.
  ///
  /// In pt, this message translates to:
  /// **'Crie um card de inscrição no feed: quem cumprir os requisitos preenche o formulário e você aprova no painel dos inscritos.'**
  String get registrationEditorIntro;

  /// No description provided for @registrationEditorTitleHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Copa Açaí de Futsal Sub 14'**
  String get registrationEditorTitleHint;

  /// No description provided for @registrationEditorAgeGroup.
  ///
  /// In pt, this message translates to:
  /// **'Faixa etária (informativa)'**
  String get registrationEditorAgeGroup;

  /// No description provided for @registrationEditorAgeGroupHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Sub 14 (nascidos em 2012 ou depois)'**
  String get registrationEditorAgeGroupHint;

  /// No description provided for @registrationEditorSectionSlots.
  ///
  /// In pt, this message translates to:
  /// **'Vagas e prazo'**
  String get registrationEditorSectionSlots;

  /// No description provided for @registrationEditorSlots.
  ///
  /// In pt, this message translates to:
  /// **'Vagas'**
  String get registrationEditorSlots;

  /// No description provided for @registrationEditorSlotsHint.
  ///
  /// In pt, this message translates to:
  /// **'Depois delas, lista de espera automática'**
  String get registrationEditorSlotsHint;

  /// No description provided for @registrationEditorNoLimit.
  ///
  /// In pt, this message translates to:
  /// **'Livre'**
  String get registrationEditorNoLimit;

  /// No description provided for @registrationEditorVideos.
  ///
  /// In pt, this message translates to:
  /// **'Assistir vídeos'**
  String get registrationEditorVideos;

  /// No description provided for @registrationEditorVideosHint.
  ///
  /// In pt, this message translates to:
  /// **'Vídeos premiados que o atleta assiste antes de se inscrever'**
  String get registrationEditorVideosHint;

  /// No description provided for @registrationEditorAdsOff.
  ///
  /// In pt, this message translates to:
  /// **'Os anúncios estão desligados (painel → Anúncios): sem eles, ninguém consegue cumprir o requisito dos vídeos.'**
  String get registrationEditorAdsOff;

  /// No description provided for @registrationEditorQuestions.
  ///
  /// In pt, this message translates to:
  /// **'Perguntas extras'**
  String get registrationEditorQuestions;

  /// No description provided for @registrationEditorQuestionsHint.
  ///
  /// In pt, this message translates to:
  /// **'Até 5 perguntas no fim do formulário.'**
  String get registrationEditorQuestionsHint;

  /// No description provided for @registrationEditorQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Pergunta {number}'**
  String registrationEditorQuestion(int number);

  /// No description provided for @registrationEditorQuestionHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Qual escola você estuda?'**
  String get registrationEditorQuestionHint;

  /// No description provided for @registrationEditorRequired.
  ///
  /// In pt, this message translates to:
  /// **'Obrigatória'**
  String get registrationEditorRequired;

  /// No description provided for @registrationEditorAddQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar pergunta'**
  String get registrationEditorAddQuestion;

  /// No description provided for @registrationEditorRulesHint.
  ///
  /// In pt, this message translates to:
  /// **'Regras, datas e o que levar (opcional)'**
  String get registrationEditorRulesHint;

  /// No description provided for @registrationErrorClosesAt.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um encerramento no futuro.'**
  String get registrationErrorClosesAt;

  /// No description provided for @registrationErrorQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Escreva a pergunta {number}.'**
  String registrationErrorQuestion(int number);

  /// No description provided for @registrationPublished.
  ///
  /// In pt, this message translates to:
  /// **'Evento publicado!'**
  String get registrationPublished;

  /// No description provided for @registrationTabPending.
  ///
  /// In pt, this message translates to:
  /// **'Pendentes'**
  String get registrationTabPending;

  /// No description provided for @registrationTabApproved.
  ///
  /// In pt, this message translates to:
  /// **'Aprovadas'**
  String get registrationTabApproved;

  /// No description provided for @registrationTabWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Espera'**
  String get registrationTabWaiting;

  /// No description provided for @registrationTabRejected.
  ///
  /// In pt, this message translates to:
  /// **'Rejeitadas'**
  String get registrationTabRejected;

  /// No description provided for @registrationAdminEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma inscrição aqui.'**
  String get registrationAdminEmpty;

  /// No description provided for @registrationAdminApproved.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 aprovada} other{{count} aprovadas}}'**
  String registrationAdminApproved(int count);

  /// No description provided for @registrationAdminApprovedOf.
  ///
  /// In pt, this message translates to:
  /// **'{approved} de {slots} vagas aprovadas'**
  String registrationAdminApprovedOf(int approved, int slots);

  /// No description provided for @registrationApprove.
  ///
  /// In pt, this message translates to:
  /// **'Aprovar'**
  String get registrationApprove;

  /// No description provided for @registrationApproveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aprovar a inscrição?'**
  String get registrationApproveTitle;

  /// No description provided for @registrationApproveMessage.
  ///
  /// In pt, this message translates to:
  /// **'{name} recebe o aviso e a conquista \"Inscrição feita\".'**
  String registrationApproveMessage(String name);

  /// No description provided for @registrationReject.
  ///
  /// In pt, this message translates to:
  /// **'Rejeitar'**
  String get registrationReject;

  /// No description provided for @registrationRejectTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rejeitar a inscrição?'**
  String get registrationRejectTitle;

  /// No description provided for @registrationRejectMessage.
  ///
  /// In pt, this message translates to:
  /// **'{name} recebe o aviso com o motivo.'**
  String registrationRejectMessage(String name);

  /// No description provided for @registrationRejectReason.
  ///
  /// In pt, this message translates to:
  /// **'Motivo (opcional)'**
  String get registrationRejectReason;

  /// No description provided for @registrationMoveToPending.
  ///
  /// In pt, this message translates to:
  /// **'Voltar para pendente'**
  String get registrationMoveToPending;

  /// No description provided for @registrationDelete.
  ///
  /// In pt, this message translates to:
  /// **'Apagar'**
  String get registrationDelete;

  /// No description provided for @registrationDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Apagar a inscrição?'**
  String get registrationDeleteTitle;

  /// No description provided for @registrationDeleteMessage.
  ///
  /// In pt, this message translates to:
  /// **'A inscrição de {name} sai da lista de vez.'**
  String registrationDeleteMessage(String name);

  /// No description provided for @registrationNoticeApproved.
  ///
  /// In pt, this message translates to:
  /// **'Inscrição aprovada'**
  String get registrationNoticeApproved;

  /// No description provided for @registrationNoticeRejected.
  ///
  /// In pt, this message translates to:
  /// **'Inscrição rejeitada'**
  String get registrationNoticeRejected;

  /// No description provided for @registrationNoticePending.
  ///
  /// In pt, this message translates to:
  /// **'Inscrição voltou para pendente'**
  String get registrationNoticePending;

  /// No description provided for @registrationNoticeDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Inscrição apagada'**
  String get registrationNoticeDeleted;

  /// No description provided for @registrationNoticeSlotsFull.
  ///
  /// In pt, this message translates to:
  /// **'As vagas acabaram: aumente as vagas no evento ou tire alguém das aprovadas.'**
  String get registrationNoticeSlotsFull;

  /// No description provided for @registrationWhatsappError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o WhatsApp.'**
  String get registrationWhatsappError;

  /// No description provided for @registrationExportPdf.
  ///
  /// In pt, this message translates to:
  /// **'Exportar PDF'**
  String get registrationExportPdf;

  /// No description provided for @registrationExportCsv.
  ///
  /// In pt, this message translates to:
  /// **'Exportar planilha (CSV)'**
  String get registrationExportCsv;

  /// No description provided for @registrationExportError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível gerar o PDF.'**
  String get registrationExportError;

  /// No description provided for @registrationExportOrder.
  ///
  /// In pt, this message translates to:
  /// **'Nº'**
  String get registrationExportOrder;

  /// No description provided for @registrationExportStatus.
  ///
  /// In pt, this message translates to:
  /// **'Situação'**
  String get registrationExportStatus;

  /// No description provided for @registrationExportAge.
  ///
  /// In pt, this message translates to:
  /// **'Idade'**
  String get registrationExportAge;

  /// No description provided for @registrationExportReason.
  ///
  /// In pt, this message translates to:
  /// **'Motivo'**
  String get registrationExportReason;

  /// No description provided for @registrationExportPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Foto'**
  String get registrationExportPhoto;

  /// No description provided for @registrationExportSummary.
  ///
  /// In pt, this message translates to:
  /// **'{count} inscritos · {approved} aprovados'**
  String registrationExportSummary(int count, int approved);

  /// No description provided for @achievementMetricRegistrations.
  ///
  /// In pt, this message translates to:
  /// **'Inscrições aprovadas'**
  String get achievementMetricRegistrations;

  /// No description provided for @pushActionRegistration.
  ///
  /// In pt, this message translates to:
  /// **'Nova inscrição'**
  String get pushActionRegistration;

  /// No description provided for @pushActionRegistrationHint.
  ///
  /// In pt, this message translates to:
  /// **'Admins · alguém se inscreveu num evento'**
  String get pushActionRegistrationHint;

  /// No description provided for @pushActionRegistrationAnswer.
  ///
  /// In pt, this message translates to:
  /// **'Resposta da inscrição'**
  String get pushActionRegistrationAnswer;

  /// No description provided for @pushActionRegistrationAnswerHint.
  ///
  /// In pt, this message translates to:
  /// **'Quem se inscreveu · aprovada ou não aprovada'**
  String get pushActionRegistrationAnswerHint;

  /// No description provided for @pushActionHighlightExpiry.
  ///
  /// In pt, this message translates to:
  /// **'Prazo do destaque'**
  String get pushActionHighlightExpiry;

  /// No description provided for @pushActionHighlightExpiryHint.
  ///
  /// In pt, this message translates to:
  /// **'Parceiro · penúltimo e último dia do destaque no ar (toque abre para renovar)'**
  String get pushActionHighlightExpiryHint;

  /// No description provided for @highlightExpiryActive.
  ///
  /// In pt, this message translates to:
  /// **'Exibindo até {date} · {days, plural, =0{vence hoje} =1{falta 1 dia} other{faltam {days} dias}}'**
  String highlightExpiryActive(String date, int days);

  /// No description provided for @highlightExpiryExtend.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =1{+1 dia · assistir vídeo} other{+{days} dias · assistir vídeo}}'**
  String highlightExpiryExtend(int days);

  /// No description provided for @highlightExpiryExpired.
  ///
  /// In pt, this message translates to:
  /// **'Vencido · assista {videos} {videos, plural, =1{vídeo} other{vídeos}} para voltar por {days} {days, plural, =1{dia} other{dias}} ({done}/{videos})'**
  String highlightExpiryExpired(int videos, int days, int done);

  /// No description provided for @highlightExpiryExpiredNoVideo.
  ///
  /// In pt, this message translates to:
  /// **'Vencido · fale com o admin para renovar o prazo.'**
  String get highlightExpiryExpiredNoVideo;

  /// No description provided for @highlightExpiryPending.
  ///
  /// In pt, this message translates to:
  /// **'Prazo sendo definido…'**
  String get highlightExpiryPending;

  /// No description provided for @highlightExpiryWatchVideo.
  ///
  /// In pt, this message translates to:
  /// **'Assistir vídeo'**
  String get highlightExpiryWatchVideo;

  /// No description provided for @highlightVideoWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Confirmando o vídeo…'**
  String get highlightVideoWaiting;

  /// No description provided for @highlightVideoSlow.
  ///
  /// In pt, this message translates to:
  /// **'A confirmação está demorando. O prazo muda aqui assim que ela chegar.'**
  String get highlightVideoSlow;

  /// No description provided for @highlightVideoGranted.
  ///
  /// In pt, this message translates to:
  /// **'Vídeo confirmado!'**
  String get highlightVideoGranted;

  /// No description provided for @highlightVideoReactivated.
  ///
  /// In pt, this message translates to:
  /// **'Seu destaque voltou ao carrossel!'**
  String get highlightVideoReactivated;

  /// No description provided for @highlightVideoIncomplete.
  ///
  /// In pt, this message translates to:
  /// **'Assista ao vídeo até o fim para contar.'**
  String get highlightVideoIncomplete;

  /// No description provided for @highlightVideoFailed.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum vídeo disponível agora. Tente de novo em instantes.'**
  String get highlightVideoFailed;

  /// No description provided for @highlightVideoLimit.
  ///
  /// In pt, this message translates to:
  /// **'Você já assistiu os vídeos de hoje. Volte amanhã!'**
  String get highlightVideoLimit;

  /// No description provided for @highlightExpiredBadge.
  ///
  /// In pt, this message translates to:
  /// **'Vencido'**
  String get highlightExpiredBadge;

  /// No description provided for @highlightExpiredOwnerHint.
  ///
  /// In pt, this message translates to:
  /// **'Vencido: só você vê. Assista aos vídeos abaixo para voltar ao carrossel.'**
  String get highlightExpiredOwnerHint;

  /// No description provided for @highlightExpiredLocked.
  ///
  /// In pt, this message translates to:
  /// **'Vencido: reative assistindo vídeos na área do parceiro.'**
  String get highlightExpiredLocked;

  /// No description provided for @highlightInitialDeadlineHint.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =1{Fica no ar por 1 dia. Depois, renove assistindo vídeos.} other{Fica no ar por {days} dias. Depois, renove assistindo vídeos.}}'**
  String highlightInitialDeadlineHint(int days);

  /// No description provided for @highlightAdminUntil.
  ///
  /// In pt, this message translates to:
  /// **'No ar até {date}'**
  String highlightAdminUntil(String date);

  /// No description provided for @highlightAdminExpired.
  ///
  /// In pt, this message translates to:
  /// **'Vencido · {done}/{videos} vídeos'**
  String highlightAdminExpired(int done, int videos);

  /// No description provided for @highlightRenew.
  ///
  /// In pt, this message translates to:
  /// **'Renovar prazo'**
  String get highlightRenew;

  /// No description provided for @highlightRenewed.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =1{Prazo renovado por 1 dia} other{Prazo renovado por {days} dias}}'**
  String highlightRenewed(int days);

  /// No description provided for @highlightSettingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Destaques dos parceiros'**
  String get highlightSettingsTitle;

  /// No description provided for @highlightSettingsEnabled.
  ///
  /// In pt, this message translates to:
  /// **'Prazo de exibição'**
  String get highlightSettingsEnabled;

  /// No description provided for @highlightSettingsEnabledOn.
  ///
  /// In pt, this message translates to:
  /// **'Os destaques dos parceiros saem do carrossel quando o prazo vence e voltam com vídeos.'**
  String get highlightSettingsEnabledOn;

  /// No description provided for @highlightSettingsEnabledOff.
  ///
  /// In pt, this message translates to:
  /// **'Os destaques dos parceiros ficam no ar sem prazo.'**
  String get highlightSettingsEnabledOff;

  /// No description provided for @highlightSettingsInitialDays.
  ///
  /// In pt, this message translates to:
  /// **'Dias no ar ao criar'**
  String get highlightSettingsInitialDays;

  /// No description provided for @highlightSettingsInitialDaysHint.
  ///
  /// In pt, this message translates to:
  /// **'Depois de criado, o destaque fica no carrossel por esse tempo.'**
  String get highlightSettingsInitialDaysHint;

  /// No description provided for @highlightSettingsReactivateVideos.
  ///
  /// In pt, this message translates to:
  /// **'Vídeos para reativar'**
  String get highlightSettingsReactivateVideos;

  /// No description provided for @highlightSettingsReactivateVideosHint.
  ///
  /// In pt, this message translates to:
  /// **'Vencido, o parceiro assiste esses vídeos para o destaque voltar.'**
  String get highlightSettingsReactivateVideosHint;

  /// No description provided for @highlightSettingsReactivateDays.
  ///
  /// In pt, this message translates to:
  /// **'Dias no ar ao reativar'**
  String get highlightSettingsReactivateDays;

  /// No description provided for @highlightSettingsReactivateDaysHint.
  ///
  /// In pt, this message translates to:
  /// **'Quanto tempo o destaque reativado volta a ficar no ar.'**
  String get highlightSettingsReactivateDaysHint;

  /// No description provided for @highlightSettingsDaysPerVideo.
  ///
  /// In pt, this message translates to:
  /// **'Dias a mais por vídeo'**
  String get highlightSettingsDaysPerVideo;

  /// No description provided for @highlightSettingsDaysPerVideoHint.
  ///
  /// In pt, this message translates to:
  /// **'No ar, cada vídeo do \"+1 dia\" soma esses dias ao prazo.'**
  String get highlightSettingsDaysPerVideoHint;

  /// No description provided for @highlightSettingsVideosPerDay.
  ///
  /// In pt, this message translates to:
  /// **'Vídeos por dia'**
  String get highlightSettingsVideosPerDay;

  /// No description provided for @highlightSettingsVideosPerDayHint.
  ///
  /// In pt, this message translates to:
  /// **'Limite diário de vídeos de cada parceiro (reativar e +1 dia).'**
  String get highlightSettingsVideosPerDayHint;

  /// No description provided for @highlightSettingsInfo.
  ///
  /// In pt, this message translates to:
  /// **'Só os destaques dos parceiros têm prazo; os do admin ficam sem. Os vídeos precisam dos anúncios ligados (painel Anúncios). Ao ligar o prazo, os destaques que já existem ganham o prazo contado de agora.'**
  String get highlightSettingsInfo;

  /// No description provided for @highlightSettingsSaved.
  ///
  /// In pt, this message translates to:
  /// **'Prazo dos destaques salvo'**
  String get highlightSettingsSaved;

  /// No description provided for @highlightSettingsSaveError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar o prazo dos destaques.'**
  String get highlightSettingsSaveError;

  /// No description provided for @partnerShortcutSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Área do parceiro: criar e acompanhar seus destaques'**
  String get partnerShortcutSemantics;

  /// No description provided for @partnerShortcutExpired.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 destaque vencido} other{{count} destaques vencidos}}'**
  String partnerShortcutExpired(int count);

  /// No description provided for @rewardedInfoTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Por que vídeos?'**
  String get rewardedInfoTooltip;

  /// No description provided for @rewardedInfoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Por que vídeos?'**
  String get rewardedInfoTitle;

  /// No description provided for @rewardedInfoBody.
  ///
  /// In pt, this message translates to:
  /// **'O Arena Football é e continua gratuito. Os vídeos são anúncios que ajudam a pagar os servidores e o desenvolvimento do app.'**
  String get rewardedInfoBody;

  /// No description provided for @rewardedInfoChoice.
  ///
  /// In pt, this message translates to:
  /// **'Você só vê quando escolhe: nenhum vídeo abre sozinho.'**
  String get rewardedInfoChoice;

  /// No description provided for @rewardedInfoWatchAll.
  ///
  /// In pt, this message translates to:
  /// **'Assista até o fim para ganhar a recompensa.'**
  String get rewardedInfoWatchAll;

  /// No description provided for @rewardedInfoDailyLimit.
  ///
  /// In pt, this message translates to:
  /// **'Há um limite de vídeos por dia.'**
  String get rewardedInfoDailyLimit;

  /// No description provided for @partnerApprovedBadge.
  ///
  /// In pt, this message translates to:
  /// **'Parceiro aprovado'**
  String get partnerApprovedBadge;

  /// No description provided for @partnerQuotaTitle.
  ///
  /// In pt, this message translates to:
  /// **'Vagas de hoje'**
  String get partnerQuotaTitle;

  /// No description provided for @partnerQuotaFreeToday.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 livre hoje} other{{count} livres hoje}}'**
  String partnerQuotaFreeToday(int count);

  /// No description provided for @partnerQuotaFree.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 livre} other{{count} livres}}'**
  String partnerQuotaFree(int count);

  /// No description provided for @partnerQuotaFullToday.
  ///
  /// In pt, this message translates to:
  /// **'Limite de hoje'**
  String get partnerQuotaFullToday;

  /// No description provided for @partnerQuotaAllInUse.
  ///
  /// In pt, this message translates to:
  /// **'Tudo em uso'**
  String get partnerQuotaAllInUse;

  /// No description provided for @partnerQuotaBackTomorrow.
  ///
  /// In pt, this message translates to:
  /// **'Volta amanhã'**
  String get partnerQuotaBackTomorrow;

  /// No description provided for @partnerQuotaNextApproval.
  ///
  /// In pt, this message translates to:
  /// **'Próximas: aprovação'**
  String get partnerQuotaNextApproval;

  /// No description provided for @partnerQuotaFreeOnDelete.
  ///
  /// In pt, this message translates to:
  /// **'Apague um para liberar'**
  String get partnerQuotaFreeOnDelete;

  /// No description provided for @partnerQuotaPerDay.
  ///
  /// In pt, this message translates to:
  /// **'por dia'**
  String get partnerQuotaPerDay;

  /// No description provided for @partnerQuotaAtOnce.
  ///
  /// In pt, this message translates to:
  /// **'ao mesmo tempo'**
  String get partnerQuotaAtOnce;

  /// No description provided for @partnerPublishFull.
  ///
  /// In pt, this message translates to:
  /// **'Sem vaga'**
  String get partnerPublishFull;

  /// No description provided for @partnerPublishViaApproval.
  ///
  /// In pt, this message translates to:
  /// **'Com aprovação'**
  String get partnerPublishViaApproval;

  /// No description provided for @partnerAttentionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Precisa de atenção'**
  String get partnerAttentionTitle;

  /// No description provided for @partnerAttentionExpired.
  ///
  /// In pt, this message translates to:
  /// **'{videos, plural, =0{Venceu · saiu do carrossel} =1{Venceu · assista 1 vídeo para voltar} other{Venceu · assista {videos} vídeos para voltar}}'**
  String partnerAttentionExpired(int videos);

  /// No description provided for @partnerAttentionExpiring.
  ///
  /// In pt, this message translates to:
  /// **'Fica no ar até {date} · {days, plural, =0{vence hoje} =1{falta 1 dia} other{faltam {days} dias}}'**
  String partnerAttentionExpiring(String date, int days);

  /// No description provided for @partnerAttentionRejected.
  ///
  /// In pt, this message translates to:
  /// **'Notícia não aprovada'**
  String get partnerAttentionRejected;

  /// No description provided for @partnerAttentionMore.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{+1 item na aba} other{+{count} itens nas abas}}'**
  String partnerAttentionMore(int count);

  /// No description provided for @partnerStatsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Desempenho'**
  String get partnerStatsTitle;

  /// No description provided for @partnerStatsOnAir.
  ///
  /// In pt, this message translates to:
  /// **'Destaques no ar'**
  String get partnerStatsOnAir;

  /// No description provided for @partnerStatsOfTotal.
  ///
  /// In pt, this message translates to:
  /// **'de {total}'**
  String partnerStatsOfTotal(int total);

  /// No description provided for @partnerStatsPosts.
  ///
  /// In pt, this message translates to:
  /// **'Publicações em 30 dias'**
  String get partnerStatsPosts;

  /// No description provided for @partnerStatsHidden.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{nenhuma oculta} =1{1 oculta} other{{count} ocultas}}'**
  String partnerStatsHidden(int count);

  /// No description provided for @partnerStatsWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando o admin'**
  String get partnerStatsWaiting;

  /// No description provided for @partnerTabPosts.
  ///
  /// In pt, this message translates to:
  /// **'Publicações'**
  String get partnerTabPosts;

  /// No description provided for @partnerTabWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando'**
  String get partnerTabWaiting;

  /// No description provided for @partnerFilterAll.
  ///
  /// In pt, this message translates to:
  /// **'Todas'**
  String get partnerFilterAll;

  /// No description provided for @partnerFilterHidden.
  ///
  /// In pt, this message translates to:
  /// **'Ocultas'**
  String get partnerFilterHidden;

  /// No description provided for @partnerFilterEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma publicação neste filtro.'**
  String get partnerFilterEmpty;

  /// No description provided for @partnerCreateHighlight.
  ///
  /// In pt, this message translates to:
  /// **'Criar destaque'**
  String get partnerCreateHighlight;

  /// No description provided for @partnerPublishNewsAction.
  ///
  /// In pt, this message translates to:
  /// **'Publicar notícia'**
  String get partnerPublishNewsAction;

  /// No description provided for @partnerHighlightOnAirUntil.
  ///
  /// In pt, this message translates to:
  /// **'No ar até {date}'**
  String partnerHighlightOnAirUntil(String date);

  /// No description provided for @partnerHighlightOnAir.
  ///
  /// In pt, this message translates to:
  /// **'No ar'**
  String get partnerHighlightOnAir;

  /// No description provided for @partnerHighlightExpiring.
  ///
  /// In pt, this message translates to:
  /// **'{days, plural, =0{Vence hoje} =1{Vence em 1 dia} other{Vence em {days} dias}}'**
  String partnerHighlightExpiring(int days);

  /// No description provided for @partnerHighlightScheduling.
  ///
  /// In pt, this message translates to:
  /// **'Definindo prazo'**
  String get partnerHighlightScheduling;

  /// No description provided for @partnerHighlightOptions.
  ///
  /// In pt, this message translates to:
  /// **'Opções do destaque'**
  String get partnerHighlightOptions;

  /// No description provided for @statsArtAction.
  ///
  /// In pt, this message translates to:
  /// **'Gerar arte do ranking'**
  String get statsArtAction;

  /// No description provided for @statsArtTitle.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar ranking'**
  String get statsArtTitle;

  /// No description provided for @statsArtTopScorer.
  ///
  /// In pt, this message translates to:
  /// **'Artilheiro'**
  String get statsArtTopScorer;

  /// No description provided for @statsArtTopScorers.
  ///
  /// In pt, this message translates to:
  /// **'Artilheiros'**
  String get statsArtTopScorers;

  /// No description provided for @statsArtTopAssist.
  ///
  /// In pt, this message translates to:
  /// **'Rei das assistências'**
  String get statsArtTopAssist;

  /// No description provided for @statsArtTopAssists.
  ///
  /// In pt, this message translates to:
  /// **'Reis das assistências'**
  String get statsArtTopAssists;

  /// No description provided for @statsArtGoalsUnit.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{gol} other{gols}}'**
  String statsArtGoalsUnit(int count);

  /// No description provided for @statsArtAssistsUnit.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{assistência} other{assistências}}'**
  String statsArtAssistsUnit(int count);

  /// No description provided for @statsArtShareText.
  ///
  /// In pt, this message translates to:
  /// **'{title} · {where}\n{lines}\nConfira o ranking completo no Arena Football: {link}'**
  String statsArtShareText(
      String title, String where, String lines, String link);

  /// No description provided for @matchScheduleExportAction.
  ///
  /// In pt, this message translates to:
  /// **'Exportar tabela de jogos (PDF)'**
  String get matchScheduleExportAction;

  /// No description provided for @matchSchedulePdfTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tabela de jogos'**
  String get matchSchedulePdfTitle;

  /// No description provided for @matchScheduleUndated.
  ///
  /// In pt, this message translates to:
  /// **'Data a definir'**
  String get matchScheduleUndated;

  /// No description provided for @matchScheduleColNumber.
  ///
  /// In pt, this message translates to:
  /// **'Nº'**
  String get matchScheduleColNumber;

  /// No description provided for @matchScheduleColTime.
  ///
  /// In pt, this message translates to:
  /// **'Hora'**
  String get matchScheduleColTime;

  /// No description provided for @matchScheduleColHome.
  ///
  /// In pt, this message translates to:
  /// **'Mandante'**
  String get matchScheduleColHome;

  /// No description provided for @matchScheduleColScore.
  ///
  /// In pt, this message translates to:
  /// **'Placar'**
  String get matchScheduleColScore;

  /// No description provided for @matchScheduleColAway.
  ///
  /// In pt, this message translates to:
  /// **'Visitante'**
  String get matchScheduleColAway;

  /// No description provided for @matchScheduleColPhase.
  ///
  /// In pt, this message translates to:
  /// **'Fase / rodada'**
  String get matchScheduleColPhase;

  /// No description provided for @matchScheduleColVenue.
  ///
  /// In pt, this message translates to:
  /// **'Local'**
  String get matchScheduleColVenue;

  /// No description provided for @matchScheduleColStatus.
  ///
  /// In pt, this message translates to:
  /// **'Situação'**
  String get matchScheduleColStatus;

  /// No description provided for @matchScheduleWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando'**
  String get matchScheduleWaiting;

  /// No description provided for @matchScheduleMatchday.
  ///
  /// In pt, this message translates to:
  /// **'Rodada {matchday}'**
  String matchScheduleMatchday(int matchday);

  /// No description provided for @matchScheduleTeamFilter.
  ///
  /// In pt, this message translates to:
  /// **'Só os jogos de {team}'**
  String matchScheduleTeamFilter(String team);

  /// No description provided for @matchScheduleSummary.
  ///
  /// In pt, this message translates to:
  /// **'{total, plural, =1{1 jogo} other{{total} jogos}}  ·  {played, plural, =1{1 jogado} other{{played} jogados}}  ·  {upcoming} a jogar  ·  {undated} a definir'**
  String matchScheduleSummary(int total, int played, int upcoming, int undated);

  /// No description provided for @matchScheduleExportError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível gerar a tabela de jogos. Tente de novo.'**
  String get matchScheduleExportError;

  /// No description provided for @fantasyFinishedSection.
  ///
  /// In pt, this message translates to:
  /// **'Encerrados'**
  String get fantasyFinishedSection;

  /// No description provided for @fantasyFinishedBadge.
  ///
  /// In pt, this message translates to:
  /// **'ENCERRADO'**
  String get fantasyFinishedBadge;

  /// No description provided for @fantasyFinishedEntryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Arena Fantasy · Encerrado'**
  String get fantasyFinishedEntryTitle;

  /// No description provided for @fantasyFinishedChampion.
  ///
  /// In pt, this message translates to:
  /// **'Campeão: {names}'**
  String fantasyFinishedChampion(String names);

  /// No description provided for @fantasyFinishedParticipants.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Sem participantes} =1{1 participante} other{{count} participantes}}'**
  String fantasyFinishedParticipants(int count);

  /// No description provided for @fantasyFinishedYou.
  ///
  /// In pt, this message translates to:
  /// **'Você: {points} pts · {position}º'**
  String fantasyFinishedYou(String points, int position);

  /// No description provided for @fantasyFinishedYouPoints.
  ///
  /// In pt, this message translates to:
  /// **'Você: {points} pts'**
  String fantasyFinishedYouPoints(String points);

  /// No description provided for @fantasyFinishedAction.
  ///
  /// In pt, this message translates to:
  /// **'Ver resultados'**
  String get fantasyFinishedAction;

  /// No description provided for @albumPromoAction.
  ///
  /// In pt, this message translates to:
  /// **'Divulgar álbum'**
  String get albumPromoAction;

  /// No description provided for @albumPromoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Divulgar álbum'**
  String get albumPromoTitle;

  /// No description provided for @albumPromoTemplateLaunch.
  ///
  /// In pt, this message translates to:
  /// **'Lançamento'**
  String get albumPromoTemplateLaunch;

  /// No description provided for @albumPromoTemplatePack.
  ///
  /// In pt, this message translates to:
  /// **'Pacotinho'**
  String get albumPromoTemplatePack;

  /// No description provided for @albumPromoTemplateShowcase.
  ///
  /// In pt, this message translates to:
  /// **'Vitrine'**
  String get albumPromoTemplateShowcase;

  /// No description provided for @albumPromoSeal.
  ///
  /// In pt, this message translates to:
  /// **'NOVO ÁLBUM'**
  String get albumPromoSeal;

  /// No description provided for @albumPromoHeadline.
  ///
  /// In pt, this message translates to:
  /// **'O álbum chegou!'**
  String get albumPromoHeadline;

  /// No description provided for @albumPromoPackHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Abra seu pacotinho'**
  String get albumPromoPackHeadline;

  /// No description provided for @albumPromoShowcaseHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Colecione todas'**
  String get albumPromoShowcaseHeadline;

  /// No description provided for @albumPromoStickers.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 figurinha} other{{count} figurinhas}}'**
  String albumPromoStickers(int count);

  /// No description provided for @albumPromoTeams.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 time} other{{count} times}}'**
  String albumPromoTeams(int count);

  /// No description provided for @albumPromoPages.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 página} other{{count} páginas}}'**
  String albumPromoPages(int count);

  /// No description provided for @albumPromoRares.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 rara} other{{count} raras}}'**
  String albumPromoRares(int count);

  /// No description provided for @albumPromoDailyPack.
  ///
  /// In pt, this message translates to:
  /// **'1 pacotinho GRÁTIS por dia'**
  String get albumPromoDailyPack;

  /// No description provided for @albumPromoPerPack.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 figurinha por pacote} other{{count} figurinhas por pacote}}'**
  String albumPromoPerPack(int count);

  /// No description provided for @albumPromoTrade.
  ///
  /// In pt, this message translates to:
  /// **'Troque {count} repetidas por 1 pacotinho'**
  String albumPromoTrade(int count);

  /// No description provided for @albumPromoCta.
  ///
  /// In pt, this message translates to:
  /// **'Baixe o app e comece a colecionar'**
  String get albumPromoCta;

  /// No description provided for @albumPromoRare.
  ///
  /// In pt, this message translates to:
  /// **'RARA'**
  String get albumPromoRare;

  /// No description provided for @albumPromoShareText.
  ///
  /// In pt, this message translates to:
  /// **'📒 O álbum \"{title}\" chegou ao Arena Football! {stickers} e 1 pacotinho grátis por dia.{extra} Baixe o app e comece a colecionar: {link}'**
  String albumPromoShareText(
      String title, String stickers, String extra, String link);

  /// No description provided for @albumPromoShareTrade.
  ///
  /// In pt, this message translates to:
  /// **' Troque {count} repetidas por 1 pacotinho.'**
  String albumPromoShareTrade(int count);

  /// No description provided for @matchStreamWatch.
  ///
  /// In pt, this message translates to:
  /// **'Acompanhar ao vivo'**
  String get matchStreamWatch;

  /// No description provided for @matchStreamLive.
  ///
  /// In pt, this message translates to:
  /// **'Assistir'**
  String get matchStreamLive;

  /// No description provided for @matchStreamUpcoming.
  ///
  /// In pt, this message translates to:
  /// **'Transmissão'**
  String get matchStreamUpcoming;

  /// No description provided for @matchStreamCardLive.
  ///
  /// In pt, this message translates to:
  /// **'A partida está sendo transmitida no YouTube'**
  String get matchStreamCardLive;

  /// No description provided for @matchStreamCardUpcoming.
  ///
  /// In pt, this message translates to:
  /// **'Hoje tem transmissão no YouTube'**
  String get matchStreamCardUpcoming;

  /// No description provided for @matchStreamField.
  ///
  /// In pt, this message translates to:
  /// **'Transmissão ao vivo'**
  String get matchStreamField;

  /// No description provided for @matchStreamFieldLabel.
  ///
  /// In pt, this message translates to:
  /// **'Link do vídeo no YouTube (opcional)'**
  String get matchStreamFieldLabel;

  /// No description provided for @matchStreamHint.
  ///
  /// In pt, this message translates to:
  /// **'https://youtube.com/live/...'**
  String get matchStreamHint;

  /// No description provided for @matchStreamInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Cole o link do vídeo da transmissão no YouTube (não o do canal)'**
  String get matchStreamInvalid;

  /// No description provided for @matchStreamOpenYoutube.
  ///
  /// In pt, this message translates to:
  /// **'Abrir no YouTube'**
  String get matchStreamOpenYoutube;

  /// No description provided for @matchStreamOpenError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o YouTube'**
  String get matchStreamOpenError;

  /// No description provided for @matchStreamEmbedError.
  ///
  /// In pt, this message translates to:
  /// **'O canal não permite assistir por aqui. Abra no YouTube para acompanhar ao vivo.'**
  String get matchStreamEmbedError;

  /// No description provided for @matchStreamBlockedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Transmissão só no YouTube'**
  String get matchStreamBlockedTitle;

  /// No description provided for @matchStreamWatchToOpen.
  ///
  /// In pt, this message translates to:
  /// **'Assistir vídeo e abrir no YouTube'**
  String get matchStreamWatchToOpen;

  /// No description provided for @matchStreamVideoIncomplete.
  ///
  /// In pt, this message translates to:
  /// **'Assista o vídeo até o fim para abrir no YouTube'**
  String get matchStreamVideoIncomplete;

  /// No description provided for @matchStreamVideoLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando o vídeo…'**
  String get matchStreamVideoLoading;

  /// No description provided for @matchStreamShare.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar a transmissão'**
  String get matchStreamShare;

  /// No description provided for @matchStreamShareWhatsapp.
  ///
  /// In pt, this message translates to:
  /// **'Mandar no WhatsApp'**
  String get matchStreamShareWhatsapp;

  /// No description provided for @matchStreamShareLive.
  ///
  /// In pt, this message translates to:
  /// **'🔴 Ao vivo agora: {home} {homeGoals} × {awayGoals} {away}'**
  String matchStreamShareLive(
      String home, int homeGoals, int awayGoals, String away);

  /// No description provided for @matchStreamShareUpcoming.
  ///
  /// In pt, this message translates to:
  /// **'📺 Hoje tem transmissão: {home} x {away} às {time}'**
  String matchStreamShareUpcoming(String home, String away, String time);

  /// No description provided for @matchStreamShareCta.
  ///
  /// In pt, this message translates to:
  /// **'Assista no app Arena Football: {link}'**
  String matchStreamShareCta(String link);

  /// No description provided for @matchStreamEnded.
  ///
  /// In pt, this message translates to:
  /// **'A transmissão desta partida já terminou'**
  String get matchStreamEnded;

  /// No description provided for @albumPackPoints.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{+1 ponto de troca} other{+{count} pontos de troca}}'**
  String albumPackPoints(int count);

  /// No description provided for @albumPointsSettings.
  ///
  /// In pt, this message translates to:
  /// **'Pontos de troca'**
  String get albumPointsSettings;

  /// No description provided for @albumPointsEditHint.
  ///
  /// In pt, this message translates to:
  /// **'De {min} a {max}'**
  String albumPointsEditHint(int min, int max);

  /// No description provided for @albumPointsEditInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Digite um número de {min} a {max}'**
  String albumPointsEditInvalid(int min, int max);

  /// No description provided for @albumPointsPerPack.
  ///
  /// In pt, this message translates to:
  /// **'Pontos por pacotinho'**
  String get albumPointsPerPack;

  /// No description provided for @albumPointsPerPackHint.
  ///
  /// In pt, this message translates to:
  /// **'Todo pacotinho aberto (do dia, extra ou troca) dá esses pontos. 0 = desligado.'**
  String get albumPointsPerPackHint;

  /// No description provided for @albumPointsPerVideo.
  ///
  /// In pt, this message translates to:
  /// **'Pontos por vídeo'**
  String get albumPointsPerVideo;

  /// No description provided for @albumPointsPerVideoHint.
  ///
  /// In pt, this message translates to:
  /// **'Assistir um vídeo premiado até o fim dá esses pontos (com o \"Vídeo dá pontos de troca\" ligado em Anúncios). 0 = sem vídeo.'**
  String get albumPointsPerVideoHint;

  /// No description provided for @albumPointsVideoStatus.
  ///
  /// In pt, this message translates to:
  /// **'Assista e ganhe +{points} pts · {count} hoje'**
  String albumPointsVideoStatus(int points, int count);

  /// No description provided for @albumPointsVideoAction.
  ///
  /// In pt, this message translates to:
  /// **'Assistir vídeo · +{points} pts'**
  String albumPointsVideoAction(int points);

  /// No description provided for @albumPointsVideoGranted.
  ///
  /// In pt, this message translates to:
  /// **'Você ganhou +{points} pontos de troca!'**
  String albumPointsVideoGranted(int points);

  /// No description provided for @albumPointsVideoWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Somando seus pontos…'**
  String get albumPointsVideoWaiting;

  /// No description provided for @albumPointsVideoSlow.
  ///
  /// In pt, this message translates to:
  /// **'Está demorando um pouco; os pontos aparecem aqui sozinhos.'**
  String get albumPointsVideoSlow;

  /// No description provided for @albumPointsVideoIncomplete.
  ///
  /// In pt, this message translates to:
  /// **'Assista até o fim para ganhar os pontos.'**
  String get albumPointsVideoIncomplete;

  /// No description provided for @albumPointsCost.
  ///
  /// In pt, this message translates to:
  /// **'Preço da figurinha'**
  String get albumPointsCost;

  /// No description provided for @albumPointsCostHint.
  ///
  /// In pt, this message translates to:
  /// **'Pontos para escolher uma figurinha comum que falta.'**
  String get albumPointsCostHint;

  /// No description provided for @albumPointsRareCost.
  ///
  /// In pt, this message translates to:
  /// **'Preço da rara'**
  String get albumPointsRareCost;

  /// No description provided for @albumPointsRareCostHint.
  ///
  /// In pt, this message translates to:
  /// **'Pontos para escolher uma rara (nunca abaixo da comum).'**
  String get albumPointsRareCostHint;

  /// No description provided for @albumPointsStatus.
  ///
  /// In pt, this message translates to:
  /// **'Faltam {missing} pts · +{perPack} por pacote'**
  String albumPointsStatus(int missing, int perPack);

  /// No description provided for @albumPointsStatusReady.
  ///
  /// In pt, this message translates to:
  /// **'Troca liberada · +{perPack} por pacote'**
  String albumPointsStatusReady(int perPack);

  /// No description provided for @albumPointsTrade.
  ///
  /// In pt, this message translates to:
  /// **'Trocar'**
  String get albumPointsTrade;

  /// No description provided for @albumPointsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pontos de troca'**
  String get albumPointsTitle;

  /// No description provided for @albumPointsPerPackInfo.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Cada pacotinho dá +1 ponto} other{Cada pacotinho dá +{count} pontos}}'**
  String albumPointsPerPackInfo(int count);

  /// No description provided for @albumPointsReady.
  ///
  /// In pt, this message translates to:
  /// **'Você já pode escolher uma figurinha que falta ({cost} pontos).'**
  String albumPointsReady(int cost);

  /// No description provided for @albumPointsMissing.
  ///
  /// In pt, this message translates to:
  /// **'Faltam {missing} pontos para uma figurinha ({cost} pontos).'**
  String albumPointsMissing(int missing, int cost);

  /// No description provided for @albumPointsNotEnough.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 ponto para essa figurinha.} other{Faltam {count} pontos para essa figurinha.}}'**
  String albumPointsNotEnough(int count);

  /// No description provided for @albumPointsChoose.
  ///
  /// In pt, this message translates to:
  /// **'Escolher figurinha'**
  String get albumPointsChoose;

  /// No description provided for @albumRedeemTitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a figurinha'**
  String get albumRedeemTitle;

  /// No description provided for @albumRedeemBalance.
  ///
  /// In pt, this message translates to:
  /// **'{count} pontos'**
  String albumRedeemBalance(int count);

  /// No description provided for @albumRedeemSearch.
  ///
  /// In pt, this message translates to:
  /// **'Buscar por nome, número ou time'**
  String get albumRedeemSearch;

  /// No description provided for @albumRedeemEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma figurinha encontrada.'**
  String get albumRedeemEmpty;

  /// No description provided for @albumRedeemConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Trocar pontos?'**
  String get albumRedeemConfirmTitle;

  /// No description provided for @albumRedeemConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'Trocar {cost} pontos pela figurinha #{number} {name}?'**
  String albumRedeemConfirmBody(int cost, int number, String name);

  /// No description provided for @albumRedeemConfirmAction.
  ///
  /// In pt, this message translates to:
  /// **'Trocar'**
  String get albumRedeemConfirmAction;

  /// No description provided for @albumRedeemWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Buscando sua figurinha…'**
  String get albumRedeemWaiting;

  /// No description provided for @albumRedeemSlow.
  ///
  /// In pt, this message translates to:
  /// **'Está demorando. A figurinha aparece no álbum assim que chegar.'**
  String get albumRedeemSlow;

  /// No description provided for @albumRedeemHeading.
  ///
  /// In pt, this message translates to:
  /// **'Figurinha nova!'**
  String get albumRedeemHeading;

  /// No description provided for @albumRedeemRefusedBalance.
  ///
  /// In pt, this message translates to:
  /// **'Pontos insuficientes para essa figurinha.'**
  String get albumRedeemRefusedBalance;

  /// No description provided for @albumRedeemRefusedOwned.
  ///
  /// In pt, this message translates to:
  /// **'Você já tem essa figurinha.'**
  String get albumRedeemRefusedOwned;

  /// No description provided for @albumRedeemRefusedOff.
  ///
  /// In pt, this message translates to:
  /// **'Os pontos de troca não estão disponíveis neste álbum.'**
  String get albumRedeemRefusedOff;

  /// No description provided for @albumRedeemRefused.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível trocar os pontos. Tente de novo.'**
  String get albumRedeemRefused;

  /// No description provided for @globalResultsSummaryMatches.
  ///
  /// In pt, this message translates to:
  /// **'jogos'**
  String get globalResultsSummaryMatches;

  /// No description provided for @globalResultsSummaryLive.
  ///
  /// In pt, this message translates to:
  /// **'ao vivo'**
  String get globalResultsSummaryLive;

  /// No description provided for @globalResultsSummaryFinished.
  ///
  /// In pt, this message translates to:
  /// **'encerrados'**
  String get globalResultsSummaryFinished;

  /// No description provided for @globalResultsSummaryGoals.
  ///
  /// In pt, this message translates to:
  /// **'gols'**
  String get globalResultsSummaryGoals;

  /// No description provided for @globalResultsFeatured.
  ///
  /// In pt, this message translates to:
  /// **'Em destaque'**
  String get globalResultsFeatured;

  /// No description provided for @globalResultsCountry.
  ///
  /// In pt, this message translates to:
  /// **'País'**
  String get globalResultsCountry;

  /// No description provided for @globalResultsAllCountries.
  ///
  /// In pt, this message translates to:
  /// **'Todos os países'**
  String get globalResultsAllCountries;

  /// No description provided for @globalResultsCountryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Filtrar por país'**
  String get globalResultsCountryTitle;

  /// No description provided for @globalResultsCountrySearch.
  ///
  /// In pt, this message translates to:
  /// **'Buscar país'**
  String get globalResultsCountrySearch;

  /// No description provided for @globalResultsCountryEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum país encontrado'**
  String get globalResultsCountryEmpty;

  /// No description provided for @globalResultsMatchCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 jogo} other{{count} jogos}}'**
  String globalResultsMatchCount(int count);

  /// No description provided for @globalResultsLiveCount.
  ///
  /// In pt, this message translates to:
  /// **'{count} ao vivo'**
  String globalResultsLiveCount(int count);

  /// No description provided for @globalResultsSectionFavorites.
  ///
  /// In pt, this message translates to:
  /// **'Suas ligas'**
  String get globalResultsSectionFavorites;

  /// No description provided for @globalResultsSectionTop.
  ///
  /// In pt, this message translates to:
  /// **'Principais ligas'**
  String get globalResultsSectionTop;

  /// No description provided for @globalResultsSectionOthers.
  ///
  /// In pt, this message translates to:
  /// **'Outras ligas'**
  String get globalResultsSectionOthers;

  /// No description provided for @globalResultsFavoriteAdded.
  ///
  /// In pt, this message translates to:
  /// **'{league} está nas suas ligas'**
  String globalResultsFavoriteAdded(String league);

  /// No description provided for @globalResultsFavoriteRemoved.
  ///
  /// In pt, this message translates to:
  /// **'{league} saiu das suas ligas'**
  String globalResultsFavoriteRemoved(String league);

  /// No description provided for @globalResultsFavorite.
  ///
  /// In pt, this message translates to:
  /// **'Favoritar liga'**
  String get globalResultsFavorite;

  /// No description provided for @globalResultsUnfavorite.
  ///
  /// In pt, this message translates to:
  /// **'Tirar das suas ligas'**
  String get globalResultsUnfavorite;

  /// No description provided for @globalResultsKickoffAt.
  ///
  /// In pt, this message translates to:
  /// **'Início às {time}'**
  String globalResultsKickoffAt(String time);

  /// No description provided for @globalResultsGoals.
  ///
  /// In pt, this message translates to:
  /// **'Gols'**
  String get globalResultsGoals;

  /// No description provided for @globalResultsForm.
  ///
  /// In pt, this message translates to:
  /// **'Momento dos times'**
  String get globalResultsForm;

  /// No description provided for @globalResultsFormHint.
  ///
  /// In pt, this message translates to:
  /// **'Últimos jogos na liga, do mais recente para o mais antigo'**
  String get globalResultsFormHint;

  /// No description provided for @globalResultsFormWin.
  ///
  /// In pt, this message translates to:
  /// **'V'**
  String get globalResultsFormWin;

  /// No description provided for @globalResultsFormDraw.
  ///
  /// In pt, this message translates to:
  /// **'E'**
  String get globalResultsFormDraw;

  /// No description provided for @globalResultsFormLoss.
  ///
  /// In pt, this message translates to:
  /// **'D'**
  String get globalResultsFormLoss;

  /// No description provided for @globalResultsFormDetail.
  ///
  /// In pt, this message translates to:
  /// **'{score} contra {opponent} ({where})'**
  String globalResultsFormDetail(String score, String opponent, String where);

  /// No description provided for @globalResultsFormHome.
  ///
  /// In pt, this message translates to:
  /// **'em casa'**
  String get globalResultsFormHome;

  /// No description provided for @globalResultsFormAway.
  ///
  /// In pt, this message translates to:
  /// **'fora'**
  String get globalResultsFormAway;

  /// No description provided for @globalResultsCompare.
  ///
  /// In pt, this message translates to:
  /// **'Comparativo na liga'**
  String get globalResultsCompare;

  /// No description provided for @globalResultsStatRank.
  ///
  /// In pt, this message translates to:
  /// **'Posição na tabela'**
  String get globalResultsStatRank;

  /// No description provided for @globalResultsStatPpg.
  ///
  /// In pt, this message translates to:
  /// **'Pontos por jogo'**
  String get globalResultsStatPpg;

  /// No description provided for @globalResultsStatWins.
  ///
  /// In pt, this message translates to:
  /// **'Vitórias'**
  String get globalResultsStatWins;

  /// No description provided for @globalResultsStatGoalsFor.
  ///
  /// In pt, this message translates to:
  /// **'Gols marcados por jogo'**
  String get globalResultsStatGoalsFor;

  /// No description provided for @globalResultsStatGoalsAgainst.
  ///
  /// In pt, this message translates to:
  /// **'Gols sofridos por jogo'**
  String get globalResultsStatGoalsAgainst;

  /// No description provided for @globalResultsStatBothScored.
  ///
  /// In pt, this message translates to:
  /// **'Ambos marcam'**
  String get globalResultsStatBothScored;

  /// No description provided for @globalResultsDetailsError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os detalhes do jogo.'**
  String get globalResultsDetailsError;

  /// No description provided for @globalResultsNoDetails.
  ///
  /// In pt, this message translates to:
  /// **'O site ainda não tem detalhes deste jogo.'**
  String get globalResultsNoDetails;

  /// No description provided for @globalResultsShare.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get globalResultsShare;

  /// No description provided for @globalResultsViewDetails.
  ///
  /// In pt, this message translates to:
  /// **'Ver detalhes'**
  String get globalResultsViewDetails;

  /// No description provided for @globalResultsShareFinished.
  ///
  /// In pt, this message translates to:
  /// **'⚽ Fim de jogo · {league}\n{match}\n\nVeja os resultados do mundo todo no Arena Football: {link}'**
  String globalResultsShareFinished(String league, String match, String link);

  /// No description provided for @globalResultsShareLive.
  ///
  /// In pt, this message translates to:
  /// **'🔴 Ao vivo · {league}\n{match}\n\nAcompanhe no Arena Football: {link}'**
  String globalResultsShareLive(String league, String match, String link);

  /// No description provided for @globalResultsShareScheduled.
  ///
  /// In pt, this message translates to:
  /// **'📅 {league}\n{match} · {when} às {time}\n\nAcompanhe no Arena Football: {link}'**
  String globalResultsShareScheduled(
      String league, String match, String when, String time, String link);

  /// No description provided for @tourGlobalResultsSummaryTitle.
  ///
  /// In pt, this message translates to:
  /// **'O dia no mundo'**
  String get tourGlobalResultsSummaryTitle;

  /// No description provided for @tourGlobalResultsSummaryBody.
  ///
  /// In pt, this message translates to:
  /// **'Quantos jogos, ao vivo e gols o dia tem, e os jogos em destaque logo abaixo.'**
  String get tourGlobalResultsSummaryBody;

  /// No description provided for @tourGlobalResultsCountryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Filtre por país'**
  String get tourGlobalResultsCountryTitle;

  /// No description provided for @tourGlobalResultsCountryBody.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um país para ver só os jogos das ligas dele.'**
  String get tourGlobalResultsCountryBody;

  /// No description provided for @tourGlobalResultsFavoriteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Suas ligas'**
  String get tourGlobalResultsFavoriteTitle;

  /// No description provided for @tourGlobalResultsFavoriteBody.
  ///
  /// In pt, this message translates to:
  /// **'Toque na estrela para fixar a liga no topo. Toque no nome para recolher ou abrir.'**
  String get tourGlobalResultsFavoriteBody;

  /// No description provided for @tourGlobalResultsMatchTitle.
  ///
  /// In pt, this message translates to:
  /// **'Detalhes do jogo'**
  String get tourGlobalResultsMatchTitle;

  /// No description provided for @tourGlobalResultsMatchBody.
  ///
  /// In pt, this message translates to:
  /// **'Toque num jogo para ver os gols, o momento dos times e o comparativo. Segure para compartilhar.'**
  String get tourGlobalResultsMatchBody;

  /// No description provided for @athleteTabShowcase.
  ///
  /// In pt, this message translates to:
  /// **'Vitrine'**
  String get athleteTabShowcase;

  /// No description provided for @athleteTabTitles.
  ///
  /// In pt, this message translates to:
  /// **'Títulos'**
  String get athleteTabTitles;

  /// No description provided for @athleteTabNumbers.
  ///
  /// In pt, this message translates to:
  /// **'Números'**
  String get athleteTabNumbers;

  /// No description provided for @athleteEditShowcase.
  ///
  /// In pt, this message translates to:
  /// **'Editar vitrine'**
  String get athleteEditShowcase;

  /// No description provided for @athleteQuickGoals.
  ///
  /// In pt, this message translates to:
  /// **'Gols'**
  String get athleteQuickGoals;

  /// No description provided for @athleteQuickAssists.
  ///
  /// In pt, this message translates to:
  /// **'Assist.'**
  String get athleteQuickAssists;

  /// No description provided for @athleteQuickTitles.
  ///
  /// In pt, this message translates to:
  /// **'Títulos'**
  String get athleteQuickTitles;

  /// No description provided for @athleteShowcaseEmptyOwnerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Monte sua vitrine'**
  String get athleteShowcaseEmptyOwnerTitle;

  /// No description provided for @athleteShowcaseEmptyOwnerBody.
  ///
  /// In pt, this message translates to:
  /// **'Conte quem você é e mostre suas fotos, os vídeos dos seus lances e seus títulos. Times e torcedores veem tudo aqui.'**
  String get athleteShowcaseEmptyOwnerBody;

  /// No description provided for @athleteShowcaseEmpty.
  ///
  /// In pt, this message translates to:
  /// **'{name} ainda não montou a vitrine.'**
  String athleteShowcaseEmpty(String name);

  /// No description provided for @athleteShowcaseNoAccount.
  ///
  /// In pt, this message translates to:
  /// **'A vitrine aparece quando o atleta vincula a conta dele no app.'**
  String get athleteShowcaseNoAccount;

  /// No description provided for @showcaseAbout.
  ///
  /// In pt, this message translates to:
  /// **'Sobre'**
  String get showcaseAbout;

  /// No description provided for @showcaseVideos.
  ///
  /// In pt, this message translates to:
  /// **'Destaques em vídeo'**
  String get showcaseVideos;

  /// No description provided for @showcaseGallery.
  ///
  /// In pt, this message translates to:
  /// **'Galeria'**
  String get showcaseGallery;

  /// No description provided for @showcaseHeightValue.
  ///
  /// In pt, this message translates to:
  /// **'{value} m'**
  String showcaseHeightValue(String value);

  /// No description provided for @showcaseFootRight.
  ///
  /// In pt, this message translates to:
  /// **'Destro'**
  String get showcaseFootRight;

  /// No description provided for @showcaseFootLeft.
  ///
  /// In pt, this message translates to:
  /// **'Canhoto'**
  String get showcaseFootLeft;

  /// No description provided for @showcaseFootBoth.
  ///
  /// In pt, this message translates to:
  /// **'Ambidestro'**
  String get showcaseFootBoth;

  /// No description provided for @athleteTitlesEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum título ainda. Eles aparecem aqui quando uma competição em que o atleta jogou é encerrada.'**
  String get athleteTitlesEmpty;

  /// No description provided for @athleteTitlesOwnerHint.
  ///
  /// In pt, this message translates to:
  /// **'Ganhou algo fora do app? Adicione em \"Editar vitrine\".'**
  String get athleteTitlesOwnerHint;

  /// No description provided for @athleteTitlesDeclared.
  ///
  /// In pt, this message translates to:
  /// **'Títulos declarados'**
  String get athleteTitlesDeclared;

  /// No description provided for @athleteTitlesDeclaredHint.
  ///
  /// In pt, this message translates to:
  /// **'Informados pelo próprio atleta.'**
  String get athleteTitlesDeclaredHint;

  /// No description provided for @titleChampion.
  ///
  /// In pt, this message translates to:
  /// **'Campeão'**
  String get titleChampion;

  /// No description provided for @titleRunnerUp.
  ///
  /// In pt, this message translates to:
  /// **'Vice-campeão'**
  String get titleRunnerUp;

  /// No description provided for @titleThird.
  ///
  /// In pt, this message translates to:
  /// **'3º lugar'**
  String get titleThird;

  /// No description provided for @titleTopScorer.
  ///
  /// In pt, this message translates to:
  /// **'Artilheiro'**
  String get titleTopScorer;

  /// No description provided for @titleTopAssists.
  ///
  /// In pt, this message translates to:
  /// **'Rei das assistências'**
  String get titleTopAssists;

  /// No description provided for @titleBestPlayerLabel.
  ///
  /// In pt, this message translates to:
  /// **'Craque da partida'**
  String get titleBestPlayerLabel;

  /// No description provided for @titleOther.
  ///
  /// In pt, this message translates to:
  /// **'Outra conquista'**
  String get titleOther;

  /// No description provided for @titleBestPlayer.
  ///
  /// In pt, this message translates to:
  /// **'{count}× craque da partida'**
  String titleBestPlayer(int count);

  /// No description provided for @titleGoals.
  ///
  /// In pt, this message translates to:
  /// **'{count} gols'**
  String titleGoals(int count);

  /// No description provided for @titleAssists.
  ///
  /// In pt, this message translates to:
  /// **'{count} assistências'**
  String titleAssists(int count);

  /// No description provided for @titleSeason.
  ///
  /// In pt, this message translates to:
  /// **'Temporada {season}'**
  String titleSeason(String season);

  /// No description provided for @titleArtTitle.
  ///
  /// In pt, this message translates to:
  /// **'Arte do título'**
  String get titleArtTitle;

  /// No description provided for @titleArtTemplateTrophy.
  ///
  /// In pt, this message translates to:
  /// **'Taça'**
  String get titleArtTemplateTrophy;

  /// No description provided for @titleArtTemplatePoster.
  ///
  /// In pt, this message translates to:
  /// **'Pôster'**
  String get titleArtTemplatePoster;

  /// No description provided for @titleArtTemplateMedal.
  ///
  /// In pt, this message translates to:
  /// **'Medalha'**
  String get titleArtTemplateMedal;

  /// No description provided for @titleArtHeadlineChampion.
  ///
  /// In pt, this message translates to:
  /// **'CAMPEÃO!'**
  String get titleArtHeadlineChampion;

  /// No description provided for @titleArtHeadlineRunnerUp.
  ///
  /// In pt, this message translates to:
  /// **'VICE-CAMPEÃO'**
  String get titleArtHeadlineRunnerUp;

  /// No description provided for @titleArtHeadlineTopScorer.
  ///
  /// In pt, this message translates to:
  /// **'ARTILHEIRO'**
  String get titleArtHeadlineTopScorer;

  /// No description provided for @titleArtHeadlineTopAssists.
  ///
  /// In pt, this message translates to:
  /// **'REI DAS ASSISTÊNCIAS'**
  String get titleArtHeadlineTopAssists;

  /// No description provided for @titleArtHeadlineBestPlayer.
  ///
  /// In pt, this message translates to:
  /// **'CRAQUE DA PARTIDA'**
  String get titleArtHeadlineBestPlayer;

  /// No description provided for @titleArtGoals.
  ///
  /// In pt, this message translates to:
  /// **'{count} GOLS'**
  String titleArtGoals(int count);

  /// No description provided for @titleArtAssists.
  ///
  /// In pt, this message translates to:
  /// **'{count} ASSISTÊNCIAS'**
  String titleArtAssists(int count);

  /// No description provided for @titleArtTimes.
  ///
  /// In pt, this message translates to:
  /// **'{count}× ELEITO'**
  String titleArtTimes(int count);

  /// No description provided for @titleArtSeason.
  ///
  /// In pt, this message translates to:
  /// **'TEMPORADA {season}'**
  String titleArtSeason(String season);

  /// No description provided for @titleArtUseMyPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Usar minha foto'**
  String get titleArtUseMyPhoto;

  /// No description provided for @titleArtShareText.
  ///
  /// In pt, this message translates to:
  /// **'{title} — {detail}! Veja meu perfil no Arena Football: {link}'**
  String titleArtShareText(String title, String detail, String link);

  /// No description provided for @titleShare.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get titleShare;

  /// No description provided for @titleDeclared.
  ///
  /// In pt, this message translates to:
  /// **'Declarado'**
  String get titleDeclared;

  /// No description provided for @titleSummaryTitles.
  ///
  /// In pt, this message translates to:
  /// **'Títulos'**
  String get titleSummaryTitles;

  /// No description provided for @titleSummaryRunnerUps.
  ///
  /// In pt, this message translates to:
  /// **'Vices'**
  String get titleSummaryRunnerUps;

  /// No description provided for @titleSummaryTopScorer.
  ///
  /// In pt, this message translates to:
  /// **'Artilharias'**
  String get titleSummaryTopScorer;

  /// No description provided for @titleSummaryAssists.
  ///
  /// In pt, this message translates to:
  /// **'Assistências'**
  String get titleSummaryAssists;

  /// No description provided for @titleSummaryBestPlayer.
  ///
  /// In pt, this message translates to:
  /// **'Craque'**
  String get titleSummaryBestPlayer;

  /// No description provided for @showcaseEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar vitrine'**
  String get showcaseEditTitle;

  /// No description provided for @showcaseEditAsAdmin.
  ///
  /// In pt, this message translates to:
  /// **'Editando como admin: corrija textos e tire fotos, vídeos e títulos impróprios. Só o atleta envia fotos.'**
  String get showcaseEditAsAdmin;

  /// No description provided for @showcaseBio.
  ///
  /// In pt, this message translates to:
  /// **'Apresentação'**
  String get showcaseBio;

  /// No description provided for @showcaseBioHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Atacante rápido, gosto de jogar pelos lados e finalizar de primeira.'**
  String get showcaseBioHint;

  /// No description provided for @showcaseCity.
  ///
  /// In pt, this message translates to:
  /// **'Cidade'**
  String get showcaseCity;

  /// No description provided for @showcaseHeight.
  ///
  /// In pt, this message translates to:
  /// **'Altura'**
  String get showcaseHeight;

  /// No description provided for @showcaseHeightInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Altura entre 120 e 230 cm.'**
  String get showcaseHeightInvalid;

  /// No description provided for @showcaseFoot.
  ///
  /// In pt, this message translates to:
  /// **'Pé dominante'**
  String get showcaseFoot;

  /// No description provided for @showcaseFootNone.
  ///
  /// In pt, this message translates to:
  /// **'Não informar'**
  String get showcaseFootNone;

  /// No description provided for @showcaseLinks.
  ///
  /// In pt, this message translates to:
  /// **'Redes sociais'**
  String get showcaseLinks;

  /// No description provided for @showcaseLinkHint.
  ///
  /// In pt, this message translates to:
  /// **'Link do perfil (https://…)'**
  String get showcaseLinkHint;

  /// No description provided for @showcaseLinkInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Link inválido.'**
  String get showcaseLinkInvalid;

  /// No description provided for @showcaseCover.
  ///
  /// In pt, this message translates to:
  /// **'Capa'**
  String get showcaseCover;

  /// No description provided for @showcaseCoverHint.
  ///
  /// In pt, this message translates to:
  /// **'Foto larga que aparece no topo do seu perfil.'**
  String get showcaseCoverHint;

  /// No description provided for @showcaseCoverChange.
  ///
  /// In pt, this message translates to:
  /// **'Trocar'**
  String get showcaseCoverChange;

  /// No description provided for @showcaseCoverRemove.
  ///
  /// In pt, this message translates to:
  /// **'Remover'**
  String get showcaseCoverRemove;

  /// No description provided for @showcaseAddPhotos.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get showcaseAddPhotos;

  /// No description provided for @showcasePhotosFull.
  ///
  /// In pt, this message translates to:
  /// **'A galeria está cheia ({max} fotos).'**
  String showcasePhotosFull(int max);

  /// No description provided for @showcasePhotosAdded.
  ///
  /// In pt, this message translates to:
  /// **'{count} de {chosen} fotos entraram: a galeria encheu.'**
  String showcasePhotosAdded(int count, int chosen);

  /// No description provided for @showcaseCaption.
  ///
  /// In pt, this message translates to:
  /// **'Legenda'**
  String get showcaseCaption;

  /// No description provided for @showcaseRemove.
  ///
  /// In pt, this message translates to:
  /// **'Remover'**
  String get showcaseRemove;

  /// No description provided for @showcaseAddVideo.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar vídeo'**
  String get showcaseAddVideo;

  /// No description provided for @showcaseVideoLink.
  ///
  /// In pt, this message translates to:
  /// **'Link do vídeo'**
  String get showcaseVideoLink;

  /// No description provided for @showcaseVideoLinkHint.
  ///
  /// In pt, this message translates to:
  /// **'Instagram, YouTube ou TikTok'**
  String get showcaseVideoLinkHint;

  /// No description provided for @showcaseVideoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Título (opcional)'**
  String get showcaseVideoTitle;

  /// No description provided for @showcaseVideoInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Cole um link válido (https://…).'**
  String get showcaseVideoInvalid;

  /// No description provided for @showcaseTextTooLong.
  ///
  /// In pt, this message translates to:
  /// **'Texto muito longo.'**
  String get showcaseTextTooLong;

  /// No description provided for @showcaseVideosFull.
  ///
  /// In pt, this message translates to:
  /// **'Limite de {max} vídeos.'**
  String showcaseVideosFull(int max);

  /// No description provided for @showcaseTitlesHint.
  ///
  /// In pt, this message translates to:
  /// **'Títulos de fora do app. Aparecem com o selo \"Declarado\".'**
  String get showcaseTitlesHint;

  /// No description provided for @showcaseAddTitle.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar título'**
  String get showcaseAddTitle;

  /// No description provided for @showcaseTitleName.
  ///
  /// In pt, this message translates to:
  /// **'Título (ex.: Copa Verão)'**
  String get showcaseTitleName;

  /// No description provided for @showcaseTitleCompetition.
  ///
  /// In pt, this message translates to:
  /// **'Competição ou organização (opcional)'**
  String get showcaseTitleCompetition;

  /// No description provided for @showcaseTitleYear.
  ///
  /// In pt, this message translates to:
  /// **'Ano'**
  String get showcaseTitleYear;

  /// No description provided for @showcaseTitlePlacement.
  ///
  /// In pt, this message translates to:
  /// **'Conquista'**
  String get showcaseTitlePlacement;

  /// No description provided for @showcaseTitleMissing.
  ///
  /// In pt, this message translates to:
  /// **'Informe o título.'**
  String get showcaseTitleMissing;

  /// No description provided for @showcaseTitleYearInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Ano inválido.'**
  String get showcaseTitleYearInvalid;

  /// No description provided for @showcaseTitlesFull.
  ///
  /// In pt, this message translates to:
  /// **'Limite de {max} títulos.'**
  String showcaseTitlesFull(int max);

  /// No description provided for @showcaseSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar vitrine'**
  String get showcaseSave;

  /// No description provided for @showcaseSaved.
  ///
  /// In pt, this message translates to:
  /// **'Vitrine salva!'**
  String get showcaseSaved;

  /// No description provided for @showcaseFixErrors.
  ///
  /// In pt, this message translates to:
  /// **'Corrija os campos marcados antes de salvar.'**
  String get showcaseFixErrors;

  /// No description provided for @showcaseDiscardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair sem salvar?'**
  String get showcaseDiscardTitle;

  /// No description provided for @showcaseDiscardBody.
  ///
  /// In pt, this message translates to:
  /// **'As mudanças da vitrine serão perdidas.'**
  String get showcaseDiscardBody;

  /// No description provided for @showcaseDiscard.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get showcaseDiscard;

  /// No description provided for @tourShowcaseTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua vitrine'**
  String get tourShowcaseTitle;

  /// No description provided for @tourShowcaseBody.
  ///
  /// In pt, this message translates to:
  /// **'Monte sua vitrine: apresentação, fotos, vídeos dos seus lances e títulos de fora do app.'**
  String get tourShowcaseBody;

  /// No description provided for @homeTabProfile.
  ///
  /// In pt, this message translates to:
  /// **'Perfil'**
  String get homeTabProfile;

  /// No description provided for @profileTabShowcaseTitle.
  ///
  /// In pt, this message translates to:
  /// **'Monte sua vitrine de atleta'**
  String get profileTabShowcaseTitle;

  /// No description provided for @profileTabShowcaseBody.
  ///
  /// In pt, this message translates to:
  /// **'Joga bola? Peça para entrar no elenco do seu time e ganhe um perfil de atleta com fotos, vídeos dos seus lances, títulos e números.'**
  String get profileTabShowcaseBody;

  /// No description provided for @profileTabShowcaseCta.
  ///
  /// In pt, this message translates to:
  /// **'Sou jogador'**
  String get profileTabShowcaseCta;

  /// No description provided for @profileTabRequestPending.
  ///
  /// In pt, this message translates to:
  /// **'Pedido em análise'**
  String get profileTabRequestPending;

  /// No description provided for @profileTabRequestView.
  ///
  /// In pt, this message translates to:
  /// **'Ver meu pedido'**
  String get profileTabRequestView;

  /// No description provided for @profileTabRequestRejected.
  ///
  /// In pt, this message translates to:
  /// **'Pedido não aprovado'**
  String get profileTabRequestRejected;

  /// No description provided for @profileTabRequestAgain.
  ///
  /// In pt, this message translates to:
  /// **'Pedir de novo'**
  String get profileTabRequestAgain;

  /// No description provided for @profileTabGuestTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu perfil no Arena'**
  String get profileTabGuestTitle;

  /// No description provided for @profileTabGuestBody.
  ///
  /// In pt, this message translates to:
  /// **'Entre para ter a sua vitrine de atleta, a carteirinha de torcedor, as conquistas e o bolão.'**
  String get profileTabGuestBody;

  /// No description provided for @profileTabGuestCta.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get profileTabGuestCta;

  /// No description provided for @profileTabShortcuts.
  ///
  /// In pt, this message translates to:
  /// **'Atalhos'**
  String get profileTabShortcuts;

  /// No description provided for @profileTabAccount.
  ///
  /// In pt, this message translates to:
  /// **'Minha conta'**
  String get profileTabAccount;

  /// No description provided for @tourProfileTabTitle.
  ///
  /// In pt, this message translates to:
  /// **'Novo: seu perfil'**
  String get tourProfileTabTitle;

  /// No description provided for @tourProfileTabBody.
  ///
  /// In pt, this message translates to:
  /// **'Sua vitrine de atleta, títulos e números num toque. Ainda não é atleta? Veja como montar a sua.'**
  String get tourProfileTabBody;

  /// No description provided for @homeTabChampionshipsShort.
  ///
  /// In pt, this message translates to:
  /// **'Torneios'**
  String get homeTabChampionshipsShort;

  /// No description provided for @showcaseEditIntro.
  ///
  /// In pt, this message translates to:
  /// **'Mostre quem você é: apresentação, fotos, vídeos dos seus lances e títulos de fora do app.'**
  String get showcaseEditIntro;

  /// No description provided for @showcaseCoverAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar capa'**
  String get showcaseCoverAdd;

  /// No description provided for @showcaseHeightUnit.
  ///
  /// In pt, this message translates to:
  /// **'cm'**
  String get showcaseHeightUnit;

  /// No description provided for @showcasePhotos.
  ///
  /// In pt, this message translates to:
  /// **'Fotos'**
  String get showcasePhotos;

  /// No description provided for @showcasePhotosHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque numa foto para escrever a legenda.'**
  String get showcasePhotosHint;

  /// No description provided for @showcaseVideosSection.
  ///
  /// In pt, this message translates to:
  /// **'Vídeos'**
  String get showcaseVideosSection;

  /// No description provided for @showcaseVideosEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum vídeo ainda. Cole o link de um lance seu no Instagram, YouTube ou TikTok.'**
  String get showcaseVideosEmpty;

  /// No description provided for @showcaseTitlesSection.
  ///
  /// In pt, this message translates to:
  /// **'Títulos declarados'**
  String get showcaseTitlesSection;

  /// No description provided for @showcaseTitlesEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum título declarado ainda.'**
  String get showcaseTitlesEmpty;

  /// No description provided for @freeKickTitle.
  ///
  /// In pt, this message translates to:
  /// **'Desafio de Falta'**
  String get freeKickTitle;

  /// No description provided for @freeKickSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Passe a bola por cima da barreira e vença o goleiro. A cada 3 gols, uma fase mais difícil.'**
  String get freeKickSubtitle;

  /// No description provided for @freeKickPlay.
  ///
  /// In pt, this message translates to:
  /// **'Jogar'**
  String get freeKickPlay;

  /// No description provided for @freeKickHowTo.
  ///
  /// In pt, this message translates to:
  /// **'Como jogar'**
  String get freeKickHowTo;

  /// No description provided for @freeKickBest.
  ///
  /// In pt, this message translates to:
  /// **'Recorde'**
  String get freeKickBest;

  /// No description provided for @freeKickBestLevel.
  ///
  /// In pt, this message translates to:
  /// **'Maior fase'**
  String get freeKickBestLevel;

  /// No description provided for @freeKickGoals.
  ///
  /// In pt, this message translates to:
  /// **'Gols'**
  String get freeKickGoals;

  /// No description provided for @freeKickHowStep1Title.
  ///
  /// In pt, this message translates to:
  /// **'Toque na bola e puxe para trás'**
  String get freeKickHowStep1Title;

  /// No description provided for @freeKickHowStep1Body.
  ///
  /// In pt, this message translates to:
  /// **'Como um estilingue: quanto mais longe puxar, mais forte e mais alto sai o chute.'**
  String get freeKickHowStep1Body;

  /// No description provided for @freeKickHowStep2Title.
  ///
  /// In pt, this message translates to:
  /// **'Mire puxando para o lado'**
  String get freeKickHowStep2Title;

  /// No description provided for @freeKickHowStep2Body.
  ///
  /// In pt, this message translates to:
  /// **'A bola vai para o lado contrário do puxão. Puxe para a esquerda para chutar à direita.'**
  String get freeKickHowStep2Body;

  /// No description provided for @freeKickHowStep3Title.
  ///
  /// In pt, this message translates to:
  /// **'Faça a curva'**
  String get freeKickHowStep3Title;

  /// No description provided for @freeKickHowStep3Body.
  ///
  /// In pt, this message translates to:
  /// **'Puxe desenhando um arco com o dedo: a bola faz curva e engana o goleiro.'**
  String get freeKickHowStep3Body;

  /// No description provided for @freeKickLevel.
  ///
  /// In pt, this message translates to:
  /// **'FASE {level}'**
  String freeKickLevel(int level);

  /// No description provided for @freeKickDistance.
  ///
  /// In pt, this message translates to:
  /// **'{meters} m do gol'**
  String freeKickDistance(int meters);

  /// No description provided for @freeKickWind.
  ///
  /// In pt, this message translates to:
  /// **'Vento {kmh} km/h'**
  String freeKickWind(int kmh);

  /// No description provided for @freeKickHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque na bola e puxe para trás'**
  String get freeKickHint;

  /// No description provided for @freeKickResultGoal.
  ///
  /// In pt, this message translates to:
  /// **'GOLAÇO!'**
  String get freeKickResultGoal;

  /// No description provided for @freeKickResultTarget.
  ///
  /// In pt, this message translates to:
  /// **'NO ÂNGULO!'**
  String get freeKickResultTarget;

  /// No description provided for @freeKickResultWoodworkGoal.
  ///
  /// In pt, this message translates to:
  /// **'NA TRAVE E ENTROU!'**
  String get freeKickResultWoodworkGoal;

  /// No description provided for @freeKickResultSaved.
  ///
  /// In pt, this message translates to:
  /// **'DEFENDEU!'**
  String get freeKickResultSaved;

  /// No description provided for @freeKickResultWall.
  ///
  /// In pt, this message translates to:
  /// **'NA BARREIRA!'**
  String get freeKickResultWall;

  /// No description provided for @freeKickResultPost.
  ///
  /// In pt, this message translates to:
  /// **'NA TRAVE!'**
  String get freeKickResultPost;

  /// No description provided for @freeKickResultWide.
  ///
  /// In pt, this message translates to:
  /// **'PRA FORA!'**
  String get freeKickResultWide;

  /// No description provided for @freeKickResultOver.
  ///
  /// In pt, this message translates to:
  /// **'POR CIMA!'**
  String get freeKickResultOver;

  /// No description provided for @freeKickResultShort.
  ///
  /// In pt, this message translates to:
  /// **'FRACO DEMAIS!'**
  String get freeKickResultShort;

  /// No description provided for @freeKickBonusTarget.
  ///
  /// In pt, this message translates to:
  /// **'No alvo'**
  String get freeKickBonusTarget;

  /// No description provided for @freeKickBonusCorner.
  ///
  /// In pt, this message translates to:
  /// **'Na gaveta'**
  String get freeKickBonusCorner;

  /// No description provided for @freeKickBonusCurve.
  ///
  /// In pt, this message translates to:
  /// **'Curva'**
  String get freeKickBonusCurve;

  /// No description provided for @freeKickBonusNoChance.
  ///
  /// In pt, this message translates to:
  /// **'Sem chance'**
  String get freeKickBonusNoChance;

  /// No description provided for @freeKickLevelUp.
  ///
  /// In pt, this message translates to:
  /// **'SUBIU DE FASE!'**
  String get freeKickLevelUp;

  /// No description provided for @freeKickPausedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Jogo pausado'**
  String get freeKickPausedTitle;

  /// No description provided for @freeKickPausedBody.
  ///
  /// In pt, this message translates to:
  /// **'Se sair agora, a partida termina e os pontos contam para o recorde.'**
  String get freeKickPausedBody;

  /// No description provided for @freeKickExit.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get freeKickExit;

  /// No description provided for @freeKickContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get freeKickContinue;

  /// No description provided for @freeKickPause.
  ///
  /// In pt, this message translates to:
  /// **'Pausar'**
  String get freeKickPause;

  /// No description provided for @freeKickOverTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fim de jogo'**
  String get freeKickOverTitle;

  /// No description provided for @freeKickNewRecord.
  ///
  /// In pt, this message translates to:
  /// **'Novo recorde!'**
  String get freeKickNewRecord;

  /// No description provided for @freeKickPoints.
  ///
  /// In pt, this message translates to:
  /// **'Pontos'**
  String get freeKickPoints;

  /// No description provided for @freeKickReachedLevel.
  ///
  /// In pt, this message translates to:
  /// **'Fase'**
  String get freeKickReachedLevel;

  /// No description provided for @freeKickPlayAgain.
  ///
  /// In pt, this message translates to:
  /// **'Jogar de novo'**
  String get freeKickPlayAgain;

  /// No description provided for @freeKickShare.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get freeKickShare;

  /// No description provided for @freeKickShareText.
  ///
  /// In pt, this message translates to:
  /// **'⚽ Fiz {points} pontos no Desafio de Falta do Arena Football (fase {level}, {goals} gols). Duvido você bater! {link}'**
  String freeKickShareText(int points, int level, int goals, String link);

  /// No description provided for @freeKickBestLabel.
  ///
  /// In pt, this message translates to:
  /// **'Recorde: {points}'**
  String freeKickBestLabel(int points);

  /// No description provided for @tourFreeKickPlayTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bora bater falta!'**
  String get tourFreeKickPlayTitle;

  /// No description provided for @tourFreeKickPlayBody.
  ///
  /// In pt, this message translates to:
  /// **'Cada partida tem 3 vidas. Seu recorde fica guardado aqui.'**
  String get tourFreeKickPlayBody;

  /// No description provided for @tourFreeKickHowTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aprenda o chute'**
  String get tourFreeKickHowTitle;

  /// No description provided for @tourFreeKickHowBody.
  ///
  /// In pt, this message translates to:
  /// **'Veja como dar força, mirar e fazer a curva.'**
  String get tourFreeKickHowBody;

  /// Selo do replay em câmera lenta do Desafio de Falta
  ///
  /// In pt, this message translates to:
  /// **'REPLAY'**
  String get freeKickReplay;

  /// Dica para pular o replay
  ///
  /// In pt, this message translates to:
  /// **'Toque para pular'**
  String get freeKickReplaySkip;

  /// No description provided for @freeKickExtraLifeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Comece com 4 vidas'**
  String get freeKickExtraLifeTitle;

  /// No description provided for @freeKickExtraLifeBody.
  ///
  /// In pt, this message translates to:
  /// **'Assista a um vídeo e ganhe um coração a mais nesta partida.'**
  String get freeKickExtraLifeBody;

  /// No description provided for @freeKickExtraLifeWatch.
  ///
  /// In pt, this message translates to:
  /// **'Assistir vídeo · +1 vida'**
  String get freeKickExtraLifeWatch;

  /// No description provided for @freeKickExtraLifeSkip.
  ///
  /// In pt, this message translates to:
  /// **'Jogar sem'**
  String get freeKickExtraLifeSkip;

  /// No description provided for @freeKickExtraLifeEarned.
  ///
  /// In pt, this message translates to:
  /// **'+1 vida! Boa sorte nas cobranças.'**
  String get freeKickExtraLifeEarned;

  /// No description provided for @freeKickExtraLifeDismissed.
  ///
  /// In pt, this message translates to:
  /// **'Assista até o fim para ganhar a vida.'**
  String get freeKickExtraLifeDismissed;

  /// No description provided for @freeKickExtraLifeUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Vídeo indisponível agora. Bom jogo!'**
  String get freeKickExtraLifeUnavailable;

  /// No description provided for @adsSettingsVideoFreeKick.
  ///
  /// In pt, this message translates to:
  /// **'Vídeo dá vida no Desafio de Falta'**
  String get adsSettingsVideoFreeKick;

  /// No description provided for @adsSettingsVideoFreeKickHint.
  ///
  /// In pt, this message translates to:
  /// **'Antes do 1º chute (+1 vida) e no fim de jogo (continuar da fase). O prêmio fica só no aparelho.'**
  String get adsSettingsVideoFreeKickHint;

  /// No description provided for @freeKickContinueTitle.
  ///
  /// In pt, this message translates to:
  /// **'Segunda chance'**
  String get freeKickContinueTitle;

  /// No description provided for @freeKickContinueBody.
  ///
  /// In pt, this message translates to:
  /// **'Assista a um vídeo e volte com 3 vidas e os seus pontos.'**
  String get freeKickContinueBody;

  /// No description provided for @freeKickContinueWatch.
  ///
  /// In pt, this message translates to:
  /// **'Continuar da fase {level}'**
  String freeKickContinueWatch(int level);

  /// No description provided for @freeKickContinueStarted.
  ///
  /// In pt, this message translates to:
  /// **'Continuando da fase {level}. Bora!'**
  String freeKickContinueStarted(int level);

  /// No description provided for @freeKickContinueDismissed.
  ///
  /// In pt, this message translates to:
  /// **'Assista até o fim para continuar.'**
  String get freeKickContinueDismissed;

  /// No description provided for @freeKickResultLife.
  ///
  /// In pt, this message translates to:
  /// **'VIDA DE VOLTA!'**
  String get freeKickResultLife;

  /// No description provided for @freeKickBonusLife.
  ///
  /// In pt, this message translates to:
  /// **'+1 vida'**
  String get freeKickBonusLife;

  /// No description provided for @freeKickNewVenue.
  ///
  /// In pt, this message translates to:
  /// **'Novo cenário: {name}'**
  String freeKickNewVenue(String name);

  /// No description provided for @freeKickVenueSunset.
  ///
  /// In pt, this message translates to:
  /// **'Fim de tarde'**
  String get freeKickVenueSunset;

  /// No description provided for @freeKickVenueNight.
  ///
  /// In pt, this message translates to:
  /// **'Noite de refletores'**
  String get freeKickVenueNight;

  /// No description provided for @freeKickVenueRain.
  ///
  /// In pt, this message translates to:
  /// **'Chuva'**
  String get freeKickVenueRain;

  /// No description provided for @freeKickVenueDirt.
  ///
  /// In pt, this message translates to:
  /// **'Terrão'**
  String get freeKickVenueDirt;

  /// No description provided for @freeKickVenueDirtMud.
  ///
  /// In pt, this message translates to:
  /// **'Terrão com lama'**
  String get freeKickVenueDirtMud;

  /// No description provided for @freeKickVenueDirtRain.
  ///
  /// In pt, this message translates to:
  /// **'Terrão com chuva'**
  String get freeKickVenueDirtRain;

  /// No description provided for @freeKickVenueMud.
  ///
  /// In pt, this message translates to:
  /// **'Gramado com lama'**
  String get freeKickVenueMud;

  /// No description provided for @freeKickVenueSnow.
  ///
  /// In pt, this message translates to:
  /// **'Neve'**
  String get freeKickVenueSnow;

  /// No description provided for @freeKickVenueFinal.
  ///
  /// In pt, this message translates to:
  /// **'Grande final'**
  String get freeKickVenueFinal;

  /// No description provided for @freeKickPromoMenu.
  ///
  /// In pt, this message translates to:
  /// **'Desafio de Falta'**
  String get freeKickPromoMenu;

  /// No description provided for @freeKickPromoBadge.
  ///
  /// In pt, this message translates to:
  /// **'MINI GAME'**
  String get freeKickPromoBadge;

  /// No description provided for @freeKickPromoDefaultTitle.
  ///
  /// In pt, this message translates to:
  /// **'Desafio de Falta'**
  String get freeKickPromoDefaultTitle;

  /// No description provided for @freeKickPromoDefaultText.
  ///
  /// In pt, this message translates to:
  /// **'Passe da barreira, acerte o ângulo e bata o seu recorde!'**
  String get freeKickPromoDefaultText;

  /// No description provided for @freeKickPromoRecord.
  ///
  /// In pt, this message translates to:
  /// **'Seu recorde: {points} pts'**
  String freeKickPromoRecord(int points);

  /// No description provided for @freeKickPromoNoRecord.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não jogou'**
  String get freeKickPromoNoRecord;

  /// No description provided for @freeKickPromoPlay.
  ///
  /// In pt, this message translates to:
  /// **'Jogar agora'**
  String get freeKickPromoPlay;

  /// No description provided for @freeKickPromoFormTitle.
  ///
  /// In pt, this message translates to:
  /// **'Card do Desafio de Falta'**
  String get freeKickPromoFormTitle;

  /// No description provided for @freeKickPromoPreview.
  ///
  /// In pt, this message translates to:
  /// **'Prévia'**
  String get freeKickPromoPreview;

  /// No description provided for @freeKickPromoTextSection.
  ///
  /// In pt, this message translates to:
  /// **'Texto do card'**
  String get freeKickPromoTextSection;

  /// No description provided for @freeKickPromoTitleLabel.
  ///
  /// In pt, this message translates to:
  /// **'Título'**
  String get freeKickPromoTitleLabel;

  /// No description provided for @freeKickPromoTextLabel.
  ///
  /// In pt, this message translates to:
  /// **'Frase'**
  String get freeKickPromoTextLabel;

  /// No description provided for @freeKickPromoNotice.
  ///
  /// In pt, this message translates to:
  /// **'Aparece no feed de todas as regiões e envia uma notificação para todos. O toque leva ao jogo.'**
  String get freeKickPromoNotice;

  /// No description provided for @freeKickPromoNoticeEdit.
  ///
  /// In pt, this message translates to:
  /// **'Salvar atualiza o card em todas as regiões, sem nova notificação.'**
  String get freeKickPromoNoticeEdit;

  /// No description provided for @freeKickPromoPublish.
  ///
  /// In pt, this message translates to:
  /// **'Publicar'**
  String get freeKickPromoPublish;

  /// No description provided for @freeKickPromoSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get freeKickPromoSave;

  /// No description provided for @freeKickPromoPublished.
  ///
  /// In pt, this message translates to:
  /// **'Card publicado no feed'**
  String get freeKickPromoPublished;

  /// No description provided for @freeKickPromoSaved.
  ///
  /// In pt, this message translates to:
  /// **'Card atualizado'**
  String get freeKickPromoSaved;

  /// No description provided for @freeKickPromoTitleError.
  ///
  /// In pt, this message translates to:
  /// **'Escreva um título de até 60 caracteres'**
  String get freeKickPromoTitleError;

  /// No description provided for @freeKickPromoTextError.
  ///
  /// In pt, this message translates to:
  /// **'A frase pode ter até 140 caracteres'**
  String get freeKickPromoTextError;

  /// No description provided for @freeKickPromoBestLevel.
  ///
  /// In pt, this message translates to:
  /// **'Chegou à fase {level}'**
  String freeKickPromoBestLevel(int level);

  /// No description provided for @freeKickSkipLevel.
  ///
  /// In pt, this message translates to:
  /// **'Fase +1'**
  String get freeKickSkipLevel;

  /// No description provided for @freeKickClipSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar lance'**
  String get freeKickClipSave;

  /// No description provided for @freeKickClipSavedShort.
  ///
  /// In pt, this message translates to:
  /// **'Salvo'**
  String get freeKickClipSavedShort;

  /// No description provided for @freeKickClipSaved.
  ///
  /// In pt, this message translates to:
  /// **'Lance salvo em Meus lances!'**
  String get freeKickClipSaved;

  /// No description provided for @freeKickClipSaveFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar o lance.'**
  String get freeKickClipSaveFailed;

  /// No description provided for @freeKickClipCaption.
  ///
  /// In pt, this message translates to:
  /// **'Fase {level} · {points} pts · {date}'**
  String freeKickClipCaption(int level, int points, String date);

  /// No description provided for @freeKickClipsFullTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seus espaços estão cheios'**
  String get freeKickClipsFullTitle;

  /// No description provided for @freeKickClipsFullBody.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um lance para dar lugar a este golaço.'**
  String get freeKickClipsFullBody;

  /// No description provided for @freeKickClipsFullBodyUnlock.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um lance para dar lugar a este golaço, ou libere mais espaços assistindo vídeos em Meus lances.'**
  String get freeKickClipsFullBodyUnlock;

  /// No description provided for @freeKickClipReplace.
  ///
  /// In pt, this message translates to:
  /// **'Substituir'**
  String get freeKickClipReplace;

  /// No description provided for @freeKickClipReplaceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Substituir o lance?'**
  String get freeKickClipReplaceTitle;

  /// No description provided for @freeKickClipReplaceBody.
  ///
  /// In pt, this message translates to:
  /// **'O lance \"{caption}\" será apagado e o novo gol fica no lugar.'**
  String freeKickClipReplaceBody(String caption);

  /// No description provided for @freeKickClipKeep.
  ///
  /// In pt, this message translates to:
  /// **'Não salvar'**
  String get freeKickClipKeep;

  /// No description provided for @freeKickClipsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Meus lances'**
  String get freeKickClipsTitle;

  /// No description provided for @freeKickClipsOpen.
  ///
  /// In pt, this message translates to:
  /// **'Meus lances ({count}/{capacity})'**
  String freeKickClipsOpen(int count, int capacity);

  /// No description provided for @freeKickClipsCount.
  ///
  /// In pt, this message translates to:
  /// **'{count} de {capacity} espaços usados'**
  String freeKickClipsCount(int count, int capacity);

  /// No description provided for @freeKickClipsHint.
  ///
  /// In pt, this message translates to:
  /// **'Faça um gol e toque em \"Salvar lance\" durante o replay para guardá-lo aqui.'**
  String get freeKickClipsHint;

  /// No description provided for @freeKickClipEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Espaço livre'**
  String get freeKickClipEmpty;

  /// No description provided for @freeKickClipEmptyHint.
  ///
  /// In pt, this message translates to:
  /// **'Faça um gol e salve o replay.'**
  String get freeKickClipEmptyHint;

  /// No description provided for @freeKickClipLocked.
  ///
  /// In pt, this message translates to:
  /// **'Espaço extra'**
  String get freeKickClipLocked;

  /// No description provided for @freeKickClipLockedVideos.
  ///
  /// In pt, this message translates to:
  /// **'Assista {required} vídeos para liberar · {videos}/{required}'**
  String freeKickClipLockedVideos(int required, int videos);

  /// No description provided for @freeKickClipLockedNext.
  ///
  /// In pt, this message translates to:
  /// **'Libere o espaço anterior primeiro.'**
  String get freeKickClipLockedNext;

  /// No description provided for @freeKickClipLockedNoAds.
  ///
  /// In pt, this message translates to:
  /// **'Indisponível no momento.'**
  String get freeKickClipLockedNoAds;

  /// No description provided for @freeKickClipUnlock.
  ///
  /// In pt, this message translates to:
  /// **'Assistir vídeo'**
  String get freeKickClipUnlock;

  /// No description provided for @freeKickClipSlotUnlocked.
  ///
  /// In pt, this message translates to:
  /// **'Novo espaço liberado!'**
  String get freeKickClipSlotUnlocked;

  /// No description provided for @freeKickClipVideoProgress.
  ///
  /// In pt, this message translates to:
  /// **'Vídeo {videos} de {required} assistido.'**
  String freeKickClipVideoProgress(int videos, int required);

  /// No description provided for @freeKickClipVideoDismissed.
  ///
  /// In pt, this message translates to:
  /// **'Assista o vídeo até o fim para contar.'**
  String get freeKickClipVideoDismissed;

  /// No description provided for @freeKickClipDelete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir lance'**
  String get freeKickClipDelete;

  /// No description provided for @freeKickClipDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir o lance?'**
  String get freeKickClipDeleteTitle;

  /// No description provided for @freeKickClipDeleteBody.
  ///
  /// In pt, this message translates to:
  /// **'\"{caption}\" será apagado deste aparelho.'**
  String freeKickClipDeleteBody(String caption);

  /// No description provided for @freeKickClipAgain.
  ///
  /// In pt, this message translates to:
  /// **'Assistir de novo'**
  String get freeKickClipAgain;

  /// No description provided for @freeKickClipClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get freeKickClipClose;

  /// No description provided for @adsSettingsFreeKickSlotVideos.
  ///
  /// In pt, this message translates to:
  /// **'Vídeos para liberar um espaço de lance: {count}'**
  String adsSettingsFreeKickSlotVideos(int count);

  /// No description provided for @freeKickCheckpointTitle.
  ///
  /// In pt, this message translates to:
  /// **'Salvar progresso'**
  String get freeKickCheckpointTitle;

  /// No description provided for @freeKickCheckpointBody.
  ///
  /// In pt, this message translates to:
  /// **'Assista a um vídeo e, nas próximas partidas, comece daqui (fase {level}).'**
  String freeKickCheckpointBody(int level);

  /// No description provided for @freeKickCheckpointWatch.
  ///
  /// In pt, this message translates to:
  /// **'Assistir vídeo e salvar'**
  String get freeKickCheckpointWatch;

  /// No description provided for @freeKickCheckpointSkip.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get freeKickCheckpointSkip;

  /// No description provided for @freeKickCheckpointSaved.
  ///
  /// In pt, this message translates to:
  /// **'Progresso salvo! Nas próximas partidas você pode começar da fase {level}.'**
  String freeKickCheckpointSaved(int level);

  /// No description provided for @freeKickCheckpointDismissed.
  ///
  /// In pt, this message translates to:
  /// **'Assista até o fim para salvar o progresso.'**
  String get freeKickCheckpointDismissed;

  /// No description provided for @freeKickCheckpointUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Vídeo indisponível agora. Siga jogando!'**
  String get freeKickCheckpointUnavailable;

  /// No description provided for @freeKickCheckpointLine.
  ///
  /// In pt, this message translates to:
  /// **'Ponto salvo: {venue} · fase {level}'**
  String freeKickCheckpointLine(String venue, int level);

  /// No description provided for @freeKickStartTitle.
  ///
  /// In pt, this message translates to:
  /// **'Onde começar?'**
  String get freeKickStartTitle;

  /// No description provided for @freeKickStartBody.
  ///
  /// In pt, this message translates to:
  /// **'Você tem um ponto salvo. Começando dele, a partida vale do zero: 0 pontos e 3 vidas.'**
  String get freeKickStartBody;

  /// No description provided for @freeKickStartCheckpoint.
  ///
  /// In pt, this message translates to:
  /// **'Continuar da fase {level} · {venue}'**
  String freeKickStartCheckpoint(String venue, int level);

  /// No description provided for @freeKickStartFresh.
  ///
  /// In pt, this message translates to:
  /// **'Começar do início'**
  String get freeKickStartFresh;

  /// No description provided for @freeKickPowerButton.
  ///
  /// In pt, this message translates to:
  /// **'Tirar barreira'**
  String get freeKickPowerButton;

  /// No description provided for @freeKickPowerUse.
  ///
  /// In pt, this message translates to:
  /// **'Usar poder: tirar a barreira'**
  String get freeKickPowerUse;

  /// No description provided for @freeKickPowerActive.
  ///
  /// In pt, this message translates to:
  /// **'Tiro livre'**
  String get freeKickPowerActive;

  /// No description provided for @freeKickPowerEarned.
  ///
  /// In pt, this message translates to:
  /// **'+1 poder: sem barreira'**
  String get freeKickPowerEarned;

  /// No description provided for @freeKickHowPower.
  ///
  /// In pt, this message translates to:
  /// **'Raio no alvo: faça o gol pelo alvo dourado com o raio dentro e ganhe um poder (até 2). Antes de chutar, toque em \"Tirar barreira\" para bater um tiro livre só contra o goleiro.'**
  String get freeKickHowPower;

  /// No description provided for @freeKickLowShot.
  ///
  /// In pt, this message translates to:
  /// **'RASTEIRA'**
  String get freeKickLowShot;

  /// No description provided for @freeKickHowStep4Title.
  ///
  /// In pt, this message translates to:
  /// **'Falta rasteira'**
  String get freeKickHowStep4Title;

  /// No description provided for @freeKickHowStep4Body.
  ///
  /// In pt, this message translates to:
  /// **'Deslize da bola em direção ao gol: ela sai rente à grama e passa por baixo da barreira quando ela pula.'**
  String get freeKickHowStep4Body;

  /// No description provided for @freeKickRankingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ranking do Desafio'**
  String get freeKickRankingTitle;

  /// No description provided for @freeKickRankingOpen.
  ///
  /// In pt, this message translates to:
  /// **'Ranking'**
  String get freeKickRankingOpen;

  /// No description provided for @freeKickRankingAllApp.
  ///
  /// In pt, this message translates to:
  /// **'Todo o app'**
  String get freeKickRankingAllApp;

  /// No description provided for @freeKickRankingWeek.
  ///
  /// In pt, this message translates to:
  /// **'Semana'**
  String get freeKickRankingWeek;

  /// No description provided for @freeKickRankingAll.
  ///
  /// In pt, this message translates to:
  /// **'Geral'**
  String get freeKickRankingAll;

  /// No description provided for @freeKickRankingResetsDays.
  ///
  /// In pt, this message translates to:
  /// **'Zera segunda às 0h · faltam {days}d {hours}h'**
  String freeKickRankingResetsDays(int days, int hours);

  /// No description provided for @freeKickRankingResetsHours.
  ///
  /// In pt, this message translates to:
  /// **'Zera segunda às 0h · faltam {hours}h {minutes}min'**
  String freeKickRankingResetsHours(int hours, int minutes);

  /// No description provided for @freeKickRankingGuest.
  ///
  /// In pt, this message translates to:
  /// **'Entre na sua conta para aparecer no ranking.'**
  String get freeKickRankingGuest;

  /// No description provided for @freeKickRankingError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar o ranking. Puxe para tentar de novo.'**
  String get freeKickRankingError;

  /// No description provided for @freeKickRankingEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém pontuou ainda. Jogue e seja o primeiro!'**
  String get freeKickRankingEmpty;

  /// No description provided for @freeKickRankingYou.
  ///
  /// In pt, this message translates to:
  /// **'VOCÊ'**
  String get freeKickRankingYou;

  /// No description provided for @freeKickRankingLevel.
  ///
  /// In pt, this message translates to:
  /// **'fase {level}'**
  String freeKickRankingLevel(int level);

  /// No description provided for @freeKickRankingPoints.
  ///
  /// In pt, this message translates to:
  /// **'{points} pts'**
  String freeKickRankingPoints(int points);

  /// No description provided for @freeKickRankingMyPosition.
  ///
  /// In pt, this message translates to:
  /// **'Sua posição'**
  String get freeKickRankingMyPosition;

  /// No description provided for @freeKickRankingNotIn.
  ///
  /// In pt, this message translates to:
  /// **'Jogue uma partida e faça gol para entrar no ranking.'**
  String get freeKickRankingNotIn;

  /// No description provided for @freeKickRankingChase.
  ///
  /// In pt, this message translates to:
  /// **'Faltam {points} pts para passar {name}'**
  String freeKickRankingChase(int points, String name);

  /// No description provided for @freeKickRankingLeading.
  ///
  /// In pt, this message translates to:
  /// **'Você lidera o ranking!'**
  String get freeKickRankingLeading;

  /// No description provided for @freeKickOverRanking.
  ///
  /// In pt, this message translates to:
  /// **'Ver ranking'**
  String get freeKickOverRanking;

  /// No description provided for @tourFreeKickRankingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ranking'**
  String get tourFreeKickRankingTitle;

  /// No description provided for @tourFreeKickRankingBody.
  ///
  /// In pt, this message translates to:
  /// **'Compare sua pontuação com a de todo o app ou da sua região, na semana e no geral.'**
  String get tourFreeKickRankingBody;

  /// No description provided for @freeKickMoreSection.
  ///
  /// In pt, this message translates to:
  /// **'Mais do desafio'**
  String get freeKickMoreSection;

  /// No description provided for @freeKickRankingSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Semana e geral'**
  String get freeKickRankingSubtitle;

  /// No description provided for @freeKickClipsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'{count} de {capacity} espaços usados'**
  String freeKickClipsSubtitle(int count, int capacity);

  /// No description provided for @freeKickHowSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Força, mira, curva e falta rasteira'**
  String get freeKickHowSubtitle;

  /// No description provided for @freeKickClipsSaved.
  ///
  /// In pt, this message translates to:
  /// **'Lances salvos'**
  String get freeKickClipsSaved;

  /// No description provided for @freeKickClipsExtras.
  ///
  /// In pt, this message translates to:
  /// **'Espaços extras'**
  String get freeKickClipsExtras;

  /// No description provided for @freeKickClipLevelPill.
  ///
  /// In pt, this message translates to:
  /// **'FASE {level}'**
  String freeKickClipLevelPill(int level);

  /// No description provided for @freeKickClipVideoPill.
  ///
  /// In pt, this message translates to:
  /// **'Vídeo'**
  String get freeKickClipVideoPill;

  /// No description provided for @freeKickHowShotSection.
  ///
  /// In pt, this message translates to:
  /// **'O chute'**
  String get freeKickHowShotSection;

  /// No description provided for @freeKickHowScoreSection.
  ///
  /// In pt, this message translates to:
  /// **'Pontos e vidas'**
  String get freeKickHowScoreSection;

  /// No description provided for @freeKickHowTipTargetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Alvo dourado'**
  String get freeKickHowTipTargetTitle;

  /// No description provided for @freeKickHowTipTargetBody.
  ///
  /// In pt, this message translates to:
  /// **'+150 pontos e meia vida de volta.'**
  String get freeKickHowTipTargetBody;

  /// No description provided for @freeKickHowTipHeartTitle.
  ///
  /// In pt, this message translates to:
  /// **'Coração no alvo'**
  String get freeKickHowTipHeartTitle;

  /// No description provided for @freeKickHowTipHeartBody.
  ///
  /// In pt, this message translates to:
  /// **'Faça o gol pelo alvo e a vida volta inteira.'**
  String get freeKickHowTipHeartBody;

  /// No description provided for @freeKickHowTipStreakTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sequência'**
  String get freeKickHowTipStreakTitle;

  /// No description provided for @freeKickHowTipStreakBody.
  ///
  /// In pt, this message translates to:
  /// **'Gols seguidos multiplicam os pontos, até ×3.'**
  String get freeKickHowTipStreakBody;

  /// No description provided for @freeKickHowTipLivesTitle.
  ///
  /// In pt, this message translates to:
  /// **'3 vidas'**
  String get freeKickHowTipLivesTitle;

  /// No description provided for @freeKickHowTipLivesBody.
  ///
  /// In pt, this message translates to:
  /// **'Cada chute errado custa uma vida.'**
  String get freeKickHowTipLivesBody;

  /// No description provided for @freeKickHowTipVenueTitle.
  ///
  /// In pt, this message translates to:
  /// **'Novo cenário'**
  String get freeKickHowTipVenueTitle;

  /// No description provided for @freeKickHowTipVenueBody.
  ///
  /// In pt, this message translates to:
  /// **'O cenário muda a cada 2 fases.'**
  String get freeKickHowTipVenueBody;

  /// No description provided for @freeKickHowPowerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Poder: sem barreira'**
  String get freeKickHowPowerTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
