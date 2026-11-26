
import 'package:flutter/material.dart';
import '../app_data.dart';
import '../attendance_store.dart';
import '../jadwal_store.dart';

const Color _burgundy = Color(0xFF701A32);
const Color _blush = Color(0xFFF6E3E8);

class PresensiPage extends StatefulWidget {
  const PresensiPage({super.key});

  @override
  State<PresensiPage> createState() => _PresensiPageState();
}

class _PresensiPageState extends State<PresensiPage> {
  String mataPelajaran = 'Matematika';
  String kelasTerpilih = 'Kelas 10A';
  String? guruTerpilih;
  DateTime tanggal = DateTime.now();

  final Map<String, String> statusSiswa = {};

  List<DataGuru> daftarGuru = [];
  List<JadwalPelajaran> daftarJadwal = [];

  bool memuatData = true;

  final List<String> pilihanStatus = [
    'Hadir',
    'Izin',
    'Sakit',
    'Alpa',
  ];

  @override
  void initState() {
    super.initState();
    muatData();
  }

  Future<void> muatData() async {
    await AttendanceStore.muat();

    final guru = await GuruStore.ambilSemua();
    final jadwal = await JadwalStore.ambilSemua();

    if (!mounted) return;

    setState(() {
      daftarGuru = guru;
      daftarJadwal = jadwal;
      memuatData = false;
      guruTerpilih = cariGuruJadwal();
    });
  }

  String get hariTanggal {
    const hari = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];

    return hari[tanggal.weekday - 1];
  }

  String? cariGuruJadwal() {
    final jadwalCocok = daftarJadwal.where((j) {
      return j.hari == hariTanggal &&
          j.kelas == kelasTerpilih &&
          j.mataPelajaran == mataPelajaran;
    });

    if (jadwalCocok.isNotEmpty) {
      return jadwalCocok.first.namaGuru;
    }

    final guruMapel = daftarGuru.where(
      (g) => g.mapel.trim().toLowerCase() ==
          mataPelajaran.trim().toLowerCase(),
    );

    if (guruMapel.isNotEmpty) {
      return guruMapel.first.nama;
    }

    return null;
  }

  void perbaruiGuru() {
    final nama = cariGuruJadwal();

    setState(() {
      guruTerpilih = nama;
    });
  }

  Future<void> pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: tanggal,
      firstDate: DateTime(2025),
      lastDate: DateTime(2035),
    );

    if (hasil != null && mounted) {
      setState(() {
        tanggal = hasil;
        guruTerpilih = cariGuruJadwal();
      });
    }
  }

  String tanggalText() =>
      '${tanggal.day}/${tanggal.month}/${tanggal.year}';

  Future<void> simpanPresensi() async {
    if (guruTerpilih == null || guruTerpilih!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih nama guru terlebih dahulu.'),
        ),
      );
      return;
    }

    final siswa = dataSiswa[kelasTerpilih] ?? [];

    final record = PresensiRecord(
      mapel: mataPelajaran,
      kelas: kelasTerpilih,
      tanggal: tanggal,
      namaGuru: guruTerpilih!,
      statusSiswa: {
        for (final nama in siswa)
          nama: statusSiswa[nama] ?? 'Hadir',
      },
    );

    await AttendanceStore.simpan(record);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Presensi berhasil disimpan beserta nama guru.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final siswa = dataSiswa[kelasTerpilih] ?? [];

    if (memuatData) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Presensi Siswa'),
        foregroundColor: _burgundy,
        actions: [
          IconButton(
            onPressed: simpanPresensi,
            tooltip: 'Simpan presensi',
            icon: const Icon(Icons.save_outlined),
          ),
        ],
      ),
      backgroundColor: const Color(0xFFFFF7F8),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: mataPelajaran,
                  decoration: const InputDecoration(
                    labelText: 'Mata Pelajaran',
                    border: OutlineInputBorder(),
                  ),
                  items: daftarMataPelajaran
                      .map((mapel) => DropdownMenuItem(
                            value: mapel,
                            child: Text(mapel),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        mataPelajaran = value;
                        guruTerpilih = cariGuruJadwal();
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: kelasTerpilih,
                  decoration: const InputDecoration(
                    labelText: 'Kelas',
                    border: OutlineInputBorder(),
                  ),
                  items: dataSiswa.keys
                      .map((kelas) => DropdownMenuItem(
                            value: kelas,
                            child: Text(kelas),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        kelasTerpilih = value;
                        statusSiswa.clear();
                        guruTerpilih = cariGuruJadwal();
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.calendar_month,
                    color: _burgundy,
                  ),
                  title: const Text('Tanggal Presensi'),
                  subtitle: Text('${tanggalText()} • $hariTanggal'),
                  trailing: const Icon(Icons.edit_calendar),
                  onTap: pilihTanggal,
                ),
                DropdownButtonFormField<String>(
                  initialValue: daftarGuru.any(
                    (g) => g.nama == guruTerpilih,
                  )
                      ? guruTerpilih
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Nama Guru',
                    border: OutlineInputBorder(),
                  ),
                  items: daftarGuru.map((guru) {
                    return DropdownMenuItem(
                      value: guru.nama,
                      child: Text(guru.nama),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => guruTerpilih = value);
                  },
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _blush,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$mataPelajaran • $kelasTerpilih • ${tanggalText()}',
                    style: const TextStyle(
                      color: _burgundy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: siswa.length,
              itemBuilder: (context, index) {
                final nama = siswa[index];
                final status = statusSiswa[nama] ?? 'Hadir';

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _blush,
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(color: _burgundy),
                      ),
                    ),
                    title: Text(nama),
                    trailing: DropdownButton<String>(
                      value: status,
                      items: pilihanStatus.map((item) {
                        return DropdownMenuItem(
                          value: item,
                          child: Text(item),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => statusSiswa[nama] = value);
                        }
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: simpanPresensi,
                  icon: const Icon(Icons.save),
                  label: const Text('SIMPAN PRESENSI'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _burgundy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
