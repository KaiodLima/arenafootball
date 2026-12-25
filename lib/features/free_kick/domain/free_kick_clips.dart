import 'dart:convert';

import 'package:arena_soccer/features/free_kick/domain/free_kick_career.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_setup.dart';
import 'package:arena_soccer/features/free_kick/domain/free_kick_shot.dart';

/// Lance salvo ("Meus lances"): a receita da cobrança (fase, semente e o
/// chute). O replay é a mesma cobrança simulada de novo, então não precisa
/// de vídeo.
class FreeKickClip {
  /// Id = hora em que foi salvo (ms).
  final int id;
  final int level;
  final int seed;
  final double power;
  final double yaw;
  final double curve;

  /// O que o gol valeu e os bônus.
  final int points;
  final List<FreeKickBonus> bonuses;

  /// Cores do tema (int ARGB): primária, secundária, barreira, calção e
  /// goleiro, e o nome do time.
  final List<int> colors;
  final String teamName;

  /// Cobrança com o poder "sem barreira" (tiro livre).
  final bool noWall;

  /// Falta rasteira.
  final bool low;
  final DateTime savedAt;

  const FreeKickClip({
    required this.id,
    required this.level,
    required this.seed,
    required this.power,
    required this.yaw,
    required this.curve,
    required this.points,
    this.bonuses = const [],
    this.colors = const [],
    this.teamName = '',
    this.noWall = false,
    this.low = false,
    required this.savedAt,
  });

  FreeKickSetup get setup {
    final setup = FreeKickSetup.forLevel(level, seed);
    return noWall ? setup.withoutWall() : setup;
  }

  FreeKickShot get shot => FreeKickShot(power: power, yaw: yaw, curve: curve, low: low);
  bool get target => bonuses.contains(FreeKickBonus.target);

  Map<String, dynamic> toMap() => {
        'id': id,
        'level': level,
        'seed': seed,
        'power': power,
        'yaw': yaw,
        'curve': curve,
        'points': points,
        'bonuses': [for (final b in bonuses) b.name],
        'colors': colors,
        'team': teamName,
        if (noWall) 'semBarreira': true,
        if (low) 'rasteira': true,
        'savedAt': savedAt.millisecondsSinceEpoch,
      };

  /// Nulo = mapa inválido (descartado).
  static FreeKickClip? fromMap(Object? raw) {
    if (raw is! Map) return null;
    try {
      final names = {for (final b in FreeKickBonus.values) b.name: b};
      return FreeKickClip(
        id: (raw['id'] as num).toInt(),
        level: (raw['level'] as num).toInt().clamp(1, 99),
        seed: (raw['seed'] as num).toInt(),
        power: (raw['power'] as num).toDouble(),
        yaw: (raw['yaw'] as num).toDouble(),
        curve: (raw['curve'] as num?)?.toDouble() ?? 0,
        points: (raw['points'] as num?)?.toInt() ?? 0,
        bonuses: [
          for (final n in (raw['bonuses'] as List? ?? const []))
            if (names[n] case final b?) b,
        ],
        colors: [for (final c in (raw['colors'] as List? ?? const [])) (c as num).toInt()],
        teamName: raw['team'] as String? ?? '',
        noWall: raw['semBarreira'] == true,
        low: raw['rasteira'] == true,
        savedAt: DateTime.fromMillisecondsSinceEpoch((raw['savedAt'] as num).toInt()),
      );
    } catch (_) {
      return null;
    }
  }
}

/// Resultado de salvar um lance.
enum FreeKickClipSave { saved, full, failed }

/// Os lances guardados: 3 espaços grátis + 2 que se liberam com vídeos.
class FreeKickClipBook {
  final List<FreeKickClip> clips;

  /// Espaços extras já liberados (0..[extraSlots]).
  final int unlocked;

  /// Vídeos vistos para o próximo espaço extra.
  final int videos;

  const FreeKickClipBook({this.clips = const [], this.unlocked = 0, this.videos = 0});

  static const empty = FreeKickClipBook();
  static const int freeSlots = 3;
  static const int extraSlots = 2;
  static const int totalSlots = freeSlots + extraSlots;

  /// Vídeos por espaço quando o admin não configurou.
  static const int defaultVideosPerSlot = 3;

  int get capacity => freeSlots + unlocked;
  bool get isFull => clips.length >= capacity;
  bool get canUnlock => unlocked < extraSlots;

  /// Acrescenta (o mais novo primeiro); nulo = cheio.
  FreeKickClipBook? add(FreeKickClip clip) {
    if (isFull) return null;
    return FreeKickClipBook(clips: [clip, ...clips], unlocked: unlocked, videos: videos);
  }

  FreeKickClipBook remove(int id) => FreeKickClipBook(clips: [
        for (final c in clips)
          if (c.id != id) c
      ], unlocked: unlocked, videos: videos);

  /// Troca o lance [id] pelo [clip] (cheio, substituir).
  FreeKickClipBook replace(int id, FreeKickClip clip) => FreeKickClipBook(clips: [
        clip,
        for (final c in clips)
          if (c.id != id) c
      ], unlocked: unlocked, videos: videos);

  /// Um vídeo assistido até o fim: ao chegar em [required], libera um espaço.
  FreeKickClipBook watchedVideo(int required) {
    if (!canUnlock) return this;
    final need = required < 1 ? 1 : required;
    final seen = videos + 1;
    if (seen >= need) return FreeKickClipBook(clips: clips, unlocked: unlocked + 1);
    return FreeKickClipBook(clips: clips, unlocked: unlocked, videos: seen);
  }

  String toJson() => jsonEncode({
        'clips': [for (final c in clips) c.toMap()],
        'unlocked': unlocked,
        'videos': videos,
      });

  static FreeKickClipBook fromJson(String? raw) {
    if (raw == null || raw.isEmpty) return empty;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final unlocked = ((map['unlocked'] as num?)?.toInt() ?? 0).clamp(0, extraSlots);
      final clips = [
        for (final c in (map['clips'] as List? ?? const []))
          if (FreeKickClip.fromMap(c) case final clip?) clip,
      ];
      return FreeKickClipBook(
        clips: clips.take(freeSlots + unlocked).toList(),
        unlocked: unlocked,
        videos: ((map['videos'] as num?)?.toInt() ?? 0).clamp(0, 99),
      );
    } catch (_) {
      return empty;
    }
  }
}
