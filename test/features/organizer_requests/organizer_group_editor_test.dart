import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/championships/data/dtos/group_dto.dart';
import 'package:arena_soccer/features/organizer_requests/presentation/page/organizer_groups_page.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/team_picker_sheet.dart';

List<TeamDTO> _teams(int n) => [for (var i = 0; i < n; i++) TeamDTO(id: 't$i', name: 'Time número $i')];

/// Abre a folha do grupo como a página faz e guarda o resultado.
Future<void> _open(WidgetTester tester, List<TeamDTO> teams, ValueSetter<GroupDTO?> onResult) async {
  await tester.pumpWidget(MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('pt'),
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () async {
              final group = await showModalBottomSheet<GroupDTO>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                builder: (_) => SafeArea(
                  top: false,
                  child: OrganizerGroupEditor(group: null, suggestedName: 'A', allTeams: teams, freeTeams: teams),
                ),
              );
              onResult(group);
            },
            child: const Text('abrir'),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('grupo com 20 times numa tela pequena: sem estourar, salvar visível', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    GroupDTO? saved;
    await _open(tester, _teams(22), (g) => saved = g);
    expect(find.text('Times · 0/20'), findsOneWidget);
    expect(find.text('Nenhum time no grupo ainda'), findsOneWidget);

    // Seleção múltipla: no máximo 20; o 21º fica travado.
    await tester.tap(find.byKey(const ValueKey('group-editor-add')));
    await tester.pumpAndSettle();
    final list = find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable)).first;
    // Na ordem da lista (alfabética), descendo.
    final ids = [for (final t in _teams(22)) t]..sort((a, b) => a.name.compareTo(b.name));
    for (final team in ids) {
      final tile = find.byKey(ValueKey('team-multi-id:${team.id}'), skipOffstage: false);
      await tester.scrollUntilVisible(tile, 60, scrollable: list);
      await tester.tap(tile);
      await tester.pump();
    }
    expect(find.text('20 de 20 selecionados'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('team-multi-add')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Times · 20/20'), findsOneWidget);
    // Cheio: some o "Adicionar times"; o "Salvar" segue na tela.
    expect(find.byKey(const ValueKey('group-editor-add')), findsNothing);
    final save = find.byKey(const ValueKey('group-editor-save'));
    expect(tester.getBottomLeft(save).dy, lessThanOrEqualTo(640));

    // Tirar um time pelo "x".
    await tester.tap(find.descendant(
        of: find.byKey(const ValueKey('group-editor-team-id:t0')), matching: find.byIcon(Icons.close_rounded)));
    await tester.pumpAndSettle();
    expect(find.text('Times · 19/20'), findsOneWidget);
    expect(find.byKey(const ValueKey('group-editor-add')), findsOneWidget);

    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(saved!.teams.where((t) => t.isNotEmpty), hasLength(19));
    expect(tester.takeException(), isNull);
  });

  testWidgets('seletor múltiplo: busca, limite e devolve os marcados', (tester) async {
    List<TeamDTO>? picked;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async =>
                picked = await showTeamMultiPickerSheet(context, title: 'Times', teams: _teams(5), maxSelected: 2),
            child: const Text('abrir'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('team-multi-id:t1')));
    await tester.tap(find.byKey(const ValueKey('team-multi-id:t3')));
    await tester.pump();
    // Limite: o terceiro não marca.
    await tester.tap(find.byKey(const ValueKey('team-multi-id:t0')));
    await tester.pump();
    expect(find.text('Adicionar (2)'), findsOneWidget);
    // Busca.
    await tester.enterText(find.byType(TextField), 'número 4');
    await tester.pump();
    expect(find.byKey(const ValueKey('team-multi-id:t4')), findsOneWidget);
    expect(find.byKey(const ValueKey('team-multi-id:t1')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('team-multi-add')));
    await tester.pumpAndSettle();
    expect(picked!.map((t) => t.id), ['t1', 't3']);
  });
}
