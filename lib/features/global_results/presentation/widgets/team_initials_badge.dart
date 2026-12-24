import 'package:flutter/material.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';

/// Escudo substituto dos times de fora (o site não traz escudos): círculo
/// com as iniciais numa cor fixa pelo nome do time.
class TeamInitialsBadge extends StatelessWidget {
  final String name;
  final double size;

  const TeamInitialsBadge({super.key, required this.name, this.size = AppSizes.s40});

  static const List<Color> _palette = [
    AppColors.teamRed,
    AppColors.teamBlue,
    AppColors.teamGreen,
    AppColors.teamNavy,
    AppColors.teamOrange,
    AppColors.teamPurple,
    AppColors.teamWine,
    AppColors.teamPink,
    AppColors.teamBlack,
    AppColors.primaryStrong,
  ];

  /// Cor estável para o mesmo nome (não usa o `hashCode`, que muda entre execuções).
  static Color colorOf(String name) {
    var hash = 0;
    for (final unit in name.toLowerCase().codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return _palette[hash % _palette.length];
  }

  /// "Manchester United" → "MU"; "Arsenal" → "AR"; ignora "FC", "SC"...
  static String initialsOf(String name) {
    const ignored = {'fc', 'sc', 'cf', 'ac', 'afc', 'ec', 'cd', 'sd', 'fk', 'sk', 'kf', 'if', 'bk', 'de', 'da', 'do'};
    final words =
        name.split(RegExp(r'[\s\-.]+')).where((w) => w.isNotEmpty && !ignored.contains(w.toLowerCase())).toList();
    if (words.isEmpty) return name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
    if (words.length == 1) {
      final word = words.first;
      return (word.length >= 2 ? word.substring(0, 2) : word).toUpperCase();
    }
    return (words[0].substring(0, 1) + words[1].substring(0, 1)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final color = colorOf(name);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(color, AppColors.white, 0.18)!, color],
        ),
        border: Border.all(color: AppColors.white, width: size * 0.06),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: AppSizes.s4, offset: Offset(0, 1))],
      ),
      child: Text(
        initialsOf(name),
        style: TextStyle(
          color: AppColors.white,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.36,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

/// Bandeira do país da liga (URL do site); sem ela, o globo.
class LeagueFlag extends StatelessWidget {
  final String url;
  final double width;

  const LeagueFlag({super.key, required this.url, this.width = AppSizes.s22});

  @override
  Widget build(BuildContext context) {
    final height = width * 0.72;
    final globe = Icon(Icons.public_rounded, size: height + AppSizes.s2, color: AppColors.textSecondary);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.s2),
      child: url.isEmpty
          ? globe
          : Image.network(
              url,
              width: width,
              height: height,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) => globe,
            ),
    );
  }
}
