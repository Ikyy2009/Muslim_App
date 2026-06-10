import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_providers.dart';
import '../providers/auth_provider.dart';
import '../constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Page title
          const Text('Pengaturan',
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreen)),
          const SizedBox(height: 20),

          // Profile card
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Akun & Profil',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () {},
                child: const Text('Edit Profil',
                    style: TextStyle(color: AppColors.primaryGreen)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    spreadRadius: 1),
              ],
            ),
            child: Row(
              children: [
                // Profile avatar
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryGreen.withValues(alpha: 0.15),
                    border: Border.all(
                        color: AppColors.primaryGreen.withValues(alpha: 0.3),
                        width: 2),
                  ),
                  child: const Icon(Icons.person,
                      color: AppColors.primaryGreen, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.name ?? 'Pengguna',
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(user?.email ?? 'Belum login',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.greyText)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Notifikasi Adzan
          const Text('Notifikasi Adzan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _SettingsCard(children: [
            const _NotifTile(icon: Icons.wb_sunny_outlined, label: 'Subuh'),
            Divider(height: 1, color: Colors.grey.shade200),
            const _NotifTile(icon: Icons.wb_sunny, label: 'Dzuhur'),
            Divider(height: 1, color: Colors.grey.shade200),
            const _NotifTile(icon: Icons.wb_twilight, label: 'Ashar'),
            Divider(height: 1, color: Colors.grey.shade200),
            const _NotifTile(icon: Icons.nights_stay_outlined, label: 'Maghrib'),
            Divider(height: 1, color: Colors.grey.shade200),
            const _NotifTile(icon: Icons.dark_mode_outlined, label: 'Isya'),
          ]),

          const SizedBox(height: 28),

          // Lokasi
          const Text('Lokasi Waktu Shalat',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _SettingsCard(children: [
            _SettingsTile(
              icon: Icons.my_location,
              title: 'Deteksi Otomatis (GPS)',
              subtitle: 'Menggunakan lokasi saat ini',
              trailing: Switch(
                value: Provider.of<SholatProvider>(context).isAutoLocation,
                onChanged: (v) => Provider.of<SholatProvider>(context, listen: false).toggleAutoLocation(v),
              ),
            ),
            Divider(height: 1, color: Colors.grey.shade200),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.location_city, color: AppColors.primaryGreen),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      enabled: !Provider.of<SholatProvider>(context).isAutoLocation,
                      decoration: const InputDecoration(
                        hintText: 'Masukkan nama kota...',
                        border: InputBorder.none,
                      ),
                      onSubmitted: (val) {
                        if (val.isNotEmpty) {
                          Provider.of<SholatProvider>(context, listen: false).setManualCity(val);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Mencari jadwal untuk $val...')),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ]),

          const SizedBox(height: 28),

          // Tampilan
          const Text('Tampilan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _SettingsCard(children: [
            _SettingsTile(
              icon: Icons.dark_mode_outlined,
              title: 'Mode Gelap',
              subtitle: appProvider.isDarkMode ? 'Aktif' : 'Nonaktif',
              trailing: Switch(
                value: appProvider.isDarkMode,
                onChanged: (_) => appProvider.toggleTheme(),
              ),
            ),
          ]),

          const SizedBox(height: 28),

          // Tentang
          const Text('Tentang',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _SettingsCard(children: [
            const _SettingsTile(
              icon: Icons.info_outline,
              title: 'Versi Aplikasi',
              subtitle: '1.0.0',
            ),
            Divider(height: 1, color: Colors.grey.shade200),
            const _SettingsTile(
              icon: Icons.code,
              title: 'Dibuat dengan Flutter',
              subtitle: 'Muslim App © 2026',
            ),
          ]),

          const SizedBox(height: 32),
          
          // Logout Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () {
                authProvider.logout();
              },
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('Keluar (Logout)', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              spreadRadius: 1),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle = '',
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaryGreen),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: subtitle.isNotEmpty
          ? Text(subtitle,
              style: const TextStyle(fontSize: 12, color: AppColors.greyText))
          : null,
      trailing: trailing,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}

class _NotifTile extends StatefulWidget {
  final IconData icon;
  final String label;
  const _NotifTile({required this.icon, required this.label});

  @override
  State<_NotifTile> createState() => _NotifTileState();
}

class _NotifTileState extends State<_NotifTile> {
  bool _enabled = true;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(widget.icon, color: AppColors.primaryGreen),
      title: Text(widget.label,
          style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: Switch(
        value: _enabled,
        onChanged: (v) => setState(() => _enabled = v),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );
  }
}
