class DailyQuote {
  const DailyQuote({
    required this.id,
    required this.dayIndex,
    required this.quote,
    required this.author,
    required this.reference,
    required this.isPlaceholder,
    required this.verseRef,
    required this.verseText,
  });

  final String id;
  final int dayIndex;
  final String quote;
  final String author;
  final String reference;
  final bool isPlaceholder;
  final String verseRef;
  final String verseText;

  factory DailyQuote.fromJson(Map<String, dynamic> json) {
    return DailyQuote(
      id: json['id'] as String,
      dayIndex: json['dayIndex'] as int,
      quote: json['quote'] as String,
      author: json['author'] as String,
      reference: json['reference'] as String,
      isPlaceholder: (json['isPlaceholder'] as bool?) ?? false,
      verseRef: json['verseRef'] as String,
      verseText: json['verseText'] as String,
    );
  }
}
