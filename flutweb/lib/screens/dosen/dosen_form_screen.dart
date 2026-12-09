import 'package:flutter/material.dart';

import '../../models/dosen.dart';
import '../../services/api_service.dart';

class DosenFormScreen extends StatefulWidget {
  final Dosen? dosen;

  const DosenFormScreen({
    super.key,
    this.dosen,
  });

  @override
  State<DosenFormScreen> createState() => _DosenFormScreenState();
}

class _DosenFormScreenState extends State<DosenFormScreen> {
  // ==========================================
  // CONTROLLER
  // ==========================================

  final nidn = TextEditingController();
  final nip = TextEditingController();
  final tmt = TextEditingController();
  final namaLengkap = TextEditingController();
  final pangkatId = TextEditingController();
  final foto = TextEditingController();
  final kelompokBidangKeahlianId = TextEditingController();
  final keahlian = TextEditingController();
  final userId = TextEditingController();
  final programStudiId = TextEditingController();

  // ==========================================
  // DROPDOWN
  // ==========================================

  String? jenisKelamin;
  String? jabatanFungsional;
  String? status;

  bool loading = false;

  bool get isEdit => widget.dosen != null;

  static const List<String> pilihanJabatan = [
    'tenaga pengajar',
    'asisten ahli',
    'lektor',
    'lektor kepala',
    'guru besar',
  ];

  static const List<String> pilihanStatus = [
    'aktif',
    'cuti',
    'ijin belajar',
    'tugas di instansi lain',
  ];

  // ==========================================
  // NORMALISASI DATA DROPDOWN
  // ==========================================

  String? normalisasiJenisKelamin(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final v = value.trim().toLowerCase();

    if ([
      '1',
      'l',
      'laki-laki',
      'laki laki',
      'laki',
      'male',
    ].contains(v)) {
      return '1';
    }

    if ([
      '0',
      'p',
      'perempuan',
      'wanita',
      'female',
    ].contains(v)) {
      return '0';
    }

    return null;
  }

  String? normalisasiPilihan(
    String? value,
    List<String> pilihan,
  ) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final v = value
        .trim()
        .toLowerCase()
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .replaceAll(RegExp(r'\s+'), ' ');

    for (final item in pilihan) {
      if (item == v) {
        return item;
      }
    }

