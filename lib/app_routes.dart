import 'package:flutter/material.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String loginPage = '/login_page';
  static const String registerUserPage = '/register_user_page';
  static const String chooseTeamPage = '/choose_team_page';
  static const String fanCardPage = '/fan_card_page';
  static const String profilePage = '/profile_page';
  static const String eventPollPage = '/event_poll_page';
  static const String eventPollFormPage = '/event_poll_form_page';
  static const String registrationPage = '/registration_page';
  static const String registrationFormPage = '/registration_form_page';
  static const String registrationEditorPage = '/registration_editor_page';
  static const String registrationAdminPage = '/registration_admin_page';
  static const String eventResultArtPage = '/event_result_art_page';
  static const String fantasyRoundArtPage = '/fantasy_round_art_page';
  static const String championArtPage = '/champion_art_page';
  static const String fantasyChampionArtPage = '/fantasy_champion_art_page';
  static const String voteCallArtPage = '/vote_call_art_page';
  static const String fantasyRankingArtPage = '/fantasy_ranking_art_page';
  static const String fantasyLineupArtPage = '/fantasy_lineup_art_page';
  static const String albumRankingArtPage = '/album_ranking_art_page';
  static const String albumPromoArtPage = '/album_promo_art_page';
  static const String standingsArtPage = '/standings_art_page';
  static const String statsArtPage = '/stats_art_page';
  static const String matchesArtPage = '/matches_art_page';
  static const String qrCodesPage = '/qr_codes_page';
  static const String nowPage = '/now_page';
  static const String home = '/home';

  // Resultados globais (web scraping)
  static const String globalResultsPage = '/global_results_page';

  // Notícias e destaques
  static const String newsDetailsPage = '/news_details_page';
  static const String highlightDetailsPage = '/highlight_details_page';

  // Times, jogadores e estatísticas
  static const String teamPlayersPage = '/team_players_page';
  static const String playerProfilePage = '/player_profile_page';

  /// "Editar vitrine" do atleta (argumento `ShowcaseEditArgs`).
  static const String athleteShowcaseEditPage = '/athlete_showcase_edit_page';
  static const String statsRankingPage = '/stats_ranking_page';
  static const String playerRequestPage = '/player_request_page';
  static const String teamRequestPage = '/team_request_page';
  static const String partnerRequestPage = '/partner_request_page';

  // Partidas, campeonatos e votação
  static const String matchesPage = '/matches_page';
  static const String matchDetailsPage = '/match_details_page';
  static const String votingRulesPage = '/voting_rules_page';
  static const String achievementsPage = '/achievements_page';
  static const String manageAchievementsPage = '/manage_achievements_page';
  static const String achievementFormPage = '/achievement_form_page';
  static const String championshipDetailsPage = '/championship_details_page';
  static const String groupsPage = '/groups_page';
  static const String standingsPage = '/standings_page';
  static const String voteBestPlayerPage = '/vote_best_player_page';
  static const String electedPlayerPage = '/elected_player_page';

  // Cadastros do admin
  static const String registerHighlightPage = '/register_highlight_page';
  static const String registerPlayerPage = '/register_player_page';
  static const String registerMatchPage = '/register_match_page';
  static const String registerNewsPage = '/register_news_page';
  static const String registerTeamPage = '/register_team_page';
  static const String editTeamPage = '/edit_team_page';
  static const String publishAdPage = '/publish_ad_page';
  static const String manageHighlightsPage = '/manage_highlights_page';
  static const String manageRegionsPage = '/manage_regions_page';
  static const String notificationsPanelPage = '/notifications_panel_page';
  static const String goalNotificationPage = '/goal_notification_page';
  static const String playerRequestsPanelPage = '/player_requests_panel_page';
  static const String teamRequestsPanelPage = '/team_requests_panel_page';
  static const String partnerRequestsPanelPage = '/partner_requests_panel_page';
  static const String recompressImagesPage = '/recompress_images_page';
  static const String albumPage = '/album_page';
  static const String albumArchivePage = '/album_archive_page';
  static const String albumPagesPage = '/album_pages_page';
  static const String matchReportPage = '/match_report_page';
  static const String stickerDetailPage = '/sticker_detail_page';
  static const String manageAlbumPage = '/manage_album_page';
  static const String manageChampionshipsPage = '/manage_championships_page';
  static const String championshipFormPage = '/championship_form_page';
  static const String seasonsPanelPage = '/seasons_panel_page';
  static const String adminPanelPage = '/admin_panel_page';
  static const String settingsPage = '/settings_page';
  static const String fanRankingPage = '/fan_ranking_page';
  static const String freeKickPage = '/free_kick_page';
  static const String freeKickGamePage = '/free_kick_game_page';
  static const String freeKickPromoFormPage = '/free_kick_promo_form_page';
  static const String freeKickClipsPage = '/free_kick_clips_page';
  static const String freeKickClipPlayerPage = '/free_kick_clip_player_page';
  static const String freeKickRankingPage = '/free_kick_ranking_page';
  static const String referralPage = '/referral_page';
  static const String referralSettingsPage = '/referral_settings_page';
  static const String appVersionSettingsPage = '/app_version_settings_page';
  static const String matchSettingsPage = '/match_settings_page';
  static const String adsSettingsPage = '/ads_settings_page';
  static const String highlightSettingsPage = '/highlight_settings_page';
  static const String scoringSettingsPage = '/scoring_settings_page';
  static const String fantasySettingsPage = '/fantasy_settings_page';
  static const String fantasyLineupPage = '/fantasy_lineup_page';
  static const String fantasyRankingPage = '/fantasy_ranking_page';
  static const String fantasyAdminPage = '/fantasy_admin_page';
  static const String fantasyHomePage = '/fantasy_home_page';
  static const String fantasyRulesPage = '/fantasy_rules_page';
  static const String organizerRequestPage = '/organizer_request_page';
  static const String organizerRequestsPanelPage = '/organizer_requests_panel_page';
  static const String organizerGroupsPage = '/organizer_groups_page';
  static const String shareArtPage = '/share_art_page';
  static const String playerArtPage = '/player_art_page';
  static const String playerMatchArtPage = '/player_match_art_page';
  static const String titleArtPage = '/title_art_page';
  static const String predictionRankingPage = '/prediction_ranking_page';
}

class AppSession {
  /// Navigator do MaterialApp, para quem precisa navegar de fora da árvore
  /// de widgets.
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
}
