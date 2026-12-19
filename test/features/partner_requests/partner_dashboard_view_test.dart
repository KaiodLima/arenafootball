import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_config_dto.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlight_config_cubit.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/data/dtos/pending_news_dto.dart';
import 'package:arena_soccer/features/partner_requests/data/dtos/partner_request_dto.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_slots.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_request_state.dart';
import 'package:arena_soccer/features/partner_requests/presentation/widgets/partner_dashboard/partner_dashboard_view.dart';
import 'package:arena_soccer/features/partner_requests/presentation/widgets/partner_preview_notice.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/l10n/app_localizations_pt.dart';

final _now = DateTime.utc(2026, 12, 19, 15);

const _partner = PartnerRequestDTO(
  userId: 'p1',
  name: 'Rádio Floresta',
  region: 'Floresta',
  status: PlayerRequestStatus.approved,
);

class _Config extends Cubit<HighlightConfigDTO> implements HighlightConfigCubit {
  _Config() : super(const HighlightConfigDTO(enabled: true, reactivateVideos: 3));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Vagas: 1 de 3 notícias, os 2 destaques e a publicidade usados.
PartnerSlotUsage _slots() => PartnerSlotUsage(
      newsIds: PartnerSlots.newsIds('p1', 3, _now),
      takenNews: {PartnerSlots.newsId('p1', 0, _now)},
      highlightIds: PartnerSlots.highlightIds('p1', 2),
      takenHighlights: PartnerSlots.highlightIds('p1', 2).toSet(),
      adIds: PartnerSlots.adIds('p1', 1, _now),
      takenAds: const {},
    );

final _expired = HighlightDTO(
  id: 'dest0_p1',
  title: 'Loja do Zé',
  authorId: 'p1',
  expiresAt: _now.subtract(const Duration(days: 1)),
  expired: true,
);
final _onAir = HighlightDTO(
  id: 'dest1_p1',
  title: 'Rádio ao vivo',
  authorId: 'p1',
  isVisible: true,
  expiresAt: _now.add(const Duration(days: 6)),
);

const _news = NewsDTO(id: 'not0', title: 'Peneira no sábado', isVisible: true, authorId: 'p1');
const _hidden = NewsDTO(id: 'not1', title: 'Rascunho', isVisible: false, authorId: 'p1');
const _ad = NewsDTO(id: 'pub0', tag: NewsDTO.adTag, title: 'Promoção', isVisible: true, authorId: 'p1');
const _rejected = PendingNewsDTO(
  news: NewsDTO(id: 'pend0', title: 'Quarta notícia'),
  status: PendingNewsStatus.rejected,
  reason: 'Repetida',
);

class _Calls {
  final published = <String>[];
  final deletedHighlights = <String>[];
}

Future<_Calls> _pump(
  WidgetTester tester, {
  PartnerRequestDTO partner = _partner,
  PartnerSlotUsage? slots,
  List<HighlightDTO> highlights = const [],
  List<NewsDTO> posts = const [],
  List<PendingNewsDTO> pending = const [],
  bool preview = false,
}) async {
  tester.view.physicalSize = const Size(720, 2800);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final calls = _Calls();
  await tester.pumpWidget(BlocProvider<HighlightConfigCubit>(
    create: (_) => _Config(),
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      onGenerateRoute: (settings) => MaterialPageRoute(builder: (_) => const Scaffold(body: Text('rota'))),
      home: Scaffold(
        body: PartnerDashboardView(
          state: ReadyPartnerRequestState(
            request: partner,
            slots: slots,
            highlights: highlights,
            myNews: posts,
            pendingNews: pending,
          ),
          preview: preview,
          now: _now,
          onPublish: (route, {arguments}) async => calls.published.add(route),
          onDeleteHighlight: (h) => calls.deletedHighlights.add(h.id),
          onToggleLink: (_) {},
          onDeletePending: (_) {},
          onEditNews: (_) {},
          onDeleteNews: (_) {},
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return calls;
}

void main() {
  final l10n = AppLocalizationsPt();

  testWidgets('cabeçalho com nome, região e as vagas de hoje', (tester) async {
    await _pump(tester, slots: _slots());
    expect(find.text('Rádio Floresta'), findsOneWidget);
    expect(find.text('Floresta'), findsOneWidget);
    expect(find.text(l10n.partnerApprovedBadge), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('partner-quota-news')), matching: find.text('1/3')),
        findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('partner-quota-highlights')), matching: find.text('2/2')),
        findsOneWidget);
    expect(find.text(l10n.partnerQuotaAllInUse), findsOneWidget);
    expect(find.text(l10n.partnerQuotaFreeToday(2)), findsOneWidget);
  });

  testWidgets('sem as vagas carregadas: o limite e "por dia"', (tester) async {
    await _pump(tester);
    expect(find.descendant(of: find.byKey(const ValueKey('partner-quota-news')), matching: find.text('3')),
        findsOneWidget);
    expect(find.text(l10n.partnerQuotaPerDay), findsNWidgets(2));
    expect(find.text(l10n.partnerQuotaAtOnce), findsOneWidget);
  });

  testWidgets('atalhos só dos permitidos; cheio avisa e não abre', (tester) async {
    final calls = await _pump(
      tester,
      partner: _partner.copyWith(permissions: const PartnerPermissions(canAds: false)),
      slots: _slots(),
    );
    expect(find.byKey(const ValueKey('partner-publish-ads')), findsNothing);
    expect(find.byKey(const ValueKey('partner-quota-ads')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('partner-publish-highlights')));
    await tester.pump();
    expect(find.text(l10n.partnerHighlightLimit), findsOneWidget);
    expect(calls.published, isEmpty);

    await tester.tap(find.byKey(const ValueKey('partner-publish-news')));
    await tester.pump();
    expect(calls.published, [AppRoutes.registerNewsPage]);
  });

  testWidgets('sem nenhuma permissão: o aviso e sem atalhos', (tester) async {
    await _pump(
      tester,
      partner: _partner.copyWith(
        permissions: const PartnerPermissions(canNews: false, canHighlights: false, canAds: false),
      ),
    );
    expect(find.text(l10n.partnerNothingAllowed), findsOneWidget);
    expect(find.byKey(const ValueKey('partner-publish-news')), findsNothing);
  });

  testWidgets('"Precisa de atenção" aparece com o vencido e a rejeitada; o toque leva à aba', (tester) async {
    await _pump(tester, highlights: [_onAir, _expired], pending: const [_rejected]);
    expect(find.byKey(const ValueKey('partner-attention')), findsOneWidget);
    expect(find.text(l10n.partnerAttentionExpired(3)), findsOneWidget);
    expect(find.text(l10n.partnerAttentionRejected), findsOneWidget);
    expect(find.text(l10n.playerRequestReason('Repetida')), findsOneWidget);

    // Vencido primeiro na grade.
    final expiredTile = tester.getTopLeft(find.byKey(const ValueKey('partner-highlight-dest0_p1')));
    final onAirTile = tester.getTopLeft(find.byKey(const ValueKey('partner-highlight-dest1_p1')));
    expect(expiredTile.dx, lessThan(onAirTile.dx));

    await tester.tap(find.byKey(const ValueKey('partner-attention-pend0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('partner-pending-pend0')), findsOneWidget);
    expect(find.byKey(const ValueKey('partner-highlight-dest0_p1')), findsNothing);
  });

  testWidgets('sem nada pendente, sem "Precisa de atenção"', (tester) async {
    await _pump(tester, highlights: [_onAir], posts: const [_news]);
    expect(find.byKey(const ValueKey('partner-attention')), findsNothing);
  });

  testWidgets('abas com as contagens; "Aguardando" só com pendentes', (tester) async {
    await _pump(tester, highlights: [_onAir], posts: const [_news, _ad]);
    expect(
        find.descendant(of: find.byKey(const ValueKey('partner-tab-highlights')), matching: find.text('1')),
        findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('partner-tab-posts')), matching: find.text('2')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('partner-tab-waiting')), findsNothing);

    await _pump(tester, pending: const [_rejected]);
    expect(find.byKey(const ValueKey('partner-tab-waiting')), findsOneWidget);
  });

  testWidgets('menu do destaque: editar abre o formulário e excluir chama o callback', (tester) async {
    final calls = await _pump(tester, highlights: [_onAir]);
    await tester.tap(find.byKey(const ValueKey('partner-highlight-menu-dest1_p1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.commonEdit));
    await tester.pumpAndSettle();
    expect(calls.published, [AppRoutes.registerHighlightPage]);

    await tester.tap(find.byKey(const ValueKey('partner-highlight-menu-dest1_p1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.commonDelete));
    await tester.pumpAndSettle();
    expect(calls.deletedHighlights, ['dest1_p1']);
  });

  testWidgets('vazio: estado vazio com "Criar destaque" e "Publicar notícia"', (tester) async {
    final calls = await _pump(tester);
    expect(find.byKey(const ValueKey('partner-highlights-empty')), findsOneWidget);
    await tester.tap(find.text(l10n.partnerCreateHighlight));
    await tester.pump();
    expect(calls.published, [AppRoutes.registerHighlightPage]);

    await tester.tap(find.byKey(const ValueKey('partner-tab-posts')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('partner-posts-empty')), findsOneWidget);
    await tester.tap(find.text(l10n.partnerPublishNewsAction));
    await tester.pump();
    expect(calls.published.last, AppRoutes.registerNewsPage);
  });

  testWidgets('filtro das publicações', (tester) async {
    await _pump(tester, posts: const [_news, _hidden, _ad]);
    await tester.tap(find.byKey(const ValueKey('partner-tab-posts')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('my-news-not0')), findsOneWidget);
    expect(find.byKey(const ValueKey('my-news-pub0')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('partner-filter-hidden')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('my-news-not1')), findsOneWidget);
    expect(find.byKey(const ValueKey('my-news-not0')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('partner-filter-ads')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('my-news-pub0')), findsOneWidget);
    expect(find.byKey(const ValueKey('my-news-not1')), findsNothing);
  });

  testWidgets('prévia do admin: nome simulado e o aviso', (tester) async {
    await _pump(tester, partner: _partner.copyWith(name: ''), preview: true);
    expect(find.text(l10n.partnerPreviewName), findsOneWidget);
    expect(find.byType(PartnerPreviewNotice), findsOneWidget);
  });

  testWidgets('360 px de largura sem estouro', (tester) async {
    tester.view.physicalSize = const Size(720, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final calls = _Calls();
    await tester.pumpWidget(BlocProvider<HighlightConfigCubit>(
      create: (_) => _Config(),
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: MediaQuery(
          data: const MediaQueryData(size: Size(360, 800), textScaler: TextScaler.linear(1.15)),
          child: Scaffold(
            body: PartnerDashboardView(
              state: ReadyPartnerRequestState(
                request: _partner.copyWith(name: 'Rádio Esportiva Floresta do Norte e Região'),
                slots: _slots(),
                highlights: [_expired, _onAir],
                myNews: const [_news, _hidden, _ad],
                pendingNews: const [_rejected],
              ),
              now: _now,
              onPublish: (route, {arguments}) async => calls.published.add(route),
              onDeleteHighlight: (_) {},
              onToggleLink: (_) {},
              onDeletePending: (_) {},
              onEditNews: (_) {},
              onDeleteNews: (_) {},
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.dragUntilVisible(
        find.byKey(const ValueKey('partner-tab-posts')), find.byType(CustomScrollView), const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('partner-tab-posts')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
