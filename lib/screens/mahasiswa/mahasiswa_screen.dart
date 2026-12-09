import 'package:flutter/material.dart';

import '../../models/mahasiswa.dart';
import '../../services/api_service.dart';
import 'mahasiswa_form_screen.dart';

class MahasiswaScreen extends StatefulWidget {
  const MahasiswaScreen({super.key});

  @override
  State<MahasiswaScreen> createState() => _MahasiswaScreenState();
}

class _MahasiswaScreenState extends State<MahasiswaScreen> {
  List<Mahasiswa> daftarMahasiswa = [];

  final TextEditingController pencarianController =
      TextEditingController();

  bool loading = true;
  String kataKunci = '';

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // MENGAMBIL DATA MAHASISWA
  Future<void> loadData({String search = ''}) async {
    if (!mounted) return;

    setState(() {
      loading = true;
    });

    try {
      final hasil = await ApiService.getMahasiswa(
        search: search,
      );

      if (!mounted) return;

      setState(() {
        daftarMahasiswa = hasil;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil data mahasiswa: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  // PENCARIAN MAHASISWA
  void cariMahasiswa(String value) {
    setState(() {
      kataKunci = value;
    });

    loadData(search: value.trim());
  }

  // TAMBAH MAHASISWA
  Future<void> tambahMahasiswa() async {
    final hasil = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MahasiswaFormScreen(),
      ),
    );

    if (hasil == true && mounted) {
      loadData(search: kataKunci);
    }
  }

  // EDIT MAHASISWA
  Future<void> editMahasiswa(Mahasiswa mahasiswa) async {
    final hasil = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MahasiswaFormScreen(
          mahasiswa: mahasiswa,
        ),
      ),
    );

    if (hasil == true && mounted) {
      loadData(search: kataKunci);
    }
  }

  // HAPUS MAHASISWA
  Future<void> hapusMahasiswa(Mahasiswa mahasiswa) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Data Mahasiswa'),
          content: Text(
            'Apakah kamu yakin ingin menghapus data '
            '${mahasiswa.nama}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('BATAL'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('HAPUS'),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true || !mounted) return;

    try {
      await ApiService.hapusMahasiswa(mahasiswa.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data mahasiswa berhasil dihapus.'),
          backgroundColor: Colors.green,
        ),
      );

      loadData(search: kataKunci);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus mahasiswa: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // INFORMASI MAHASISWA
  Widget informasi(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // KARTU MAHASISWA
  Widget kartuMahasiswa(Mahasiswa mahasiswa, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFDBEAFE),
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: Color(0xFF2563EB),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    mahasiswa.nama,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      editMahasiswa(mahasiswa);
                    } else if (value == 'hapus') {
                      hapusMahasiswa(mahasiswa);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(
                            Icons.edit,
                            color: Colors.blue,
                          ),
                          SizedBox(width: 10),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'hapus',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                          SizedBox(width: 10),
                          Text('Hapus'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const Divider(height: 24),

            informasi('NIM', mahasiswa.nim),
            informasi('Email', mahasiswa.email ?? '-'),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    pencarianController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      // APP BAR
      appBar: AppBar(
        title: const Text(
          'Data Mahasiswa',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Muat Ulang',
            onPressed: () {
              loadData(search: kataKunci);
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      // TOMBOL TAMBAH
      floatingActionButton: FloatingActionButton.extended(
        onPressed: tambahMahasiswa,
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Mahasiswa'),
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 1000,
          ),
          child: Column(
            children: [
              // HEADER
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF2563EB),
                      Color(0xFF1D4ED8),
                      Color(0xFF1E40AF),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Manajemen Data Mahasiswa',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Total data ditampilkan: '
                      '${daftarMahasiswa.length} mahasiswa',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              // PENCARIAN
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                child: TextField(
                  controller: pencarianController,
                  onChanged: cariMahasiswa,
                  decoration: InputDecoration(
                    hintText: 'Cari nama atau NIM mahasiswa...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF2563EB),
                    ),
                    suffixIcon: pencarianController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              pencarianController.clear();
                              cariMahasiswa('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // DAFTAR MAHASISWA
              Expanded(
                child: loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF2563EB),
                        ),
                      )
                    : daftarMahasiswa.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.people_outline,
                                  size: 65,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Data mahasiswa tidak ditemukan.',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextButton.icon(
                                  onPressed: () {
                                    pencarianController.clear();
                                    cariMahasiswa('');
                                  },
                                  icon: const Icon(Icons.refresh),
                                  label: const Text(
                                    'Tampilkan Semua',
                                  ),
                                  style: TextButton.styleFrom(
                                    foregroundColor:
                                        const Color(0xFF2563EB),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: () {
                              return loadData(
                                search: kataKunci,
                              );
                            },
                            color: const Color(0xFF2563EB),
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                4,
                                16,
                                90,
                              ),
                              itemCount: daftarMahasiswa.length,
                              itemBuilder: (context, index) {
                                return kartuMahasiswa(
                                  daftarMahasiswa[index],
                                  index,
                                );
                              },
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}