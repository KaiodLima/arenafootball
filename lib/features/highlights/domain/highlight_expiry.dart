import 'package:equatable/equatable.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_config_dto.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/partner_requests/domain/partner_slots.dart';

/// Prazo de exibição do destaque do parceiro (regras puras; o servidor é o
/// `functions/src/highlight_expiry.ts`). Os do admin (sem `idAutor`) e todos
/// com o prazo desligado no `config/destaques` não têm prazo.
enum HighlightExpiryPhase {
  /// Sem prazo (admin ou prazo desligado).
  noLimit,

  /// Prazo ligado, destaque do parceiro ainda sem `exibeAte`: o servidor está
  /// gravando (gatilho na hora ou o preenchimento do `closeVotings`). Conta
  /// como no ar, sem limite, e não tem vídeo.
  pending,

  /// No ar até [HighlightExpiry.until].
  active,

  /// Vencido: some do carrossel; volta com os vídeos.
  expired,
}

class HighlightExpiry extends Equatable {
  final HighlightExpiryPhase phase;

  /// Fim do prazo (nulo em [HighlightExpiryPhase.noLimit] e [HighlightExpiryPhase.pending]).
  final DateTime? until;

  /// Vencido: vídeos já assistidos e quantos o admin pede.
  final int videosDone;
  final int videosNeeded;

  /// Dias que o vencido fica no ar depois de reativado.
  final int reactivateDays;

  const HighlightExpiry._({
    required this.phase,
    this.until,
    this.videosDone = 0,
    this.videosNeeded = 0,
    this.reactivateDays = 0,
  });

  static const HighlightExpiry noLimit = HighlightExpiry._(phase: HighlightExpiryPhase.noLimit);

  static const HighlightExpiry pending = HighlightExpiry._(phase: HighlightExpiryPhase.pending);

  /// Situação do [highlight] em [now] com a [config] do admin.
  factory HighlightExpiry.of(HighlightDTO highlight, HighlightConfigDTO config, DateTime now) {
    if (!config.enabled || highlight.authorId.isEmpty) return noLimit;
    final until = highlight.expiresAt;
    if (highlight.expired || (until != null && !until.isAfter(now))) {
      return HighlightExpiry._(
        phase: HighlightExpiryPhase.expired,
        until: until,
        videosDone: highlight.reactivateVideos.clamp(0, config.reactivateVideos).toInt(),
        videosNeeded: config.reactivateVideos,
        reactivateDays: config.reactivateDays,
      );
    }
    if (until == null) return pending;
    return HighlightExpiry._(phase: HighlightExpiryPhase.active, until: until);
  }

  bool get isExpired => phase == HighlightExpiryPhase.expired;

  bool get isActive => phase == HighlightExpiryPhase.active;

  /// Prazo sendo gravado pelo servidor ("Prazo sendo definido…").
  bool get isPending => phase == HighlightExpiryPhase.pending;

  /// Tem um prazo de verdade (no ar com `exibeAte` ou vencido). O [pending]
  /// fica de fora: sem data, sem vídeo e sem "Renovar prazo".
  bool get hasLimit => isActive || isExpired;

  /// Vídeos que faltam para reativar.
  int get videosLeft => (videosNeeded - videosDone).clamp(0, videosNeeded).toInt();

  /// Dias que faltam (arredondado para cima; no ar = pelo menos 1).
  int daysLeft(DateTime now) {
    final end = until;
    if (end == null || !isActive) return 0;
    final minutes = end.difference(now).inMinutes;
    return minutes <= 0 ? 0 : (minutes / Duration.minutesPerDay).ceil();
  }

  @override
  List<Object?> get props => [phase, until, videosDone, videosNeeded, reactivateDays];
}

/// O destaque aparece no carrossel para todos: visível e não vencido pelo
/// relógio (some na hora, mesmo antes da limpeza do servidor).
bool highlightOnCarousel(HighlightDTO highlight, HighlightConfigDTO config, DateTime now) =>
    highlight.isVisible && !HighlightExpiry.of(highlight, config, now).isExpired;

/// Vídeos do destaque já ganhos no dia de Brasília [day] (`indicacoes/{uid}.videosDestaqueDia`).
class HighlightVideoDay extends Equatable {
  final String day;
  final int count;

  const HighlightVideoDay({this.day = '', this.count = 0});

  factory HighlightVideoDay.fromMap(Object? data) {
    if (data is! Map) return const HighlightVideoDay();
    final count = data['qtd'];
    return HighlightVideoDay(day: data['dia']?.toString() ?? '', count: count is num ? count.toInt() : 0);
  }

  @override
  List<Object?> get props => [day, count];
}

/// Vídeos que o parceiro ainda pode assistir hoje (reativar + "+1 dia").
int highlightVideosLeftToday({required int perDay, required HighlightVideoDay day, required DateTime now}) {
  final used = day.day == PartnerSlots.brasiliaDay(now) ? day.count : 0;
  return (perDay - used).clamp(0, perDay).toInt();
}

/// `custom_data` do vídeo premiado do destaque (o `adReward` lê o prefixo).
const String highlightRewardPrefix = 'destaque:';
