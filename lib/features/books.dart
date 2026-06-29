import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../core/error.dart';
import '../core/network.dart';
import '../core/di.dart';
// Providers
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Entity
class Book extends Equatable {
  final String id, title;
  final List<String> authors;
  final String? description,
      thumbnailUrl,
      publisher,
      publishedDate,
      language,
      previewLink,
      infoLink;
  final double? averageRating;
  final int? ratingsCount, pageCount;
  final List<String> categories;

  const Book({
    required this.id,
    required this.title,
    this.authors = const [],
    this.description,
    this.thumbnailUrl,
    this.publisher,
    this.publishedDate,
    this.averageRating,
    this.ratingsCount,
    this.pageCount,
    this.categories = const [],
    this.language,
    this.previewLink,
    this.infoLink,
  });

  String get authorsLabel => authors.isEmpty ? 'Unknown' : authors.join(', ');

  @override
  List<Object?> get props => [id];
}

// Model
class BookModel extends Book {
  const BookModel({
    required super.id,
    required super.title,
    super.authors,
    super.description,
    super.thumbnailUrl,
    super.publisher,
    super.publishedDate,
    super.averageRating,
    super.ratingsCount,
    super.pageCount,
    super.categories,
    super.language,
    super.previewLink,
    super.infoLink,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    final v = json['volumeInfo'] as Map? ?? {};
    final img = (v['imageLinks'] as Map? ?? {});
    String? thumb = img['thumbnail'] ?? img['smallThumbnail'];
    thumb = thumb?.replaceFirst('http://', 'https://');

    return BookModel(
      id: (json['id'] as String?) ?? '',
      title: (v['title'] as String?) ?? 'Untitled',
      authors: (v['authors'] as List?)?.cast<String>() ?? const [],
      description: v['description'] as String?,
      thumbnailUrl: thumb,
      publisher: v['publisher'] as String?,
      publishedDate: v['publishedDate'] as String?,
      averageRating: (v['averageRating'] as num?)?.toDouble(),
      ratingsCount: v['ratingsCount'] as int?,
      pageCount: v['pageCount'] as int?,
      categories: (v['categories'] as List?)?.cast<String>() ?? const [],
      language: v['language'] as String?,
      previewLink: v['previewLink'] as String?,
      infoLink: v['infoLink'] as String?,
    );
  }
}

class BookListResponse {
  final List<BookModel> books;
  final int total;

  BookListResponse({required this.books, required this.total});

  factory BookListResponse.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List?) ?? [];
    return BookListResponse(
      books: items
          .whereType<Map<String, dynamic>>()
          .map(BookModel.fromJson)
          .where((b) => b.id.isNotEmpty)
          .toList(),
      total: (json['totalItems'] as int?) ?? 0,
    );
  }
}

// Datasource
abstract class BooksRemoteDataSource {
  Future<BookListResponse> search(
      {required String q, int start = 0, int limit = 20});
  Future<BookListResponse> getByCategory(
      {required String cat, int start = 0, int limit = 20});
  Future<BookListResponse> getTrending({int limit = 20});
  Future<BookListResponse> getNewReleases({int limit = 20});
  Future<BookModel> getDetails(String id);
}

class BooksRemoteDataSourceImpl implements BooksRemoteDataSource {
  final DioClient client;
  BooksRemoteDataSourceImpl(this.client);

  @override
  Future<BookListResponse> search(
      {required String q, int start = 0, int limit = 20}) async {
    final resp = await client.get('https://www.googleapis.com/books/v1/volumes',
        queryParameters: {'q': q, 'startIndex': start, 'maxResults': limit});
    if (resp.statusCode != 200) throw ServerException();
    try {
      return BookListResponse.fromJson(resp.data as Map<String, dynamic>);
    } catch (_) {
      throw ParsingException();
    }
  }

  @override
  Future<BookListResponse> getByCategory(
      {required String cat, int start = 0, int limit = 20}) {
    return search(q: 'subject:$cat', start: start, limit: limit);
  }

  @override
  Future<BookListResponse> getTrending({int limit = 20}) {
    return search(q: 'subject:fiction', limit: limit);
  }

  @override
  Future<BookListResponse> getNewReleases({int limit = 20}) {
    final yr = DateTime.now().year;
    return search(q: 'publishedDate:$yr', limit: limit);
  }

