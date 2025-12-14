class Note {
  final int id;
  double value;
  String? comment;
  DateTime date;

  Note({required this.id, required this.value, this.comment, DateTime? date})
    : date = date ?? DateTime.now();

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'] as int,
    value: (json['value'] as num).toDouble(),
    comment: json['comment'] as String?,
    date: DateTime.parse(json['date'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'value': value,
    'comment': comment,
    'date': date.toIso8601String(),
  };
}
