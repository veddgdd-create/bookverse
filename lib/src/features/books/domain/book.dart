import 'package:equatable/equatable.dart';

class Book extends Equatable {
  const Book({
    required this.id,
    required this.title,
    required this.authors,
    required this.description,
    required this.thumbnail,
    required this.rating,
    required this.publishedDate,
    required this.language,
    required this.pageCount,
    required this.publisher,
    required this.previewLink,
    required this.infoLink,
    required this.categories,
    this.isFavorite = false,
    this.isSaved = false,
  });

  final String id;
  final String title;
  final List<String> authors;
  final String description;
  final String thumbnail;
  final double rating;
  final String publishedDate;
  final String language;
  final int pageCount;
  final String publisher;
  final String previewLink;
  final String infoLink;
  final List<String> categories;
  final bool isFavorite;
  final bool isSaved;

  String get authorLine =>
      authors.isEmpty ? 'Unknown author' : authors.join(', ');

  Book copyWith({bool? isFavorite, bool? isSaved}) {
    return Book(
      id: id,
      title: title,
      authors: authors,
      description: description,
      thumbnail: thumbnail,
      rating: rating,
      publishedDate: publishedDate,
      language: language,
      pageCount: pageCount,
      publisher: publisher,
      previewLink: previewLink,
      infoLink: infoLink,
      categories: categories,
      isFavorite: isFavorite ?? this.isFavorite,
      isSaved: isSaved ?? this.isSaved,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    authors,
    description,
    thumbnail,
    rating,
    publishedDate,
    language,
    pageCount,
    publisher,
    previewLink,
    infoLink,
    categories,
    isFavorite,
    isSaved,
  ];
}
