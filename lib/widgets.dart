import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'core/theme.dart';
import 'features/books.dart';

class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;
  final double width;

  const BookCard({super.key, required this.book, required this.onTap, this.width = 140});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'book-${book.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 2 / 3,
                  child: book.thumbnailUrl != null
                      ? CachedNetworkImage(imageUrl: book.thumbnailUrl!, fit: BoxFit.cover, placeholder: (_, __) => Container(color: Colors.grey[300]))
                      : Container(color: Colors.grey[300], child: const Icon(Icons.menu_book)),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            Text(book.authorsLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            if (book.averageRating != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.star, size: 12, color: AppColors.star),
                  const SizedBox(width: 2),
                  Text('${book.averageRating}', style: const TextStyle(fontSize: 11)),
                ],
              ),
            ]
          ],
        ),
      ),
    );
  }
}

class ShimmerBook extends StatelessWidget {
  final double width;
  const ShimmerBook({super.key, this.width = 140});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: SizedBox(
        width: width,
        child: Column(
          children: [
            AspectRatio(aspectRatio: 2 / 3, child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Container(color: Colors.grey))),
            const SizedBox(height: 8),
            Container(height: 12, width: width * 0.8, color: Colors.grey),
            const SizedBox(height: 6),
            Container(height: 10, width: width * 0.5, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;
  const SectionHeader({super.key, required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), if (onSeeAll != null) TextButton(onPressed: onSeeAll, child: const Text('See all'))],
      ),
    );
  }
}

class ErrorWidget extends StatelessWidget {
  final String msg;
  final VoidCallback onRetry;
  const ErrorWidget({super.key, required this.msg, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          Text(msg, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Retry')),
        ],
      ),
    );
  }
}

class EmptyWidget extends StatelessWidget {
  final String msg;
  const EmptyWidget({super.key, required this.msg});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.menu_book, size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          Text(msg),
        ],
      ),
    );
  }
}
