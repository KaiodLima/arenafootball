import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_clips.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_clips_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_ranking_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_game_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_clip_player_page.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_clips_page.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_ranking_page.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_home_cubit.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_promo.dart';
import 'package:arena_soccer/features/free_kick/presentation/bloc/free_kick_promo_form_cubit.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_promo_form_page.dart';
import 'package:arena_soccer/features/free_kick/presentation/free_kick_theme.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_game_page.dart';
import 'package:arena_soccer/features/free_kick/presentation/page/free_kick_home_page.dart';
import 'package:arena_soccer/features/registrations/domain/registration_entry.dart';
import 'package:arena_soccer/features/registrations/presentation/bloc/registration_admin_cubit.dart';
import 'package:arena_soccer/features/registrations/presentation/bloc/registration_cubit.dart';
import 'package:arena_soccer/features/registrations/presentation/bloc/registration_editor_cubit.dart';
import 'package:arena_soccer/features/registrations/presentation/bloc/registration_form_cubit.dart';
import 'package:arena_soccer/features/registrations/presentation/page/registration_admin_page.dart';
import 'package:arena_soccer/features/registrations/presentation/page/registration_editor_page.dart';
import 'package:arena_soccer/features/registrations/presentation/page/registration_form_page.dart';
import 'package:arena_soccer/features/registrations/presentation/page/registration_page.dart';
import 'package:arena_soccer/features/ads/presentation/bloc/ads_settings_cubit.dart';
import 'package:arena_soccer/features/ads/presentation/page/ads_settings_page.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlight_settings_cubit.dart';
import 'package:arena_soccer/features/highlights/presentation/page/highlight_settings_page.dart';
import 'package:arena_soccer/features/scoring/presentation/bloc/scoring_settings_cubit.dart';
import 'package:arena_soccer/features/scoring/presentation/page/scoring_settings_page.dart';
import 'package:arena_soccer/core/services/preferences_service.dart';
import 'package:arena_soccer/features/app_version/presentation/page/app_version_settings_page.dart';
import 'package:arena_soccer/features/app_version/presentation/bloc/app_version_settings_cubit.dart';
import 'package:arena_soccer/core/firebase/season_collection.dart';
import 'package:arena_soccer/features/share_art/presentation/page/share_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/page/player_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/page/title_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/title_art_cubit.dart';
import 'package:arena_soccer/features/share_art/domain/title_art_data.dart';
import 'package:arena_soccer/features/athlete_showcase/domain/athlete_titles.dart';
import 'package:arena_soccer/features/share_art/presentation/page/player_match_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/player_match_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/player_art_cubit.dart';
import 'package:arena_soccer/features/share_art/domain/player_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/share_art_cubit.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/bloc/organizer_mode_cubit.dart';
import 'package:arena_soccer/features/share_art/domain/player_cutout.dart';
import 'package:arena_soccer/features/share_art/presentation/cutout_permission.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/bloc/organizer_groups_cubit.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/page/organizer_groups_page.dart';
import 'package:arena_soccer/features/album/presentation/page/album_pages_page.dart';
import 'package:arena_soccer/features/album/presentation/page/sticker_detail_page.dart';
import 'package:arena_soccer/features/matches/presentation/page/match_report_page.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/match_report_cubit.dart';
import 'package:arena_soccer/features/album/presentation/bloc/album_cubit.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/presentation/bloc/completed_albums_cubit.dart';
import 'package:arena_soccer/features/album/presentation/bloc/manage_album_cubit.dart';
import 'package:arena_soccer/features/album/presentation/page/album_page.dart';
import 'package:arena_soccer/features/album/presentation/page/manage_album_page.dart';
import 'package:arena_soccer/features/maintenance/presentation/bloc/recompress_images_cubit.dart';
import 'package:arena_soccer/features/maintenance/presentation/page/recompress_images_page.dart';
import 'package:arena_soccer/features/players/presentation/bloc/player_totals_repair_cubit.dart';
import 'package:arena_soccer/features/achievements/data/dtos/achievement_dto.dart';
import 'package:arena_soccer/features/achievements/presentation/bloc/achievement_form_cubit.dart';
import 'package:arena_soccer/features/achievements/presentation/bloc/manage_achievements_cubit.dart';
import 'package:arena_soccer/features/achievements/presentation/page/achievement_form_page.dart';
import 'package:arena_soccer/features/achievements/presentation/page/achievements_page.dart';
import 'package:arena_soccer/features/achievements/presentation/page/manage_achievements_page.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/core/navigation/route_stack.dart';
import 'package:arena_soccer/features/fan_card/presentation/bloc/fan_card_cubit.dart';
import 'package:arena_soccer/features/fan_card/presentation/page/fan_card_page.dart';
import 'package:arena_soccer/features/global_results/presentation/bloc/global_results_cubit.dart';
import 'package:arena_soccer/features/global_results/presentation/bloc/global_match_details_cubit.dart';
import 'package:arena_soccer/features/global_results/presentation/page/global_results_page.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/choose_team_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/login_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/register_user_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/page/choose_team_page.dart';
import 'package:arena_soccer/features/auth/presentation/page/login_page.dart';
import 'package:arena_soccer/features/auth/presentation/page/register_user_page.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/championships/data/dtos/group_rules.dart';
import 'package:arena_soccer/features/championships/presentation/bloc/championship_details_cubit.dart';
import 'package:arena_soccer/features/championships/presentation/bloc/championship_form_cubit.dart';
import 'package:arena_soccer/features/championships/presentation/bloc/groups_cubit.dart';
import 'package:arena_soccer/features/championships/presentation/bloc/championships_cubit.dart';
import 'package:arena_soccer/features/championships/presentation/bloc/manage_championships_cubit.dart';
import 'package:arena_soccer/features/championships/presentation/bloc/standings_cubit.dart';
import 'package:arena_soccer/features/championships/presentation/page/championship_details_page.dart';
import 'package:arena_soccer/features/championships/presentation/page/championship_form_page.dart';
import 'package:arena_soccer/features/championships/presentation/page/groups_page.dart';
import 'package:arena_soccer/features/championships/presentation/page/manage_championships_page.dart';
import 'package:arena_soccer/features/championships/presentation/page/standings_page.dart';
import 'package:arena_soccer/features/home/presentation/bloc/home_cubit.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlight_form_cubit.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/manage_highlights_cubit.dart';
import 'package:arena_soccer/features/highlights/presentation/page/manage_highlights_page.dart';
import 'package:arena_soccer/features/predictions/presentation/bloc/prediction_hub_cubit.dart';
import 'package:arena_soccer/features/predictions/presentation/page/prediction_ranking_page.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/manage_regions_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/page/manage_regions_page.dart';
import 'package:arena_soccer/features/notifications/presentation/bloc/notifications_panel_cubit.dart';
import 'package:arena_soccer/features/notifications/presentation/page/notifications_panel_page.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlight_news_cubit.dart';
import 'package:arena_soccer/features/highlights/presentation/page/highlight_details_page.dart';
import 'package:arena_soccer/features/highlights/presentation/page/highlight_form_page.dart';
import 'package:arena_soccer/features/home/presentation/page/home_page.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_goal.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/match_form_cubit.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/matches_cubit.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/match_details_cubit.dart';
import 'package:arena_soccer/features/matches/presentation/page/match_details_page.dart';
import 'package:arena_soccer/features/voting/presentation/bloc/voting_rules_cubit.dart';
import 'package:arena_soccer/features/voting/presentation/page/voting_rules_page.dart';
import 'package:arena_soccer/features/matches/presentation/page/match_form_page.dart';
import 'package:arena_soccer/features/matches/presentation/page/match_settings_page.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/match_settings_cubit.dart';
import 'package:arena_soccer/features/matches/presentation/page/matches_page.dart';
import 'package:arena_soccer/features/news/presentation/bloc/news_feed_cubit.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/presentation/bloc/goal_notification_cubit.dart';
import 'package:arena_soccer/features/news/presentation/bloc/news_by_id_cubit.dart';
import 'package:arena_soccer/features/news/presentation/bloc/news_form_cubit.dart';
import 'package:arena_soccer/features/news/presentation/page/ad_form_page.dart';
import 'package:arena_soccer/features/news/presentation/page/goal_notification_page.dart';
import 'package:arena_soccer/features/news/presentation/page/news_by_id_page.dart';
import 'package:arena_soccer/features/news/presentation/page/news_details_page.dart';
import 'package:arena_soccer/features/news/presentation/page/news_form_page.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_request_cubit.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_requests_panel_cubit.dart';
import 'package:arena_soccer/features/partner_requests/presentation/page/partner_request_page.dart';
import 'package:arena_soccer/features/partner_requests/presentation/page/partner_requests_panel_page.dart';
import 'package:arena_soccer/features/player_requests/presentation/bloc/player_request_cubit.dart';
import 'package:arena_soccer/features/player_requests/presentation/bloc/player_requests_panel_cubit.dart';
import 'package:arena_soccer/features/player_requests/presentation/page/player_request_page.dart';
import 'package:arena_soccer/features/player_requests/presentation/page/player_requests_panel_page.dart';
import 'package:arena_soccer/features/players/presentation/bloc/player_form_cubit.dart';
import 'package:arena_soccer/features/players/presentation/bloc/team_players_cubit.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/bloc/showcase_edit_cubit.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/page/athlete_showcase_edit_page.dart';
import 'package:arena_soccer/features/players/presentation/player_profile_providers.dart';
import 'package:arena_soccer/features/players/presentation/page/player_profile_page.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/players/presentation/page/player_form_page.dart';
import 'package:arena_soccer/features/players/presentation/page/team_players_page.dart';
import 'package:arena_soccer/features/splash/presentation/page/splash_page.dart';
import 'package:arena_soccer/features/seasons/presentation/bloc/seasons_panel_cubit.dart';
import 'package:arena_soccer/features/seasons/presentation/bloc/team_links_cubit.dart';
import 'package:arena_soccer/features/seasons/presentation/page/seasons_panel_page.dart';
import 'package:arena_soccer/features/home/presentation/page/admin_panel_page.dart';
import 'package:arena_soccer/features/home/presentation/page/settings_page.dart';
import 'package:arena_soccer/features/fan_ranking/presentation/bloc/fan_ranking_cubit.dart';
import 'package:arena_soccer/features/fan_ranking/presentation/page/fan_ranking_page.dart';
import 'package:arena_soccer/features/referrals/presentation/bloc/referral_cubit.dart';
import 'package:arena_soccer/features/referrals/presentation/page/referral_page.dart';
import 'package:arena_soccer/features/referrals/presentation/page/referral_settings_page.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/bloc/organizer_request_cubit.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/bloc/organizer_requests_panel_cubit.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/page/organizer_request_page.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/page/organizer_requests_panel_page.dart';
import 'package:arena_soccer/features/stats/domain/stats_ranking_type.dart';
import 'package:arena_soccer/features/stats/presentation/bloc/stats_ranking_cubit.dart';
import 'package:arena_soccer/features/stats/presentation/page/stats_ranking_page.dart';
import 'package:arena_soccer/features/team_requests/presentation/bloc/my_team_cubit.dart';
import 'package:arena_soccer/features/team_requests/presentation/bloc/team_request_cubit.dart';
import 'package:arena_soccer/features/team_requests/presentation/bloc/team_requests_panel_cubit.dart';
import 'package:arena_soccer/features/team_requests/presentation/page/team_request_page.dart';
import 'package:arena_soccer/features/team_requests/presentation/page/team_requests_panel_page.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/features/teams/presentation/bloc/edit_team_cubit.dart';
import 'package:arena_soccer/features/teams/presentation/bloc/team_form_cubit.dart';
import 'package:arena_soccer/features/teams/presentation/page/edit_team_page.dart';
import 'package:arena_soccer/features/teams/presentation/page/team_form_page.dart';
import 'package:arena_soccer/features/voting/presentation/bloc/elected_player_cubit.dart';
import 'package:arena_soccer/features/voting/presentation/bloc/vote_best_player_cubit.dart';
import 'package:arena_soccer/features/voting/presentation/page/elected_player_page.dart';
import 'package:arena_soccer/features/voting/presentation/page/vote_best_player_page.dart';
import 'package:arena_soccer/injection_container.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/themes/app_theme.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/profile_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/page/profile_page.dart';
import 'package:arena_soccer/features/event_polls/presentation/bloc/event_poll_cubit.dart';
import 'package:arena_soccer/features/event_polls/presentation/bloc/event_poll_form_cubit.dart';
import 'package:arena_soccer/features/event_polls/presentation/page/event_poll_form_page.dart';
import 'package:arena_soccer/features/event_polls/presentation/page/event_poll_page.dart';
import 'package:arena_soccer/features/share_art/domain/event_result_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/event_result_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/page/event_result_art_page.dart';
import 'package:arena_soccer/features/share_art/domain/album_ranking_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/fantasy_lineup_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/fantasy_ranking_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/fantasy_round_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/album_ranking_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/fantasy_lineup_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/fantasy_ranking_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/fantasy_round_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/page/album_ranking_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/page/album_promo_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/album_promo_art_cubit.dart';
import 'package:arena_soccer/features/share_art/domain/album_promo_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/page/fantasy_lineup_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/page/fantasy_ranking_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/page/fantasy_round_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/page/champion_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/champion_art_cubit.dart';
import 'package:arena_soccer/features/share_art/domain/champion_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/fantasy_champion_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/fantasy_champion_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/page/fantasy_champion_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/vote_call_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/page/vote_call_art_page.dart';
import 'package:arena_soccer/features/share_art/domain/standings_art_data.dart';
import 'package:arena_soccer/features/share_art/domain/stats_art_data.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/stats_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/page/stats_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/standings_art_cubit.dart';
import 'package:arena_soccer/features/share_art/presentation/page/standings_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/page/matches_art_page.dart';
import 'package:arena_soccer/features/share_art/presentation/bloc/matches_art_cubit.dart';
import 'package:arena_soccer/features/share_art/domain/matches_art_data.dart';
import 'package:arena_soccer/features/qr_codes/presentation/bloc/qr_codes_cubit.dart';
import 'package:arena_soccer/features/qr_codes/presentation/page/qr_codes_page.dart';
import 'package:arena_soccer/features/qr_codes/presentation/bloc/now_cubit.dart';
import 'package:arena_soccer/features/qr_codes/presentation/page/now_page.dart';
import 'package:arena_soccer/features/player_requests/domain/player_claim_args.dart';
import 'package:arena_soccer/features/fantasy/presentation/bloc/fantasy_settings_cubit.dart';
import 'package:arena_soccer/features/fantasy/presentation/page/fantasy_settings_page.dart';
import 'package:arena_soccer/features/fantasy/presentation/bloc/fantasy_lineup_cubit.dart';
import 'package:arena_soccer/features/fantasy/presentation/page/fantasy_lineup_page.dart';
import 'package:arena_soccer/features/fantasy/presentation/bloc/fantasy_badge_cubit.dart';
import 'package:arena_soccer/features/fantasy/presentation/bloc/fantasy_ranking_cubit.dart';
import 'package:arena_soccer/features/fantasy/presentation/page/fantasy_ranking_page.dart';
import 'package:arena_soccer/features/fantasy/presentation/bloc/fantasy_admin_cubit.dart';
import 'package:arena_soccer/features/fantasy/presentation/page/fantasy_admin_page.dart';
import 'package:arena_soccer/features/fantasy/presentation/bloc/fantasy_home_cubit.dart';
import 'package:arena_soccer/features/fantasy/presentation/page/fantasy_home_page.dart';
import 'package:arena_soccer/features/fantasy/presentation/page/fantasy_rules_page.dart';
import 'package:arena_soccer/features/fantasy/data/dtos/fantasy_config_dto.dart';

