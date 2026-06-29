import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'core/theme.dart';
import 'features/auth.dart';
import 'features/books.dart';
import 'features/favorites.dart';
import 'features/library.dart';
import 'features/search.dart';
import 'widgets.dart' as app_widgets;

// HOME
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('BookVerse')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(trendingProvider);
          ref.invalidate(newReleasesProvider);
          ref.invalidate(popularProvider);
          ref.invalidate(recommendedProvider);
        },
        child: ListView(
          children: [
            const app_widgets.SectionHeader(title: 'Trending'),
            _BookRow(provider: trendingProvider),
            const app_widgets.SectionHeader(title: 'New Releases'),
            _BookRow(provider: newReleasesProvider),
            const app_widgets.SectionHeader(title: 'Popular'),
            _BookRow(provider: popularProvider),
            const app_widgets.SectionHeader(title: 'Recommended'),
            _BookRow(provider: recommendedProvider),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _BookRow extends ConsumerWidget {
  final AutoDisposeFutureProvider<List<Book>> provider;
  const _BookRow({required this.provider});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(provider);
    return SizedBox(
      height: 240,
      child: async.when(
        loading: () => ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemCount: 4,
            itemBuilder: (_, __) => const app_widgets.ShimmerBook()),
        error: (err, _) => app_widgets.ErrorWidget(
            msg: err.toString(), onRetry: () => ref.invalidate(provider)),
        data: (books) => books.isEmpty
            ? const app_widgets.EmptyWidget(msg: 'No books found')
            : ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemCount: books.length,
                itemBuilder: (_, i) => app_widgets.BookCard(
                    book: books[i],
                    onTap: () => context.push('/book/${books[i].id}')),
              ),
      ),
    );
  }
}

// SEARCH
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final ctrl = TextEditingController();
  final scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    scroll.addListener(() {
      if (scroll.position.pixels >= scroll.position.maxScrollExtent - 200) {
        ref.read(searchProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    ctrl.dispose();
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchProvider);
    final notifier = ref.read(searchProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: ctrl,
              autofocus: true,
              onChanged: notifier.onQuery,
              decoration: InputDecoration(
                hintText: 'Search books...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: state.query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => ctrl.clear())
                    : null,
              ),
            ),
          ),
          Expanded(
            child: state.query.isEmpty
                ? state.recent.isEmpty
                    ? const app_widgets.EmptyWidget(msg: 'Search for books')
                    : ListView(children: [
                        const Padding(
                            padding: EdgeInsets.all(16), child: Text('Recent')),
                        ...state.recent.map((q) => ListTile(
                            title: Text(q), onTap: () => notifier.onQuery(q)))
                      ])
                : state.status == SearchStatus.loading
                    ? GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 16,
                                crossAxisSpacing: 16,
                                childAspectRatio: 0.55),
                        itemCount: 6,
                        itemBuilder: (_, __) => const app_widgets.ShimmerBook(
                            width: double.infinity))
                    : state.status == SearchStatus.error
                        ? app_widgets.ErrorWidget(
                            msg: state.error ?? 'Error',
                            onRetry: () => notifier.onQuery(state.query))
                        : state.results.isEmpty
                            ? const app_widgets.EmptyWidget(msg: 'No results')
                            : GridView.builder(
                                controller: scroll,
                                padding: const EdgeInsets.all(16),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        mainAxisSpacing: 16,
                                        crossAxisSpacing: 16,
                                        childAspectRatio: 0.55),
                                itemCount: state.results.length +
                                    (state.status == SearchStatus.loadingMore
                                        ? 2
                                        : 0),
                                itemBuilder: (_, i) => i >= state.results.length
                                    ? const app_widgets.ShimmerBook(
                                        width: double.infinity)
                                    : app_widgets.BookCard(
                                        width: double.infinity,
                                        book: state.results[i],
                                        onTap: () => context.push(
                                            '/book/${state.results[i].id}')),
                              ),
          ),
        ],
      ),
    );
  }
}

// CATEGORIES
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  static const cats = [
    'Technology',
    'Programming',
    'Business',
    'Marketing',
    'Design',
    'Science',
    'Psychology',
    'Fiction',
    'History'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, mainAxisSpacing: 16, crossAxisSpacing: 16),
        itemCount: cats.length,
        itemBuilder: (_, i) => GestureDetector(
          onTap: () => context.push('/cat/${cats[i]}'),
          child: Container(
            decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16)),
            child: Center(
                child: Text(cats[i],
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16))),
          ),
        ),
      ),
    );
  }
}

class CategoryScreen extends ConsumerWidget {
  final String cat;
  const CategoryScreen({super.key, required this.cat});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(categoryProvider(cat));
    return Scaffold(
      appBar: AppBar(title: Text(cat)),
      body: async.when(
        loading: () => GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.55),
            itemCount: 6,
            itemBuilder: (_, __) =>
                const app_widgets.ShimmerBook(width: double.infinity)),
        error: (err, _) => app_widgets.ErrorWidget(
            msg: err.toString(),
            onRetry: () => ref.invalidate(categoryProvider(cat))),
        data: (books) => books.isEmpty
            ? const app_widgets.EmptyWidget(msg: 'No books')
            : GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.55),
                itemCount: books.length,
                itemBuilder: (_, i) => app_widgets.BookCard(
                    width: double.infinity,
                    book: books[i],
                    onTap: () => context.push('/book/${books[i].id}'))),
      ),
    );
  }
}

