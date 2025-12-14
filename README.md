# Application de Gestion de Notes Étudiantes

Ce projet Flutter permet aux étudiants de gérer leurs notes par matière, calculer leurs moyennes, et suivre la progression.

Installation
1. Assurez-vous d'avoir Flutter installé.
2. Ouvrez un terminal dans le dossier du projet et exécutez :
```bash
flutter pub get
```
3. Pour lancer l'application sur un simulateur Android :
```bash
flutter run
```

Fonctionnalités
- Page d'accueil : résumé, accès à la liste des matières, toggle thème.
- Liste des matières : recherche, tri, ajout, modification, suppression.
- Détail d'une matière : gestion des notes, calcul des moyennes, meilleur/pire note.
- Stockage local via SharedPreferences.

Proposition de 15 commits

1. commit 001 — Init project structure: add folders and main files
2. commit 002 — Add models: Matiere, Note with JSON serialization
3. commit 003 — Implement StorageService with SharedPreferences
4. commit 004 — Add theme file and configure light/dark themes
5. commit 005 — Add widgets: MatiereCard and NoteTile
6. commit 006 — Implement HomePage (dashboard + theme toggle)
7. commit 007 — Implement MatiereListPage (list, search, sort, add/edit/delete)
8. commit 008 — Implement AddMatierePage (form + validation)
9. commit 009 — Implement MatiereDetailPage (notes management + average)
10. commit 010 — Integrate navigation and persistence
11. commit 011 — Add confirmation dialogs and snackbars
12. commit 012 — Add charts (optional) and CSV export groundwork
13. commit 013 — Polish UI: spacing, colors, and cards
14. commit 014 — Add tests and fix minor issues
15. commit 015 — Final polish and documentation

Prochaine étape : tester l'application et ajouter les exports CSV/PDF ou graphiques via `fl_chart`.
# gestion_notes

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
