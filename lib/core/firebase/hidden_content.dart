/// Notícia/publicidade com "Exibir" desligado (`exibir != "true"`) e com
/// autor (`idAutor`): só o autor e o admin a veem no feed (apagada, com o selo
/// "Oculta"). Configurado pelo `SessionCubit` a cada mudança de sessão (como o
/// `TestContent`); o feed filtra por aqui, sem precisar receber a sessão.
abstract final class HiddenContent {
  static String? _userId;
  static bool _isAdmin = false;

  /// Conta da sessão que vale como autora (nula = convidado ou modo torcedor).
  static String? get userId => _userId;

  /// Admin de tela (fora dos modos torcedor, jogador e parceiro).
  static bool get isAdmin => _isAdmin;

  static void configure({String? userId, required bool isAdmin}) {
    _userId = (userId == null || userId.isEmpty) ? null : userId;
    _isAdmin = isAdmin;
  }

  /// O conteúdo oculto do autor [authorId] aparece para a sessão atual.
  static bool allows(String authorId) => _isAdmin || (authorId.isNotEmpty && authorId == _userId);
}
