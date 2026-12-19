import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/referrals/presentation/bloc/referral_config_cubit.dart';
import 'package:arena_soccer/features/ads/presentation/bloc/ads_cubit.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlight_config_cubit.dart';
import 'package:arena_soccer/features/album/presentation/bloc/album_event_cubit.dart';
import 'package:arena_soccer/features/achievements/presentation/bloc/achievements_cubit.dart';
import 'package:arena_soccer/features/achievements/presentation/widgets/achievements_sync.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_state.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_state.dart';
import 'package:arena_soccer/features/notifications/presentation/widgets/push_topics_listener.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/bloc/organizer_mode_cubit.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_cubit.dart';
import 'package:arena_soccer/features/player_requests/presentation/bloc/my_player_cubit.dart';
import 'package:arena_soccer/features/team_requests/presentation/bloc/owned_team_cubit.dart';
import 'package:arena_soccer/features/scoring/presentation/bloc/scoring_config_cubit.dart';
import 'package:arena_soccer/injection_container.dart';

// Cubits em route-level (lib/arena_app.dart):
// - LoginCubit         → loginPage
// - RegisterUserCubit  → registerUserPage
// - ChooseTeamCubit    → chooseTeamPage
// - HomeCubit          → home
// - NewsFormCubit      → registerNewsPage, publishAdPage
// - GoalNotificationCubit → goalNotificationPage
// - HighlightNewsCubit → highlightDetailsPage
// - HighlightFormCubit → registerHighlightPage
// - ManageHighlightsCubit → manageHighlightsPage
// - NotificationsPanelCubit → notificationsPanelPage
// - NewsFeedCubit      → home (usado pela NewsTab)
// Cubits criados dentro de widgets: HighlightsCubit (HighlightsCarousel)

class BlocsLoad extends StatelessWidget {
  const BlocsLoad({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Sessão — global: usuário logado e flag de admin usados no app todo
        BlocProvider<SessionCubit>(create: (_) => SessionCubit(sl(), sl(), sl(), sl(), sl(), sl())),

        // Região e temporada — global: filtram notícias, times, tabelas...
        BlocProvider<RegionCubit>(create: (_) => RegionCubit(sl(), sl(), sl(), sl(), sl())..load()),

        // Time do qual o usuário logado é dono ("Sou dono de time") — global:
        // libera ao dono a edição do elenco e do time.
        BlocProvider<OwnedTeamCubit>(create: (_) => OwnedTeamCubit(sl())),

        // Time em que o usuário logado joga ("Sou jogador" aprovado) — global:
        // o menu mostra "Jogador do {time}".
        BlocProvider<MyPlayerCubit>(create: (_) => MyPlayerCubit(sl(), sl())),

        // Parceiro ("Sou parceiro" aprovado) — global: libera notícias,
        // destaques e publicidade na região dele, com as permissões do admin.
        BlocProvider<PartnerCubit>(create: (_) => PartnerCubit(sl())),

        // Organizador de campeonato aprovado — global: o toggle torcedor/organizador
        // da home e as abas só com os campeonatos dele.
        BlocProvider<OrganizerModeCubit>(create: (_) => OrganizerModeCubit(sl(), sl(), sl(), sl())),

        // Álbum de figurinhas (evento do admin) — global: o selo flutuante da
        // home e o pacotinho do dia da conta.
        BlocProvider<AlbumEventCubit>(create: (_) => AlbumEventCubit(sl(), preferences: sl())),
        // Pontuações em vigor (Fantasy padrão e bolão): criada na 1ª tela que usa.
        BlocProvider<ScoringConfigCubit>(create: (_) => ScoringConfigCubit(sl(), sl())..follow()),

        // "Indique amigos" ligado/desligado pelo admin — global: menu, álbum e
        // o link de convite.
        BlocProvider<ReferralConfigCubit>(create: (_) => ReferralConfigCubit(sl(), sl())..start()),

        // Anúncios do AdMob (`config/anuncios` + consentimento) — global: o
        // feed e o banner das telas secundárias; criado na 1ª tela com anúncio.
        BlocProvider<AdsCubit>(create: (_) => AdsCubit(sl(), sl())..start()),

        // Prazo de exibição dos destaques dos parceiros (`config/destaques`,
        // cache de 1 h) — global: carrossel, área do parceiro, detalhe e formulário.
        BlocProvider<HighlightConfigCubit>(create: (_) => HighlightConfigCubit(sl())..start()),

        // Conquistas da conta logada — global: drawer, carteirinha, contagem
        // das ações (compartilhar, ler notícia) e comemoração ao desbloquear.
        BlocProvider<AchievementsCubit>(create: (_) => AchievementsCubit(sl(), sl(), sl(), sl(), sl(), sl())),
      ],
      // Tópicos de push acompanham a região e o time do coração.
      child: OwnedTeamSync(child: AchievementsSync(child: PushTopicsListener(child: child))),
    );
  }
}

/// Faz o [OwnedTeamCubit], o [MyPlayerCubit], o [PartnerCubit] e o
/// [OrganizerModeCubit] seguirem a conta logada.
class OwnedTeamSync extends StatelessWidget {
  final Widget child;

  const OwnedTeamSync({super.key, required this.child});

  /// Modo parceiro do admin: o [PartnerCubit] vira o parceiro simulado na
  /// região escolhida na home.
  static void _previewPartner(BuildContext context, SessionState session, String region) {
    final user = session.user;
    if (user == null) return;
    // Fica acima do MaterialApp (sem l10n): o nome da prévia sai nas telas.
    BlocProvider.of<PartnerCubit>(context).preview(userId: user.id, userName: user.name, region: region);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<SessionCubit, SessionState>(
          listenWhen: (previous, current) =>
              previous.user?.id != current.user?.id ||
              previous.isAdmin != current.isAdmin ||
              previous.inFanMode != current.inFanMode ||
              previous.inPartnerMode != current.inPartnerMode,
          listener: (context, state) {
            // Modos torcedor e parceiro do admin: como uma conta comum, sem
            // atleta, time nem campeonatos; no parceiro, a parceria é simulada.
            final uid = state.inFanMode || state.inPartnerMode ? null : state.user?.id;
            BlocProvider.of<OwnedTeamCubit>(context).follow(uid);
            BlocProvider.of<MyPlayerCubit>(context).follow(uid);
            if (state.inPartnerMode) {
              _previewPartner(context, state, BlocProvider.of<RegionCubit>(context).state.selectedRegion);
            } else {
              BlocProvider.of<PartnerCubit>(context).follow(uid);
            }
            BlocProvider.of<OrganizerModeCubit>(context).follow(uid, isAdmin: state.isAdmin);
            BlocProvider.of<AlbumEventCubit>(context).follow(state.user?.id, isAdmin: state.isAdmin);
          },
        ),
        // A prévia do parceiro acompanha a região escolhida na home.
        BlocListener<RegionCubit, RegionState>(
          listenWhen: (previous, current) => previous.selectedRegion != current.selectedRegion,
          listener: (context, region) {
            final session = BlocProvider.of<SessionCubit>(context).state;
            if (session.inPartnerMode) _previewPartner(context, session, region.selectedRegion);
          },
        ),
      ],
      child: child,
    );
  }
}
