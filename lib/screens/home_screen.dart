import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_providers.dart';
import '../providers/data_providers.dart';
import '../constants.dart';
import 'surah_detail_screen.dart';
import 'tasbih_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onNavigateToQuran;
  const HomeScreen({super.key, this.onNavigateToQuran});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _timer;
  String _countdown = '';
  String _nextPrayer = '';
  String _nextPrayerTime = '';

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateCountdown();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _updateCountdown() {
    final schedule = Provider.of<SholatProvider>(context, listen: false).schedule;
    if (schedule == null) return;

    final now = DateTime.now();
    final prayers = {
      'Subuh': schedule.subuh,
      'Dzuhur': schedule.dzuhur,
      'Ashar': schedule.ashar,
      'Maghrib': schedule.maghrib,
      'Isya': schedule.isya,
    };

    for (final entry in prayers.entries) {
      final parts = entry.value.split(':');
      if (parts.length < 2) continue;
      final prayerTime = DateTime(now.year, now.month, now.day,
          int.parse(parts[0]), int.parse(parts[1]));
      if (prayerTime.isAfter(now)) {
        final diff = prayerTime.difference(now);
        final h = diff.inHours;
        final m = diff.inMinutes % 60;
        final s = diff.inSeconds % 60;
        setState(() {
          _nextPrayer = entry.key;
          _nextPrayerTime = entry.value;
          _countdown = h > 0
              ? '$h jam ${m.toString().padLeft(2, '0')} menit lagi'
              : '${m.toString().padLeft(2, '0')} menit ${s.toString().padLeft(2, '0')} detik lagi';
        });
        return;
      }
    }

    setState(() {
      _nextPrayer = 'Subuh';
      _nextPrayerTime = schedule.subuh;
      _countdown = 'Besok';
    });
  }

  Widget _buildPrayerRow(BuildContext context, String name, String time, bool isNext) {
    final icons = {
      'Subuh': Icons.nightlight_round,
      'Dzuhur': Icons.wb_sunny,
      'Ashar': Icons.wb_twilight,
      'Maghrib': Icons.nights_stay,
      'Isya': Icons.dark_mode,
    };

    final subtitles = {
      'Subuh': 'Fajar Shadiq',
      'Dzuhur': 'Tengah Hari',
      'Ashar': 'Waktu Mendatang',
      'Maghrib': 'Matahari Terbenam',
      'Isya': 'Malam Hari',
    };

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isNext ? AppColors.primaryGreen : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            icons[name] ?? Icons.access_time,
            color: isNext ? Colors.white : AppColors.greyText,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: TextStyle(
                      fontSize: 15,
                      color: isNext ? Colors.white : null,
                      fontWeight: isNext ? FontWeight.bold : FontWeight.w500,
                    )),
                Text(subtitles[name] ?? '',
                    style: TextStyle(
                      fontSize: 11,
                      color: isNext ? Colors.white60 : AppColors.greyText,
                    )),
              ],
            ),
          ),
          Text(time,
              style: TextStyle(
                fontSize: 16,
                color: isNext ? Colors.white : null,
                fontWeight: isNext ? FontWeight.bold : FontWeight.w500,
              )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sholatProvider = Provider.of<SholatProvider>(context);
    final quranProvider = Provider.of<QuranProvider>(context);
    final schedule = sholatProvider.schedule;

    // Update countdown once on build if timer hasn't fired yet
    if (_nextPrayer.isEmpty && schedule != null) {
      Future.microtask(_updateCountdown);
    }

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero banner with real countdown
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryGreen, Color(0xFF2D6A4F)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryGreen.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('WAKTU BERIKUTNYA',
                        style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    Text(
                      'Menuju $_nextPrayer',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '- $_countdown',
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.access_time,
                              color: Colors.white, size: 14),
                          const SizedBox(width: 8),
                          Text(
                            '$_nextPrayer akan tiba pukul $_nextPrayerTime',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Jadwal Shalat header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Jadwal Shalat',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Fitur kalender shalat bulanan akan segera hadir')),
                      );
                    },
                    child: const Text('Lihat Kalender',
                        style: TextStyle(
                            color: AppColors.primaryGreen, fontSize: 13)),
                  ),
                ],
              ),
              const SizedBox(height: 4),

              // Prayer schedule card
              if (sholatProvider.isLoading && schedule == null)
                const Center(
                    child: Padding(
                  padding: EdgeInsets.all(32),
                  child:
                      CircularProgressIndicator(color: AppColors.primaryGreen),
                ))
              else if (schedule != null)
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 10,
                          spreadRadius: 1),
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildPrayerRow(
                          context, 'Subuh', schedule.subuh,
                          _nextPrayer == 'Subuh'),
                      Divider(height: 1, color: Colors.grey.shade200),
                      _buildPrayerRow(
                          context, 'Dzuhur', schedule.dzuhur,
                          _nextPrayer == 'Dzuhur'),
                      Divider(height: 1, color: Colors.grey.shade200),
                      _buildPrayerRow(
                          context, 'Ashar', schedule.ashar,
                          _nextPrayer == 'Ashar'),
                      Divider(height: 1, color: Colors.grey.shade200),
                      _buildPrayerRow(
                          context, 'Maghrib', schedule.maghrib,
                          _nextPrayer == 'Maghrib'),
                      Divider(height: 1, color: Colors.grey.shade200),
                      _buildPrayerRow(
                          context, 'Isya', schedule.isya,
                          _nextPrayer == 'Isya'),
                    ],
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                      child: Text('Memuat jadwal sholat...',
                          style: TextStyle(color: AppColors.greyText))),
                ),

              const SizedBox(height: 28),

              // Lanjutkan Membaca
              const Text('Lanjutkan Membaca',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),

              if (quranProvider.lastRead != null)
                GestureDetector(
                  onTap: () {
                    final surah = quranProvider.surahs.firstWhere(
                      (s) =>
                          s.namaLatin == quranProvider.lastRead!['surahName'],
                      orElse: () => quranProvider.surahs.first,
                    );
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                SurahDetailScreen(surah: surah)));
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 10,
                            spreadRadius: 1),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primaryGreen.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.menu_book,
                              color: AppColors.primaryGreen, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('SURAH TERAKHIR',
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: AppColors.greyText,
                                      letterSpacing: 1.2,
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text(
                                quranProvider.lastRead!['surahName'] ?? '',
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Ayat ${quranProvider.lastRead!['ayat']} • Juz ${quranProvider.lastRead!['juz']}',
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.greyText),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: AppColors.primaryGreen,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.chevron_right,
                              color: Colors.white, size: 20),
                        ),
                      ],
                    ),
                  ),
                )
              else
                GestureDetector(
                  onTap: widget.onNavigateToQuran,
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
                    ),
                    child: const Center(
                      child: Text('Mulai membaca Al-Quran',
                          style: TextStyle(color: AppColors.greyText)),
                    ),
                  ),
                ),

              const SizedBox(height: 28),

              // Ayat of the day - pink themed card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFCE4EC), Color(0xFFF8BBD0)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Text(
                      '99',
                      style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.pink[700],
                          fontFamily: 'serif'),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '"Maka nikmat Tuhanmu yang\nmanakah yang kamu dustakan?"',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 15,
                          fontStyle: FontStyle.italic,
                          color: Colors.pink[800],
                          height: 1.5),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Surah Ar-Rahman',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.pink[600]),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),

        // Floating Tasbih Button
        Positioned(
          right: 20,
          bottom: 20,
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => Scaffold(
                    appBar: AppBar(
                      title: const Text('Digital Tasbih',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    body: const TasbihScreen(),
                  ),
                ),
              );
            },
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primaryGreen,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryGreen.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.grain,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