    return null;
  }

  // ==========================================
  // INIT STATE
  // ==========================================

  @override
  void initState() {
    super.initState();

    final d = widget.dosen;

    if (d != null) {
      nidn.text = d.nidn ?? '';
      nip.text = d.nip ?? '';
      tmt.text = d.tmt ?? '';
      namaLengkap.text = d.namaLengkap ?? '';

      pangkatId.text = d.pangkatId?.toString() ?? '';

      foto.text = d.foto ?? '';

      kelompokBidangKeahlianId.text =
          d.kelompokBidangKeahlianId?.toString() ?? '';

      keahlian.text = d.keahlian ?? '';

      userId.text = d.userId?.toString() ?? '';

      programStudiId.text =
          d.programStudiId?.toString() ?? '';

      jenisKelamin =
          normalisasiJenisKelamin(d.jenisKelamin);

      jabatanFungsional = normalisasiPilihan(
        d.jabatanFungsional,
        pilihanJabatan,
      );

      status = normalisasiPilihan(
        d.status,
        pilihanStatus,
      );
    }
  }

  // ==========================================
  // STYLE INPUT
  // ==========================================

  Widget input(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null ? Icon(icon) : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 17,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE2E8F0),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFF2563EB),
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // DATE PICKER TMT
  // ==========================================

  Future<void> pilihTmt() async {
    DateTime tanggalAwal = DateTime.now();

    if (tmt.text.isNotEmpty) {
      try {
        final tanggal = DateTime.parse(tmt.text);

        if (tanggal.year >= 1950 &&
            tanggal.year <= 2100) {
          tanggalAwal = tanggal;
        }
      } catch (_) {
        tanggalAwal = DateTime.now();
      }
    }

    final tanggal = await showDatePicker(
      context: context,
      initialDate: tanggalAwal,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
      helpText: 'Pilih TMT',
      cancelText: 'BATAL',
      confirmText: 'PILIH',
    );

    if (tanggal != null && mounted) {
      setState(() {
        tmt.text =
            '${tanggal.year.toString().padLeft(4, '0')}-'
            '${tanggal.month.toString().padLeft(2, '0')}-'
            '${tanggal.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Widget inputTmt() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: tmt,
        readOnly: true,
        onTap: pilihTmt,
        decoration: InputDecoration(
          labelText: 'TMT',
          prefixIcon: const Icon(Icons.calendar_month),
          suffixIcon: const Icon(Icons.arrow_drop_down),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE2E8F0),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // DROPDOWN JENIS KELAMIN
  // ==========================================

  Widget dropdownJenisKelamin() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: jenisKelamin,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'Jenis Kelamin',
          prefixIcon: const Icon(Icons.person_outline),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE2E8F0),
            ),
          ),
        ),
        items: const [
          DropdownMenuItem(
            value: '1',
            child: Text('Laki-laki'),
          ),
          DropdownMenuItem(
            value: '0',
            child: Text('Perempuan'),
          ),
        ],
        onChanged: (value) {
          setState(() {
            jenisKelamin = value;
          });
        },
      ),
    );
  }

  // ==========================================
  // DROPDOWN JABATAN
  // ==========================================

  Widget dropdownJabatan() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: jabatanFungsional,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'Jabatan Fungsional',
          prefixIcon: const Icon(Icons.work_outline),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE2E8F0),
            ),
          ),
        ),
        items: pilihanJabatan.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Text(
              item.toUpperCase(),
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            jabatanFungsional = value;
          });
        },
      ),
    );
  }

  // ==========================================
  // DROPDOWN STATUS
  // ==========================================

  Widget dropdownStatus() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: status,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'Status',
          prefixIcon: const Icon(Icons.toggle_on_outlined),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE2E8F0),
            ),
          ),
        ),
        items: pilihanStatus.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Text(
              item.toUpperCase(),
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            status = value;
          });
        },
      ),
    );
  }

  // ==========================================
  // SECTION TITLE
  // ==========================================

  Widget sectionTitle(
    String title,
    String subtitle,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18, top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF2563EB),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SNACKBAR
  // ==========================================

  void pesan(
    String pesan, {
    bool error = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: error
            ? Colors.red.shade700
            : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==========================================
  // SIMPAN DATA DOSEN
  // ==========================================

  Future<void> simpan() async {
    if (loading) return;

    if (isEdit && widget.dosen?.id == null) {
      pesan(
        'ID dosen tidak ditemukan.',
        error: true,
      );
      return;
    }

    if (namaLengkap.text.trim().isEmpty) {
      pesan(
        'Nama lengkap wajib diisi.',
        error: true,
      );
      return;
    }

    if (jenisKelamin == null) {
      pesan(
        'Silakan pilih jenis kelamin.',
        error: true,
      );
      return;
    }

    if (foto.text.trim().length > 255) {
      pesan(
        'URL foto maksimal 255 karakter.',
        error: true,
      );
      return;
    }

    final dosen = Dosen(
      id: widget.dosen?.id,

      nidn: nidn.text.trim().isEmpty
          ? null
          : nidn.text.trim(),

      nip: nip.text.trim().isEmpty
          ? null
          : nip.text.trim(),

      tmt: tmt.text.trim().isEmpty
          ? null
          : tmt.text.trim(),

      namaLengkap: namaLengkap.text.trim(),

      pangkatId: int.tryParse(
        pangkatId.text.trim(),
      ),

      jenisKelamin: jenisKelamin,

      foto: foto.text.trim().isEmpty
          ? null
          : foto.text.trim(),

      kelompokBidangKeahlianId: int.tryParse(
        kelompokBidangKeahlianId.text.trim(),
      ),

      keahlian: keahlian.text.trim().isEmpty
          ? null
          : keahlian.text.trim(),

      jabatanFungsional: jabatanFungsional,

      status: status,

      userId: int.tryParse(
        userId.text.trim(),
      ),

      programStudiId: int.tryParse(
        programStudiId.text.trim(),
      ),
    );

    setState(() {
      loading = true;
    });

    try {
      if (isEdit) {
        await ApiService.editDosen(
          widget.dosen!.id!,
          dosen,
        );
      } else {
        await ApiService.tambahDosen(dosen);
      }

      if (!mounted) return;

      pesan(
        isEdit
            ? 'Data dosen berhasil diperbarui.'
            : 'Data dosen berhasil ditambahkan.',
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      pesan(
        'Gagal menyimpan data: $e',
        error: true,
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
  // DISPOSE
  // ==========================================

  @override
  void dispose() {
    nidn.dispose();
    nip.dispose();
    tmt.dispose();
    namaLengkap.dispose();
    pangkatId.dispose();
    foto.dispose();
    kelompokBidangKeahlianId.dispose();
    keahlian.dispose();
    userId.dispose();
    programStudiId.dispose();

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
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
        title: Text(
          isEdit
              ? 'Edit Data Dosen'
              : 'Tambah Data Dosen',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 750,
          ),

          child: ListView(
            padding: const EdgeInsets.all(24),

            children: [
              // HEADER
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF2563EB),
                      Color(0xFF1E40AF),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),

                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEdit
                                ? 'EDIT DATA DOSEN'
                                : 'DATA DOSEN BARU',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            isEdit
                                ? 'Perbarui Informasi Dosen'
                                : 'Tambah Informasi Dosen',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 6),

                          const Text(
                            'Lengkapi informasi dosen melalui formulir berikut.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Icon(
                      Icons.school_rounded,
                      size: 55,
                      color: Colors.white24,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // FORM
              Container(
                padding: const EdgeInsets.all(22),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFFE2E8F0),
                  ),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    sectionTitle(
                      'Informasi Pribadi',
                      'Identitas dan informasi dasar dosen.',
                      Icons.person_outline,
                    ),

                    input(
                      'NIDN',
                      nidn,
                      keyboardType: TextInputType.number,
                    ),

                    input(
                      'NIP',
                      nip,
                      keyboardType: TextInputType.number,
                    ),

                    input(
                      'Nama Lengkap',
                      namaLengkap,
                      icon: Icons.person,
                    ),

                    dropdownJenisKelamin(),

                    inputTmt(),

                    const Divider(height: 30),

                    sectionTitle(
                      'Informasi Akademik',
                      'Informasi jabatan dan keahlian dosen.',
                      Icons.school_outlined,
                    ),

                    input(
                      'Pangkat ID',
                      pangkatId,
                      keyboardType: TextInputType.number,
                    ),

                    input(
                      'Kelompok Bidang Keahlian ID',
                      kelompokBidangKeahlianId,
                      keyboardType: TextInputType.number,
                    ),

                    input(
                      'Keahlian',
                      keahlian,
                      icon: Icons.workspace_premium_outlined,
                    ),

                    dropdownJabatan(),

                    dropdownStatus(),

                    const Divider(height: 30),

                    sectionTitle(
                      'Informasi Tambahan',
                      'Foto dan informasi akun dosen.',
                      Icons.settings_outlined,
                    ),

                    input(
                      'Foto (URL)',
                      foto,
                      icon: Icons.image_outlined,
                    ),

                    input(
                      'User ID',
                      userId,
                      keyboardType: TextInputType.number,
                    ),

                    input(
                      'Program Studi ID',
                      programStudiId,
                      keyboardType: TextInputType.number,
                    ),

                    const SizedBox(height: 15),

                    // TOMBOL SIMPAN
                    SizedBox(
                      width: double.infinity,
                      height: 52,

                      child: ElevatedButton.icon(
                        onPressed: loading ? null : simpan,

                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color(0xFF2563EB),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              Colors.blue.shade200,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(12),
                          ),
                        ),

                        icon: loading
                            ? const SizedBox(
                                width: 19,
                                height: 19,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.save_outlined,
                              ),

                        label: Text(
                          loading
                              ? 'MENYIMPAN...'
                              : isEdit
                                  ? 'SIMPAN PERUBAHAN'
                                  : 'TAMBAH DOSEN',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}