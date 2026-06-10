import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  // ─── Al-Quran API (equran.id v2) ──────────────────────────────
  static const String _quranBaseUrl = 'https://equran.id/api/v2';

  /// Fetch all 114 surahs
  Future<List<Surah>> getSurahs() async {
    try {
      final response = await http.get(Uri.parse('$_quranBaseUrl/surat'));
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final List data = body['data'] ?? [];
        return data.map((s) => Surah.fromJson(s)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching surahs: $e');
    }
    return [];
  }

  /// Fetch detail of a specific surah (all ayahs)
  Future<List<Ayah>> getSurahDetail(int nomor) async {
    try {
      final response = await http.get(Uri.parse('$_quranBaseUrl/surat/$nomor'));
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final data = body['data'];
        if (data != null && data['ayat'] != null) {
          final List ayatList = data['ayat'];
          return ayatList.map((a) => Ayah.fromJson(a)).toList();
        }
      }
    } catch (e) {
      debugPrint('Error fetching surah detail: $e');
    }
    return [];
  }

  // ─── Doa API (open-api.my.id) ─────────────────────────────────
  static const String _doaBaseUrl = 'https://open-api.my.id/api/doa';

  /// Fetch all duas
  Future<List<Doa>> getDoas() async {
    try {
      final response = await http.get(Uri.parse(_doaBaseUrl));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((d) => Doa.fromJson(d)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching doas: $e');
    }
    return [];
  }

  // ─── Prayer Times API (Aladhan) ───────────────────────────────
  static const String _adzanBaseUrl = 'https://api.aladhan.com/v1';

  /// Fetch today's prayer schedule by city
  Future<SholatSchedule?> getPrayerTimes({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final now = DateTime.now();
      final dateStr = '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}';
      
      final uri = Uri.parse(
        '$_adzanBaseUrl/timings/$dateStr'
        '?latitude=$latitude'
        '&longitude=$longitude'
        '&method=20' // Method 20 = Kemenag Indonesia
      );

      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final data = body['data'];
        if (data != null) {
          final timings = data['timings'] as Map<String, dynamic>;
          final dateInfo = data['date'] ?? {};
          final readable = dateInfo['readable'] ?? '';
          final hijriDate = dateInfo['hijri'] ?? {};
          final hijriStr = '${hijriDate['day'] ?? ''} ${hijriDate['month']?['en'] ?? ''} ${hijriDate['year'] ?? ''}';
          
          return SholatSchedule.fromAladhan(
            timings,
            date: readable,
            tanggal: hijriStr,
          );
        }
      }
    } catch (e) {
      debugPrint('Error fetching prayer times: $e');
    }
    return null;
  }

  /// Fetch prayer schedule by city name (fallback)
  Future<SholatSchedule?> getPrayerTimesByCity({
    required String city,
    required String country,
  }) async {
    try {
      final now = DateTime.now();
      final dateStr = '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}';
      
      final uri = Uri.parse(
        '$_adzanBaseUrl/timingsByCity/$dateStr'
        '?city=$city'
        '&country=$country'
        '&method=20'
      );

      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final data = body['data'];
        if (data != null) {
          final timings = data['timings'] as Map<String, dynamic>;
          return SholatSchedule.fromAladhan(timings);
        }
      }
    } catch (e) {
      debugPrint('Error fetching prayer times by city: $e');
    }
    return null;
  }
}
