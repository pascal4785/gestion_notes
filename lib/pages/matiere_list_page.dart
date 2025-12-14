import 'package:flutter/material.dart';
import '../models/matiere.dart';
import '../services/storage_service.dart';
import 'add_matiere_page.dart';
import 'matiere_detail_page.dart';
import '../widgets/matiere_card.dart';

enum SortMode { nameAsc, nameDesc, averageAsc, averageDesc }

class MatiereListPage extends StatefulWidget {
  const MatiereListPage({Key? key}) : super(key: key);

  @override
  State<MatiereListPage> createState() => _MatiereListPageState();
}

class _MatiereListPageState extends State<MatiereListPage> {
  List<Matiere> matieres = [];
  List<Matiere> filtered = [];
  String search = '';
  SortMode sortMode = SortMode.nameAsc;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    matieres = await StorageService.instance.loadMatieres();
    _applyFilter();
  }

  void _applyFilter() {
    filtered = matieres
        .where((m) => m.name.toLowerCase().contains(search.toLowerCase()))
        .toList();
    _applySort();
  }

  void _applySort() {
    switch (sortMode) {
      case SortMode.nameAsc:
        filtered.sort((a, b) => a.name.compareTo(b.name));
        break;
      case SortMode.nameDesc:
        filtered.sort((a, b) => b.name.compareTo(a.name));
        break;
      case SortMode.averageAsc:
        filtered.sort((a, b) => a.moyenne.compareTo(b.moyenne));
        break;
      case SortMode.averageDesc:
        filtered.sort((a, b) => b.moyenne.compareTo(a.moyenne));
        break;
    }
    setState(() {});
  }

  Future<void> _save() async =>
      await StorageService.instance.saveMatieres(matieres);

  Future<void> _addMatiere() async {
    final result = await Navigator.push<Matiere?>(
      context,
      MaterialPageRoute(builder: (c) => const AddMatierePage()),
    );
    if (result != null) {
      matieres.add(result);
      await _save();
      _applyFilter();
    }
  }

  Future<void> _editMatiere(Matiere mat) async {
    final result = await Navigator.push<Matiere?>(
      context,
      MaterialPageRoute(builder: (c) => AddMatierePage(editMatiere: mat)),
    );
    if (result != null) {
      final idx = matieres.indexWhere((m) => m.id == result.id);
      if (idx >= 0) matieres[idx] = result;
      await _save();
      _applyFilter();
    }
  }

  Future<void> _deleteMatiere(Matiere mat) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Supprimer la matière'),
        content: Text('Confirmer la suppression de ${mat.name}?'),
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
      matieres.removeWhere((m) => m.id == mat.id);
      await _save();
      _applyFilter();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Matière supprimée')));
    }
  }

  Future<void> _openDetails(Matiere m) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (c) => MatiereDetailPage(matiere: m)),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Matières'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: () => _load()),
          PopupMenuButton<SortMode>(
            onSelected: (mode) => setState(() {
              sortMode = mode;
              _applyFilter();
            }),
            itemBuilder: (c) => const [
              PopupMenuItem(value: SortMode.nameAsc, child: Text('Nom A-Z')),
              PopupMenuItem(value: SortMode.nameDesc, child: Text('Nom Z-A')),
              PopupMenuItem(
                value: SortMode.averageDesc,
                child: Text('Moyenne ↓'),
              ),
              PopupMenuItem(
                value: SortMode.averageAsc,
                child: Text('Moyenne ↑'),
              ),
            ],
            icon: const Icon(Icons.sort),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Rechercher une matière...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
              ),
              onChanged: (v) {
                search = v;
                _applyFilter();
              },
            ),
          ),
        ),
      ),
      body: filtered.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bookmarks, size: 72, color: Colors.grey[400]),
                  const SizedBox(height: 8),
                  const Text('Aucune matière trouvée.'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemCount: filtered.length,
              itemBuilder: (c, i) {
                final m = filtered[i];
                return MatiereCard(
                  matiere: m,
                  onTap: () => _openDetails(m),
                  onEdit: () => _editMatiere(m),
                  onDelete: () => _deleteMatiere(m),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addMatiere,
        child: const Icon(Icons.add),
      ),
    );
  }
}
