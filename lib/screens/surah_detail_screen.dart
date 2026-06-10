import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models.dart';
import '../services/api_service.dart';
import '../providers/data_providers.dart';
import '../constants.dart';

class SurahDetailScreen extends StatefulWidget {
  final Surah surah;
  const SurahDetailScreen({super.key, required this.surah});

  @override
  State<SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends State<SurahDetailScreen> {
  final ApiService _apiService = ApiService();
  List<Ayah> _ayahs = [];
  bool _isLoading = true;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  int? _playingAyah; // null = full surah, else ayah number

  @override
  void initState() {
    super.initState();
    _loadDetail();
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
          if (state == PlayerState.completed) {
            _playingAyah = null;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadDetail() async {
    final ayahs = await _apiService.getSurahDetail(widget.surah.nomor);
    if (mounted) {
      setState(() {
        _ayahs = ayahs;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleFullAudio() async {
    if (_isPlaying && _playingAyah == null) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.stop();
      _playingAyah = null;
      if (widget.surah.audioFull.isNotEmpty) {
        await _audioPlayer.play(UrlSource(widget.surah.audioFull));
      }
    }
  }

  Future<void> _playAyahAudio(Ayah ayah) async {
    if (_isPlaying && _playingAyah == ayah.nomorAyat) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.stop();
      setState(() => _playingAyah = ayah.nomorAyat);
      if (ayah.audio.isNotEmpty) {
        await _audioPlayer.play(UrlSource(ayah.audio));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final quranProvider = Provider.of<QuranProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.surah.namaLatin,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showSurahInfo(context),
          )
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryGreen))
          : Column(
              children: [
                // Surah header card
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Text(widget.surah.nama,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(widget.surah.namaLatin,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.surah.tempatTurun.toUpperCase()} • ${widget.surah.jumlahAyat} AYAT',
                        style: const TextStyle(color: Colors.white60, fontSize: 12),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _toggleFullAudio,
                        icon: Icon(
                          (_isPlaying && _playingAyah == null)
                              ? Icons.pause
                              : Icons.play_arrow,
                          color: AppColors.primaryGreen,
                        ),
                        label: Text(
                          (_isPlaying && _playingAyah == null)
                              ? 'Jeda Audio'
                              : 'Putar Audio',
                          style: const TextStyle(color: AppColors.primaryGreen),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                        ),
                      ),
                    ],
                  ),
                ),

                // Bismillah
                if (widget.surah.nomor != 1 && widget.surah.nomor != 9)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),

                // Ayah list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _ayahs.length,
                    itemBuilder: (context, index) {
                      final ayah = _ayahs[index];
                      final isBookmarked =
                          quranProvider.lastRead?['surahName'] ==
                                  widget.surah.namaLatin &&
                              quranProvider.lastRead?['ayat'] == ayah.nomorAyat;
                      final isAyahPlaying =
                          _isPlaying && _playingAyah == ayah.nomorAyat;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: isBookmarked ? 3 : 1,
                        child: Container(
                          decoration: isBookmarked
                              ? BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                      color: AppColors.accentGold, width: 1.5),
                                )
                              : null,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Action row
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CircleAvatar(
                                      radius: 16,
                                      backgroundColor:
                                          AppColors.primaryGreen.withValues(alpha: 0.15),
                                      child: Text(
                                        '${ayah.nomorAyat}',
                                        style: const TextStyle(
                                            color: AppColors.primaryGreen,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        // Play ayah button
                                        IconButton(
                                          icon: Icon(
                                            isAyahPlaying
                                                ? Icons.pause_circle
                                                : Icons.play_circle_outline,
                                            color: AppColors.primaryGreen,
                                            size: 24,
                                          ),
                                          onPressed: () => _playAyahAudio(ayah),
                                        ),
                                        // Bookmark button
                                        IconButton(
                                          icon: Icon(
                                            isBookmarked
                                                ? Icons.bookmark
                                                : Icons.bookmark_border,
                                            color: isBookmarked
                                                ? AppColors.accentGold
                                                : AppColors.primaryGreen,
                                          ),
                                          onPressed: () {
                                            quranProvider.saveLastRead(
                                              widget.surah.namaLatin,
                                              ayah.nomorAyat,
                                              1,
                                            );
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(const SnackBar(
                                              content:
                                                  Text('✅ Tersimpan di terakhir baca'),
                                              duration: Duration(seconds: 2),
                                            ));
                                          },
                                        ),
                                        // Copy ayah
                                        IconButton(
                                          icon: const Icon(Icons.share,
                                              color: AppColors.primaryGreen),
                                          onPressed: () {
                                            Clipboard.setData(ClipboardData(
                                              text:
                                                  '${ayah.teksArab}\n\n${ayah.teksLatin}\n\n${ayah.teksIndonesia}\n\n(${widget.surah.namaLatin}: ${ayah.nomorAyat})',
                                            ));
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(const SnackBar(
                                              content: Text('Ayat disalin!'),
                                              duration: Duration(seconds: 2),
                                            ));
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 14),

                                // Arabic text
                                Text(
                                  ayah.teksArab,
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                      height: 1.8),
                                ),
                                const SizedBox(height: 14),

                                // Latin
                                Text(
                                  ayah.teksLatin,
                                  style: const TextStyle(
                                      fontStyle: FontStyle.italic,
                                      color: AppColors.primaryGreen,
                                      fontSize: 13,
                                      height: 1.6),
                                ),
                                const SizedBox(height: 8),

                                // Translation
                                Text(
                                  ayah.teksIndonesia,
                                  style: TextStyle(
                                      color: Colors.grey.shade700,
                                      fontSize: 13,
                                      height: 1.6),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  void _showSurahInfo(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.surah.namaLatin,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold,
                    color: AppColors.primaryGreen)),
            const SizedBox(height: 4),
            Text('${widget.surah.nama} • ${widget.surah.arti}',
                style: const TextStyle(color: AppColors.greyText)),
            const SizedBox(height: 16),
            Text(
              widget.surah.deskripsi
                  .replaceAll(RegExp(r'<[^>]*>'), ''),
              style: const TextStyle(fontSize: 13, height: 1.7),
              maxLines: 8,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
