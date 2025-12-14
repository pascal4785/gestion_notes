import 'package:flutter/material.dart';
import '../models/note.dart';

class NoteTile extends StatelessWidget {
  final Note note;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const NoteTile({Key? key, required this.note, this.onEdit, this.onDelete})
    : super(key: key);

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    child: ListTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(
          context,
        ).colorScheme.primary.withOpacity(0.15),
        child: Text(note.value.toStringAsFixed(0)),
      ),
      title: Text(
        '${note.value.toStringAsFixed(2)}/20',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(note.comment ?? ''),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(icon: const Icon(Icons.edit), onPressed: onEdit),
          IconButton(icon: const Icon(Icons.delete), onPressed: onDelete),
        ],
      ),
    ),
  );
}
