import 'package:flutter_test/flutter_test.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';

void main() {
  test('newestFirst: data desc, sem data no fim, empate pelo id', () {
    final news = [
      NewsDTO(id: 'zzz', date: DateTime(2026, 1, 1)),
      const NewsDTO(id: 'semdata'),
      NewsDTO(id: 'aaa', date: DateTime(2026, 3, 1)),
      NewsDTO(id: 'b', date: DateTime(2026, 2, 1)),
      NewsDTO(id: 'c', date: DateTime(2026, 2, 1)),
    ];
    expect(newestFirst(news).map((n) => n.id), ['aaa', 'c', 'b', 'zzz', 'semdata']);
  });
}
