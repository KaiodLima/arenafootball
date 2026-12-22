import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:arena_soccer/core/utils/app_logger.dart';
import 'package:arena_soccer/features/championships/domain/usecases/get_season_championships_usecase.dart';
import 'package:arena_soccer/features/matches/data/dtos/match_dto.dart';
import 'package:arena_soccer/features/matches/domain/match_schedule_sheet.dart';
import 'package:arena_soccer/features/matches/presentation/bloc/matches_state.dart';
import 'package:arena_soccer/features/matches/presentation/export/match_schedule_pdf.dart';
import 'package:arena_soccer/features/matches/presentation/export/pdf_support.dart';
import 'package:arena_soccer/injection_container.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_images.dart';

/// Escudos baixados para o PDF (no máximo, para não demorar).
const int _maxCrests = 40;

bool _exporting = false;

/// Escudos dos times das partidas visíveis (nome → URL), pelo que a lista já carregou.
Map<String, String> matchScheduleCrests(MatchesState state) => {
      for (final m in state.visibleMatches)
        for (final team in [m.homeTeam, m.awayTeam])
          if (state.crestOf(team) case final url? when url.isNotEmpty) team: url,
    };

/// Gera o PDF da tabela de jogos com as [matches] da tela (sem leitura nova
/// das partidas) e abre a prévia (imprimir/compartilhar/salvar).
/// [crests]: escudo por nome do time. Sem [championshipTitle], o título e a
/// logo saem das competições da temporada pelo cache.
Future<void> showMatchScheduleExport(
  BuildContext context, {
  required List<MatchDTO> matches,
  required String season,
  String region = '',
  int? championshipId,
  String? championshipTitle,
  String logoUrl = '',
  String? teamFilter,
  Map<String, String> crests = const {},
}) async {
  if (_exporting || matches.isEmpty) return;
  _exporting = true;
  final l10n = AppLocalizations.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  // Carregando bloqueante enquanto o documento é montado.
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PopScope(
      canPop: false,
      child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
    ),
  );
  var loading = true;
  void closeLoading() {
    if (loading) navigator.pop();
    loading = false;
  }

  try {
    var title = championshipTitle ?? '';
    var logo = logoUrl;
    final id = championshipId ?? 0;
    if (title.isEmpty && id > 0) {
      final response = await sl<GetSeasonChampionshipsCacheFirstUseCase>().latest(season);
      response.fold((_) {}, (list) {
        for (final c in list) {
          if (c.championshipId == id) {
            title = c.title;
            if (logo.isEmpty) logo = c.artLogoUrls.firstOrNull ?? '';
          }
        }
      });
    }
    if (title.isEmpty) title = id > 0 ? l10n.pdfChampionship : l10n.matchesAllGamesTitle;

    final teams = {
      for (final m in matches) ...[m.homeTeam, m.awayTeam]
    }.where((t) => (crests[t] ?? '').isNotEmpty).take(_maxCrests).toList();
    final downloads = await Future.wait([
      rootBundle.load(AppImages.logo).then((d) => d.buffer.asUint8List()).catchError((_) => Uint8List(0)),
      downloadPdfImage(logo).then((b) => b ?? Uint8List(0)),
      for (final t in teams) downloadPdfImage(crests[t]!).then((b) => b ?? Uint8List(0)),
    ]);
    Uint8List? orNull(Uint8List bytes) => bytes.isEmpty ? null : bytes;
    final fonts = await loadPdfFonts();
    final sheet = MatchScheduleSheet.of(matches, year: int.tryParse(season) ?? DateTime.now().year);
    final bytes = await buildMatchSchedulePdf(
      sheet: sheet,
      texts: MatchSchedulePdfTexts.of(l10n),
      championship: title,
      subtitle: [region, season].where((t) => t.trim().isNotEmpty).join('  ·  '),
      generatedAt: DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now()),
      teamFilter: teamFilter,
      crests: {
        for (var i = 0; i < teams.length; i++)
          if (downloads[i + 2].isNotEmpty) teams[i]: downloads[i + 2],
      },
      logo: orNull(downloads[0]),
      championshipLogo: orNull(downloads[1]),
      font: fonts?.regular,
      fontBold: fonts?.bold,
    );
    closeLoading();
    await Printing.layoutPdf(onLayout: (_) async => bytes, name: MatchScheduleSheet.fileName(title));
  } catch (e) {
    AppLogger.e('showMatchScheduleExport', name: 'MatchScheduleExport', error: e);
    closeLoading();
    if (context.mounted) showSnackBar(context: context, message: l10n.matchScheduleExportError, isSuccess: false);
  } finally {
    closeLoading();
    _exporting = false;
  }
}
