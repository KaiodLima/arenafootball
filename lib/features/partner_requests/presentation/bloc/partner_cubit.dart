import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/errors/failure.dart';
import 'package:arena_soccer/features/partner_requests/data/dtos/partner_request_dto.dart';
import 'package:arena_soccer/features/partner_requests/domain/usecases/watch_my_partner_request_usecase.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_state.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';

/// Global: acompanha `solicitacoes_parceiro/{uid}` da conta logada (o
/// `OwnedTeamSync` chama [follow] quando a sessão muda). As telas usam o
/// [PartnerState] para liberar ao parceiro o que ele pode publicar.
class PartnerCubit extends Cubit<PartnerState> {
  final WatchMyPartnerRequestUseCase watchMyPartnerRequestUseCase;
  StreamSubscription<Either<Failure, PartnerRequestDTO?>>? _subscription;
  String? _userId;

  PartnerCubit(this.watchMyPartnerRequestUseCase) : super(const PartnerState());

  void follow(String? userId) {
    // Saindo da prévia, volta a seguir a conta mesmo com o mesmo uid.
    if (userId == _userId && !state.preview) return;
    _userId = userId;
    _subscription?.cancel();
    emit(const PartnerState());
    if (userId == null) return;
    // Falha de leitura: segue como "não é parceiro" (as regras é que protegem).
    _subscription = watchMyPartnerRequestUseCase(userId).listen((response) {
      if (response.isRight) emit(PartnerState(request: response.right));
    });
  }

  /// Modo parceiro do admin: um parceiro simulado e aprovado, com as
  /// permissões padrão ([PartnerPermissions]) na [region] escolhida na home.
  /// Só visualização (as telas bloqueiam o que grava); sem leitura nenhuma.
  /// O [follow] sai da prévia.
  void preview({required String userId, required String userName, required String region, String name = ''}) {
    _subscription?.cancel();
    _subscription = null;
    _userId = userId;
    emit(PartnerState(
      preview: true,
      request: PartnerRequestDTO(
        userId: userId,
        userName: userName,
        name: name,
        region: region,
        status: PlayerRequestStatus.approved,
      ),
    ));
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
