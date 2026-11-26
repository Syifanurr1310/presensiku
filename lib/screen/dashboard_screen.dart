
import 'package:flutter/material.dart';

import '../app_data.dart';
import '../attendance_store.dart';
import '../jadwal_store.dart';

import 'guru_screen.dart';
import 'kelas_screen.dart';
import 'siswa_screen.dart';
import 'jadwal_screen.dart';
import 'presensi_screen.dart';
import 'riwayat_screen.dart';
import 'rekap_screen.dart';

const Color burgundy = Color(0xFF701A32);
const Color blush = Color(0xFFEBC5CF);
const Color softBackground = Color(0xFFFFF7F8);
const Color mutedText = Color(0xFF94747D);

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int totalGuru = 0;
  int totalHadir = 0;
  int totalIzin = 0;
  int totalSakit = 0;
  int totalAlpa = 0;
  int totalCatatan = 0;

  bool memuat = true;

  int get totalSiswa =>
      dataSiswa.values.fold(0, (total, siswa) => total + siswa.length);

  int get totalStatus =>
      totalHadir + totalIzin + totalSakit + totalAlpa;

  double get persentaseHadir =>
      totalStatus == 0 ? 0 : totalHadir / totalStatus * 100;

  @override
  void initState() {
    super.initState();
    muatStatistik();
  }

  Future<void> muatStatistik() async {
    await AttendanceStore.muat();
    final guru = await GuruStore.ambilSemua();

    int hadir = 0;
    int izin = 0;
    int sakit = 0;
    int alpa = 0;

    for (final record in AttendanceStore.records) {
      hadir += record.hadir;
      izin += record.izin;
      sakit += record.sakit;
      alpa += record.alpa;
    }

    if (!mounted) return;

    setState(() {
      totalGuru = guru.length;
      totalHadir = hadir;
      totalIzin = izin;
      totalSakit = sakit;
      totalAlpa = alpa;
      totalCatatan = AttendanceStore.records.length;
      memuat = false;
    });
  }

  Future<void> buka(Widget halaman) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => halaman),
    );

    if (mounted) {
      await muatStatistik();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softBackground,
      appBar: AppBar(
        backgroundColor: burgundy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.school_rounded, size: 27),
            SizedBox(width: 10),
            Text(
              'PresensiKu',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: () {
              Navigator.pushReplacementNamed(context, '/login');
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),

      body: SafeArea(
        child: RefreshIndicator(
          color: burgundy,
          onRefresh: muatStatistik,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // SAMBUTAN
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  burgundy,
                                  Color(0xFF963D58),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.waving_hand_rounded,
                                  color: Colors.white,
                                  size: 29,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Selamat Datang!',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'PresensiKu',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 25,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 7),
                                Text(
                                  'Kelola guru, siswa, jadwal pelajaran, '
                                  'dan presensi dalam satu aplikasi.',
                                  style: TextStyle(
                                    color: Colors.white,
                                    height: 1.5,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // JUDUL STATISTIK
                          const Text(
                            'Statistik Presensi',
                            style: TextStyle(
                              color: burgundy,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Ringkasan data PresensiKu',
                            style: TextStyle(
                              color: mutedText,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 13),

                          // KARTU STATISTIK RESPONSIF
                          if (memuat)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20),
                                child: CircularProgressIndicator(
                                  color: burgundy,
                                ),
                              ),
                            )
                          else
                            GridView.count(
                              crossAxisCount:
                                  constraints.maxWidth >= 850 ? 4 : 2,
                              shrinkWrap: true,
                              physics:
                                  const NeverScrollableScrollPhysics(),
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              childAspectRatio:
                                  constraints.maxWidth >= 850 ? 2.0 : 1.65,
                              children: [
                                _StatCard(
                                  icon: Icons.people_alt_rounded,
                                  judul: 'Total Siswa',
                                  angka: '$totalSiswa',
                                  warna: burgundy,
                                ),
                                _StatCard(
                                  icon: Icons.person_rounded,
                                  judul: 'Total Guru',
                                  angka: '$totalGuru',
                                  warna: const Color(0xFF9B5570),
                                ),
                                _StatCard(
                                  icon: Icons.fact_check_rounded,
                                  judul: 'Catatan Presensi',
                                  angka: '$totalCatatan',
                                  warna: const Color(0xFF527C9D),
                                ),
                                _StatCard(
                                  icon: Icons.check_circle_rounded,
                                  judul: 'Total Hadir',
                                  angka: '$totalHadir',
                                  warna: Colors.green.shade700,
                                ),
                              ],
                            ),

                          const SizedBox(height: 18),

                          // RINGKASAN KEHADIRAN
                          if (!memuat)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(17),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: blush),
                              ),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Ringkasan Kehadiran',
                                    style: TextStyle(
                                      color: burgundy,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Persentase kehadiran',
                                        style: TextStyle(
                                          color: mutedText,
                                          fontSize: 12,
                                        ),
                                      ),
                                      Text(
                                        '${persentaseHadir.toStringAsFixed(1)}%',
                                        style: const TextStyle(
                                          color: burgundy,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 9),

                                  ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(20),
                                    child: LinearProgressIndicator(
                                      value: totalStatus == 0
                                          ? 0
                                          : totalHadir / totalStatus,
                                      minHeight: 10,
                                      backgroundColor: blush,
                                      color: burgundy,
                                    ),
                                  ),

                                  const SizedBox(height: 17),

                                  _BarisStatus(
                                    label: 'Hadir',
                                    jumlah: totalHadir,
                                    warna: Colors.green.shade700,
                                  ),
                                  _BarisStatus(
                                    label: 'Izin',
                                    jumlah: totalIzin,
                                    warna: Colors.orange.shade800,
                                  ),
                                  _BarisStatus(
                                    label: 'Sakit',
                                    jumlah: totalSakit,
                                    warna: Colors.blue.shade700,
                                  ),
                                  _BarisStatus(
                                    label: 'Alpa',
                                    jumlah: totalAlpa,
                                    warna: burgundy,
                                  ),
                                ],
                              ),
                            ),

                          const SizedBox(height: 25),

                          // MENU UTAMA
                          const Text(
                            'Menu Utama',
                            style: TextStyle(
                              color: burgundy,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 13),

                          Row(
                            children: [
                              Expanded(
                                child: _MenuCard(
                                  icon: Icons.person_rounded,
                                  title: 'Data Guru',
                                  subtitle: 'Kelola data guru',
                                  onTap: () => buka(
                                    const GuruScreen(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _MenuCard(
                                  icon: Icons.people_alt_rounded,
                                  title: 'Data Siswa',
                                  subtitle: 'Kelola siswa',
                                  onTap: () => buka(
                                    const SiswaPage(),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          Row(
                            children: [
                              Expanded(
                                child: _MenuCard(
                                  icon: Icons.fact_check_rounded,
                                  title: 'Presensi',
                                  subtitle: 'Catat kehadiran',
                                  onTap: () => buka(
                                    const PresensiPage(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _MenuCard(
                                  icon: Icons.class_rounded,
                                  title: 'Data Kelas',
                                  subtitle: 'Kelola kelas',
                                  onTap: () => buka(
                                    const KelasPage(),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 25),

                          // AKSES CEPAT
                          const Text(
                            'Akses Cepat',
                            style: TextStyle(
                              color: burgundy,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),

                          _QuickMenu(
                            icon: Icons.calendar_month_rounded,
                            title: 'Jadwal Pelajaran',
                            subtitle:
                                'Atur hari, kelas, guru, dan jam pelajaran',
                            onTap: () => buka(const JadwalPage()),
                          ),

                          _QuickMenu(
                            icon: Icons.history_rounded,
                            title: 'Riwayat Presensi',
                            subtitle: 'Lihat catatan kehadiran siswa',
                            onTap: () => buka(const RiwayatPage()),
                          ),

                          _QuickMenu(
                            icon: Icons.bar_chart_rounded,
                            title: 'Rekap Presensi',
                            subtitle: 'Lihat rangkuman kehadiran',
                            onTap: () => buka(const RekapPage()),
                          ),

                          const SizedBox(height: 15),

                          const Center(
                            child: Text(
                              'PresensiKu • Praktis, rapi, dan terorganisir',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: mutedText,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// KARTU STATISTIK
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String judul;
  final String angka;
  final Color warna;

  const _StatCard({
    required this.icon,
    required this.judul,
    required this.angka,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: blush),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: warna, size: 22),
          Text(
            angka,
            style: TextStyle(
              color: warna,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            judul,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: mutedText,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

// BARIS STATUS
class _BarisStatus extends StatelessWidget {
  final String label;
  final int jumlah;
  final Color warna;

  const _BarisStatus({
    required this.label,
    required this.jumlah,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: warna,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: mutedText,
                fontSize: 12,
              ),
            ),
          ),
          Text(
            '$jumlah',
            style: TextStyle(
              color: warna,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// MENU UTAMA
class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          constraints: const BoxConstraints(minHeight: 125),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: blush),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: blush.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: burgundy,
                  size: 23,
                ),
              ),
              const SizedBox(height: 11),
              Text(
                title,
                style: const TextStyle(
                  color: burgundy,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: mutedText,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// AKSES CEPAT
class _QuickMenu extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickMenu({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: blush),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 5,
        ),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: blush.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: burgundy),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: burgundy,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: mutedText,
            fontSize: 11,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: burgundy,
        ),
        onTap: onTap,
      ),
    );
  }
}
