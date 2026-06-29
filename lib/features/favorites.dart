import 'package:hive/hive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'books.dart';
import '../core/storage.dart';

abstract class FavoritesRepository {
  List<Book> getAll();
  bool isFav(String id);
  Future<void> add(Book book);
  Future<void> remove(String id);
}

class FavoritesRepositoryImpl implements FavoritesRepository {
  @override
  List<Book> getAll() {
    final box = Hive.box<BookHiveModel>('favorites');
    return box.values.map((m) => Book(
      id: m.id,
      title: m.title,
      authors: m.authors,
      description: m.description,
      thumbnailUrl: m.thumbnailUrl,
      publisher: m.publisher,
      publishedDate: m.publishedDate,
      averageRating: m.averageRating,
      ratingsCount: m.ratingsCount,
      pageCount: m.pageCount,
      categories: m.categories,
      language: m.language,
      previewLink: m.previewLink,
      infoLink: m.infoLink,
    )).toList();
  }

  @override
  bool isFav(String id) => Hive.box<BookHiveModel>('favorites').containsKey(id);

  @override
  Future<void> add(Book book) async {
    final m = BookHiveModel(
      id: book.id,
      title: book.title,
      authors: book.authors,
      description: book.description,
      thumbnailUrl: book.thumbnailUrl,
      publisher: book.publisher,
      publishedDate: book.publishedDate,
      averageRating: book.averageRating,
      ratingsCount: book.ratingsCount,
      pageCount: book.pageCount,
      categories: book.categories,
      language: book.language,
      previewLink: book.previewLink,
      infoLink: book.infoLink,
    );
    await Hive.box<BookHiveModel>('favorites').put(book.id, m);
  }

  @override
  Future<void> remove(String id) => Hive.box<BookHiveModel>('favorites').delete(id);
}

class FavoritesNotifier extends StateNotifier<List<Book>> {
  final FavoritesRepository repo;
  FavoritesNotifier(this.repo) : super(repo.getAll());

  bool isFav(String id) => state.any((b) => b.id == id);

  Future<void> toggle(Book book) async {
    if (isFav(book.id)) {
      await repo.remove(book.id);
    } else {
      await repo.add(book);
    }
    state = repo.getAll();
  }

  Future<void> remove(String id) async {
    await repo.remove(id);
    state = repo.getAll();
  }
}

final favoritesRepoProvider = Provider<FavoritesRepository>((_) => FavoritesRepositoryImpl());
final favoritesProvider = StateNotifierProvider<FavoritesNotifier, List<Book>>((ref) {
  return FavoritesNotifier(ref.watch(favoritesRepoProvider));
});
final isFavoriteProvider = Provider.family<bool, String>((ref, id) => ref.watch(favoritesProvider).any((b) => b.id == id));
