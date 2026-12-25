import 'package:flutter/material.dart';
import 'package:arena_soccer/features/teams/data/dtos/team_dto.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/team_colors.dart';

/// Cores do Desafio de Falta: o time do coração na torcida, na bola e no
/// placar; a barreira (adversário) e o goleiro em cores que contrastam com
/// ele. Sem time = o verde da marca.
class FreeKickTheme {
  final Color primary;
  final Color secondary;
  final String crestUrl;
  final String teamName;
  final Color wall;
  final Color wallShorts;
  final Color keeper;

  const FreeKickTheme({
    required this.primary,
    required this.secondary,
    this.crestUrl = '',
    this.teamName = '',
    required this.wall,
    required this.wallShorts,
    required this.keeper,
  });

  static const FreeKickTheme brand = FreeKickTheme(
    primary: AppColors.primaryStrong,
    secondary: AppColors.white,
    wall: AppColors.teamNavy,
    wallShorts: AppColors.white,
    keeper: AppColors.teamYellow,
  );

  /// Cores guardadas no lance salvo (primária, secundária, barreira, calção
  /// e goleiro), em ARGB.
  List<int> get colorValues => [
        for (final c in [primary, secondary, wall, wallShorts, keeper]) c.toARGB32()
      ];

  /// Tema de um lance salvo; cores faltando = a marca.
  static FreeKickTheme fromValues(List<int> values, {String teamName = ''}) {
    if (values.length < 5) return brand;
    return FreeKickTheme(
      primary: Color(values[0]),
      secondary: Color(values[1]),
      teamName: teamName,
      wall: Color(values[2]),
      wallShorts: Color(values[3]),
      keeper: Color(values[4]),
    );
  }

  /// Cor sobre o [primary] (texto do placar).
  Color get onPrimary => isLightColor(primary) ? AppColors.textPrimary : AppColors.white;

  factory FreeKickTheme.of(TeamDTO? team) {
    if (team == null) return brand;
    final primary = colorFromHex(team.primaryColor) ?? colorFromHex(team.secondaryColor);
    if (primary == null) return FreeKickTheme.brand.withTeam(team);
    var secondary = colorFromHex(team.secondaryColor) ?? AppColors.white;
    if (_distance(primary, secondary) < 60) secondary = isLightColor(primary) ? AppColors.textPrimary : AppColors.white;
    final wall = _farthest(primary, const [AppColors.teamNavy, AppColors.teamRed, AppColors.teamBlack]);
    final keeper = _farthest(primary, const [AppColors.teamYellow, AppColors.teamOrange, AppColors.teamPink]);
    return FreeKickTheme(
      primary: primary,
      secondary: secondary,
      crestUrl: team.imageUrl,
      teamName: team.name,
      wall: wall,
      wallShorts: AppColors.white,
      keeper: keeper,
    );
  }

  FreeKickTheme withTeam(TeamDTO team) => FreeKickTheme(
        primary: primary,
        secondary: secondary,
        crestUrl: team.imageUrl,
        teamName: team.name,
        wall: wall,
        wallShorts: wallShorts,
        keeper: keeper,
      );

  static double _distance(Color a, Color b) {
    final dr = (a.r - b.r) * 255;
    final dg = (a.g - b.g) * 255;
    final db = (a.b - b.b) * 255;
    return dr.abs() + dg.abs() + db.abs();
  }

  static Color _farthest(Color from, List<Color> options) {
    var best = options.first;
    var bestDistance = -1.0;
    for (final option in options) {
      final d = _distance(from, option);
      if (d > bestDistance) {
        best = option;
        bestDistance = d;
      }
    }
    return best;
  }
}
