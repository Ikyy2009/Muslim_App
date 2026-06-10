import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_providers.dart';
import '../constants.dart';
import '../models.dart';
import 'surah_detail_screen.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _filter = 'Semua'; // Semua, Makkiyah, Madaniyah

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Surah> _filtered(List<Surah> surahs) {
    return surahs.where((s) {
      final matchSearch = _searchQuery.isEmpty ||
          s.namaLatin.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          s.nama.contains(_searchQuery) ||
          s.nomor.toString() == _searchQuery;
      final matchFilter = _filter == 'Semua' ||
          s.tempatTurun.toLowerCase() == _filter.toLowerCase();
      return matchSearch && matchFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final quranProvider = Provider.of<QuranProvider>(context);
    final filtered = _filtered(quranProvider.surahs);

    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'Cari Surah...',
              prefixIcon: const Icon(Icons.search, color: AppColors.primaryGreen),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primaryGreen),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              filled: true,
              fillColor: Theme.of(context).cardColor,
            ),
          ),
        ),

        // Filter chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: ['Semua', 'Makkiyah', 'Madaniyah'].map((label) {
              final isSelected = _filter == label;
              return GestureDetector(
                onTap: () => setState(() => _filter = label),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryGreen : Colors.grey.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),

        // Last read banner
        if (quranProvider.lastRead != null)
          GestureDetector(
            onTap: () {
              // find surah and navigate
              final surah = quranProvider.surahs.firstWhere(
                (s) => s.namaLatin == quranProvider.lastRead!['surahName'],
                orElse: () => quranProvider.surahs.first,
              );
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => SurahDetailScreen(surah: surah)));
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.menu_book, color: Colors.white, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Terakhir Baca',
                            style: TextStyle(color: Colors.white70, fontSize: 11)),
                        Text(
                          '${quranProvider.lastRead!['surahName']}: Ayat ${quranProvider.lastRead!['ayat']}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.white),
                ],
              ),
            ),
          ),

        const SizedBox(height: 8),

        // Surah list
        Expanded(
          child: quranProvider.isLoading
              ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGreen))
              : filtered.isEmpty
                  ? const Center(child: Text('Surah tidak ditemukan'))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final surah = filtered[index];
                        return Card(
                          elevation: 1,
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SurahDetailScreen(surah: surah),
                                ),
                              );
                            },
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.primaryGreen.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  '${surah.nomor}',
                                  style: const TextStyle(
                                      color: AppColors.primaryGreen,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            title: Text(surah.namaLatin,
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(
                              '${surah.jumlahAyat} AYAT • ${surah.tempatTurun.toUpperCase()}',
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                            trailing: Text(
                              surah.nama,
                              style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryGreen),
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
