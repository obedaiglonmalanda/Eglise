class BibleVerse {
  const BibleVerse({
    required this.number,
    required this.text,
  });

  final int number;
  final String text;

  factory BibleVerse.fromJson(Map<String, dynamic> json) {
    return BibleVerse(
      number: (json['n'] ?? json['number']) as int,
      text: (json['t'] ?? json['text']) as String,
    );
  }
}

class BibleChapter {
  const BibleChapter({
    required this.number,
    required this.verses,
  });

  final int number;
  final List<BibleVerse> verses;

  factory BibleChapter.fromJson(Map<String, dynamic> json) {
    final rawVerses = (json['v'] ?? json['verses']) as List<dynamic>;
    return BibleChapter(
      number: (json['n'] ?? json['number']) as int,
      verses: rawVerses
          .map((e) => BibleVerse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class BibleBook {
  const BibleBook({
    required this.id,
    required this.name,
    required this.testament,
    required this.chapters,
  });

  final String id;
  final String name;
  final String testament;
  final List<BibleChapter> chapters;

  factory BibleBook.fromJson(Map<String, dynamic> json) {
    final rawChapters = json['chapters'] as List<dynamic>;
    return BibleBook(
      id: json['id'] as String,
      name: json['name'] as String,
      testament: json['testament'] as String,
      chapters: rawChapters
          .map((e) => BibleChapter.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class BibleDataset {
  const BibleDataset({
    required this.versionLabel,
    required this.note,
    required this.books,
  });

  final String versionLabel;
  final String note;
  final List<BibleBook> books;

  int get totalChapters =>
      books.fold(0, (sum, book) => sum + book.chapters.length);

  int get totalVerses => books.fold(
        0,
        (sum, book) =>
            sum + book.chapters.fold(0, (cs, ch) => cs + ch.verses.length),
      );

  factory BibleDataset.fromJson(Map<String, dynamic> json) {
    final rawBooks = json['books'] as List<dynamic>;
    return BibleDataset(
      versionLabel: json['versionLabel'] as String,
      note: json['note'] as String,
      books: rawBooks
          .map((e) => BibleBook.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
