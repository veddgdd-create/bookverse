import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/book_categories.dart';
import '../../../core/theme/theme_controller.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/book.dart';
import 'books_providers.dart';
import 'widgets/book_widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeBooksProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('BookVerse'),
        actions: [
          IconButton(
            onPressed: () => ref.refresh(homeBooksProvider),
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(homeBooksProvider.future),
        child: home.when(
          loading: () => const LoadingList(),
          error: (error, _) => EmptyState(
            message: '$error',
            onRetry: () => ref.refresh(homeBooksProvider),
          ),
          data: (data) => ListView(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
                child: SearchBar(
                  hintText: 'Search books, authors, categories',
                  leading: const Icon(Icons.search_rounded),
                  onTap: () {},
                ),
              ),
              const SectionHeader(title: 'Trending Books'),
              BookCarousel(books: data.trending),
              const SectionHeader(title: 'Popular Books'),
              BookCarousel(books: data.popular),
              const SectionHeader(title: 'New Releases'),
              BookCarousel(books: data.newReleases),
              const SectionHeader(title: 'Best Rated Books'),
              BookCarousel(books: data.bestRated),
              const SectionHeader(title: 'Recommended For You'),
              BookCarousel(books: data.recommended),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchBooksProvider);
    final recent = ref.watch(recentSearchesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextField(
              controller: _controller,
              autofocus: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Title, author, or topic',
              ),
              onChanged: (value) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 360), () {
                  ref.read(searchBooksProvider.notifier).search(value);
                });
              },
            ),
          ),
          if (_controller.text.isEmpty && recent.isNotEmpty)
            SizedBox(
              height: 48,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: recent.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, index) => ActionChip(
                  avatar: const Icon(Icons.history_rounded),
                  label: Text(recent[index]),
                  onPressed: () {
                    _controller.text = recent[index];
                    ref
                        .read(searchBooksProvider.notifier)
                        .search(recent[index]);
                  },
                ),
              ),
            ),
          Expanded(
            child: state.isLoading
                ? const LoadingList()
                : state.error != null
                ? EmptyState(
                    message: state.error!,
                    onRetry: () => ref
                        .read(searchBooksProvider.notifier)
                        .search(state.query),
                  )
                : state.books.isEmpty
                ? const EmptyState(
                    message: 'Start typing to discover your next read.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: state.books.length,
                    itemBuilder: (_, index) =>
                        BookListTile(book: state.books[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          childAspectRatio: 1.45,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: bookCategories.length,
        itemBuilder: (_, index) {
          final category = bookCategories[index];
          return InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CategoryBooksScreen(category: category),
              ),
            ),
            child: Ink(
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(
                      Icons.category_rounded,
                      color: scheme.onPrimaryContainer,
                    ),
                    Text(
                      category,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class CategoryBooksScreen extends ConsumerWidget {
  const CategoryBooksScreen({required this.category, super.key});

  final String category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(pagedCategoryProvider(category));
    return Scaffold(
      appBar: AppBar(title: Text(category)),
      body: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.pixels >
              notification.metrics.maxScrollExtent - 420) {
            ref.read(pagedCategoryProvider(category).notifier).loadMore();
          }
          return false;
        },
        child: state.books.isEmpty && state.isLoading
            ? const LoadingList()
            : state.error != null && state.books.isEmpty
            ? EmptyState(
                message: state.error!,
                onRetry: () => ref
                    .read(pagedCategoryProvider(category).notifier)
                    .loadMore(),
              )
            : ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                itemCount: state.books.length + (state.isLoading ? 1 : 0),
                itemBuilder: (_, index) {
                  if (index >= state.books.length)
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  return BookListTile(book: state.books[index]);
                },
              ),
      ),
    );
  }
}

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    return _BookCollectionScreen(
      title: 'Favorites',
      books: favorites,
      empty: 'Favorite books will appear here.',
      onRefresh: () async => ref.refresh(favoritesProvider.future),
    );
  }
}

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryProvider);
    return _BookCollectionScreen(
      title: 'Library',
      books: library,
      empty: 'Saved offline books will appear here.',
      onRefresh: () async => ref.refresh(libraryProvider.future),
    );
  }
}

class _BookCollectionScreen extends StatelessWidget {
  const _BookCollectionScreen({
    required this.title,
    required this.books,
    required this.empty,
    required this.onRefresh,
  });

  final String title;
  final AsyncValue<List<Book>> books;
  final String empty;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: RefreshIndicator(
        onRefresh: onRefresh,
        child: books.when(
          loading: () => const LoadingList(),
          error: (error, _) => EmptyState(message: '$error'),
          data: (items) => items.isEmpty
              ? EmptyState(message: empty)
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: items.length,
                  itemBuilder: (_, index) => BookListTile(book: items[index]),
                ),
        ),
      ),
    );
  }
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final theme = ref.watch(themeControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CircleAvatar(
            radius: 38,
            child: Text(
              (auth.user?.name ?? 'B').characters.first.toUpperCase(),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            auth.user?.name ?? 'BookVerse Reader',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            auth.user?.email ?? 'reader@bookverse.app',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.system,
                icon: Icon(Icons.brightness_auto_rounded),
                label: Text('System'),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                icon: Icon(Icons.light_mode_rounded),
                label: Text('Light'),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: Icon(Icons.dark_mode_rounded),
                label: Text('Dark'),
              ),
            ],
            selected: {theme},
            onSelectionChanged: (value) => ref
                .read(themeControllerProvider.notifier)
                .setThemeMode(value.first),
          ),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.language_rounded),
            title: const Text('Language'),
            subtitle: const Text('English'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.settings_rounded),
            title: const Text('App settings'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.logout_rounded),
            title: const Text('Logout'),
            onTap: () async {
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) context.go('/auth');
            },
          ),
        ],
      ),
    );
  }
}