class ArenaApp extends StatelessWidget {
  const ArenaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      navigatorKey: AppSession.navigatorKey,
      // Pilha de rotas: Atleta/Time voltam à tela já aberta em vez de empilhar.
      navigatorObservers: [routeStackObserver],
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (_) => const SplashPage(),
        AppRoutes.loginPage: (_) => BlocProvider<LoginCubit>(
              create: (_) => LoginCubit(sl(), sl(), sl(), sl()),
              child: const LoginPage(),
            ),
        AppRoutes.registerUserPage: (_) => BlocProvider<RegisterUserCubit>(
              create: (_) => RegisterUserCubit(sl()),
              child: const RegisterUserPage(),
            ),
        AppRoutes.chooseTeamPage: (_) => BlocProvider<ChooseTeamCubit>(
              create: (_) => ChooseTeamCubit(sl(), sl(), sl()),
              child: const ChooseTeamPage(),
            ),
        AppRoutes.profilePage: (_) => BlocProvider<ProfileCubit>(
              create: (_) => ProfileCubit(sl(), sl(), sl()),
              child: const ProfilePage(),
            ),
        // Evento de votação: a página (args: news do feed e/ou id) e o formulário do admin.
        AppRoutes.eventPollPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          final news = args?['news'] as NewsDTO?;
          return BlocProvider<EventPollCubit>(
            create: (_) => EventPollCubit(sl()),
            child: EventPollPage(eventId: news?.id ?? args?['id'] as String? ?? '', initial: news),
          );
        },
        // Evento com inscrição: página, formulário do atleta, editor e inscritos (admin).
        AppRoutes.registrationPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          final news = args?['news'] as NewsDTO?;
          return BlocProvider<RegistrationCubit>(
            create: (_) => RegistrationCubit(sl(), ads: sl()),
            child: RegistrationPage(eventId: news?.id ?? args?['id'] as String? ?? '', initial: news),
          );
        },
        AppRoutes.registrationFormPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          return BlocProvider<RegistrationFormCubit>(
            create: (_) => RegistrationFormCubit(sl()),
            child: RegistrationFormPage(news: args['news'] as NewsDTO, editing: args['entry'] as RegistrationEntry?),
          );
        },
        AppRoutes.registrationEditorPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return BlocProvider<RegistrationEditorCubit>(
            create: (_) => RegistrationEditorCubit(sl()),
            child: RegistrationEditorPage(editing: args?['news'] as NewsDTO?),
          );
        },
        AppRoutes.registrationAdminPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          return BlocProvider<RegistrationAdminCubit>(
            create: (_) => RegistrationAdminCubit(sl()),
            child: RegistrationAdminPage(news: args['news'] as NewsDTO),
          );
        },
        // Central de QR codes do admin (o que está ativo na região).
        AppRoutes.qrCodesPage: (_) => BlocProvider<QrCodesCubit>(
              create: (_) => QrCodesCubit(sl(), sl(), sl()),
              child: const QrCodesPage(),
            ),
        // "Acontecendo agora" da região do QR fixo (`/agora/<idRegiao>`).
        AppRoutes.nowPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return BlocProvider<NowCubit>(
            create: (_) => NowCubit(sl(), sl(), sl()),
            child: NowPage(regionId: args?['regionId'] as String? ?? ''),
          );
        },
        AppRoutes.eventResultArtPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          return BlocProvider<EventResultArtCubit>(
            create: (_) => EventResultArtCubit(args['data'] as EventResultArtData),
            child: const EventResultArtPage(),
          );
        },
        AppRoutes.fantasyRoundArtPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          return BlocProvider<FantasyRoundArtCubit>(
            create: (_) => FantasyRoundArtCubit(args['data'] as FantasyRoundArtData),
            child: const FantasyRoundArtPage(),
          );
        },
        // "Compartilhar" do card de campeão e do banner do campeonato encerrado: args {data}.
        AppRoutes.championArtPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          return BlocProvider<ChampionArtCubit>(
            create: (_) => ChampionArtCubit(args['data'] as ChampionArtData),
            child: const ChampionArtPage(),
          );
        },
        // "Compartilhar" do cartão "Campeão do Arena Fantasy" (aba Geral do ranking): args {data}.
        AppRoutes.fantasyChampionArtPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          return BlocProvider<FantasyChampionArtCubit>(
            create: (_) => FantasyChampionArtCubit(args['data'] as FantasyChampionArtData),
            child: const FantasyChampionArtPage(),
          );
        },
        // "Divulgar votação" da tela de votação: args {match, season, homePlayers, awayPlayers}.
        AppRoutes.voteCallArtPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          return BlocProvider<VoteCallArtCubit>(
            create: (_) => VoteCallArtCubit(sl())
              ..load(
                match: args['match'] as MatchDTO,
                season: (args['season'] as String?) ?? SeasonCollection.currentSeason,
                homePlayers: (args['homePlayers'] as List<PlayerDTO>?) ?? const [],
                awayPlayers: (args['awayPlayers'] as List<PlayerDTO>?) ?? const [],
              ),
            child: const VoteCallArtPage(),
          );
        },
        AppRoutes.fantasyRankingArtPage: (context) {
          final data = ModalRoute.of(context)?.settings.arguments as FantasyRankingArtData;
          return BlocProvider<FantasyRankingArtCubit>(
            create: (_) => FantasyRankingArtCubit(data),
            child: const FantasyRankingArtPage(),
          );
        },
        AppRoutes.fantasyLineupArtPage: (context) {
          final data = ModalRoute.of(context)?.settings.arguments as FantasyLineupArtData;
          return BlocProvider<FantasyLineupArtCubit>(
            create: (_) => FantasyLineupArtCubit(data),
            child: const FantasyLineupArtPage(),
          );
        },
        AppRoutes.albumRankingArtPage: (context) {
          final data = ModalRoute.of(context)?.settings.arguments as AlbumRankingArtData;
          return BlocProvider<AlbumRankingArtCubit>(
            create: (_) => AlbumRankingArtCubit(data),
            child: const AlbumRankingArtPage(),
          );
        },
        AppRoutes.albumPromoArtPage: (context) {
          final data = ModalRoute.of(context)?.settings.arguments as AlbumPromoArtData;
          return BlocProvider<AlbumPromoArtCubit>(
            create: (_) => AlbumPromoArtCubit(data),
            child: const AlbumPromoArtPage(),
          );
        },
        AppRoutes.standingsArtPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as StandingsArtArgs;
          return BlocProvider<StandingsArtCubit>(
            create: (_) => StandingsArtCubit(sl(), sl(), StandingsArtData.of(args)),
            child: StandingsArtPage(championshipId: args.championshipId),
          );
        },
        AppRoutes.statsArtPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as StatsArtArgs;
          return BlocProvider<StatsArtCubit>(
            create: (_) => StatsArtCubit(sl(), StatsArtData.of(args)),
            child: const StatsArtPage(),
          );
        },
        AppRoutes.matchesArtPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as MatchesArtArgs;
          return BlocProvider<MatchesArtCubit>(
            create: (_) => MatchesArtCubit(sl(), sl(), args),
            child: const MatchesArtPage(),
          );
        },
        AppRoutes.eventPollFormPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return BlocProvider<EventPollFormCubit>(
            create: (_) => EventPollFormCubit(sl()),
            child: EventPollFormPage(editing: args?['news'] as NewsDTO?),
          );
        },
        AppRoutes.fanCardPage: (_) => BlocProvider<FanCardCubit>(
              create: (_) => FanCardCubit(sl(), sl(), sl()),
              child: const FanCardPage(),
            ),
        // Feed de notícias, campeonatos e partidas da aba de tabelas vivem na
        // home: trocar de aba não reabre as consultas (cada doc relido é
        // cobrado).
        AppRoutes.home: (_) => MultiBlocProvider(
              providers: [
                BlocProvider<HomeCubit>(create: (_) => HomeCubit(sl(), sl(), sl(), sl(), sl(), sl(), sl())),
                BlocProvider<ChampionshipsCubit>(create: (_) => ChampionshipsCubit(sl())),
                BlocProvider<MatchesCubit>(
                    create: (_) => MatchesCubit(sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl())),
                BlocProvider<NewsFeedCubit>(create: (_) => NewsFeedCubit(sl(), sl(), sl(), sl(), sl())),
                // Selo do Arena Fantasy (Fantasy ativos da temporada).
                BlocProvider<FantasyBadgeCubit>(create: (_) => FantasyBadgeCubit(sl())),
              ],
              child: const HomePage(),
            ),

        // Notícias
        // `news` (já carregada) ou `newsId` (deep link: busca antes de mostrar).
        AppRoutes.newsDetailsPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          final news = args?['news'] as NewsDTO?;
          if (news != null) return NewsDetailsPage(news: news);
          return BlocProvider<NewsByIdCubit>(
            create: (_) => NewsByIdCubit(sl()),
            child: NewsByIdPage(newsId: args?['newsId'] as String? ?? ''),
          );
        },
        // Sem argumento cria; com `news` edita.
        AppRoutes.registerNewsPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return BlocProvider<NewsFormCubit>(
            create: (_) => NewsFormCubit(sl(), sl(), sl(), sl(), sl(), sl()),
            child: NewsFormPage(news: args?['news'] as NewsDTO?, tag: args?['tag'] as String?),
          );
        },
        // `news` opcional: anúncio a editar.
        AppRoutes.publishAdPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return BlocProvider<NewsFormCubit>(
            create: (_) => NewsFormCubit(sl(), sl(), sl(), sl(), sl(), sl()),
            child: AdFormPage(news: args?['news'] as NewsDTO?),
          );
        },
        // Opcionais: `news` (card de gol tocado pelo admin) ou `match` + `season`
        // (card de partida tocado pelo admin) preenchem times e placar.
        AppRoutes.goalNotificationPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return BlocProvider<GoalNotificationCubit>(
            create: (_) => GoalNotificationCubit(sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl()),
            child: GoalNotificationPage(
              initial: args?['news'] as NewsDTO?,
              initialMatch: args?['match'] as MatchDTO?,
              season: args?['season'] as String?,
            ),
          );
        },

        // Destaques
        AppRoutes.highlightDetailsPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return BlocProvider<HighlightNewsCubit>(
            create: (_) => HighlightNewsCubit(sl(), sl()),
            child: HighlightDetailsPage(highlight: args?['highlight'] as HighlightDTO),
          );
        },
        // `highlight` opcional: destaque a editar.
        AppRoutes.registerHighlightPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return BlocProvider<HighlightFormCubit>(
            create: (_) => HighlightFormCubit(sl(), sl(), sl(), sl()),
            child: HighlightFormPage(highlight: args?['highlight'] as HighlightDTO?),
          );
        },
        AppRoutes.notificationsPanelPage: (_) => BlocProvider<NotificationsPanelCubit>(
              create: (_) => NotificationsPanelCubit(sl(), sl(), sl(), sl(), sl()),
              child: const NotificationsPanelPage(),
            ),
        AppRoutes.manageRegionsPage: (_) => BlocProvider<ManageRegionsCubit>(
              create: (_) => ManageRegionsCubit(sl(), sl(), sl(), sl(), sl(), sl()),
              child: const ManageRegionsPage(),
            ),
        AppRoutes.manageHighlightsPage: (_) => BlocProvider<ManageHighlightsCubit>(
              create: (_) => ManageHighlightsCubit(sl(), sl(), sl(), sl(), renewHighlightUseCase: sl()),
              child: const ManageHighlightsPage(),
            ),

        // Times e jogadores
        AppRoutes.registerTeamPage: (_) => BlocProvider<TeamFormCubit>(
              create: (_) => TeamFormCubit(sl(), sl(), sl(), sl()),
              child: const TeamFormPage(),
            ),
        // `team` obrigatório; `season` nulo = atual. Devolve o time salvo.
        AppRoutes.editTeamPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          return BlocProvider<EditTeamCubit>(
            create: (_) => EditTeamCubit(sl(), team: args['team'] as TeamDTO, season: args['season'] as String?),
            child: const EditTeamPage(),
          );
        },
        AppRoutes.teamPlayersPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return BlocProvider<TeamPlayersCubit>(
            create: (_) => TeamPlayersCubit(sl(), sl(), sl(), sl(), sl(), sl(), sl()),
            child: TeamPlayersPage(
              team: args?['team'] as TeamDTO,
              championshipId: args?['championshipId'] as int?,
              onlyChampionship: args?['onlyChampionship'] == true,
              season: args?['season'] as String?,
            ),
          );
        },
        // `playerId` obrigatório; `season` nulo = corrente; `player` (opcional) aparece na hora.
        AppRoutes.playerProfilePage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          return MultiBlocProvider(
            providers: playerProfileProviders(),
            child: PlayerProfilePage(
              playerId: args['playerId'] as String,
              season: args['season'] as String?,
              name: args['name'] as String?,
              initial: args['player'] as PlayerDTO?,
              openPhotoPicker: args['openPhotoPicker'] == true,
            ),
          );
        },
        AppRoutes.athleteShowcaseEditPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as ShowcaseEditArgs;
          return BlocProvider<ShowcaseEditCubit>(
            create: (_) => ShowcaseEditCubit(sl(), initial: args.showcase),
            child: AthleteShowcaseEditPage(asAdmin: args.asAdmin),
          );
        },
        AppRoutes.playerRequestPage: (context) => BlocProvider<PlayerRequestCubit>(
              create: (_) => PlayerRequestCubit(sl(), sl(), sl(), sl(), sl(), sl(), sl()),
              child: PlayerRequestPage(
                claim: switch (ModalRoute.of(context)?.settings.arguments) {
                  final PlayerClaimArgs args => args,
                  _ => null,
                },
              ),
            ),
        AppRoutes.playerRequestsPanelPage: (_) => BlocProvider<PlayerRequestsPanelCubit>(
              create: (_) => PlayerRequestsPanelCubit(sl(), sl(), sl(), sl(), sl(), sl()),
              child: const PlayerRequestsPanelPage(),
            ),
        // Pedido de time e, aprovado, a área "Meu time" do dono (mesma rota).
        AppRoutes.teamRequestPage: (_) => MultiBlocProvider(
              providers: [
                BlocProvider<TeamRequestCubit>(create: (_) => TeamRequestCubit(sl(), sl(), sl(), sl(), sl())),
                BlocProvider<MyTeamCubit>(create: (_) => MyTeamCubit(sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl())),
              ],
              child: const TeamRequestPage(),
            ),
        AppRoutes.teamRequestsPanelPage: (_) => BlocProvider<TeamRequestsPanelCubit>(
              create: (_) => TeamRequestsPanelCubit(sl(), sl(), sl(), sl(), sl()),
              child: const TeamRequestsPanelPage(),
            ),
        // Pedido "Sou parceiro" e, aprovado, a área do parceiro (mesma rota).
        AppRoutes.partnerRequestPage: (_) => BlocProvider<PartnerRequestCubit>(
              create: (_) => PartnerRequestCubit(sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl()),
              child: const PartnerRequestPage(),
            ),
        // Capa do álbum ativo escolhido (argumento: o evento; `openAlbum`).
        AppRoutes.albumPage: (context) {
          final event = ModalRoute.of(context)?.settings.arguments as AlbumEventDTO?;
          return BlocProvider<AlbumCubit>(
            create: (_) => AlbumCubit(sl(), sl(), sl(), preferences: sl(), ads: sl()),
            child: StickerAlbumPage(event: event),
          );
        },
        // Álbum completo de evento encerrado ("Minhas conquistas"): só leitura.
        AppRoutes.albumArchivePage: (context) {
          final event = ModalRoute.of(context)?.settings.arguments as AlbumEventDTO;
          return BlocProvider<AlbumCubit>(
            create: (_) => AlbumCubit(sl(), sl(), sl(), preferences: sl()),
            child: StickerAlbumPage(archivedEvent: event),
          );
        },
        // Páginas do álbum: o mesmo AlbumCubit da capa (sem leitura nova).
        AppRoutes.albumPagesPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          return BlocProvider<AlbumCubit>.value(
            value: args['cubit'] as AlbumCubit,
            child: AlbumPagesPage(initialPage: args['index'] as int? ?? 0),
          );
        },
        // Detalhe da figurinha: o mesmo AlbumCubit, folheando as coladas da página.
        AppRoutes.stickerDetailPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          return BlocProvider<AlbumCubit>.value(
            value: args['cubit'] as AlbumCubit,
            child: StickerDetailPage(teamId: args['teamId'] as String, stickerId: args['stickerId'] as String),
          );
        },
        // Súmula da partida (admin e organizador da competição): args {match,
        // season, homeCrest, awayCrest}.
        AppRoutes.matchReportPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          // Organizador: garante o índice da competição antes de gravar (o admin
          // não organiza: não faz nada).
          BlocProvider.of<OrganizerModeCubit>(context).ensureIndexFor((args['match'] as MatchDTO).championshipId);
          return BlocProvider<MatchReportCubit>(
            create: (_) => MatchReportCubit(sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl())
              ..load(match: args['match'] as MatchDTO, season: args['season'] as String?),
            child: MatchReportPage(
              homeCrest: args['homeCrest'] as String?,
              awayCrest: args['awayCrest'] as String?,
              homeColor: args['homeColor'] as Color?,
              awayColor: args['awayColor'] as Color?,
            ),
          );
        },
        // Pelo painel: a lista; pela capa do álbum (admin): o editor do evento.
        AppRoutes.manageAlbumPage: (context) => BlocProvider<ManageAlbumCubit>(
              create: (_) => ManageAlbumCubit(sl(), sl(), sl(), sl()),
              child: ManageAlbumPage(initialEvent: ModalRoute.of(context)?.settings.arguments as AlbumEventDTO?),
            ),
        AppRoutes.recompressImagesPage: (_) => BlocProvider<RecompressImagesCubit>(
              create: (_) => RecompressImagesCubit(sl()),
              child: const RecompressImagesPage(),
            ),
        AppRoutes.partnerRequestsPanelPage: (_) => BlocProvider<PartnerRequestsPanelCubit>(
              create: (_) => PartnerRequestsPanelCubit(sl(), sl(), sl(), sl(), sl(), sl()),
              child: const PartnerRequestsPanelPage(),
            ),
        AppRoutes.registerPlayerPage: (_) => BlocProvider<PlayerFormCubit>(
              create: (_) => PlayerFormCubit(sl(), sl(), sl(), sl(), sl()),
              child: const PlayerFormPage(),
            ),

        // Estatísticas. `region`/`season` opcionais: sem eles, usa o RegionCubit.
        AppRoutes.statsRankingPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return BlocProvider<StatsRankingCubit>(
            create: (_) => StatsRankingCubit(sl(), sl(), sl<PreferencesService>()),
            child: StatsRankingPage(
              type: args?['type'] as StatsRankingType? ?? StatsRankingType.goals,
              region: args?['region'] as String?,
              season: args?['season'] as String?,
              championshipId: args?['championshipId'] as int?,
            ),
          );
        },

        // Conquistas da conta logada (o cubit é global).
        AppRoutes.achievementsPage: (context) => BlocProvider<CompletedAlbumsCubit>(
              create: (_) => CompletedAlbumsCubit(sl()),
              child: const AchievementsPage(),
            ),
        // Admin: catálogo de conquistas e o formulário (`achievement` nulo = nova; `order` = posição).
        AppRoutes.manageAchievementsPage: (context) => BlocProvider<ManageAchievementsCubit>(
              create: (_) => ManageAchievementsCubit(sl(), sl(), sl(), sl())..watch(),
              child: const ManageAchievementsPage(),
            ),
        AppRoutes.achievementFormPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return BlocProvider<AchievementFormCubit>(
            create: (_) => AchievementFormCubit(
              sl(),
              initial: args?['achievement'] as AchievementDTO?,
              order: args?['order'] as int? ?? 0,
            ),
            child: const AchievementFormPage(),
          );
        },
        // Admin: regras da votação de melhor jogador.
        AppRoutes.votingRulesPage: (context) => BlocProvider<VotingRulesCubit>(
              create: (_) => VotingRulesCubit(sl(), sl())..load(),
              child: const VotingRulesPage(),
            ),
        // Detalhes da partida: `match` obrigatório; escudos, cores e o nome da competição opcionais.
        AppRoutes.matchDetailsPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          final season = args['season'] as String?;
          return BlocProvider<MatchDetailsCubit>(
            create: (_) => MatchDetailsCubit(sl(), sl(), sl(), sl(), sl(),
                match: args['match'] as MatchDTO, updateMatchInfoUseCase: sl(), setVotingPausedUseCase: sl())
              ..start(season: season),
            child: MatchDetailsPage(
              season: season,
              homeCrest: args['homeCrest'] as String?,
              awayCrest: args['awayCrest'] as String?,
              homeColor: args['homeColor'] as Color?,
              awayColor: args['awayColor'] as Color?,
              championshipLabel: args['championshipLabel'] as String?,
              openStream: args['openStream'] == true,
            ),
          );
        },
        // Partidas. `region`/`season` opcionais: sem eles, usa o RegionCubit.
        AppRoutes.matchesPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return BlocProvider<MatchesCubit>(
            create: (_) => MatchesCubit(sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl()),
            child: MatchesPage(
              championshipId: args?['championshipId'] as int?,
              region: args?['region'] as String?,
              season: args?['season'] as String?,
            ),
          );
        },
        // `championship` (opcional): organizador, cadastro só nessa competição.
        AppRoutes.registerMatchPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return BlocProvider<MatchFormCubit>(
            create: (_) => MatchFormCubit(sl(), sl(), sl(), sl(), sl(), sl(), sl()),
            child: MatchFormPage(organizerChampionship: args?['championship'] as ChampionshipDTO?),
          );
        },

        // Campeonatos, grupos e classificação
        AppRoutes.championshipDetailsPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          // MatchesCubit: aba "Jogos" (só ouve as partidas quando a aba abre).
          return MultiBlocProvider(
            providers: [
              BlocProvider<ChampionshipDetailsCubit>(
                  create: (_) => ChampionshipDetailsCubit(
                        sl(),
                        setTeamEnrollmentUseCase: sl(),
                        getSeasonChampionshipsUseCase: sl(),
                      )),
              BlocProvider<MatchesCubit>(
                  create: (_) => MatchesCubit(sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl())),
            ],
            child: ChampionshipDetailsPage(championship: args?['championship'] as ChampionshipDTO),
          );
        },
        AppRoutes.adminPanelPage: (_) => const AdminPanelPage(),
        AppRoutes.settingsPage: (_) => const SettingsPage(),
        // Central do bolão: ranking, próximos jogos e os palpites da conta.
        AppRoutes.predictionRankingPage: (_) => BlocProvider<PredictionHubCubit>(
              create: (_) => PredictionHubCubit(sl(), sl(), sl(), sl()),
              child: const PredictionHubPage(),
            ),
        AppRoutes.fanRankingPage: (_) => BlocProvider<FanRankingCubit>(
              create: (_) => FanRankingCubit(sl()),
              child: const FanRankingPage(),
            ),
        // Desafio de Falta (mini game): recorde no aparelho e a partida.
        AppRoutes.freeKickPage: (_) => BlocProvider<FreeKickHomeCubit>(
              create: (_) => FreeKickHomeCubit(sl(), sl(), getClips: sl(), getCheckpoint: sl()),
              child: const FreeKickHomePage(),
            ),
        AppRoutes.freeKickPromoFormPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          final l10n = AppLocalizations.of(context);
          return BlocProvider<FreeKickPromoFormCubit>(
            create: (_) => FreeKickPromoFormCubit(
              sl(),
              sl(),
              initial: FreeKickPromoDraft(title: l10n.freeKickPromoDefaultTitle, text: l10n.freeKickPromoDefaultText),
              editing: args?['news'] as NewsDTO?,
            ),
            child: const FreeKickPromoFormPage(),
          );
        },
        // "Meus lances": replays de gol salvos no aparelho (argumento: uid).
        AppRoutes.freeKickClipsPage: (context) {
          final uid = ModalRoute.of(context)?.settings.arguments as String? ?? '';
          return BlocProvider<FreeKickClipsCubit>(
            create: (_) => FreeKickClipsCubit(sl(), sl(), uid: uid),
            child: const FreeKickClipsPage(),
          );
        },
        // Ranking do Desafio de Falta (argumento: FreeKickRankingArgs).
        AppRoutes.freeKickRankingPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as FreeKickRankingArgs?;
          return BlocProvider<FreeKickRankingCubit>(
            create: (_) => FreeKickRankingCubit(sl()),
            child: FreeKickRankingPage(args: args ?? const FreeKickRankingArgs(uid: '')),
          );
        },
        AppRoutes.freeKickClipPlayerPage: (context) =>
            FreeKickClipPlayerPage(clip: ModalRoute.of(context)!.settings.arguments as FreeKickClip),
        AppRoutes.freeKickGamePage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as FreeKickGameArgs?;
          return BlocProvider<FreeKickGameCubit>(
            create: (_) => FreeKickGameCubit(
              sl(),
              sl(),
              uid: args?.uid ?? '',
              startLevel: args?.startLevel ?? 1,
              getClips: sl(),
              saveClips: sl(),
              getCheckpoint: sl(),
              saveCheckpoints: sl(),
              submitScore: sl(),
              playerName: args?.name ?? '',
              playerPhoto: args?.photoUrl ?? '',
              regionId: args?.regionId ?? '',
            ),
            child: FreeKickGamePage(theme: args?.theme ?? FreeKickTheme.brand),
          );
        },
        AppRoutes.referralPage: (_) => BlocProvider<ReferralCubit>(
              create: (_) => ReferralCubit(sl(), sl(), sl(), sl(), sl()),
              child: const ReferralPage(),
            ),
        AppRoutes.referralSettingsPage: (_) => const ReferralSettingsPage(),
        // Admin: versões mínima/recomendada do app (aviso de atualização).
        // Painel do admin → "Pontuações" (Fantasy padrão e bolão).
        AppRoutes.scoringSettingsPage: (_) => BlocProvider<ScoringSettingsCubit>(
              create: (_) => ScoringSettingsCubit(sl(), sl(), sl(), sl()),
              child: const ScoringSettingsPage(),
            ),
        // Painel do admin → "Partidas": início automático das partidas novas.
        AppRoutes.matchSettingsPage: (_) => BlocProvider<MatchSettingsCubit>(
              create: (_) => MatchSettingsCubit(sl(), sl()),
              child: const MatchSettingsPage(),
            ),
        // Painel do admin → "Anúncios": AdMob liga/desliga, intervalo do feed e banner.
        AppRoutes.adsSettingsPage: (_) => BlocProvider<AdsSettingsCubit>(
              create: (_) => AdsSettingsCubit(sl(), sl()),
              child: const AdsSettingsPage(),
            ),
        // Painel do admin → "Destaques dos parceiros": prazo de exibição e os vídeos.
        AppRoutes.highlightSettingsPage: (_) => BlocProvider<HighlightSettingsCubit>(
              create: (_) => HighlightSettingsCubit(sl(), sl()),
              child: const HighlightSettingsPage(),
            ),
        AppRoutes.appVersionSettingsPage: (_) => BlocProvider<AppVersionSettingsCubit>(
              create: (_) => AppVersionSettingsCubit(sl(), sl(), sl()),
              child: const AppVersionSettingsPage(),
            ),
        // Arena Fantasy do campeonato: entrar e montar a escalação da rodada.
        AppRoutes.fantasyLineupPage: (context) => BlocProvider<FantasyLineupCubit>(
              create: (_) => FantasyLineupCubit(sl(), sl(), sl(), sl(), sl(), sl(), sl(),
                  teams: sl(), rounds: sl(), topAthletes: sl()),
              child: FantasyLineupPage(
                championship: ModalRoute.of(context)!.settings.arguments as ChampionshipDTO,
              ),
            ),
        // Arena Fantasy: rankings da rodada e geral e o histórico da conta.
        AppRoutes.fantasyRankingPage: (context) => BlocProvider<FantasyRankingCubit>(
              create: (_) => FantasyRankingCubit(sl(), sl(), sl(), sl(), sl(), sl(), sl(), topAthletes: sl()),
              child: Builder(builder: (context) {
                final args = FantasyRankingArgs.of(ModalRoute.of(context)!.settings.arguments);
                return FantasyRankingPage(championship: args.championship, initialTab: args.tab);
              }),
            ),
        // Arena Fantasy: home com os campeonatos ativos da região.
        AppRoutes.fantasyHomePage: (_) => BlocProvider<FantasyHomeCubit>(
              create: (_) => FantasyHomeCubit(sl(), sl(), sl(), sl(), sl()),
              child: const FantasyHomePage(),
            ),
        // Arena Fantasy: regras e pontuação (config do campeonato opcional; sem ela, os padrões).
        AppRoutes.fantasyRulesPage: (context) => FantasyRulesPage(
              config: ModalRoute.of(context)!.settings.arguments as FantasyConfigDTO?,
            ),
        // Arena Fantasy (admin): rodadas/apuração e participantes.
        AppRoutes.fantasyAdminPage: (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return BlocProvider<FantasyAdminCubit>(
            create: (_) =>
                FantasyAdminCubit(sl(), sl(), sl(), sl(), sl(), sl(), reset: sl(), roundAction: sl(), teamsReset: sl()),
            child: FantasyAdminPage(
              championship: args['championship'] as ChampionshipDTO,
              initialTab: args['tab'] as int? ?? 0,
            ),
          );
        },
        // Arena Fantasy do campeonato (admin): liga/desliga e os parâmetros.
        AppRoutes.fantasySettingsPage: (context) => BlocProvider<FantasySettingsCubit>(
              create: (_) => FantasySettingsCubit(sl(), sl()),
              child: FantasySettingsPage(
                championship: ModalRoute.of(context)!.settings.arguments as ChampionshipDTO,
              ),
            ),
        AppRoutes.organizerRequestPage: (_) => BlocProvider<OrganizerRequestCubit>(
              create: (_) => OrganizerRequestCubit(sl(), sl(), sl(), sl(), sl()),
              child: const OrganizerRequestPage(),
            ),
        AppRoutes.organizerRequestsPanelPage: (_) => BlocProvider<OrganizerRequestsPanelCubit>(
              create: (_) => OrganizerRequestsPanelCubit(sl(), sl(), sl(), sl(), sl()),
              child: const OrganizerRequestsPanelPage(),
            ),
        // "Gerar arte" do resultado: args {match, season}.
        AppRoutes.shareArtPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          return BlocProvider<ShareArtCubit>(
            create: (_) => ShareArtCubit(sl())
              ..load(
                match: args['match'] as MatchDTO,
                season: (args['season'] as String?) ?? SeasonCollection.currentSeason,
              ),
            child: const ShareArtPage(),
          );
        },
        // "Gerar arte do atleta" (elenco): args {player, team, season, championship?}.
        AppRoutes.playerArtPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          final player = args['player'] as PlayerDTO;
          final season = (args['season'] as String?) ?? SeasonCollection.currentSeason;
          return BlocProvider<PlayerArtCubit>(
            create: (_) => PlayerArtCubit(
              PlayerArtData.of(
                player: player,
                team: args['team'] as TeamDTO,
                season: season,
                championship: args['championship'] as ChampionshipDTO?,
              ),
              cutouts: sl(),
            )..startCutout(PlayerCutoutRequest.of(player, season: season, canSave: canSaveCutoutFrom(context, player))),
            child: const PlayerArtPage(),
          );
        },
        // Arte de comemoração do título (aba Títulos, só o próprio atleta):
        // args {title, player, team?, season} (season = a do cadastro).
        AppRoutes.titleArtPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          final player = args['player'] as PlayerDTO;
          final season = (args['season'] as String?) ?? SeasonCollection.currentSeason;
          return BlocProvider<TitleArtCubit>(
            create: (_) => TitleArtCubit(
              TitleArtData.of(
                title: args['title'] as AthleteTitle,
                player: player,
                profileTeam: args['team'] as TeamDTO?,
                playerSeason: season,
              ),
              cutouts: sl(),
            )..startCutout(PlayerCutoutRequest.of(player, season: season, canSave: canSaveCutoutFrom(context, player))),
            child: const TitleArtPage(),
          );
        },
        // "Arte do atleta" do card de partida: args {match, season, player, side}.
        AppRoutes.playerMatchArtPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          return BlocProvider<PlayerMatchArtCubit>(
            create: (_) => PlayerMatchArtCubit(sl(), cutouts: sl())
              ..load(
                match: args['match'] as MatchDTO,
                season: (args['season'] as String?) ?? SeasonCollection.currentSeason,
                player: args['player'] as PlayerDTO,
                side: args['side'] as MatchSide,
                canSaveCutout: canSaveCutoutFrom(context, args['player'] as PlayerDTO),
              ),
            child: const PlayerMatchArtPage(),
          );
        },
        AppRoutes.organizerGroupsPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          final championship = args!['championship'] as ChampionshipDTO;
          return BlocProvider<OrganizerGroupsCubit>(
            create: (_) => OrganizerGroupsCubit(sl(), sl(), sl(), sl(), sl())..start(championship),
            child: OrganizerGroupsPage(championship: championship),
          );
        },
        AppRoutes.seasonsPanelPage: (_) => MultiBlocProvider(
              providers: [
                BlocProvider<SeasonsPanelCubit>(create: (_) => SeasonsPanelCubit(sl(), sl())),
                BlocProvider<TeamLinksCubit>(create: (_) => TeamLinksCubit(sl())),
                BlocProvider<PlayerTotalsRepairCubit>(create: (_) => PlayerTotalsRepairCubit(sl())),
              ],
              child: const SeasonsPanelPage(),
            ),
        AppRoutes.manageChampionshipsPage: (_) => BlocProvider<ManageChampionshipsCubit>(
              create: (_) => ManageChampionshipsCubit(sl(), sl(), sl()),
              child: const ManageChampionshipsPage(),
            ),
        // `championship` opcional: campeonato a editar (sem ele, cadastra um novo);
        // `organizer`: edição do organizador (nome, sede, categoria e temporada travados).
        AppRoutes.championshipFormPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return BlocProvider<ChampionshipFormCubit>(
            create: (_) => ChampionshipFormCubit(sl(), sl(), sl()),
            child: ChampionshipFormPage(
              championship: args?['championship'] as ChampionshipDTO?,
              organizer: args?['organizer'] == true,
            ),
          );
        },
        AppRoutes.groupsPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return BlocProvider<GroupsCubit>(
            create: (_) => GroupsCubit(sl(), sl(), sl(), sl()),
            child: GroupsPage(
              region: args?['region'] as String?,
              season: args?['season'] as String?,
              championshipId: args?['championshipId'] as int?,
            ),
          );
        },
        AppRoutes.standingsPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return BlocProvider<StandingsCubit>(
            create: (_) => StandingsCubit(sl(), sl(), sl()),
            child: StandingsPage(
              region: args?['region'] as String,
              season: args?['season'] as String,
              group: args?['group'] as String,
              groupId: args?['groupId'] as String? ?? '',
              rules: args?['rules'] as GroupRules? ?? GroupRules.standard,
              championshipId: args?['championshipId'] as int? ?? 0,
            ),
          );
        },

        // Votação de melhor jogador
        AppRoutes.voteBestPlayerPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return BlocProvider<VoteBestPlayerCubit>(
            create: (_) => VoteBestPlayerCubit(sl(), sl(), sl(), sl(), sl()),
            child: VoteBestPlayerPage(match: args?['match'] as MatchDTO, season: args?['season'] as String),
          );
        },
        AppRoutes.electedPlayerPage: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return BlocProvider<ElectedPlayerCubit>(
            create: (_) => ElectedPlayerCubit(sl(), sl()),
            child: ElectedPlayerPage(match: args?['match'] as MatchDTO, season: args?['season'] as String),
          );
        },

        // Os detalhes dos jogos (gols, forma, números) vêm sob demanda (GlobalMatchDetailsCubit).
        AppRoutes.globalResultsPage: (_) => MultiBlocProvider(
              providers: [
                BlocProvider<GlobalResultsCubit>(create: (_) => GlobalResultsCubit(sl(), preferences: sl())),
                BlocProvider<GlobalMatchDetailsCubit>(create: (_) => GlobalMatchDetailsCubit(sl())),
              ],
              child: const GlobalResultsPage(),
            ),
      },
    );
  }
}
