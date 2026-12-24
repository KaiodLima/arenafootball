import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/athlete_showcase/presentation/bloc/athlete_showcase_cubit.dart';
import 'package:arena_soccer/features/players/presentation/bloc/player_profile_cubit.dart';
import 'package:arena_soccer/injection_container.dart';

/// Cubits do perfil do atleta: a rota do perfil e a aba Perfil da home usam
/// os mesmos.
List<BlocProvider> playerProfileProviders() => [
      BlocProvider<PlayerProfileCubit>(
        create: (_) => PlayerProfileCubit(
            sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl()),
      ),
      BlocProvider<AthleteShowcaseCubit>(create: (_) => AthleteShowcaseCubit(sl(), sl(), sl())),
    ];
