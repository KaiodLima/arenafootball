import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:arena_soccer/core/services/preferences_service.dart';
import 'package:arena_soccer/utils/components/tour/tour_overlay.dart';
import 'package:arena_soccer/utils/components/tour/tour_step.dart';

/// Ids dos tours (guardados como vistos no aparelho).
class TourIds {
  const TourIds._();

  static const String welcome = 'boas_vindas';
  static const String home = 'home';
  static const String tables = 'tabelas';
  static const String teams = 'times';
  static const String championships = 'campeonatos';
  static const String drawer = 'menu';
  static const String album = 'album';
  static const String predictions = 'bolao';
  static const String fanCard = 'carteirinha';
  static const String fanRanking = 'torcidas';
  static const String achievements = 'conquistas';
  static const String matchDetails = 'partida';
  static const String eventPoll = 'evento_votacao';
  static const String registration = 'inscricao_evento';
  static const String shareArt = 'arte';
  static const String referrals = 'indicacao';
  static const String playerClaim = 'atleta_reivindicar';

  /// "Editar vitrine" no perfil do próprio atleta.
  static const String athleteShowcase = 'perfil_vitrine';

  /// Aba Perfil da barra inferior (contas que já viram o tour da home).
  static const String profileTab = 'aba_perfil';
  static const String profile = 'perfil';

  static const String fantasy = 'fantasy';
  static const String fantasyLineup = 'fantasy_escalacao';
  static const String fantasyRanking = 'fantasy_ranking';

  /// "Resultados pelo mundo" (resumo, país, favoritas e o detalhe do jogo).
  static const String globalResults = 'resultados_mundo';

  /// Desafio de Falta (mini game): "Jogar" e "Como jogar".
  static const String freeKick = 'desafio_falta';

  /// Atalhos novos do menu (id próprio: quem já viu o `drawer` também vê).
  static const String drawerNews = 'menu_novidades';

  /// Atalho do Arena Fantasy no menu (só aparece com Fantasy ativo na região).
  static const String drawerFantasy = 'menu_fantasy';
}

/// Tutoriais no contexto: cada tour aparece uma vez, na primeira visita
/// àquela parte do app (o "Rever tutoriais" das configurações zera). Um por
/// vez; tour sem nenhum alvo na tela não conta como visto.
class TourService {
  final PreferencesService _preferences;
  bool _showing = false;

  TourService(this._preferences);

  bool get isShowing => _showing;

  /// Atalho das telas: o tour [id] depois do frame atual. Sem o serviço
  /// registrado (testes de widget das telas), não faz nada.
  static void request(
    BuildContext context,
    String id,
    List<TourStep> Function() steps, {
    Duration delay = const Duration(milliseconds: 500),
  }) {
    final getIt = GetIt.instance;
    if (!getIt.isRegistered<TourService>()) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      getIt<TourService>().show(context, id, steps, delay: delay);
    });
  }

  Future<bool> isSeen(String id) async => (await _preferences.getSeenTours()).contains(id);

  Future<void> markSeen(String id) => _preferences.markTourSeen(id);

  Future<void> reset() => _preferences.resetTours();

  /// Mostra o tour [id] se ainda não foi visto, depois de [delay] (a tela
  /// assentar). [steps] é montado na hora (os alvos já na tela).
  Future<void> show(
    BuildContext context,
    String id,
    List<TourStep> Function() steps, {
    Duration delay = const Duration(milliseconds: 500),
  }) async {
    if (_showing || await isSeen(id)) return;
    _showing = true;
    try {
      await Future<void>.delayed(delay);
      if (!context.mounted) return;
      final result = await showTourOverlay(context, steps());
      if (result != null) await markSeen(id);
    } finally {
      _showing = false;
    }
  }
}
