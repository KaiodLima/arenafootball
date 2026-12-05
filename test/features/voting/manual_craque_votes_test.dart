import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/voting/domain/elected_player.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/elected_player_card.dart';
import 'package:arena_soccer/features/voting/presentation/widgets/match_mvp_share_card.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';

const _elected = ElectedPlayer(playerName: 'Kaio', team: 'Real', votes: 3);
const _result = VotingResult(
  elected: _elected,
  ranking: [
    VoteTally(playerName: 'Zé', team: 'Lava Jato', votes: 9),
    VoteTally(playerName: 'Kaio', team: 'Real', votes: 3),
  ],
);
const _match = MatchDTO(id: 'm1', homeTeam: 'Lava Jato', awayTeam: 'Real', date: '15/11/2026', time: '18:00');

Widget _app(Widget child, {double width = 400}) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: MediaQuery(
        data: MediaQueryData(size: Size(width, 1400), disableAnimations: true),
        child: Scaffold(body: SingleChildScrollView(child: SizedBox(width: width, child: child))),
      ),
    );

void main() {
  testWidgets('cartão do eleito: com votos mostra a contagem; manual, não', (tester) async {
    tester.view.physicalSize = const Size(1400, 2800);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const ElectedPlayerCard(elected: _elected, share: 0.25), width: 700));
    await tester.pump();
    expect(find.textContaining('3 votos'), findsOneWidget);

    await tester
        .pumpWidget(_app(const ElectedPlayerCard(elected: _elected, share: 0.25, showVotes: false), width: 700));
    await tester.pump();
    expect(find.text('Kaio'), findsOneWidget);
    expect(find.textContaining('voto'), findsNothing);
    expect(find.textContaining('%'), findsNothing);
  });

  testWidgets('arte de compartilhar: manual sem % nem os mais votados', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const MatchMvpShareCard(match: _match, result: _result), width: 500));
    await tester.pump();
    expect(find.text('Zé'), findsOneWidget);

    await tester
        .pumpWidget(_app(const MatchMvpShareCard(match: _match, result: _result, showVotes: false), width: 500));
    await tester.pump();
    expect(find.text('Kaio'), findsOneWidget);
    expect(find.text('Zé'), findsNothing);
    expect(find.textContaining('voto'), findsNothing);
    expect(find.textContaining('%'), findsNothing);
  });
}
