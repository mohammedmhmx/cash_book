class NoteModel {
  final String id;
  final String content;
  final DateTime date;

  NoteModel({required this.id, required this.content, required this.date});

  Map<String, Object?> toMap() => {
        'id': id,
        'content': content,
        'date': date.millisecondsSinceEpoch,
      };

  static NoteModel fromMap(Map<String, Object?> m) => NoteModel(
        id: m['id'] as String,
        content: m['content'] as String,
        date: DateTime.fromMillisecondsSinceEpoch(m['date'] as int),
      );
}