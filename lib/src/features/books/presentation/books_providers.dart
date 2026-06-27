import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/di/service_locator.dart';
import '../data/books_repository.dart';
import '../domain/book.dart';

final booksRepositoryProvider = Provider<BooksRepository>(
  (ref) => getIt<BooksRepository>(),
);

final homeBooksProvider = FutureProvider<HomeBooks>((ref) async {
  final repository = ref.watch(booksRepositoryProvider);
  final results = await Future.wait([
    repository.trending(),
    repository.popular(),
    repository.newReleases(),
    repository.bestRated(),
    repository.recommendations(),
  ]);
  return HomeBooks(
    trending: results[0],
    popular: results[1],
    newReleases: results[2],
    bestRated: results[3],
    recommended: results[4],
  );
});

final favoritesProvider = FutureProvider<List<Book>>((ref) async {
  return ref.watch(booksRepositoryProvider).favorites;
});

final libraryProvider = FutureProvider<List<Book>>((ref) async {
  return ref.watch(booksRepositoryProvider).library;
});

final recentSearchesProvider = Provider<List<String>>((ref) {
  return ref.watch(booksRepositoryProvider).recentSearches;
});

final searchBooksProvider =
    StateNotifierProvider<SearchBooksController, SearchState>((ref) {
      return SearchBooksController(ref.watch(booksRepositoryProvider), ref);
    });

final pagedCategoryProvider =
    StateNotifierProvider.family<PagedBooksController, PagedBooksState, String>(
      (ref, category) {
        return PagedBooksController(
          ref.watch(booksRepositoryProvider),
          category,
        );
      },
    );

class HomeBooks {
  const HomeBooks({
    required this.trending,
    required this.popular,
    required this.newReleases,
    required this.bestRated,
    required this.recommended,
  });

  final List<Book> trending;
  final List<Book> popular;
  final List<Book> newReleases;
  final List<Book> bestRated;
  final List<Book> recommended;
}

class SearchState {
  const SearchState({
    this.query = '',
    this.books = const [],
    this.isLoading = false,
    this.error,
  });

  final String query;
  final List<Book> books;
  final bool isLoading;
  final String? error;

  SearchState copyWith({
    String? query,
    List<Book>? books,
    bool? isLoading,
    String? error,
  }) {
    return SearchState(
      query: query ?? this.query,
      books: books ?? this.books,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class SearchBooksController extends StateNotifier<SearchState> {
  SearchBooksController(this._repository, this._ref)
    : super(const SearchState());

  final BooksRepository _repository;
  final Ref _ref;

  Future<void> search(String query) async {
    state = state.copyWith(query: query, isLoading: true);
    if (query.trim().length < 2) {
      state = state.copyWith(books: const [], isLoading: false);
      return;
    }
    try {
      final books = await _repository.search(query);
      state = state.copyWith(books: books, isLoading: false);
      _ref.invalidate(recentSearchesProvider);
    } catch (error) {
      state = state.copyWith(isLoading: false, error: '$error');
    }
  }
}

class PagedBooksState {
  const PagedBooksState({
    this.books = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.error,
  });

  final List<Book> books;
  final bool isLoading;
  final bool hasMore;
  final String? error;
}

class PagedBooksController extends StateNotifier<PagedBooksState> {
  PagedBooksController(this._repository, this.category)
    : super(const PagedBooksState()) {
    loadMore();
  }

  final BooksRepository _repository;
  final String category;

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    state = PagedBooksState(
      books: state.books,
      isLoading: true,
      hasMore: state.hasMore,
    );
    try {
      final books = await _repository.byCategory(
        category,
        startIndex: state.books.length,
      );
      state = PagedBooksState(
        books: [...state.books, ...books],
        hasMore: books.length == 20,
      );
    } catch (error) {
      state = PagedBooksState(
        books: state.books,
        hasMore: state.hasMore,
        error: '$error',
      );
    }
  }
}
