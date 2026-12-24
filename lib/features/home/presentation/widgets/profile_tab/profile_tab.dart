import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_state.dart';
import 'package:arena_soccer/features/home/presentation/widgets/profile_tab/profile_account_strip.dart';
import 'package:arena_soccer/features/home/presentation/widgets/profile_tab/profile_no_athlete_view.dart';
import 'package:arena_soccer/features/player_requests/presentation/bloc/my_player_cubit.dart';
import 'package:arena_soccer/features/player_requests/presentation/bloc/my_player_state.dart';
import 'package:arena_soccer/features/players/presentation/page/player_profile_page.dart';
import 'package:arena_soccer/features/players/presentation/player_profile_providers.dart';

/// Cubit global, se houver (testes e prévias montam a aba sem ele).
T? maybeCubit<T extends StateStreamableSource<Object?>>(BuildContext context) {
  try {
    return BlocProvider.of<T>(context);
  } catch (_) {
    return null;
  }
}

/// Monta o perfil do atleta embutido (troca nos testes, que não têm o DI).
typedef ProfileAthleteBuilder = Widget Function(String playerId, String? season, Widget top);

/// Aba Perfil da home ("Eu"), que se adapta à conta:
/// - com atleta: o perfil do atleta embutido (vitrine, títulos e números) com
///   a faixa da conta em cima;
/// - logada sem atleta: a conta, o convite "Sou jogador" com a prévia da
///   vitrine e os atalhos;
/// - convidado: a chamada para entrar.
class ProfileTab extends StatelessWidget {
  final ProfileAthleteBuilder? athleteBuilder;

  const ProfileTab({super.key, this.athleteBuilder});

  static Widget _athlete(String playerId, String? season, Widget top) => MultiBlocProvider(
        // Um perfil por atleta: trocar de atleta (modo jogador do admin) refaz os cubits.
        key: ValueKey('profile-athlete-$playerId-$season'),
        providers: playerProfileProviders(),
        child: PlayerProfilePage(playerId: playerId, season: season, embedded: true, top: top),
      );

  @override
  Widget build(BuildContext context) {
    final user = context.select<SessionCubit, SessionState>((cubit) => cubit.state).user;
    if (user == null) return const ProfileGuestView();

    final myPlayer =
        maybeCubit<MyPlayerCubit>(context) == null ? const MyPlayerState() : context.watch<MyPlayerCubit>().state;
    final playerId = myPlayer.playerId;
    if (playerId != null) {
      return (athleteBuilder ?? _athlete)(playerId, myPlayer.season, ProfileAccountStrip(user: user));
    }
    return ProfileNoAthleteView(user: user, request: myPlayer.request);
  }
}
