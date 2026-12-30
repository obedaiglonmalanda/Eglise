class Sermon {
  const Sermon({
    required this.id,
    required this.title,
    required this.speaker,
    required this.date,
    required this.location,
    required this.category,
    required this.duration,
    required this.hasAudio,
    required this.summary,
    required this.transcriptNote,
    required this.scriptureRefs,
    required this.content,
    this.audioUrl,
  });

  final String id;
  final String title;
  final String speaker;
  final String date;
  final String location;
  final String category;
  final String duration;
  final bool hasAudio;
  final String summary;
  final String transcriptNote;
  final List<String> scriptureRefs;
  final List<String> content;
  final String? audioUrl;

  factory Sermon.fromJson(Map<String, dynamic> json) {
    return Sermon(
      id: json['id'] as String,
      title: json['title'] as String,
      speaker: json['speaker'] as String,
      date: json['date'] as String,
      location: json['location'] as String,
      category: json['category'] as String,
      duration: json['duration'] as String,
      hasAudio: (json['hasAudio'] as bool?) ?? false,
      summary: json['summary'] as String,
      transcriptNote: json['transcriptNote'] as String,
      scriptureRefs: List<String>.from(json['scriptureRefs'] as List<dynamic>),
      content: List<String>.from(json['content'] as List<dynamic>),
      audioUrl: json['audioUrl'] as String?,
    );
  }
}
