import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'books.dart';

enum SearchStatus { idle, loading, success, empty, error, loadingMore }

class SearchState {
  final String query;
  final List<Book> results;
  final SearchStatus status;
  final String? error;
  final int total;
  final bool hasMore;
  final List<String> recent;

  const SearchState({
    this.query = '',
    this.results = const [],
    this.status = SearchStatus.idle,
    this.error,
    this.total = 0,
    this.hasMore = false,
    this.recent = const [],
  });

  SearchState copyWith({
    String? query,
    List<Book>? results,
    SearchStatus? status,
    String? error,
    int? total,
    bool? hasMore,
    List<String>? recent,
  }) =>
      SearchState(
        query: query ?? this.query,
        results: results ?? this.results,
        status: status ?? this.status,
        error: error,
        total: total ?? this.total,
        hasMore: hasMore ?? this.hasMore,
        recent: recent ?? this.recent,
      );
}

class SearchNotifier extends StateNotifier<SearchState> {
  final BooksRepository repo;
  Timer? _debounce;

  SearchNotifier(this.repo) : super(const SearchState());

  void onQuery(String q) {
    state = state.copyWith(query: q);
    _debounce?.cancel();
    if (q.trim().isEmpty) {
      state = state.copyWith(status: SearchStatus.idle, results: const []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () => _performSearch(q));
  }

  Future<void> _performSearch(String q) async {
    state = state.copyWith(status: SearchStatus.loading);
    final result = await repo.search(q: q, start: 0, limit: 20);
    result.fold(
      (f) => state = state.copyWith(status: SearchStatus.error, error: f.message),
      (p) {
        state = state.copyWith(
          results: p.books,
          total: p.total,
          hasMore: p.books.length < p.total,
          status: p.books.isEmpty ? SearchStatus.empty : SearchStatus.success,
        );
        _addRecent(q);
      },
    );
  }

  Future<void> loadMore() async {
    if (state.status == SearchStatus.loadingMore || !state.hasMore) return;
    state = state.copyWith(status: SearchStatus.loadingMore);
    final result = await repo.search(q: state.query, start: state.results.length, limit: 20);
    result.fold(
      (_) {},
      (p) {
        final combined = [...state.results, ...p.books];
        state = state.copyWith(
          results: combined,
          hasMore: combined.length < p.total,
          status: SearchStatus.success,
        );
      },
    );
  }

  void _addRecent(String q) {
    final t = q.trim();
    if (t.isEmpty) return;
    final u = [t, ...state.recent.where((x) => x.toLowerCase() != t.toLowerCase())].take(10).toList();
    state = state.copyWith(recent: u);
  }

  void rmRecent(String q) => state = state.copyWith(recent: state.recent.where((x) => x != q).toList());
  void clearRecent() => state = state.copyWith(recent: const []);
  void clear() => state = const SearchState();

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

final searchProvider = StateNotifierProvider.autoDispose<SearchNotifier, SearchState>((ref) {
  final repo = ref.watch(booksRepositoryProvider);
  return SearchNotifier(repo);
});
