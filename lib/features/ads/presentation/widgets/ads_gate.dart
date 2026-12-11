import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/ads/data/dtos/ads_config_dto.dart';
import 'package:arena_soccer/features/ads/domain/ads_visibility.dart';
import 'package:arena_soccer/features/ads/presentation/bloc/ads_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_state.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_cubit.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_state.dart';

/// Decide se a conta vê anúncio (`adsVisible`) e entrega a configuração ao
/// [builder]; nula = sem anúncio. Sem os cubits na árvore (testes de widget
/// das telas) = sem anúncio.
class AdsGate extends StatelessWidget {
  final Widget Function(BuildContext context, AdsConfigDTO? config) builder;

  const AdsGate({super.key, required this.builder});

  static T? _find<T extends StateStreamableSource<Object?>>(BuildContext context) {
    try {
      // `context.read` repassa o ProviderNotFoundException (o BlocProvider.of
      // troca por um FlutterError).
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ads = _find<AdsCubit>(context);
    final session = _find<SessionCubit>(context);
    final partner = _find<PartnerCubit>(context);
    if (ads == null || session == null || partner == null) return builder(context, null);

    return BlocBuilder<AdsCubit, AdsState>(
      bloc: ads,
      builder: (context, adsState) => BlocBuilder<SessionCubit, SessionState>(
        bloc: session,
        buildWhen: (previous, current) => previous.isAccountAdmin != current.isAccountAdmin,
        builder: (context, sessionState) => BlocBuilder<PartnerCubit, PartnerState>(
          bloc: partner,
          buildWhen: (previous, current) => previous.isPartner != current.isPartner,
          builder: (context, partnerState) {
            final visible = adsVisible(
              config: adsState.config,
              ready: adsState.ready,
              isAccountAdmin: sessionState.isAccountAdmin,
              isPartner: partnerState.isPartner,
            );
            return builder(context, visible ? adsState.config : null);
          },
        ),
      ),
    );
  }
}
