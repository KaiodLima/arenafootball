import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';

/// Álbuns que a folha "Escolha o álbum" mostra antes do "Ver mais".
const int albumPickerVisible = 2;

/// O que a folha de escolha mostra: os [visible] (os mais novos, ou todos
/// quando expandida), quantos ficaram escondidos e quantos desses têm
/// pacotinho liberado (para não esconder um pacote para abrir).
class AlbumPickerView {
  final List<AlbumEventDTO> visible;
  final int hidden;
  final int hiddenWithPack;

  /// Tem o botão "Ver mais"/"Ver menos" (mais álbuns que o limite).
  final bool canExpand;

  const AlbumPickerView({
    required this.visible,
    required this.hidden,
    required this.hiddenWithPack,
    required this.canExpand,
  });
}

/// [events] já vêm do mais novo para o mais antigo (`watchActiveEvents`).
AlbumPickerView albumPickerView(
  List<AlbumEventDTO> events, {
  required bool expanded,
  required bool Function(String eventId) hasPack,
}) {
  final canExpand = events.length > albumPickerVisible;
  if (!canExpand || expanded) {
    return AlbumPickerView(visible: events, hidden: 0, hiddenWithPack: 0, canExpand: canExpand);
  }
  final rest = events.skip(albumPickerVisible);
  return AlbumPickerView(
    visible: events.take(albumPickerVisible).toList(),
    hidden: rest.length,
    hiddenWithPack: rest.where((e) => hasPack(e.id)).length,
    canExpand: true,
  );
}
