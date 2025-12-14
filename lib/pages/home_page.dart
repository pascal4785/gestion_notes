import 'package:flutter/material.dart';
import '../models/matiere.dart';
import 'matiere_list_page.dart';
import '../services/storage_service.dart';

class HomePage extends StatefulWidget {
  final void Function(bool) onToggleTheme;
  final bool isDarkMode;
  const HomePage({
    Key? key,
    required this.onToggleTheme,
    required this.isDarkMode,
  }) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Matiere> matieres = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    matieres = await StorageService.instance.loadMatieres();
    setState(() {});
  }

  double get moyenneGenerale {
    final weighted = matieres.where((m) => m.notes.isNotEmpty).toList();
    if (weighted.isEmpty) return 0.0;
    double total = weighted.fold(
      0.0,
      (prev, m) => prev + m.moyenne * m.coefficient,
    );
    double denom = weighted.fold(0.0, (prev, m) => prev + m.coefficient);
    return denom == 0 ? 0.0 : total / denom;
  }

  int get totalMatieres => matieres.length;
  int get totalNotes => matieres.fold(0, (p, m) => p + m.nombreNotes);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion de Notes Étudiantes'),
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.dark_mode : Icons.light_mode),
            onPressed: () => widget.onToggleTheme(!widget.isDarkMode),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _load(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Summary card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.menu_book,
                        size: 48,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Résumé',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text('Matières: $totalMatieres'),
                            const SizedBox(height: 4),
                            Text('Notes totales: $totalNotes'),
                            const SizedBox(height: 4),
                            Text(
                              'Moyenne Générale: ${moyenneGenerale.toStringAsFixed(2)}/20',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                title: const Text(
                  'Matières récentes',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                trailing: ElevatedButton.icon(
                  icon: const Icon(Icons.list),
                  label: const Text('Voir'),
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (c) => const MatiereListPage(),
                      ),
                    );
                    _load();
                  },
                ),
              ),
              const SizedBox(height: 8),
              if (matieres.isEmpty)
                Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 72,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 8),
                      const Text('Aucune matière. Ajoutez-en une.'),
                    ],
                  ),
                )
              else
                ...matieres
                    .take(3)
                    .map(
                      (m) => Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          title: Text(m.name),
                          subtitle: Text(
                            '${m.nombreNotes} notes • Moy: ${m.moyenne.toStringAsFixed(2)}',
                          ),
                        ),
                      ),
                    )
                    .toList(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (c) => const MatiereListPage()),
          );
          await _load();
        },
        child: const Icon(Icons.menu_book),
      ),
    );
  }
}
