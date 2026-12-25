import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_ranking.dart';

/// Conversões do doc `ranking_falta/{uid}` e do cache local.
abstract final class FreeKickRankingDTO {
  static const String collection = 'ranking_falta';

  static int _int(Object? v) => (v as num?)?.toInt() ?? 0;

  static DateTime? _date(Object? v) => v is Timestamp ? v.toDate().toUtc() : null;

  /// Linha da aba [scope] lida do doc.
  static FreeKickRankingEntry entryOf(Map<String, dynamic> data, String id, FreeKickRankingScope scope) {
    final week = scope == FreeKickRankingScope.week;
    return FreeKickRankingEntry(
      uid: data['uid']?.toString() ?? id,
      name: data['nome']?.toString() ?? '',
      photoUrl: data['urlImagem']?.toString() ?? '',
      regionId: data['idRegiao']?.toString() ?? '',
      points: _int(week ? data['melhorSemana'] : data['melhor']),
      level: _int(week ? data['faseSemana'] : data['faseMelhor']).clamp(1, FreeKickRankingLimits.maxLevel),
      at: _date(week ? data['melhorSemanaEm'] : data['melhorEm']),
    );
  }

  static FreeKickRankingRecord recordOf(Map<String, dynamic> data) => FreeKickRankingRecord(
        best: _int(data['melhor']),
        bestGoals: _int(data['golsMelhor']),
        bestLevel: _int(data['faseMelhor']).clamp(1, FreeKickRankingLimits.maxLevel),
        bestAt: _date(data['melhorEm']),
        weekStart: _date(data['inicioSemana']),
        weekBest: _int(data['melhorSemana']),
        weekGoals: _int(data['golsSemana']),
        weekLevel: _int(data['faseSemana']).clamp(1, FreeKickRankingLimits.maxLevel),
        weekBestAt: _date(data['melhorSemanaEm']),
      );

  /// Doc completo para gravar (a hora do servidor em `atualizadoEm`).
  static Map<String, dynamic> toFirestore({
    required String uid,
    required String name,
    required String photoUrl,
    required String regionId,
    required FreeKickRankingRecord record,
  }) {
    final trimmed = name.trim();
    return {
      'uid': uid,
      'nome': trimmed.length > FreeKickRankingLimits.nameMaxLength
          ? trimmed.substring(0, FreeKickRankingLimits.nameMaxLength)
          : trimmed,
      'urlImagem': photoUrl.length > 500 ? '' : photoUrl,
      'idRegiao': regionId,
      'melhor': record.best,
      'golsMelhor': record.bestGoals,
      'faseMelhor': record.bestLevel,
      'melhorEm': Timestamp.fromDate(record.bestAt ?? DateTime.now()),
      'inicioSemana': Timestamp.fromDate(record.weekStart!),
      'melhorSemana': record.weekBest,
      'golsSemana': record.weekGoals,
      'faseSemana': record.weekLevel,
      'melhorSemanaEm': Timestamp.fromDate(record.weekBestAt ?? DateTime.now()),
      'atualizadoEm': FieldValue.serverTimestamp(),
    };
  }

  // ---- Cache ----

  static Map<String, dynamic> entryToCache(FreeKickRankingEntry e) => {
        'uid': e.uid,
        'nome': e.name,
        'urlImagem': e.photoUrl,
        'idRegiao': e.regionId,
        'pontos': e.points,
        'fase': e.level,
        if (e.at != null) 'em': e.at!.millisecondsSinceEpoch,
      };

  static FreeKickRankingEntry entryFromCache(Map<String, dynamic> m) => FreeKickRankingEntry(
        uid: m['uid']?.toString() ?? '',
        name: m['nome']?.toString() ?? '',
        photoUrl: m['urlImagem']?.toString() ?? '',
        regionId: m['idRegiao']?.toString() ?? '',
        points: _int(m['pontos']),
        level: _int(m['fase']).clamp(1, FreeKickRankingLimits.maxLevel),
        at: m['em'] == null ? null : DateTime.fromMillisecondsSinceEpoch(_int(m['em']), isUtc: true),
      );

  static Map<String, dynamic> boardToCache(FreeKickRankingBoard b) => {
        'top': [for (final e in b.top) entryToCache(e)],
        if (b.mine != null) 'mine': entryToCache(b.mine!),
        if (b.myPosition != null) 'pos': b.myPosition,
      };

  static FreeKickRankingBoard boardFromCache(Map<String, dynamic> m) => FreeKickRankingBoard(
        top: [
          for (final item in (m['top'] as List? ?? const [])) entryFromCache(Map<String, dynamic>.from(item as Map)),
        ],
        mine: m['mine'] == null ? null : entryFromCache(Map<String, dynamic>.from(m['mine'] as Map)),
        myPosition: m['pos'] == null ? null : _int(m['pos']),
      );
}
