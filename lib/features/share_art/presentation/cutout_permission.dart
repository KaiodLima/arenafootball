import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/bloc/organizer_mode_cubit.dart';
import 'package:arena_soccer/features/players/data/dtos/player_dto.dart';
import 'package:arena_soccer/features/share_art/domain/player_cutout.dart';
import 'package:arena_soccer/features/team_requests/presentation/bloc/owned_team_cubit.dart';

/// Quem abre a arte pode gravar o recorte no atleta ([canSavePlayerCutout])?
/// Pela sessão (admin de verdade: as regras não olham o modo de visão), pelo
/// time de que a conta é dona e pelos campeonatos que ela organiza.
bool canSaveCutoutFrom(BuildContext context, PlayerDTO player) {
  final session = context.read<SessionCubit>().state;
  final owned = context.read<OwnedTeamCubit>().state;
  final organizer = context.read<OrganizerModeCubit>().state;
  return canSavePlayerCutout(
    player: player,
    isAdmin: session.isAccountAdmin,
    uid: session.user?.id ?? '',
    ownsTeam: (id, name) => owned.owns(id: id, name: name),
    organizerChampionships: {for (final c in organizer.championships) c.championshipId},
  );
}
