import 'package:equatable/equatable.dart';

/// Um item do feed: uma notícia ([newsIndex]) ou o anúncio número [adIndex].
class FeedSlot extends Equatable {
  final int? newsIndex;
  final int? adIndex;

  const FeedSlot.news(int index)
      : newsIndex = index,
        adIndex = null;

  const FeedSlot.ad(int index)
      : newsIndex = null,
        adIndex = index;

  bool get isAd => adIndex != null;

  @override
  List<Object?> get props => [newsIndex, adIndex];
}

/// Intercala um anúncio a cada [interval] notícias, sempre **entre** duas
/// notícias (nunca no topo nem no fim) e nunca encostado numa notícia
/// [sensitive] (publicidade de parceiro, card ao vivo): aí o anúncio espera
/// o próximo espaço livre. Os anúncios são numerados em ordem (0, 1, 2...),
/// a chave do widget de cada um.
List<FeedSlot> feedAdLayout({required List<bool> sensitive, required int interval}) {
  final slots = <FeedSlot>[];
  var sinceLastAd = 0;
  var ads = 0;
  for (var i = 0; i < sensitive.length; i++) {
    slots.add(FeedSlot.news(i));
    sinceLastAd++;
    final hasNext = i + 1 < sensitive.length;
    if (interval > 0 && sinceLastAd >= interval && hasNext && !sensitive[i] && !sensitive[i + 1]) {
      slots.add(FeedSlot.ad(ads++));
      sinceLastAd = 0;
    }
  }
  return slots;
}
