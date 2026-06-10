import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';
import '../services/api_service.dart';
import 'dart:convert';

class QuranProvider with ChangeNotifier {
  final ApiService apiService = ApiService();
  List<Surah> surahs = [];
  bool isLoading = false;
  Map<String, dynamic>? lastRead;
  List<Map<String, dynamic>> bookmarks = [];

  QuranProvider() {
    fetchSurahs();
    loadLastRead();
    loadBookmarks();
  }

  Future<void> fetchSurahs() async {
    isLoading = true;
    notifyListeners();
    surahs = await apiService.getSurahs();
    isLoading = false;
    notifyListeners();
  }

  Future<void> loadLastRead() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('lastRead');
    if (data != null) {
      lastRead = json.decode(data);
      notifyListeners();
    }
  }

  Future<void> saveLastRead(String surahName, int ayat, int juz) async {
    lastRead = {'surahName': surahName, 'ayat': ayat, 'juz': juz};
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lastRead', json.encode(lastRead));
    notifyListeners();
  }

  Future<void> loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('bookmarks');
    if (data != null) {
      bookmarks = List<Map<String, dynamic>>.from(json.decode(data));
      notifyListeners();
    }
  }

  Future<void> toggleBookmark(String surahName, int ayat) async {
    final exists = bookmarks.any(
        (b) => b['surahName'] == surahName && b['ayat'] == ayat);
    if (exists) {
      bookmarks.removeWhere(
          (b) => b['surahName'] == surahName && b['ayat'] == ayat);
    } else {
      bookmarks.add({'surahName': surahName, 'ayat': ayat});
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('bookmarks', json.encode(bookmarks));
    notifyListeners();
  }

  bool isBookmarked(String surahName, int ayat) {
    return bookmarks.any(
        (b) => b['surahName'] == surahName && b['ayat'] == ayat);
  }
}

class DoaProvider with ChangeNotifier {
  final ApiService apiService = ApiService();
  List<Doa> doas = [];
  List<Doa> customDoas = [];
  bool isLoading = false;

  DoaProvider() {
    fetchDoas();
    loadCustomDoas();
  }

  Future<void> fetchDoas() async {
    isLoading = true;
    notifyListeners();
    doas = await apiService.getDoas();
    isLoading = false;
    notifyListeners();
  }

  Future<void> loadCustomDoas() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('custom_doas');
    if (data != null) {
      final List decoded = json.decode(data);
      customDoas = decoded.map((d) => Doa.fromJson(d)).toList();
      notifyListeners();
    }
  }

  Future<void> saveCustomDoas() async {
    final prefs = await SharedPreferences.getInstance();
    final list = customDoas.map((d) => <String, dynamic>{
      'id': d.id,
      'doa': d.doa,
      'ayat': d.ayat,
      'latin': d.latin,
      'artinya': d.artinya,
    }).toList();
    final encoded = json.encode(list);
    await prefs.setString('custom_doas', encoded);
  }

  Future<void> addCustomDoa(Doa doa) async {
    customDoas.add(doa);
    await saveCustomDoas();
    notifyListeners();
  }

  Future<void> deleteCustomDoa(int id) async {
    customDoas.removeWhere((d) => d.id == id);
    await saveCustomDoas();
    notifyListeners();
  }
}

class TasbihProvider with ChangeNotifier {
  int count = 0;
  int target = 33;
  int totalToday = 0;

  TasbihProvider() {
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().split('T')[0];
    final savedDate = prefs.getString('tasbih_date');
    if (savedDate == today) {
      count = prefs.getInt('tasbih_count') ?? 0;
      target = prefs.getInt('tasbih_target') ?? 33;
      totalToday = prefs.getInt('tasbih_total') ?? 0;
    } else {
      await prefs.setString('tasbih_date', today);
      count = 0;
      totalToday = 0;
    }
    notifyListeners();
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('tasbih_count', count);
    await prefs.setInt('tasbih_target', target);
    await prefs.setInt('tasbih_total', totalToday);
  }

  void increment() {
    count++;
    totalToday++;
    if (count > target) count = 1;
    _saveData();
    notifyListeners();
  }

  void reset() {
    count = 0;
    _saveData();
    notifyListeners();
  }

  void setTarget(int newTarget) {
    target = newTarget;
    if (count > target) count = 0;
    _saveData();
    notifyListeners();
  }
}
