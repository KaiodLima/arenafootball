import 'package:equatable/equatable.dart';
import 'package:arena_soccer/core/firebase/region_registry.dart';
import 'package:arena_soccer/features/championships/data/dtos/championship_dto.dart';
import 'package:arena_soccer/features/fantasy/domain/fantasy_lineup.dart';
import 'package:arena_soccer/features/fantasy/domain/fantasy_scoring_table.dart';
import 'package:arena_soccer/features/fantasy/domain/fantasy_settings.dart';

/// Configuração do Arena Fantasy de um campeonato (`fantasy/{idDocCampeonato}`).
/// Sem o doc = desligado com os padrões. O admin grava a chave, os parâmetros
/// e as cópias do campeonato; `rodadaAtual`, `participantes` e `campeao` só
/// as functions gravam.
/// Campeão do Fantasy (gravado pela function ao encerrar a competição).
class FantasyChampionDTO extends Equatable {
  final String uid;
  final String name;
  final String photoUrl;
  final double points;

  const FantasyChampionDTO({required this.uid, this.name = '', this.photoUrl = '', this.points = 0});

  factory FantasyChampionDTO.fromMap(Map<String, dynamic> data) => FantasyChampionDTO(
        uid: data['uid']?.toString() ?? '',
        name: data['nome']?.toString() ?? '',
        photoUrl: data['urlImagem']?.toString() ?? '',
        points: (data['pontos'] as num?)?.toDouble() ?? 0,
      );

  @override
  List<Object?> get props => [uid, name, photoUrl, points];
}

class FantasyConfigDTO extends Equatable {
  /// Id do doc do campeonato (= id do doc do Fantasy).
  final String championshipDocId;
  final int championshipId;
  final String season;
  final String title;
  final String imageUrl;
  final String region;
  final List<String> regionIds;
  final bool active;
  final int minMinutes;
  final int minDefenseMinutes;
  final double captainMultiplier;

  /// Tabela de pontos própria do campeonato (`pontuacao`); nula = a padrão
  /// (`config/pontuacao_fantasy`).
  final FantasyScoringTable? scoringTable;

  /// Quantas vagas de cada posição a escalação tem (`vagas`; sem o campo =
  /// uma de cada). Vale para a rodada aberta; a rodada congela ao fechar.
  final FantasyFormation formation;

  /// Gravados pelas functions (só leitura no app).
  final int currentRound;
  final int participants;

  /// Campeões (empate = vários); vazio = competição não encerrada.
  final List<FantasyChampionDTO> champions;

  static const String collection = 'fantasy';

  const FantasyConfigDTO({
    required this.championshipDocId,
    this.championshipId = 0,
    this.season = '',
    this.title = '',
    this.imageUrl = '',
    this.region = '',
    this.regionIds = const [],
    this.active = false,
    this.minMinutes = FantasyLimits.defaultMinMinutes,
    this.minDefenseMinutes = FantasyLimits.defaultMinDefenseMinutes,
    this.captainMultiplier = FantasyLimits.defaultCaptain,
    this.scoringTable,
    this.formation = FantasyFormation.defaults,
    this.currentRound = 0,
    this.participants = 0,
    this.champions = const [],
  });

  /// Configuração nova do [championship] (desligada, com os padrões).
  factory FantasyConfigDTO.forChampionship(ChampionshipDTO championship) =>
      const FantasyConfigDTO(championshipDocId: '').withChampionship(championship);

