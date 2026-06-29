import 'package:hive/hive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'books.dart';
import '../core/storage.dart';

abstract class LibraryRepository {
  List<Book> getAll();
  bool isSaved(String id);
  Future<void> add(Book book);
  Future<void> remove(String id);
}

class LibraryRepositoryImpl implements LibraryRepository {
  @override
  List<Book> getAll() {
    final box = Hive.box<BookHiveModel>('library');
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
  bool isSaved(String id) => Hive.box<BookHiveModel>('library').containsKey(id);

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
    await Hive.box<BookHiveModel>('library').put(book.id, m);
  }

  @override
  Future<void> remove(String id) => Hive.box<BookHiveModel>('library').delete(id);
}

class LibraryNotifier extends StateNotifier<List<Book>> {
  final LibraryRepository repo;
  LibraryNotifier(this.repo) : super(repo.getAll());

  bool isSaved(String id) => state.any((b) => b.id == id);

  Future<void> toggle(Book book) async {
    if (isSaved(book.id)) {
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

final libraryRepoProvider = Provider<LibraryRepository>((_) => LibraryRepositoryImpl());
final libraryProvider = StateNotifierProvider<LibraryNotifier, List<Book>>((ref) {
  return LibraryNotifier(ref.watch(libraryRepoProvider));
});
final isSavedProvider = Provider.family<bool, String>((ref, id) => ref.watch(libraryProvider).any((b) => b.id == id));
