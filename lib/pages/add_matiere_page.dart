import 'package:flutter/material.dart';
import '../models/matiere.dart';

class AddMatierePage extends StatefulWidget {
  final Matiere? editMatiere;
  const AddMatierePage({Key? key, this.editMatiere}) : super(key: key);

  @override
  State<AddMatierePage> createState() => _AddMatierePageState();
}

class _AddMatierePageState extends State<AddMatierePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _coeffCtrl = TextEditingController(text: '1.0');

  @override
  void initState() {
    super.initState();
    if (widget.editMatiere != null) {
      _nameCtrl.text = widget.editMatiere!.name;
      _coeffCtrl.text = widget.editMatiere!.coefficient.toString();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _coeffCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameCtrl.text.trim();
    final coeff = double.tryParse(_coeffCtrl.text.trim()) ?? 1.0;
    if (widget.editMatiere != null) {
      final edited = widget.editMatiere!;
      edited.name = name;
      edited.coefficient = coeff;
      Navigator.pop(context, edited);
    } else {
      final newM = Matiere(
        id: DateTime.now().millisecondsSinceEpoch,
        name: name,
        coefficient: coeff,
        notes: [],
      );
      Navigator.pop(context, newM);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editMatiere != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Modifier Matière' : 'Ajouter Matière'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nom de la matière',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Le nom est obligatoire'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _coeffCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Coefficient (optionnel)',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (v) {
                      final d = double.tryParse(v ?? '');
                      if (d == null || d <= 0)
                        return 'Coefficient doit être un nombre positif';
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: _save,
                    child: Text(isEdit ? 'Mettre à jour' : 'Enregistrer'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
