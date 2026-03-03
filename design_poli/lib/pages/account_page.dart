import 'package:design_poli/helpers/user_info.dart';
import 'package:design_poli/models/dokter.dart';
import 'package:design_poli/models/pasien.dart';
import 'package:design_poli/pages/item_page.dart';
import 'package:design_poli/pages/login_page.dart';
import 'package:design_poli/services/dokter_service.dart';
import 'package:design_poli/services/pasien_service.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  String _username = "Pengguna";
  String _role = "User";
  Dokter? _currentDokter;
  Pasien? _currentPasien;
  bool _isLoading = true;
  String _identity = "User";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final id = await UserInfo().getUserID();
    final role = await UserInfo().getRole();
    final identity = await UserInfo().getIdentity();
    final nama = await UserInfo().getUsername();

    // Default name (bisa diambil dari UserInfo jika ada method getNama)
    String displayNama = nama ?? "User Aplikasi";

    if (role == 'dokter' && id != null) {
      try {
        final dokters = await DokterService().listData();
        final me = dokters.firstWhere(
          (d) => d.id.toString() == id,
          orElse: () => Dokter(
            id: 0,
            nama: "",
            poli_id: 0,
            sip: "",
            no_hp: "",
            tanggal_lahir: "",
            jenis_kelamin: "",
            password: "",
            status: "",
          ),
        );
        if (me.id != 0) {
          _currentDokter = me;
          displayNama = me.nama;
        }
      } catch (e) {
        debugPrint("Gagal memuat data dokter: $e");
      }
    } else if (role == 'pasien' && id != null) {
      try {
        final pasiens = await PasienService().listData();
        final me = pasiens.firstWhere(
          (p) => p.id.toString() == id,
          orElse: () => Pasien(
            id: 0,
            nama: "",
            nik: "",
            no_hp: "",
            tanggal_lahir: "",
            jenis_kelamin: "",
            alamat: "",
            password: "",
          ),
        );
        if (me.id != 0) {
          _currentPasien = me;
          displayNama = me.nama;
        }
      } catch (e) {
        debugPrint("Gagal memuat data pasien: $e");
      }
    } else if (role == 'admin') {
      displayNama = "Administrator";
    }

    if (mounted) {
      setState(() {
        _role = role ?? "User";
        _username = displayNama;
        _identity = (role == 'admin')
            ? "Administrator"
            : (identity ?? role ?? "User");
        _isLoading = false;
      });
    }
  }

  Future<void> _handleLogout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi Logout"),
        content: const Text("Apakah anda yakin ingin keluar dari aplikasi?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await UserInfo().logout();
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                  (route) => false,
                );
              }
            },
            child: const Text("Logout", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildMenuSection(context),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _handleLogout,
                  icon: const Icon(
                    Ionicons.log_out_outline,
                    color: Colors.white,
                  ),
                  label: const Text(
                    "Keluar Aplikasi",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[400],
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.only(
          top: 60,
          bottom: 30,
          left: 20,
          right: 20,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.white,
              child: Icon(
                _role == 'dokter' ? Ionicons.medkit : Ionicons.person,
                size: 40,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _username,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Container(
              margin: const EdgeInsets.only(top: 5),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _identity.toUpperCase(),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuSection(BuildContext context) {
    return Column(
      children: [
        if (_role == 'dokter' && _currentDokter != null)
          _buildMenuItem(
            icon: Ionicons.person_circle_outline,
            title: "Edit Profil Dokter",
            subtitle: "Perbarui data sip, telepon, dll",
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ItemPage(
                    title: "Perbarui Data Dokter",
                    dokter: _currentDokter,
                  ),
                ),
              );
              // Refresh data setelah edit
              _loadUserData();
            },
          ),
        if (_role == 'pasien' && _currentPasien != null) ...[
          _buildMenuItem(
            icon: Ionicons.person_circle_outline,
            title: "Edit Profil Pasien",
            subtitle: "Perbarui data pribadi",
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ItemPage(
                    title: "Perbarui Data Pasien",
                    pasien: _currentPasien,
                  ),
                ),
              );
              _loadUserData();
            },
          ),
          _buildMenuItem(
            icon: Ionicons.document_text_outline,
            title: "Riwayat Rekam Medis",
            subtitle: "Lihat riwayat pemeriksaan",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ItemPage(
                    title: "Riwayat Rekam Medis",
                    pasien: _currentPasien,
                  ),
                ),
              );
            },
          ),
        ],
        _buildMenuItem(
          icon: Ionicons.footsteps_outline,
          title: "Kunjungan Dibatalkan",
          subtitle: "Lihat kunjungan yang dibatalkan",
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ItemPage(title: "Kunjungan Dibatalkan"),
            ),
          ),
        ),
        _buildMenuItem(
          icon: Ionicons.settings_outline,
          title: "Pengaturan Aplikasi",
          onTap: () => _navigateToComingSoon("Pengaturan Aplikasi"),
        ),
        _buildMenuItem(
          icon: Ionicons.shield_checkmark_outline,
          title: "Keamanan & Privasi",
          onTap: () => _navigateToComingSoon("Keamanan & Privasi"),
        ),
        _buildMenuItem(
          icon: Ionicons.help_circle_outline,
          title: "Pusat Bantuan",
          onTap: () => _navigateToComingSoon("Pusat Bantuan"),
        ),
      ],
    );
  }

  void _navigateToComingSoon(String title) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ItemPage(title: title)),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Theme.of(context).primaryColor),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: subtitle != null
          ? Text(subtitle, style: const TextStyle(fontSize: 12))
          : null,
      trailing: const Icon(
        Ionicons.chevron_forward,
        size: 18,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }
}