// BOOK DETAILS
class BookDetailsScreen extends ConsumerWidget {
  final String id;
  const BookDetailsScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(bookDetailsProvider(id));
    return Scaffold(
      body: async.when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (err, _) => Scaffold(
            appBar: AppBar(),
            body: app_widgets.ErrorWidget(
                msg: err.toString(),
                onRetry: () => ref.invalidate(bookDetailsProvider(id)))),
        data: (book) {
          final isFav = ref.watch(isFavoriteProvider(book.id));
          final isSaved = ref.watch(isSavedProvider(book.id));
          return CustomScrollView(slivers: [
            SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                    background: Hero(
                        tag: 'book-${book.id}',
                        child: book.thumbnailUrl != null
                            ? Image.network(book.thumbnailUrl!,
                                fit: BoxFit.cover)
                            : const Placeholder()))),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold)),
                    Text(book.authorsLabel,
                        style:
                            const TextStyle(fontSize: 14, color: Colors.grey)),
                    if (book.averageRating != null)
                      Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(children: [
                            const Icon(Icons.star,
                                size: 16, color: AppColors.star),
                            const SizedBox(width: 4),
                            Text('${book.averageRating}')
                          ])),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                            child: ElevatedButton.icon(
                                onPressed: () async => launchUrl(Uri.parse(
                                    book.previewLink ?? book.infoLink ?? '')),
                                icon: const Icon(Icons.menu_book),
                                label: const Text('Preview'))),
                        const SizedBox(width: 8),
                        IconButton(
                            icon: Icon(
                                isFav ? Icons.favorite : Icons.favorite_border,
                                color: isFav ? AppColors.error : null),
                            onPressed: () => ref
                                .read(favoritesProvider.notifier)
                                .toggle(book)),
                        IconButton(
                            icon: Icon(
                                isSaved
                                    ? Icons.download_done
                                    : Icons.download_for_offline_outlined,
                                color: isSaved ? AppColors.success : null),
                            onPressed: () => ref
                                .read(libraryProvider.notifier)
                                .toggle(book)),
                        IconButton(
                            icon: const Icon(Icons.share),
                            onPressed: () => Share.share(book.title)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text('About',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(book.description ?? 'No description',
                        style: const TextStyle(fontSize: 14)),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ]);
        },
      ),
    );
  }
}

// FAVORITES
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favs = ref.watch(favoritesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: favs.isEmpty
          ? const app_widgets.EmptyWidget(msg: 'No favorites yet')
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.55),
              itemCount: favs.length,
              itemBuilder: (_, i) => app_widgets.BookCard(
                  width: double.infinity,
                  book: favs[i],
                  onTap: () => context.push('/book/${favs[i].id}'))),
    );
  }
}

// LIBRARY
class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lib = ref.watch(libraryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('My Library')),
      body: lib.isEmpty
          ? const app_widgets.EmptyWidget(msg: 'No saved books')
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.55),
              itemCount: lib.length,
              itemBuilder: (_, i) => app_widgets.BookCard(
                  width: double.infinity,
                  book: lib[i],
                  onTap: () => context.push('/book/${lib[i].id}'))),
    );
  }
}

// PROFILE

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: authState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Error')),
        data: (auth) => auth.isAuthenticated
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const CircleAvatar(
                        radius: 50,
                        backgroundColor: AppColors.accent,
                        child: Icon(Icons.person, size: 50)),
                    const SizedBox(height: 20),
                    Text('UID: ${auth.uid}'),
                    const SizedBox(height: 40),
                    ElevatedButton.icon(
                      onPressed: () {
                        // Keep navigation synchronous with the tap callback.
                        // (Analyzer warning suppression: lints only; runtime guards
                        // rely on GoRouter/Widget mounting.)
                        ref.read(authRepositoryProvider).signOut();
                        context.go('/splash');
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text('Sign Out'),
                    ),
                  ],
                ),
              )
            : const Center(child: Text('Not logged in')),
      ),
    );
  }
}

// SPLASH
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () => context.go('/'));
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book, size: 80, color: AppColors.primary),
            SizedBox(height: 20),
            Text('BookVerse',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            SizedBox(height: 40),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

// ONBOARDING
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late PageController _ctrl;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = PageController();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _ctrl,
        onPageChanged: (p) => setState(() => _page = p),
        children: const [
          _OnboardPage(
              icon: Icons.search,
              title: 'Search',
              desc: 'Find millions of books'),
          _OnboardPage(
              icon: Icons.favorite,
              title: 'Favorites',
              desc: 'Save your favorite books'),
          _OnboardPage(
              icon: Icons.download,
              title: 'Offline',
              desc: 'Read offline anytime'),
        ],
      ),
      bottomSheet: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
                onPressed: () => context.go('/home'),
                child: const Text('Skip')),
            Row(
                children: List.generate(
                    3,
                    (i) => Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == _page
                                ? AppColors.primary
                                : Colors.grey)))),
            ElevatedButton(
                onPressed: () => _page == 2
                    ? context.go('/home')
                    : _ctrl.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.ease),
                child: Text(_page == 2 ? 'Done' : 'Next')),
          ],
        ),
      ),
    );
  }
}

class _OnboardPage extends StatelessWidget {
  final IconData icon;
  final String title, desc;
  const _OnboardPage(
      {required this.icon, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 120, color: AppColors.primary),
          const SizedBox(height: 40),
          Text(title,
              style:
                  const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(desc, style: const TextStyle(fontSize: 16, color: Colors.grey)),
        ],
      ),
    );
  }
}
