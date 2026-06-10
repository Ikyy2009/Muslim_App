import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models.dart';
import '../services/api_service.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

/// Manages app-wide settings like theme
class AppProvider with ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  AppProvider() {
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('darkMode') ?? false;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', _isDarkMode);
    notifyListeners();
  }
}

/// Manages prayer schedule and location
class SholatProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  SholatSchedule? _schedule;
  bool _isLoading = false;
  String _cityName = 'Memuat lokasi...';
  double _latitude = -6.2088; // Default Jakarta
  double _longitude = 106.8456;
  bool _isAutoLocation = true;

  SholatSchedule? get schedule => _schedule;
  bool get isLoading => _isLoading;
  String get cityName => _cityName;
  bool get isAutoLocation => _isAutoLocation;

  SholatProvider() {
    _initLocation();
  }

  Future<void> _initLocation() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Use default Jakarta location
        await _fetchWithDefaults();
        return;
      }

      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          await _fetchWithDefaults();
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        await _fetchWithDefaults();
        return;
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );

      _latitude = position.latitude;
      _longitude = position.longitude;

      // Reverse geocode to get city name
      await _getCityName(_latitude, _longitude);

      // Fetch prayer times
      _schedule = await _apiService.getPrayerTimes(
        latitude: _latitude,
        longitude: _longitude,
      );
    } catch (e) {
      debugPrint('Location error: $e');
      await _fetchWithDefaults();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _fetchWithDefaults() async {
    _cityName = 'Jakarta, Indonesia';
    _schedule = await _apiService.getPrayerTimesByCity(
      city: 'Jakarta',
      country: 'Indonesia',
    );
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _getCityName(double lat, double lon) async {
    try {
      // Use Nominatim for reverse geocoding (free, no API key needed)
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse'
        '?format=json&lat=$lat&lon=$lon&accept-language=id',
      );
      final response = await http.get(uri, headers: {
        'User-Agent': 'MuslimApp/1.0',
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final address = data['address'] ?? {};
        final city = address['city'] ??
            address['town'] ??
            address['county'] ??
            address['state'] ??
            '';
        final country = address['country'] ?? '';
        _cityName = city.isNotEmpty ? '$city, $country' : 'Indonesia';
      } else {
        _cityName = 'Indonesia';
      }
    } catch (e) {
      _cityName = 'Indonesia';
    }
  }

  /// Refresh prayer times
  Future<void> refresh() async {
    _isLoading = true;
    notifyListeners();

    if (_isAutoLocation) {
      await _initLocation();
    } else {
      // Refresh current manual city
      final parts = _cityName.split(',');
      final city = parts.isNotEmpty ? parts[0].trim() : 'Jakarta';
      final country = parts.length > 1 ? parts[1].trim() : 'Indonesia';
      _schedule = await _apiService.getPrayerTimesByCity(
        city: city,
        country: country,
      );
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleAutoLocation(bool value) async {
    _isAutoLocation = value;
    notifyListeners();
    if (_isAutoLocation) {
      await _initLocation();
    }
  }

  Future<void> setManualCity(String city) async {
    _isLoading = true;
    _isAutoLocation = false;
    _cityName = '$city, Indonesia';
    notifyListeners();

    _schedule = await _apiService.getPrayerTimesByCity(
      city: city,
      country: 'Indonesia',
    );
    _isLoading = false;
    notifyListeners();
  }
}
