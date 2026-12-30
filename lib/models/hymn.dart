class Hymn {
  const Hymn({
    required this.id,
    required this.number,
    required this.title,
    required this.author,
    required this.category,
    required this.refrain,
    required this.verses,
  });

  final String id;
  final int number;
  final String title;
  final String author;
  final String category;
  final String refrain;
  final List<String> verses;

  bool get hasRefrain => refrain.trim().isNotEmpty;

  String get fullText {
    final buffer = StringBuffer('$number. $title\n');
    for (var i = 0; i < verses.length; i++) {
      buffer.writeln('\n${i + 1}. ${verses[i]}');
      if (hasRefrain && i == 0) {
        buffer.writeln('\nRefrain :\n$refrain');
      }
    }
    return buffer.toString().trim();
  }

  factory Hymn.fromJson(Map<String, dynamic> json) {
    return Hymn(
      id: json['id'] as String,
      number: json['number'] as int,
      title: json['title'] as String,
      author: json['author'] as String,
      category: json['category'] as String,
      refrain: (json['refrain'] as String?) ?? '',
      verses: List<String>.from(json['verses'] as List<dynamic>),
    );
  }
}