  /// Lido do doc [data] (nulo = padrões), com as cópias do [championship]
  /// quando ele vier (o campeonato manda: nome/logo podem ter mudado).
  factory FantasyConfigDTO.fromMap(String id, Map<String, dynamic>? data, {ChampionshipDTO? championship}) {
    final map = data ?? const <String, dynamic>{};
    int asInt(Object? value, int fallback) => value is num ? value.toInt() : fallback;
    final config = FantasyConfigDTO(
      championshipDocId: id,
      championshipId: asInt(map['idCampeonato'], 0),
      season: map['temporada']?.toString() ?? '',
      title: map['titulo']?.toString() ?? '',
      imageUrl: map['urlImagem']?.toString() ?? '',
      region: RegionRegistry.nameFromDoc(map),
      regionIds: (map['idsRegioes'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      active: map['ativo'] == true,
      minMinutes: asInt(map['minMinutos'], FantasyLimits.defaultMinMinutes),
      minDefenseMinutes: asInt(map['minMinutosDefesa'], FantasyLimits.defaultMinDefenseMinutes),
      captainMultiplier: (map['capitao'] as num?)?.toDouble() ?? FantasyLimits.defaultCaptain,
      scoringTable: map['pontuacao'] is Map
          ? FantasyScoringTable.fromMap(Map<String, dynamic>.from(map['pontuacao'] as Map))
          : null,
      formation: FantasyFormation.fromMap(map['vagas']),
      currentRound: asInt(map['rodadaAtual'], 0),
      participants: asInt(map['participantes'], 0),
      champions: [
        for (final item in (map['campeao'] as List?) ?? const [])
          if (item is Map) FantasyChampionDTO.fromMap(Map<String, dynamic>.from(item)),
      ],
    );
    return championship == null ? config : config.withChampionship(championship);
  }

  /// Copia os dados do campeonato (id, número, temporada, nome, logo, regiões).
  FantasyConfigDTO withChampionship(ChampionshipDTO championship) => copyWith(
        championshipDocId: championship.id,
        championshipId: championship.championshipId,
        season: championship.season,
        title: championship.title,
        imageUrl: championship.imageUrl,
        region: championship.region,
        regionIds: championship.regionIds,
      );

  /// Campeonato montado pelas cópias (abre o Fantasy sem ler `campeonatos`).
  ChampionshipDTO toChampionship() => ChampionshipDTO(
        id: championshipDocId,
        championshipId: championshipId,
        title: title,
        imageUrl: imageUrl,
        region: region,
        season: season,
        regionIds: regionIds,
      );

  /// **Encerrado**: desligado depois de ter tido participantes (ou campeão).
  /// O que nunca foi usado segue escondido.
  bool get isFinished => !active && (participants > 0 || champions.isNotEmpty);

  /// Vale para a região [regionName] (vazia = todas): pelo id em
  /// `idsRegioes` ou pela região-sede.
  bool appliesTo(String regionName) {
    final name = regionName.trim();
    if (name.isEmpty) return true;
    final id = RegionRegistry.idOf(name);
    if (id.isNotEmpty && regionIds.contains(id)) return true;
    return region.trim().toLowerCase() == name.toLowerCase();
  }

  /// Os parâmetros com os valores padrão (a chave e as cópias ficam).
  FantasyConfigDTO withDefaults() => copyWith(
        minMinutes: FantasyLimits.defaultMinMinutes,
        minDefenseMinutes: FantasyLimits.defaultMinDefenseMinutes,
        captainMultiplier: FantasyLimits.defaultCaptain,
      );

  /// A mesma config com a tabela própria [table] (nula = volta à padrão).
  FantasyConfigDTO withScoringTable(FantasyScoringTable? table) => FantasyConfigDTO(
        championshipDocId: championshipDocId,
        championshipId: championshipId,
        season: season,
        title: title,
        imageUrl: imageUrl,
        region: region,
        regionIds: regionIds,
        active: active,
        minMinutes: minMinutes,
        minDefenseMinutes: minDefenseMinutes,
        captainMultiplier: captainMultiplier,
        scoringTable: table,
        formation: formation,
        currentRound: currentRound,
        participants: participants,
        champions: champions,
      );

  /// O que o admin grava (sem `atualizadoEm`, posto pelo data source; a
  /// tabela própria nula o data source apaga do doc).
  Map<String, dynamic> toAdminMap() => {
        'idCampeonato': championshipId,
        'temporada': season,
        'titulo': title,
        'urlImagem': imageUrl,
        ...RegionRegistry.fieldsFor(region),
        'idsRegioes': regionIds,
        'ativo': active,
        'minMinutos': minMinutes,
        'minMinutosDefesa': minDefenseMinutes,
        'capitao': captainMultiplier,
        'vagas': formation.toMap(),
        if (scoringTable != null) 'pontuacao': scoringTable!.toMap(),
      };

  FantasyConfigDTO copyWith({
    String? championshipDocId,
    int? championshipId,
    String? season,
    String? title,
    String? imageUrl,
    String? region,
    List<String>? regionIds,
    bool? active,
    int? minMinutes,
    int? minDefenseMinutes,
    double? captainMultiplier,
    FantasyFormation? formation,
  }) {
    return FantasyConfigDTO(
      championshipDocId: championshipDocId ?? this.championshipDocId,
      championshipId: championshipId ?? this.championshipId,
      season: season ?? this.season,
      title: title ?? this.title,
      imageUrl: imageUrl ?? this.imageUrl,
      region: region ?? this.region,
      regionIds: regionIds ?? this.regionIds,
      active: active ?? this.active,
      minMinutes: minMinutes ?? this.minMinutes,
      minDefenseMinutes: minDefenseMinutes ?? this.minDefenseMinutes,
      captainMultiplier: captainMultiplier ?? this.captainMultiplier,
      scoringTable: scoringTable,
      formation: formation ?? this.formation,
      currentRound: currentRound,
      participants: participants,
      champions: champions,
    );
  }

  @override
  List<Object?> get props => [
        championshipDocId,
        championshipId,
        season,
        title,
        imageUrl,
        region,
        regionIds,
        active,
        minMinutes,
        minDefenseMinutes,
        captainMultiplier,
        scoringTable,
        formation,
        currentRound,
        participants,
        champions,
      ];
}
