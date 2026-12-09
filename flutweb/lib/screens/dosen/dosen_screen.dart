
import 'package:flutter/material.dart';

import '../../models/dosen.dart';
import '../../services/api_service.dart';
import 'dosen_form_screen.dart';

class DosenScreen extends StatefulWidget {
  const DosenScreen({super.key});

  @override
  State<DosenScreen> createState() => _DosenScreenState();
}

class _DosenScreenState extends State<DosenScreen> {
  List<Dosen> daftarDosen = [];

  final TextEditingController pencarianController =
      TextEditingController();

  bool loading = true;
  String kataKunci = '';

  static const Color warnaBiru = Color(0xFF2563EB);
  static const Color warnaBiruTua = Color(0xFF1E40AF);

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // ==========================================
  // MENGAMBIL DATA DOSEN
  // ==========================================

  Future<void> loadData({String search = ''}) async {
    if (!mounted) return;

    setState(() {
      loading = true;
    });

    try {
      final hasil = await ApiService.getDosen(
        search: search,
      );

      if (!mounted) return;

      setState(() {
        daftarDosen = hasil;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil data dosen: $e'),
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

  // ==========================================
  // PENCARIAN DOSEN
  // ==========================================

  void cariDosen(String value) {
    kataKunci = value;

    loadData(
      search: value.trim(),
    );

    setState(() {});
  }

  // ==========================================
  // TAMBAH DOSEN
  // ==========================================

  Future<void> tambahDosen() async {
    final hasil = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const DosenFormScreen(),
      ),
    );

    if (!mounted) return;

    if (hasil == true) {
      loadData(search: kataKunci);
    }
  }

  // ==========================================
  // EDIT DOSEN
  // ==========================================

  Future<void> editDosen(Dosen dosen) async {
    final hasil = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DosenFormScreen(
          dosen: dosen,
        ),
      ),
    );

    if (!mounted) return;

    if (hasil == true) {
      loadData(search: kataKunci);
    }
  }

  // ==========================================
  // HAPUS DOSEN
  // ==========================================

  Future<void> hapusDosen(Dosen dosen) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Data Dosen'),
          content: Text(
            'Apakah kamu yakin ingin menghapus data '
            '${dosen.namaLengkap ?? "dosen ini"}?',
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

    if (konfirmasi != true) return;

    try {
      if (dosen.id == null) {
        throw Exception('ID dosen tidak ditemukan.');
      }

      await ApiService.hapusDosen(dosen.id!);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data dosen berhasil dihapus.'),
          backgroundColor: Colors.green,
        ),
      );

      loadData(search: kataKunci);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus data dosen: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ==========================================
  // INFORMASI DOSEN
  // ==========================================

  Widget informasi(String label, String? value) {
    final isi = value == null || value.trim().isEmpty
        ? '-'
        : value;

    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 145,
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
              isi,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF334155),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // KARTU DOSEN
  // ==========================================

  Widget kartuDosen(Dosen dosen, int index) {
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
                      color: warnaBiru,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    dosen.namaLengkap ?? 'Nama tidak tersedia',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),

                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      editDosen(dosen);
                    } else if (value == 'hapus') {
                      hapusDosen(dosen);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(
                            Icons.edit,
                            color: warnaBiru,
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

            informasi('NIDN', dosen.nidn),
            informasi('NIP', dosen.nip),
            informasi('TMT', dosen.tmt),
            informasi('Jenis Kelamin', dosen.jenisKelamin),
            informasi(
              'Jabatan Fungsional',
              dosen.jabatanFungsional,
            ),
            informasi('Status', dosen.status),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // DISPOSE
  // ==========================================

  @override
  void dispose() {
    pencarianController.dispose();
    super.dispose();
  }

  // ==========================================
  // BUILD UI
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        title: const Text(
          'Data Dosen',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: tambahDosen,
        backgroundColor: warnaBiru,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Dosen'),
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
                      warnaBiru,
                      warnaBiruTua,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Manajemen Data Dosen',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Total data ditampilkan: '
                      '${daftarDosen.length} dosen',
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
                  onChanged: cariDosen,
                  decoration: InputDecoration(
                    hintText: 'Cari nama, NIDN, atau NIP dosen...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: warnaBiru,
                    ),

                    suffixIcon: pencarianController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              pencarianController.clear();
                              cariDosen('');
                            },
                          )
                        : null,

                    filled: true,
                    fillColor: Colors.white,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: BorderSide.none,
                    ),

                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: BorderSide(
                        color: Colors.grey.shade200,
                      ),
                    ),

                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: const BorderSide(
                        color: warnaBiru,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // DAFTAR DOSEN
              Expanded(
                child: loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: warnaBiru,
                        ),
                      )
                    : daftarDosen.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.people_outline,
                                  size: 65,
                                  color: Colors.grey.shade400,
                                ),

                                const SizedBox(height: 12),

                                const Text(
                                  'Data dosen tidak ditemukan.',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                TextButton.icon(
                                  onPressed: () {
                                    pencarianController.clear();
                                    cariDosen('');
                                  },
                                  icon: const Icon(Icons.refresh),
                                  label: const Text(
                                    'Tampilkan Semua',
                                  ),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            color: warnaBiru,
                            onRefresh: () {
                              return loadData(
                                search: kataKunci,
                              );
                            },
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                4,
                                16,
                                90,
                              ),
                              itemCount: daftarDosen.length,
                              itemBuilder: (context, index) {
                                return kartuDosen(
                                  daftarDosen[index],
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
