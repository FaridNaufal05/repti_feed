import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pet.dart';

class StorageService {
  static const _key = 'pets';

  Future<List<Pet>> loadPets() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final List data = jsonDecode(raw);
    return data.map((e) => Pet.fromJson(e)).toList();
  }

  Future<void> savePets(List<Pet> pets) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(pets.map((p) => p.toJson()).toList()));
  }

  Future<Pet?> getById(String id) async {
    final pets = await loadPets();
    for (final p in pets) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Tambah baru jika id belum ada, update jika sudah ada.
  Future<void> upsertPet(Pet pet) async {
    final pets = await loadPets();
    final i = pets.indexWhere((p) => p.id == pet.id);
    if (i >= 0) {
      pets[i] = pet;
    } else {
      pets.add(pet);
    }
    await savePets(pets);
  }

  Future<void> deletePet(String id) async {
    final pets = await loadPets();
    pets.removeWhere((p) => p.id == id);
    await savePets(pets);
  }
}