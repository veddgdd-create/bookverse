import '../../../core/constants/book_categories.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/network_info.dart';
import '../../../core/storage/local_store.dart';
import '../domain/book.dart';
import 'book_model.dart';

class BooksRepository {
  BooksRepository({
    required ApiClient apiClient,
    required LocalStore store,
    required NetworkInfo networkInfo,
  }) : _apiClient = apiClient,
       _store = store,
       _networkInfo = networkInfo;

  final ApiClient _apiClient;
  final LocalStore _store;
  final NetworkInfo _networkInfo;

  List<Book> get favorites => _store.favorites.map(BookModel.fromMap).toList();
  List<Book> get library => _store.library.map(BookModel.fromMap).toList();
  List<String> get recentSearches => _store.recentSearches;

  Future<List<Book>> trending({int startIndex = 0}) => search(
    'subject:fiction',
    startIndex: startIndex,
    orderBy: 'relevance',
    remember: false,
  );

  Future<List<Book>> popular({int startIndex = 0}) => search(
    'bestsellers',
    startIndex: startIndex,
    orderBy: 'relevance',
    remember: false,
  );

  Future<List<Book>> newReleases({int startIndex = 0}) => search(
    '2026 books',
    startIndex: startIndex,
    orderBy: 'newest',
    remember: false,
  );

  Future<List<Book>> bestRated({int startIndex = 0}) async {
    final books = await search(
      'award winning books',
      startIndex: startIndex,
      orderBy: 'relevance',
      remember: false,
    );
    final sorted = [...books]..sort((a, b) => b.rating.compareTo(a.rating));
    return sorted;
  }

  Future<List<Book>> recommendations({int startIndex = 0}) => search(
    'subject:technology OR subject:design',
    startIndex: startIndex,
    orderBy: 'relevance',
    remember: false,
  );

  Future<List<Book>> byCategory(String category, {int startIndex = 0}) =>
      search(
        'subject:$category',
        startIndex: startIndex,
        orderBy: 'relevance',
        remember: false,
      );

  Future<List<Book>> search(
    String query, {
    int startIndex = 0,
    String orderBy = 'relevance',
    bool remember = true,
  }) async {
    final cleanQuery = query.trim().isEmpty ? 'books' : query.trim();
    final cacheKey = 'books:$cleanQuery:$startIndex:$orderBy';
    final cached = _store.getFreshCache(cacheKey);
    if (cached is List) {
      return _withLocalFlags(
        cached
            .map(
              (item) =>
                  BookModel.fromMap(Map<String, dynamic>.from(item as Map)),
            )
            .toList(),
      );
    }

    if (!await _networkInfo.isConnected) {
      if (startIndex == 0) {
        final offline = [...favorites, ...library];
        if (offline.isNotEmpty) return offline;
      }
      throw const NetworkException(
        'You are offline. Showing saved books where available.',
      );
    }

    final data = await _apiClient.get(
      '/volumes',
      queryParameters: {
        'q': cleanQuery,
        'startIndex': startIndex,
        'maxResults': 20,
        'orderBy': orderBy,
        'printType': 'books',
      },
    );
    final items = data['items'];
    final books = items is List
        ? items
              .map(
                (item) => BookModel.fromGoogleJson(
                  Map<String, dynamic>.from(item as Map),
                ),
              )
              .where((book) => book.title.trim().isNotEmpty)
              .toList()
        : <BookModel>[];

    if (remember) await _store.rememberSearch(cleanQuery);
    await _store.putCache(cacheKey, books.map((book) => book.toMap()).toList());
    return _withLocalFlags(books);
  }

  Future<void> toggleFavorite(Book book) async {
    final model = _toModel(book);
    await _store.toggleFavorite(
      model.withLocalFlags(favorite: true, saved: book.isSaved).toMap(),
    );
  }

  Future<void> toggleSaved(Book book) async {
    final model = _toModel(book);
    await _store.toggleSaved(
      model.withLocalFlags(favorite: book.isFavorite, saved: true).toMap(),
    );
  }

  List<Book> _withLocalFlags(List<BookModel> books) {
    return books
        .map(
          (book) => book.withLocalFlags(
            favorite: _store.isFavorite(book.id),
            saved: _store.isSaved(book.id),
          ),
        )
        .toList();
  }

  BookModel _toModel(Book book) {
    return BookModel(
      id: book.id,
      title: book.title,
      authors: book.authors,
      description: book.description,
      thumbnail: book.thumbnail,
      rating: book.rating,
      publishedDate: book.publishedDate,
      language: book.language,
      pageCount: book.pageCount,
      publisher: book.publisher,
      previewLink: book.previewLink,
      infoLink: book.infoLink,
      categories: book.categories.isEmpty
          ? bookCategories.take(1).toList()
          : book.categories,
      isFavorite: book.isFavorite,
      isSaved: book.isSaved,
    );
  }
}
