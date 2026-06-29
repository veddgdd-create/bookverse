import 'package:hive_flutter/hive_flutter.dart';

class BookHiveModel {
  final String id, title;
  final List<String> authors;
  final String? description,
      thumbnailUrl,
      publisher,
      publishedDate,
      language,
      previewLink,
      infoLink;
  final double? averageRating;
  final int? ratingsCount, pageCount;
  final List<String> categories;
  final int savedAtEpochMs;

  BookHiveModel({
    required this.id,
    required this.title,
    this.authors = const [],
    this.description,
    this.thumbnailUrl,
    this.publisher,
    this.publishedDate,
    this.averageRating,
    this.ratingsCount,
    this.pageCount,
    this.categories = const [],
    this.language,
    this.previewLink,
    this.infoLink,
    int? savedAtEpochMs,
  }) : savedAtEpochMs = savedAtEpochMs ?? DateTime.now().millisecondsSinceEpoch;
}

class BookHiveModelAdapter extends TypeAdapter<BookHiveModel> {
  @override
  final int typeId = 1;

  @override
  BookHiveModel read(BinaryReader reader) {
    final fields = <int, dynamic>{};
    for (var i = 0; i < reader.readByte(); i++) {
      fields[reader.readByte()] = reader.read();
    }
    return BookHiveModel(
      id: fields[0] as String,
      title: fields[1] as String,
      authors: (fields[2] as List?)?.cast<String>() ?? const [],
      description: fields[3] as String?,
      thumbnailUrl: fields[4] as String?,
      publisher: fields[5] as String?,
      publishedDate: fields[6] as String?,
      averageRating: fields[7] as double?,
      ratingsCount: fields[8] as int?,
      pageCount: fields[9] as int?,
      categories: (fields[10] as List?)?.cast<String>() ?? const [],
      language: fields[11] as String?,
      previewLink: fields[12] as String?,
      infoLink: fields[13] as String?,
      savedAtEpochMs: fields[14] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, BookHiveModel obj) {
    writer.writeByte(15);
    writer.writeByte(0);
    writer.write(obj.id);
    writer.writeByte(1);
    writer.write(obj.title);
    writer.writeByte(2);
    writer.write(obj.authors);
    writer.writeByte(3);
    writer.write(obj.description);
    writer.writeByte(4);
    writer.write(obj.thumbnailUrl);
    writer.writeByte(5);
    writer.write(obj.publisher);
    writer.writeByte(6);
    writer.write(obj.publishedDate);
    writer.writeByte(7);
    writer.write(obj.averageRating);
    writer.writeByte(8);
    writer.write(obj.ratingsCount);
    writer.writeByte(9);
    writer.write(obj.pageCount);
    writer.writeByte(10);
    writer.write(obj.categories);
    writer.writeByte(11);
    writer.write(obj.language);
    writer.writeByte(12);
    writer.write(obj.previewLink);
    writer.writeByte(13);
    writer.write(obj.infoLink);
    writer.writeByte(14);
    writer.write(obj.savedAtEpochMs);
  }
}

Future<void> initHive() async {
  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(BookHiveModelAdapter());
  }
  await Future.wait([
    Hive.openBox<BookHiveModel>('favorites'),
    Hive.openBox<BookHiveModel>('library'),
    Hive.openBox('settings'),
  ]);
}
