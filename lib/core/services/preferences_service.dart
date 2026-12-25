import 'package:shared_preferences/shared_preferences.dart';

/// Preferências locais do usuário (região e temporada escolhidas).
/// As chaves são as mesmas usadas pelas versões anteriores do app, para
/// não perder a escolha de quem atualizar.
class PreferencesService {
  static const String _regionKey = 'regiaoPadrao';
  static const String _seasonKey = 'anoEscolhido';

  /// Id da região escolhida (o nome pode mudar; o id não).
  static const String _regionIdKey = 'regiaoPadraoId';

  /// Tutoriais (tours) já vistos neste aparelho.
  static const String _seenToursKey = 'tutoriaisVistos';

  Future<Set<String>> getSeenTours() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_seenToursKey) ?? const []).toSet();
  }

  Future<void> markTourSeen(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final seen = (prefs.getStringList(_seenToursKey) ?? const []).toSet()..add(id);
    await prefs.setStringList(_seenToursKey, seen.toList());
  }

  /// "Rever tutoriais": todos voltam a aparecer.
  Future<void> resetTours() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_seenToursKey);
  }

  /// Partidas liberadas hoje para o "Abrir no YouTube" (vídeo assistido),
  /// chaves `<idPartida>|<dia>` do `StreamUnlock`.
  static const String _streamUnlocksKey = 'transmissoesLiberadas';

  Future<Set<String>> getStreamUnlocks() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_streamUnlocksKey) ?? const []).toSet();
  }

  /// Guarda [key] e descarta as de outros dias ([day] = o dia de [key]).
  Future<void> addStreamUnlock(String key, {required String day}) async {
    final prefs = await SharedPreferences.getInstance();
    final kept = (prefs.getStringList(_streamUnlocksKey) ?? const []).where((k) => k.endsWith('|$day')).toSet()
      ..add(key);
    await prefs.setStringList(_streamUnlocksKey, kept.toList());
  }

  /// Recorde do Desafio de Falta (JSON do `FreeKickStats`), por conta
  /// (`convidado` sem login).
  static String _freeKickKey(String uid) => 'desafioFalta_${uid.isEmpty ? 'convidado' : uid}';

  Future<String?> getFreeKickStats(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_freeKickKey(uid));
  }

  Future<void> setFreeKickStats(String uid, String json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_freeKickKey(uid), json);
  }

  /// Lances salvos do Desafio de Falta (JSON do `FreeKickClipBook`), por conta.
  static String _freeKickClipsKey(String uid) => 'desafioFaltaLances_${uid.isEmpty ? 'convidado' : uid}';

  Future<String?> getFreeKickClips(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_freeKickClipsKey(uid));
  }

  Future<void> setFreeKickClips(String uid, String json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_freeKickClipsKey(uid), json);
  }

  /// Ponto salvo do Desafio de Falta (a fase de onde a partida pode começar;
  /// 0 = nenhum), por conta.
  static String _freeKickCheckpointKey(String uid) => 'desafioFaltaPonto_${uid.isEmpty ? 'convidado' : uid}';

  Future<int> getFreeKickCheckpoint(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_freeKickCheckpointKey(uid)) ?? 0;
  }

  Future<void> setFreeKickCheckpoint(String uid, int level) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_freeKickCheckpointKey(uid), level);
  }

  /// Ids das regiões escolhidas por último (seletor da home).
  static const String _recentRegionIdsKey = 'regioesRecentesIds';

  Future<List<String>> getRecentRegionIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_recentRegionIdsKey) ?? const [];
  }

  Future<void> setRecentRegionIds(List<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_recentRegionIdsKey, ids);
  }

  Future<String?> getRegion() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_regionKey);
  }

  Future<void> setRegion(String region) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_regionKey, region);
  }

  Future<String?> getRegionId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_regionIdKey);
  }

  Future<void> setRegionId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_regionIdKey, id);
  }

  Future<String?> getSeason() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_seasonKey);
  }

  Future<void> setSeason(String season) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_seasonKey, season);
  }

  /// Modo organizador ligado na home, por conta (organizador aprovado).
  static String _organizerModeKey(String uid) => 'modoOrganizador_$uid';

  Future<bool> getOrganizerMode(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_organizerModeKey(uid)) ?? false;
  }

  Future<void> setOrganizerMode(String uid, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_organizerModeKey(uid), value);
  }

  /// Modo jogador do admin (toggle do topo da home), por conta.
  static String _playerModeKey(String uid) => 'modoJogador_$uid';

  Future<bool> getPlayerMode(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_playerModeKey(uid)) ?? false;
  }

  Future<void> setPlayerMode(String uid, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_playerModeKey(uid), value);
  }

  /// Modo torcedor do admin (ver o app como usuário comum), por conta.
  static String _fanModeKey(String uid) => 'modoTorcedor_$uid';

  Future<bool> getFanMode(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_fanModeKey(uid)) ?? false;
  }

  Future<void> setFanMode(String uid, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_fanModeKey(uid), value);
  }

  /// Modo parceiro do admin (parceiro simulado, só visualização), por conta.
  static String _partnerModeKey(String uid) => 'modoParceiro_$uid';

  Future<bool> getPartnerMode(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_partnerModeKey(uid)) ?? false;
  }

  Future<void> setPartnerMode(String uid, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_partnerModeKey(uid), value);
  }

  /// Aviso de atualização sugerida: o build recomendado que o usuário dispensou
  /// ("Depois"); só volta a avisar quando o admin subir a recomendada.
  static const String _dismissedUpdateKey = 'atualizacaoDispensada';

  Future<int> getDismissedUpdateBuild() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_dismissedUpdateKey) ?? 0;
  }

  Future<void> setDismissedUpdateBuild(int build) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_dismissedUpdateKey, build);
  }

  /// Último filtro de competição (aba Tabelas e artilharia/assistências), por
  /// região e temporada; sem a chave = todas as competições.
  static String _championshipFilterKey(String region, String season) => 'filtroCompeticao_$region|$season';

  /// "Resultados pelo mundo": ligas favoritas (fixas no topo) e as que o
  /// usuário recolheu ou abriu, pelo nome da liga do site.
  static const String _favoriteLeaguesKey = 'resultadosLigasFavoritas';
  static const String _collapsedLeaguesKey = 'resultadosLigasRecolhidas';
  static const String _expandedLeaguesKey = 'resultadosLigasAbertas';

  Future<Set<String>> getFavoriteLeagues() => _stringSet(_favoriteLeaguesKey);

  Future<void> setFavoriteLeagues(Set<String> leagues) => _saveStringSet(_favoriteLeaguesKey, leagues);

  Future<({Set<String> collapsed, Set<String> expanded})> getLeagueFolding() async =>
      (collapsed: await _stringSet(_collapsedLeaguesKey), expanded: await _stringSet(_expandedLeaguesKey));

  Future<void> setLeagueFolding({required Set<String> collapsed, required Set<String> expanded}) async {
    await _saveStringSet(_collapsedLeaguesKey, collapsed);
    await _saveStringSet(_expandedLeaguesKey, expanded);
  }

  Future<Set<String>> _stringSet(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(key) ?? const []).toSet();
  }

  Future<void> _saveStringSet(String key, Set<String> values) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(key, values.toList());
  }

  /// Aba Tabelas no modo calendário (falso/ausente = lista do dia).
  Future<bool> getMatchesCalendarView() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('matches_calendar_view') ?? false;
  }

  Future<void> setMatchesCalendarView(bool calendar) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('matches_calendar_view', calendar);
  }

  Future<int?> getChampionshipFilter(String region, String season) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_championshipFilterKey(region, season));
  }

  Future<void> setChampionshipFilter(String region, String season, int? championshipId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _championshipFilterKey(region, season);
    if (championshipId == null) {
      await prefs.remove(key);
    } else {
      await prefs.setInt(key, championshipId);
    }
  }

  /// Pacotinhos do álbum pedidos e ainda não revelados (a animação não tocou),
  /// por conta e evento: a capa do álbum retoma ao abrir. O doc do pacote não
  /// pode ser marcado pelo app (regras), então a pendência fica no aparelho.
  static String _pendingPacksKey(String uid, String eventId) => 'pacotesPendentes_${uid}_$eventId';

  Future<List<String>> getPendingPacks(String uid, String eventId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_pendingPacksKey(uid, eventId)) ?? const [];
  }

  Future<void> addPendingPack(String uid, String eventId, String packId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _pendingPacksKey(uid, eventId);
    final ids = prefs.getStringList(key) ?? const [];
    if (ids.contains(packId)) return;
    await prefs.setStringList(key, [...ids, packId]);
  }

  Future<void> removePendingPack(String uid, String eventId, String packId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _pendingPacksKey(uid, eventId);
    final ids = [...?prefs.getStringList(key)]..remove(packId);
    if (ids.isEmpty) {
      await prefs.remove(key);
    } else {
      await prefs.setStringList(key, ids);
    }
  }
}
