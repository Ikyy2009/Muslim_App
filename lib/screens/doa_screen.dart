import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/data_providers.dart';
import '../constants.dart';
import '../models.dart';

class DoaScreen extends StatefulWidget {
  const DoaScreen({super.key});

  @override
  State<DoaScreen> createState() => _DoaScreenState();
}

class _DoaScreenState extends State<DoaScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _filter = 'Semua';

  final Map<String, List<String>> _categoryKeywords = {
    'Pagi & Petang': ['pagi', 'petang', 'bangun', 'tidur', 'malam'],
    'Shalat': ['shalat', 'sholat', 'wudhu', 'masjid', 'qunut'],
    'Adab': ['makan', 'minum', 'masuk', 'keluar', 'rumah', 'bepergian'],
  };

  List<Doa> _filtered(List<Doa> doas) {
    return doas.where((d) {
      final matchSearch = _searchQuery.isEmpty ||
          d.doa.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          d.artinya.toLowerCase().contains(_searchQuery.toLowerCase());

      bool matchFilter = true;
      if (_filter != 'Semua') {
        final keywords = _categoryKeywords[_filter] ?? [];
        matchFilter = keywords.any(
            (k) => d.doa.toLowerCase().contains(k));
      }

      return matchSearch && matchFilter;
    }).toList();
  }

  List<Doa> _filteredCustom(List<Doa> customDoas) {
    if (_filter != 'Semua' && _filter != 'Doa Pribadi') return [];
    return customDoas.where((d) {
      final matchSearch = _searchQuery.isEmpty ||
          d.doa.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          d.artinya.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchSearch;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final doaProvider = Provider.of<DoaProvider>(context);
    final filteredApi = _filtered(doaProvider.doas);
    final filteredCustom = _filteredCustom(doaProvider.customDoas);
    
    // Merge API and custom doas for display
    final List<Doa> allFiltered = [...filteredCustom, ...filteredApi];

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const _AddDoaScreen()));
        },
        backgroundColor: AppColors.primaryGreen,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text('Doa Harian',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ),

        // Search
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'Temukan doa tertentu...',
              prefixIcon: const Icon(Icons.search, color: AppColors.primaryGreen),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      })
                  : null,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primaryGreen)),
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
            children: ['Semua', 'Pagi & Petang', 'Shalat', 'Adab', 'Doa Pribadi'].map((label) {
              final isSelected = _filter == label;
              return GestureDetector(
                onTap: () => setState(() => _filter = label),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryGreen
                        : Colors.grey.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),

        // Doa list
        Expanded(
          child: doaProvider.isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primaryGreen))
              : allFiltered.isEmpty
                  ? const Center(child: Text('Doa tidak ditemukan'))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: allFiltered.length + 1, // +1 for ayat card
                      itemBuilder: (context, index) {
                        // Insert Ayat Hari Ini card after the first 2 featured doas
                        if (index == 2 || (allFiltered.length < 2 && index == allFiltered.length)) {
                          return _buildAyatHariIniCard();
                        }
                        final doaIndex = index > 2 ? index - 1 : index;
                        if (doaIndex >= allFiltered.length) return const SizedBox();
                        final doa = allFiltered[doaIndex];
                        final isCustom = doaIndex < filteredCustom.length;
                        
                        // First 2 doas use featured card style
                        if (doaIndex < 2) {
                          return _FeaturedDoaCard(doa: doa, isCustom: isCustom);
                        }
                        return _DoaListItem(doa: doa, isCustom: isCustom);
                      },
                    ),
        ),
      ],
      ),
    );
  }

  Widget _buildAyatHariIniCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: [
            Colors.amber.shade100,
            Colors.amber.shade50,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          Text(
            'AYAT HARI INI',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.5,
              color: Colors.amber.shade800,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '"Berdoalah kepada-Ku, niscaya akan Kuperkenankan bagimu."\n(QS. Ghafir: 60)',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontStyle: FontStyle.italic,
              color: Colors.amber.shade900,
              height: 1.6,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Featured doa card (expandable, with full Arabic text)
class _FeaturedDoaCard extends StatefulWidget {
  final Doa doa;
  final bool isCustom;
  const _FeaturedDoaCard({required this.doa, this.isCustom = false});

  @override
  State<_FeaturedDoaCard> createState() => _FeaturedDoaCardState();
}

class _FeaturedDoaCardState extends State<_FeaturedDoaCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _expanded = !_expanded),
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title & actions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      widget.doa.doa,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryGreen),
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.copy,
                            size: 18, color: AppColors.greyText),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(
                              text:
                                  '${widget.doa.doa}\n\n${widget.doa.ayat}\n\n${widget.doa.latin}\n\n${widget.doa.artinya}'));
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Doa disalin!')));
                        },
                      ),
                      if (widget.isCustom)
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              size: 18, color: Colors.red),
                          onPressed: () {
                            Provider.of<DoaProvider>(context, listen: false).deleteCustomDoa(widget.doa.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Doa dihapus')));
                          },
                        ),
                      Icon(
                        _expanded ? Icons.expand_less : Icons.expand_more,
                        color: AppColors.greyText,
                      ),
                    ],
                  ),
                ],
              ),

              // Arabic text
              const SizedBox(height: 12),
              Text(
                widget.doa.ayat,
                textAlign: TextAlign.right,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, height: 1.8),
              ),

              // Expanded content
              if (_expanded) ...[
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  widget.doa.latin,
                  style: const TextStyle(
                      fontStyle: FontStyle.italic,
                      color: AppColors.primaryGreen,
                      fontSize: 14,
                      height: 1.6),
                ),
                const SizedBox(height: 10),
                Text(
                  '"${widget.doa.artinya}"',
                  style: const TextStyle(
                      color: Colors.black87, fontSize: 14, height: 1.6),
                ),
              ] else ...[
                const SizedBox(height: 8),
                Text(
                  widget.doa.latin,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontStyle: FontStyle.italic,
                      color: AppColors.greyText,
                      fontSize: 13),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact doa list item (for doas after the featured ones)
class _DoaListItem extends StatelessWidget {
  final Doa doa;
  final bool isCustom;
  const _DoaListItem({required this.doa, this.isCustom = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.primaryGreen.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.auto_awesome,
              color: AppColors.primaryGreen, size: 20),
        ),
        title: Text(doa.doa,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(
          doa.latin.isNotEmpty ? doa.latin : doa.artinya,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: AppColors.greyText),
        ),
        trailing: isCustom
            ? IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                onPressed: () {
                  Provider.of<DoaProvider>(context, listen: false).deleteCustomDoa(doa.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Doa dihapus')));
                },
              )
            : const Icon(Icons.chevron_right,
                color: AppColors.greyText, size: 20),
        onTap: () => _showDoaDetail(context, doa),
      ),
    );
  }

  void _showDoaDetail(BuildContext context, Doa doa) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(doa.doa,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen)),
                const SizedBox(height: 20),
                Text(
                  doa.ayat,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold, height: 1.8),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 12),
                Text(
                  doa.latin,
                  style: const TextStyle(
                      fontStyle: FontStyle.italic,
                      color: AppColors.primaryGreen,
                      fontSize: 14,
                      height: 1.6),
                ),
                const SizedBox(height: 16),
                Text(
                  '"${doa.artinya}"',
                  style: const TextStyle(
                      fontSize: 14, height: 1.6, color: Colors.black87),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(
                        text:
                            '${doa.doa}\n\n${doa.ayat}\n\n${doa.latin}\n\n${doa.artinya}'));
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Doa disalin!')));
                  },
                  icon: const Icon(Icons.copy, size: 18),
                  label: const Text('Salin Doa'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Screen for adding custom personal doa
class _AddDoaScreen extends StatefulWidget {
  const _AddDoaScreen();

  @override
  State<_AddDoaScreen> createState() => _AddDoaScreenState();
}

class _AddDoaScreenState extends State<_AddDoaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _arabicController = TextEditingController();
  final _latinController = TextEditingController();
  final _meaningController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _arabicController.dispose();
    _latinController.dispose();
    _meaningController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final newDoa = Doa(
        id: DateTime.now().millisecondsSinceEpoch,
        doa: _titleController.text.trim(),
        ayat: _arabicController.text.trim(),
        latin: _latinController.text.trim(),
        artinya: _meaningController.text.trim(),
      );
      Provider.of<DoaProvider>(context, listen: false).addCustomDoa(newDoa);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Doa pribadi berhasil ditambahkan!'),
          backgroundColor: AppColors.primaryGreen,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Doa Pribadi',
            style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header illustration
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryGreen.withValues(alpha: 0.1),
                      AppColors.primaryGreen.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.edit_note, size: 48, color: AppColors.primaryGreen),
                    SizedBox(height: 8),
                    Text(
                      'Tulis doa pribadi Anda',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Simpan doa favorit atau doa harian Anda sendiri',
                      style: TextStyle(fontSize: 13, color: AppColors.greyText),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Title field
              _buildTextField(
                controller: _titleController,
                label: 'Judul Doa *',
                hint: 'Contoh: Doa Sebelum Makan',
                icon: Icons.title,
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Judul doa wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),

              // Arabic text field
              _buildTextField(
                controller: _arabicController,
                label: 'Teks Arab (Opsional)',
                hint: 'Masukkan teks Arab doa...',
                icon: Icons.translate,
                maxLines: 3,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 20, height: 1.8),
              ),
              const SizedBox(height: 16),

              // Latin transliteration
              _buildTextField(
                controller: _latinController,
                label: 'Latin / Transliterasi (Opsional)',
                hint: 'Contoh: Bismillahirrahmanirrahim',
                icon: Icons.abc,
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // Meaning
              _buildTextField(
                controller: _meaningController,
                label: 'Arti / Terjemahan *',
                hint: 'Masukkan arti atau terjemahan doa...',
                icon: Icons.description,
                maxLines: 3,
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Arti doa wajib diisi'
                    : null,
              ),
              const SizedBox(height: 32),

              // Save button
              ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save, size: 20),
                label: const Text('Simpan Doa',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextAlign textAlign = TextAlign.start,
    TextStyle? style,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      textAlign: textAlign,
      style: style,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.primaryGreen),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2),
        ),
        filled: true,
        fillColor: Theme.of(context).cardColor,
      ),
    );
  }
}
