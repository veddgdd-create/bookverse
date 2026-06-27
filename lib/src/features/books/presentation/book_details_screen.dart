import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/book.dart';
import 'books_providers.dart';
import 'widgets/book_widgets.dart';

class BookDetailsScreen extends ConsumerStatefulWidget {
  const BookDetailsScreen({required this.book, super.key});

  final Book book;

  @override
  ConsumerState<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends ConsumerState<BookDetailsScreen> {
  late Book _book = widget.book;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Details'),
        actions: [
          IconButton(
            onPressed: _share,
            icon: const Icon(Icons.ios_share_rounded),
            tooltip: 'Share',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Center(child: BookCover(book: _book, width: 172, height: 248)),
          const SizedBox(height: 22),
          Text(
            _book.title,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            _book.authorLine,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: scheme.primary),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoChip(
                icon: Icons.star_rounded,
                label: _book.rating == 0
                    ? 'Unrated'
                    : _book.rating.toStringAsFixed(1),
              ),
              _InfoChip(
                icon: Icons.calendar_month_rounded,
                label: _book.publishedDate,
              ),
              _InfoChip(icon: Icons.translate_rounded, label: _book.language),
              _InfoChip(
                icon: Icons.menu_book_rounded,
                label: _book.pageCount == 0
                    ? 'Pages N/A'
                    : '${_book.pageCount} pages',
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _toggleFavorite,
                  icon: Icon(
                    _book.isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                  ),
                  label: Text(_book.isFavorite ? 'Favorited' : 'Favorite'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _toggleSaved,
                  icon: Icon(
                    _book.isSaved
                        ? Icons.download_done_rounded
                        : Icons.download_rounded,
                  ),
                  label: Text(_book.isSaved ? 'Saved' : 'Save Offline'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _open(_book.previewLink),
                  icon: const Icon(Icons.visibility_rounded),
                  label: const Text('Open Preview'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _open(
                    _book.infoLink.isNotEmpty
                        ? _book.infoLink
                        : _book.previewLink,
                  ),
                  icon: const Icon(Icons.chrome_reader_mode_rounded),
                  label: const Text('Read Online'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Publisher',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(_book.publisher),
          const SizedBox(height: 18),
          Text(
            'Description',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(_book.description),
        ],
      ),
    );
  }

  Future<void> _toggleFavorite() async {
    await ref.read(booksRepositoryProvider).toggleFavorite(_book);
    setState(() => _book = _book.copyWith(isFavorite: !_book.isFavorite));
    ref.invalidate(favoritesProvider);
    ref.invalidate(homeBooksProvider);
  }

  Future<void> _toggleSaved() async {
    await ref.read(booksRepositoryProvider).toggleSaved(_book);
    setState(() => _book = _book.copyWith(isSaved: !_book.isSaved));
    ref.invalidate(libraryProvider);
  }

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open this book link.')),
      );
    }
  }

  void _share() {
    SharePlus.instance.share(
      ShareParams(
        text:
            '${_book.title}\n${_book.infoLink.isNotEmpty ? _book.infoLink : _book.previewLink}',
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label, overflow: TextOverflow.ellipsis),
    );
  }
}
