import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/matiere.dart';

class StorageService {
  static late SharedPreferences _prefs;
  static final StorageService instance = StorageService._();
  StorageService._();

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<List<Matiere>> loadMatieres() async {
    final jsonString = _prefs.getString('matieres') ?? '[]';
    final list = (jsonDecode(jsonString) as List<dynamic>);
    return list
        .map((e) => Matiere.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveMatieres(List<Matiere> matieres) async {
    final jsonString = jsonEncode(matieres.map((m) => m.toJson()).toList());
    await _prefs.setString('matieres', jsonString);
  }

  Future<bool?> getBool(String key) async => _prefs.getBool(key);

  Future<void> setBool(String key, bool value) async =>
      await _prefs.setBool(key, value);
}
