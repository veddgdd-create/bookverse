import 'package:bookverse/src/features/books/data/book_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses Google Books volume safely', () {
    final book = BookModel.fromGoogleJson(const {
      'id': 'abc',
      'volumeInfo': {
        'title': 'Flutter in Action',
        'authors': ['Eric Windmill'],
        'averageRating': 4.5,
        'imageLinks': {'thumbnail': 'http://example.com/cover.jpg'},
      },
    });

    expect(book.id, 'abc');
    expect(book.title, 'Flutter in Action');
    expect(book.authorLine, 'Eric Windmill');
    expect(book.thumbnail.startsWith('https://'), isTrue);
    expect(book.rating, 4.5);
  });
}
