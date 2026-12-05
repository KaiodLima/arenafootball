import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/voting/data/dtos/voting_rules_dto.dart';
import 'package:arena_soccer/features/voting/domain/elected_player.dart';
import 'package:arena_soccer/features/voting/domain/usecases/get_elected_player_usecase.dart';
import 'package:arena_soccer/features/voting/domain/voting_outcome.dart';
import 'package:arena_soccer/features/voting/presentation/bloc/elected_player_cubit.dart';
import 'package:arena_soccer/features/voting/presentation/bloc/elected_player_state.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/close_voting_preview_sheet.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

class _UseCase implements GetElectedPlayerUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Cubit com o estado fixo (sem leitura).
class _Cubit extends ElectedPlayerCubit {
  _Cubit(ElectedPlayerState state) : super(_UseCase()) {
    emit(state);
  }
}

const _ranking = [
  VoteTally(playerName: 'Kaio', team: 'Real', votes: 9),
  VoteTally(playerName: 'Zé', team: 'Lava Jato', votes: 3),
];

Future<CloseVotingChoice?> _open(WidgetTester tester, ElectedPlayerState state, {String? tap}) async {
  tester.view.physicalSize = const Size(1400, 3000);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  CloseVotingChoice? choice;
  var closed = false;
  await tester.pumpWidget(MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('pt'),
    home: MediaQuery(
      data: const MediaQueryData(size: Size(700, 1500), disableAnimations: true),
      child: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              choice = await showModalBottomSheet<CloseVotingChoice>(
                context: context,
                isScrollControlled: true,
                builder: (_) => BlocProvider<ElectedPlayerCubit>(
                  create: (_) => _Cubit(state),
                  child: const CloseVotingPreviewSheet(),
                ),
              );
              closed = true;
            },
            child: const Text('abrir'),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('abrir'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  if (tap != null) {
    await tester.tap(find.byKey(ValueKey(tap)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(closed, isTrue);
  }
  return choice;
}

void main() {
  testWidgets('prévia: o líder com votos e %, o ranking e o selo "só você vê"', (tester) async {
    await _open(
      tester,
      const SuccessElectedPlayerState(
        result: VotingResult(
          elected: ElectedPlayer(playerName: 'Kaio', team: 'Real', votes: 9),
          ranking: _ranking,
        ),
      ),
    );
    expect(find.text('Resultado da votação'), findsOneWidget);
    expect(find.text('Prévia · só você vê'), findsOneWidget);
    expect(find.text('Kaio'), findsWidgets);
    expect(find.text('Zé'), findsOneWidget);
    expect(find.textContaining('75%'), findsWidgets);
    expect(find.text('Encerrar e divulgar'), findsOneWidget);
  });

  testWidgets('prévia sem eleito: mostra o motivo', (tester) async {
    await _open(
      tester,
      const SuccessElectedPlayerState(
        result: VotingResult(
          outcome: VotingOutcome(
            reason: VotingOutcomeReason.notEnoughVotes,
            totalVotes: 12,
            leaderPercent: 75,
            rules: VotingRulesDTO(),
          ),
          ranking: _ranking,
        ),
      ),
    );
    expect(find.text('Sem melhor da partida'), findsOneWidget);
    expect(find.textContaining('Mínimo de 20 votos'), findsOneWidget);
  });

  const result = SuccessElectedPlayerState(
    result: VotingResult(elected: ElectedPlayer(playerName: 'Kaio', team: 'Real', votes: 9), ranking: _ranking),
  );

  testWidgets('"Encerrar e divulgar" devolve publish', (tester) async {
    expect(await _open(tester, result, tap: 'voting-preview-publish'), CloseVotingChoice.publish);
  });

  testWidgets('"Definir outro craque" devolve manual', (tester) async {
    expect(await _open(tester, result, tap: 'voting-preview-manual'), CloseVotingChoice.manual);
  });

  testWidgets('"Manter aberta" não escolhe nada', (tester) async {
    expect(await _open(tester, result, tap: 'voting-preview-keep'), isNull);
  });
}
