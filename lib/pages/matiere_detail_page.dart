import 'package:flutter/material.dart';
import '../models/matiere.dart';
import '../models/note.dart';
import '../services/storage_service.dart';
import '../widgets/note_tile.dart';

class MatiereDetailPage extends StatefulWidget {
  final Matiere matiere;
  const MatiereDetailPage({Key? key, required this.matiere}) : super(key: key);

  @override
  State<MatiereDetailPage> createState() => _MatiereDetailPageState();
}

class _MatiereDetailPageState extends State<MatiereDetailPage> {
  late Matiere matiere;

  @override
  void initState() {
    super.initState();
    matiere = widget.matiere;
  }

  Future<void> _save() async {
    final all = await StorageService.instance.loadMatieres();
    final idx = all.indexWhere((m) => m.id == matiere.id);
    if (idx >= 0) {
      all[idx] = matiere;
      await StorageService.instance.saveMatieres(all);
    }
    setState(() {});
  }

  Future<void> _addNote() async {
    final result = await showDialog<Note>(
      context: context,
      builder: (c) => _NoteDialog(),
    );
    if (result != null) {
      matiere.notes.add(result);
      await _save();
    }
  }

  Future<void> _editNote(Note note) async {
    final result = await showDialog<Note>(
      context: context,
      builder: (c) => _NoteDialog(editNote: note),
    );
    if (result != null) {
      final idx = matiere.notes.indexWhere((n) => n.id == result.id);
      if (idx >= 0) matiere.notes[idx] = result;
      await _save();
    }
  }

  Future<void> _deleteNote(Note note) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Supprimer la note'),
        content: const Text('Confirmez la suppression de cette note ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      matiere.notes.removeWhere((n) => n.id == note.id);
      await _save();
    }
  }

  @override
  Widget build(BuildContext context) {
    final moyenne = matiere.moyenne;
    return Scaffold(
      appBar: AppBar(title: Text(matiere.name)),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Moyenne : ${moyenne.toStringAsFixed(2)}/20',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text('Notes : ${matiere.nombreNotes}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: matiere.notes.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.note_alt_outlined,
                            size: 60,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 8),
                          const Text('Aucune note. Ajoutez la première note.'),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: matiere.notes.length,
                      itemBuilder: (c, i) {
                        final note = matiere.notes[i];
                        return NoteTile(
                          note: note,
                          onEdit: () => _editNote(note),
                          onDelete: () => _deleteNote(note),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _NoteDialog extends StatefulWidget {
  final Note? editNote;
  const _NoteDialog({Key? key, this.editNote}) : super(key: key);

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  final _formKey = GlobalKey<FormState>();
  final _valueCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.editNote != null) {
      _valueCtrl.text = widget.editNote!.value.toString();
      _commentCtrl.text = widget.editNote!.comment ?? '';
    }
  }

  @override
  void dispose() {
    _valueCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final value = double.parse(_valueCtrl.text.trim());
    final comment = _commentCtrl.text.trim().isEmpty
        ? null
        : _commentCtrl.text.trim();
    if (widget.editNote != null) {
      final n = widget.editNote!;
      n.value = value;
      n.comment = comment;
      n.date = DateTime.now();
      Navigator.pop(context, n);
    } else {
      final newNote = Note(
        id: DateTime.now().millisecondsSinceEpoch,
        value: value,
        comment: comment,
      );
      Navigator.pop(context, newNote);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editNote != null;
    return AlertDialog(
      title: Text(isEdit ? 'Modifier la note' : 'Ajouter une note'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _valueCtrl,
              decoration: const InputDecoration(labelText: 'Note (0-20)'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) {
                final val = double.tryParse(v ?? '');
                if (val == null) return 'Entrez un nombre';
                if (val < 0 || val > 20)
                  return 'La note doit être entre 0 et 20';
                return null;
              },
            ),
            TextFormField(
              controller: _commentCtrl,
              decoration: const InputDecoration(
                labelText: 'Commentaire (optionnel)',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('Enregistrer')),
      ],
    );
  }
}
