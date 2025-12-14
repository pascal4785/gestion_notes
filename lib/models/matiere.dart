import 'note.dart';

class Matiere {
  final int id;
  String name;
  double coefficient;
  List<Note> notes;
  DateTime createdAt;

  Matiere({
    required this.id,
    required this.name,
    this.coefficient = 1.0,
    List<Note>? notes,
    DateTime? createdAt,
  }) : notes = notes ?? [],
       createdAt = createdAt ?? DateTime.now();

  double get moyenne {
    if (notes.isEmpty) return 0.0;
    return notes.map((n) => n.value).reduce((a, b) => a + b) / notes.length;
  }

  int get nombreNotes => notes.length;

  Note? get meilleureNote {
    if (notes.isEmpty) return null;
    notes.sort((a, b) => b.value.compareTo(a.value));
    return notes.first;
  }

  Note? get pireNote {
    if (notes.isEmpty) return null;
    notes.sort((a, b) => a.value.compareTo(b.value));
    return notes.first;
  }

  factory Matiere.fromJson(Map<String, dynamic> json) => Matiere(
    id: json['id'] as int,
    name: json['name'] as String,
    coefficient: (json['coefficient'] as num).toDouble(),
    notes: (json['notes'] as List<dynamic>)
        .map((e) => Note.fromJson(e as Map<String, dynamic>))
        .toList(),
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'coefficient': coefficient,
    'notes': notes.map((n) => n.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
  };
}
