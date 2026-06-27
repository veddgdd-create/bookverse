import '../domain/book.dart';

class BookModel extends Book {
  const BookModel({
    required super.id,
    required super.title,
    required super.authors,
    required super.description,
    required super.thumbnail,
    required super.rating,
    required super.publishedDate,
    required super.language,
    required super.pageCount,
    required super.publisher,
    required super.previewLink,
    required super.infoLink,
    required super.categories,
    super.isFavorite,
    super.isSaved,
  });

  factory BookModel.fromGoogleJson(Map<String, dynamic> json) {
    final info = Map<String, dynamic>.from(json['volumeInfo'] as Map? ?? {});
    final imageLinks = Map<String, dynamic>.from(
      info['imageLinks'] as Map? ?? {},
    );
    return BookModel(
      id: '${json['id'] ?? info['canonicalVolumeLink'] ?? info['title']}',
      title: '${info['title'] ?? 'Untitled book'}',
      authors: _stringList(info['authors']),
      description:
          '${info['description'] ?? 'No description is available for this title.'}',
      thumbnail: _secureImage(
        '${imageLinks['thumbnail'] ?? imageLinks['smallThumbnail'] ?? ''}',
      ),
      rating: (info['averageRating'] as num?)?.toDouble() ?? 0,
      publishedDate: '${info['publishedDate'] ?? 'Unknown'}',
      language: '${info['language'] ?? 'Unknown'}'.toUpperCase(),
      pageCount: (info['pageCount'] as num?)?.toInt() ?? 0,
      publisher: '${info['publisher'] ?? 'Unknown publisher'}',
      previewLink: '${info['previewLink'] ?? ''}',
      infoLink: '${info['infoLink'] ?? ''}',
      categories: _stringList(info['categories']),
    );
  }

  factory BookModel.fromMap(Map<String, dynamic> map) {
    return BookModel(
      id: '${map['id']}',
      title: '${map['title']}',
      authors: _stringList(map['authors']),
      description: '${map['description']}',
      thumbnail: '${map['thumbnail']}',
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      publishedDate: '${map['publishedDate']}',
      language: '${map['language']}',
      pageCount: (map['pageCount'] as num?)?.toInt() ?? 0,
      publisher: '${map['publisher']}',
      previewLink: '${map['previewLink']}',
      infoLink: '${map['infoLink']}',
      categories: _stringList(map['categories']),
      isFavorite: map['isFavorite'] == true,
      isSaved: map['isSaved'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'authors': authors,
      'description': description,
      'thumbnail': thumbnail,
      'rating': rating,
      'publishedDate': publishedDate,
      'language': language,
      'pageCount': pageCount,
      'publisher': publisher,
      'previewLink': previewLink,
      'infoLink': infoLink,
      'categories': categories,
      'isFavorite': isFavorite,
      'isSaved': isSaved,
    };
  }

  BookModel withLocalFlags({required bool favorite, required bool saved}) {
    return BookModel(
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
      isFavorite: favorite,
      isSaved: saved,
    );
  }

  static List<String> _stringList(Object? value) {
    if (value is Iterable)
      return value
          .map((item) => '$item')
          .where((item) => item.isNotEmpty)
          .toList();
    return const [];
  }

  static String _secureImage(String url) =>
      url.replaceFirst('http://', 'https://');
}