  @override
  Future<BookModel> getDetails(String id) async {
    final resp =
        await client.get('https://www.googleapis.com/books/v1/volumes/$id');
    if (resp.statusCode != 200) throw ServerException();
    try {
      return BookModel.fromJson(resp.data as Map<String, dynamic>);
    } catch (_) {
      throw ParsingException();
    }
  }
}

// Repository interface
class BookPage {
  final List<Book> books;
  final int total;
  const BookPage({required this.books, required this.total});
}

abstract class BooksRepository {
  Future<Either<Failure, BookPage>> search(
      {required String q, int start, int limit});
  Future<Either<Failure, BookPage>> getByCategory(
      {required String cat, int start, int limit});
  Future<Either<Failure, BookPage>> getTrending({int limit});
  Future<Either<Failure, BookPage>> getNewReleases({int limit});
  Future<Either<Failure, Book>> getDetails(String id);
}

// Repository impl
class BooksRepositoryImpl implements BooksRepository {
  final BooksRemoteDataSource remote;
  BooksRepositoryImpl(this.remote);

  Future<Either<Failure, BookPage>> _guard(
      Future<BookListResponse> Function() call) async {
    try {
      final r = await call();
      return Right(BookPage(books: r.books, total: r.total));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on ParsingException catch (e) {
      return Left(ParsingFailure(e.message));
    } catch (e) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, BookPage>> search(
      {required String q, int start = 0, int limit = 20}) {
    return _guard(() => remote.search(q: q, start: start, limit: limit));
  }

  @override
  Future<Either<Failure, BookPage>> getByCategory(
      {required String cat, int start = 0, int limit = 20}) {
    return _guard(
        () => remote.getByCategory(cat: cat, start: start, limit: limit));
  }

  @override
  Future<Either<Failure, BookPage>> getTrending({int limit = 20}) {
    return _guard(() => remote.getTrending(limit: limit));
  }

  @override
  Future<Either<Failure, BookPage>> getNewReleases({int limit = 20}) {
    return _guard(() => remote.getNewReleases(limit: limit));
  }

  @override
  Future<Either<Failure, Book>> getDetails(String id) async {
    try {
      final book = await remote.getDetails(id);
      return Right(book);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on ParsingException catch (e) {
      return Left(ParsingFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }
}

final booksRepositoryProvider = Provider<BooksRepository>((ref) {
  final remote = BooksRemoteDataSourceImpl(sl<DioClient>());
  return BooksRepositoryImpl(remote);
});

final trendingProvider = FutureProvider.autoDispose<List<Book>>((ref) async {
  final repo = ref.watch(booksRepositoryProvider);
  final result = await repo.getTrending(limit: 12);
  return result.fold((f) => throw f, (p) => p.books);
});

final newReleasesProvider = FutureProvider.autoDispose<List<Book>>((ref) async {
  final repo = ref.watch(booksRepositoryProvider);
  final result = await repo.getNewReleases(limit: 12);
  return result.fold((f) => throw f, (p) => p.books);
});

final popularProvider = FutureProvider.autoDispose<List<Book>>((ref) async {
  final repo = ref.watch(booksRepositoryProvider);
  final result = await repo.getByCategory(cat: 'bestseller', limit: 12);
  return result.fold((f) => throw f, (p) => p.books);
});

final recommendedProvider = FutureProvider.autoDispose<List<Book>>((ref) async {
  final repo = ref.watch(booksRepositoryProvider);
  final result = await repo.getByCategory(cat: 'psychology', limit: 12);
  return result.fold((f) => throw f, (p) => p.books);
});

final categoryProvider =
    FutureProvider.autoDispose.family<List<Book>, String>((ref, cat) async {
  final repo = ref.watch(booksRepositoryProvider);
  final result = await repo.getByCategory(cat: cat, limit: 20);
  return result.fold((f) => throw f, (p) => p.books);
});

final bookDetailsProvider =
    FutureProvider.autoDispose.family<Book, String>((ref, id) async {
  final repo = ref.watch(booksRepositoryProvider);
  final result = await repo.getDetails(id);
  return result.fold((f) => throw f, (b) => b);
});
