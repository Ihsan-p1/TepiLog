import 'package:flutter_test/flutter_test.dart';
import 'package:tepilog/features/map/presentation/widgets/year_chapters.dart';
import 'package:tepilog/features/post/data/post_repository.dart';

PostModel _post(String id, DateTime? takenAt) => PostModel.fromJson({
      'id': id,
      'media_url': 'asset:assets/demo/prau/prau-01.jpg',
      'media_type': 'photo',
      'taken_at': takenAt?.toUtc().toIso8601String(),
      'uploaded_at': '2026-01-01T00:00:00.000Z',
      'user_id': 'u',
      'location_id': 'l',
    });

void main() {
  test('chapters run newest year first, photos newest first', () {
    final chapters = chaptersByYear([
      _post('a', DateTime(2019, 8, 17)),
      _post('b', DateTime(2025, 5, 28, 8)),
      _post('c', DateTime(2025, 8, 1)),
      _post('d', DateTime(2019, 8, 18)),
    ]);

    expect(chapters.map((c) => c.year), [2025, 2019]);
    expect(chapters.first.posts.map((p) => p.id), ['c', 'b']);
    expect(chapters.last.posts.map((p) => p.id), ['d', 'a']);
  });

  test('chapter line names its months and photo count', () {
    final chapters = chaptersByYear([
      _post('a', DateTime(2019, 8, 17)),
      _post('b', DateTime(2025, 5, 28)),
      _post('c', DateTime(2025, 8, 1)),
      _post('d', DateTime(2025, 5, 2)),
    ]);

    expect(chapters.first.line, 'Mei–Agu · 3 foto');
    expect(chapters.last.line, 'Agu · 1 foto');
  });

  test('undated photos share one last chapter, whatever their upload time', () {
    final chapters = chaptersByYear([
      _post('x', null),
      _post('a', DateTime(2019, 8, 17)),
      _post('y', null),
      _post('b', DateTime(2025, 5, 28)),
    ]);

    expect(chapters.map((c) => c.year), [2025, 2019, null]);
    expect(chapters.last.posts.map((p) => p.id), ['y', 'x']);
    expect(chapters.last.title, 'Tanpa tanggal');
    expect(chapters.last.line, '2 foto');
  });

  test('no photos gives no chapters', () {
    expect(chaptersByYear([]), isEmpty);
  });
}
