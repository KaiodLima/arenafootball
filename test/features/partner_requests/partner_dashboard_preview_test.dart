import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_config_dto.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/highlights/presentation/bloc/highlight_config_cubit.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/news/data/dtos/pending_news_dto.dart';
import 'package:arena_soccer/features/partner_requests/data/dtos/partner_request_dto.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_slots.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_request_state.dart';
import 'package:arena_soccer/features/partner_requests/presentation/widgets/partner_dashboard/partner_dashboard_view.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

// Prévia em PNG fora do CI:
// PARTNER_PREVIEW=1 flutter test test/features/partner_requests/partner_dashboard_preview_test.dart
// → build/partner_previews/<caso>.png (tela de 360 px; `_tela` = o que cabe na 1ª dobra).

Future<void> _font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await loader.load();
}

final _now = DateTime.utc(2026, 12, 19, 15);

const _partner = PartnerRequestDTO(
  userId: 'p1',
  name: 'Rádio Esportiva Floresta',
  region: 'Floresta',
  status: PlayerRequestStatus.approved,
);

class _Config extends Cubit<HighlightConfigDTO> implements HighlightConfigCubit {
  _Config() : super(const HighlightConfigDTO(enabled: true, reactivateVideos: 3));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PartnerSlotUsage _slots({int news = 1, int highlights = 2, int ads = 0}) => PartnerSlotUsage(
      newsIds: PartnerSlots.newsIds('p1', 3, _now),
      takenNews: PartnerSlots.newsIds('p1', 3, _now).take(news).toSet(),
      highlightIds: PartnerSlots.highlightIds('p1', 3),
      takenHighlights: PartnerSlots.highlightIds('p1', 3).take(highlights).toSet(),
      adIds: PartnerSlots.adIds('p1', 1, _now),
      takenAds: PartnerSlots.adIds('p1', 1, _now).take(ads).toSet(),
    );

HighlightDTO _highlight(String id, String title, {int? days, bool visible = true, bool expired = false}) =>
    HighlightDTO(
      id: id,
      title: title,
      authorId: 'p1',
      isVisible: visible && !expired,
      expired: expired,
      reactivateVideos: expired ? 1 : 0,
      expiresAt: days == null ? null : _now.add(Duration(days: days)),
    );

final _posts = [
  NewsDTO(id: 'n1', title: 'Peneira do Floresta FC no sábado às 8h', date: _now.subtract(const Duration(hours: 3)),
      isVisible: true),
  NewsDTO(
      id: 'n2',
      tag: NewsDTO.adTag,
      title: 'Promoção de chuteiras na Loja do Zé',
      date: _now.subtract(const Duration(days: 1)),
      isVisible: true),
  NewsDTO(id: 'n3', title: 'Rascunho da cobertura da final', date: _now.subtract(const Duration(days: 4)),
      isVisible: false),
];

const _rejected = PendingNewsDTO(
  news: NewsDTO(id: 'p1', title: 'Quarta notícia do dia: entrevista com o técnico'),
  status: PendingNewsStatus.rejected,
  reason: 'Notícia repetida',
);
const _waiting = PendingNewsDTO(news: NewsDTO(id: 'p2', title: 'Resultado da rodada de domingo'));

void main() {
  Future<void> pump(WidgetTester tester, GlobalKey boundary, PartnerRequestState state,
      {bool preview = false, double height = 1300}) async {
    tester.view.physicalSize = Size(360 * 2, height * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(KeyedSubtree(
      key: UniqueKey(),
      child: BlocProvider<HighlightConfigCubit>(
        create: (_) => _Config(),
        child: RepaintBoundary(
          key: boundary,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('pt'),
            theme: ThemeData(fontFamily: 'Roboto'),
            home: Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                backgroundColor: AppColors.primaryDark,
                foregroundColor: AppColors.white,
                surfaceTintColor: AppColors.transparent,
                leading: const BackButton(),
                titleSpacing: 0,
                title: Text('Área do parceiro', style: AppTypography.title(color: AppColors.white).copyWith(fontSize: 20)),
              ),
              body: PartnerDashboardView(
                state: state,
                preview: preview,
                now: _now,
                onPublish: (route, {arguments}) async {},
                onDeleteHighlight: (_) {},
                onToggleLink: (_) {},
                onDeletePending: (_) {},
                onEditNews: (_) {},
                onDeleteNews: (_) {},
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('prévias da área do parceiro', (tester) async {
    await tester.runAsync(() async {
      await _font('Roboto', ['lib/assets/fonts/roboto/Roboto-Regular.ttf']);
      await _font('Montserrat', ['lib/assets/fonts/montserrat/Montserrat-VariableFont_wght.ttf']);
      final root = Platform.environment['FLUTTER_ROOT'] ?? '';
      await _font('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    });
    // Imagens da rede não carregam no teste: o cache pede a pasta temporária e
    // o erro da imagem fica só no log (o anel mostra o fundo cinza).
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => Directory.systemTemp.path,
    );
    final onError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.library == 'image resource service') return;
      onError?.call(details);
    };
    addTearDown(() => FlutterError.onError = onError);
    Directory('build/partner_previews').createSync(recursive: true);
    Future<void> shot(String name, GlobalKey key) async {
      final png = await tester.runAsync(() async {
        final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        return data!.buffer.asUint8List();
      });
      File('build/partner_previews/$name.png').writeAsBytesSync(png!);
    }

    final partner = _partner.copyWith(permissions: const PartnerPermissions(highlightLimit: 3));
    final full = ReadyPartnerRequestState(
      request: partner,
      slots: _slots(news: 3, highlights: 3, ads: 1),
      highlights: [
        _highlight('dest0_p1', 'Loja do Zé', days: 6),
        _highlight('dest1_p1', 'Rádio Floresta ao vivo', days: 12),
        _highlight('dest2_p1', 'Escolinha Craques do Amanhã', visible: false),
      ],
      myNews: _posts,
      pendingNews: const [_waiting],
    );
    var key = GlobalKey();
    await pump(tester, key, full);
    await shot('cheio', key);
    expect(tester.takeException(), isNull);
    key = GlobalKey();
    await pump(tester, key, full, height: 780);
    await shot('cheio_tela', key);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('partner-tab-posts')));
    await tester.pumpAndSettle();
    key = GlobalKey();
    await pump(tester, key, full);
    await tester.tap(find.byKey(const ValueKey('partner-tab-posts')));
    await tester.pumpAndSettle();
    await shot('cheio_publicacoes', key);

    key = GlobalKey();
    await pump(tester, key, ReadyPartnerRequestState(request: _partner, slots: _slots(news: 0, highlights: 0)));
    await shot('vazio', key);
    expect(tester.takeException(), isNull);

    final attention = ReadyPartnerRequestState(
      request: _partner,
      slots: _slots(news: 1, highlights: 2),
      highlights: [
        _highlight('dest0_p1', 'Rádio Floresta ao vivo', days: 9),
        _highlight('dest1_p1', 'Loja do Zé — chuteiras e camisas', expired: true, days: -1),
        _highlight('dest2_p1', 'Escolinha Craques do Amanhã', days: 2),
      ],
      myNews: _posts,
      pendingNews: const [_rejected, _waiting],
      unlinkedHighlights: const [HighlightDTO(id: 'h9', title: 'Arena Sports Bar', isVisible: true)],
    );
    key = GlobalKey();
    await pump(tester, key, attention, height: 1500);
    await shot('atencao', key);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('partner-attention-p1')));
    await tester.pumpAndSettle();
    await shot('atencao_aguardando', key);

    key = GlobalKey();
    await pump(tester, key, ReadyPartnerRequestState(request: _partner.copyWith(name: ''), slots: _slots(news: 0, highlights: 0)),
        preview: true);
    await shot('previa_admin', key);
    expect(tester.takeException(), isNull);
  }, skip: Platform.environment['PARTNER_PREVIEW'] != '1');
}
