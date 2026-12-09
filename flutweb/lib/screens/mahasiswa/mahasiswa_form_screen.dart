
import 'package:flutter/material.dart';

import '../../models/mahasiswa.dart';
import '../../services/api_service.dart';

class MahasiswaFormScreen extends StatefulWidget {
  final Mahasiswa? mahasiswa;

  const MahasiswaFormScreen({
    super.key,
    this.mahasiswa,
  });

  @override
  State<MahasiswaFormScreen> createState() =>
      _MahasiswaFormScreenState();
}

class _MahasiswaFormScreenState
    extends State<MahasiswaFormScreen> {
  // ==========================================
  // CONTROLLER
  // ==========================================

  final nim = TextEditingController();
  final nama = TextEditingController();
  final programStudi = TextEditingController();
  final email = TextEditingController();
  final nomorHp = TextEditingController();
  final tempatLahir = TextEditingController();
  final tanggalLahir = TextEditingController();

  // ==========================================
  // DROPDOWN
  // ==========================================

  bool? jenisKelamin;
  String? golonganDarah;

  bool loading = false;

  bool get isEdit => widget.mahasiswa != null;

  static const List<String> daftarGolonganDarah = [
    'A',
    'B',
    'AB',
    'O',
  ];

  // ==========================================
  // INIT STATE
  // ==========================================

  @override
  void initState() {
    super.initState();

    final m = widget.mahasiswa;

    if (m != null) {
      nim.text = m.nim;
      nama.text = m.nama;
      programStudi.text =
          m.programStudiId?.toString() ?? '';
      email.text = m.email ?? '';
      nomorHp.text = m.nomorHp ?? '';
      jenisKelamin = m.jenisKelamin;
      tempatLahir.text = m.tempatLahir ?? '';
      tanggalLahir.text = m.tanggalLahir ?? '';

      final golongan =
          m.golonganDarah?.trim().toUpperCase();

      golonganDarah =
          daftarGolonganDarah.contains(golongan)
              ? golongan
              : null;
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
        enabled: !loading,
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
  // DROPDOWN JENIS KELAMIN
  // ==========================================

  Widget dropdownJenisKelamin() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<bool>(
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
            value: true,
            child: Text('Laki-laki'),
          ),
          DropdownMenuItem(
            value: false,
            child: Text('Perempuan'),
          ),
        ],
        onChanged: loading
            ? null
            : (value) {
                setState(() {
                  jenisKelamin = value;
                });
              },
      ),
    );
  }

  // ==========================================
  // DROPDOWN GOLONGAN DARAH
  // ==========================================

  Widget dropdownGolonganDarah() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: golonganDarah,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'Golongan Darah',
          prefixIcon: const Icon(Icons.bloodtype_outlined),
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
        items: daftarGolonganDarah.map((golongan) {
          return DropdownMenuItem(
            value: golongan,
            child: Text(golongan),
          );
        }).toList(),
        onChanged: loading
            ? null
            : (value) {
                setState(() {
                  golonganDarah = value;
                });
              },
      ),
    );
  }

  // ==========================================
  // DATE PICKER
  // ==========================================

  Future<void> pilihTanggal() async {
    DateTime tanggalAwal = DateTime(2000);

    if (tanggalLahir.text.isNotEmpty) {
      try {
        tanggalAwal = DateTime.parse(tanggalLahir.text);

        if (tanggalAwal.isAfter(DateTime.now())) {
          tanggalAwal = DateTime.now();
        }
      } catch (_) {
        tanggalAwal = DateTime(2000);
      }
    }

    final tanggal = await showDatePicker(
      context: context,
      initialDate: tanggalAwal,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'Pilih Tanggal Lahir',
      cancelText: 'BATAL',
      confirmText: 'PILIH',
    );

    if (tanggal != null && mounted) {
      setState(() {
        tanggalLahir.text =
            '${tanggal.year.toString().padLeft(4, '0')}-'
            '${tanggal.month.toString().padLeft(2, '0')}-'
            '${tanggal.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Widget inputTanggalLahir() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: tanggalLahir,
        readOnly: true,
        enabled: !loading,
        onTap: loading ? null : pilihTanggal,
        decoration: InputDecoration(
          labelText: 'Tanggal Lahir',
          hintText: 'Pilih tanggal lahir',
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
  // SECTION TITLE
  // ==========================================

  Widget sectionTitle(
    String title,
    String subtitle,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 18,
        top: 8,
      ),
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

  void tampilkanPesan(
    String pesan, {
    bool error = true,
  }) {
    if (!mounted) return;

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
  // VALIDASI
  // ==========================================

  bool validasi() {
    if (nim.text.trim().isEmpty ||
        nama.text.trim().isEmpty) {
      tampilkanPesan(
        'NIM dan Nama wajib diisi.',
      );
      return false;
    }

    if (programStudi.text.trim().isEmpty ||
        int.tryParse(programStudi.text.trim()) == null) {
      tampilkanPesan(
        'Program Studi ID wajib diisi dengan angka.',
      );
      return false;
    }

    if (jenisKelamin == null) {
      tampilkanPesan(
        'Silakan pilih jenis kelamin.',
      );
      return false;
    }

    if (isEdit && widget.mahasiswa?.id == null) {
      tampilkanPesan(
        'ID mahasiswa tidak ditemukan.',
      );
      return false;
    }

    return true;
  }

  // ==========================================
  // SIMPAN DATA MAHASISWA
  // ==========================================

  Future<void> simpan() async {
    if (loading || !validasi()) return;

    final mahasiswa = Mahasiswa(
      id: widget.mahasiswa?.id ?? 0,
      nim: nim.text.trim(),
      nama: nama.text.trim(),
      programStudiId: int.parse(
        programStudi.text.trim(),
      ),
      email: email.text.trim().isEmpty
          ? null
          : email.text.trim(),
      nomorHp: nomorHp.text.trim().isEmpty
          ? null
          : nomorHp.text.trim(),
      jenisKelamin: jenisKelamin,
      tempatLahir: tempatLahir.text.trim().isEmpty
          ? null
          : tempatLahir.text.trim(),
      tanggalLahir: tanggalLahir.text.trim().isEmpty
          ? null
          : tanggalLahir.text.trim(),
      golonganDarah: golonganDarah,
    );

    setState(() {
      loading = true;
    });

    try {
      if (isEdit) {
        await ApiService.editMahasiswa(
          widget.mahasiswa!.id!,
          mahasiswa,
        );
      } else {
        await ApiService.tambahMahasiswa(mahasiswa);
      }

      if (!mounted) return;

      tampilkanPesan(
        isEdit
            ? 'Data mahasiswa berhasil diperbarui.'
            : 'Data mahasiswa berhasil ditambahkan.',
        error: false,
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      tampilkanPesan(
        'Gagal menyimpan data: $e',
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
    nim.dispose();
    nama.dispose();
    programStudi.dispose();
    email.dispose();
    nomorHp.dispose();
    tempatLahir.dispose();
    tanggalLahir.dispose();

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
              ? 'Edit Data Mahasiswa'
              : 'Tambah Data Mahasiswa',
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
                                ? 'EDIT DATA MAHASISWA'
                                : 'DATA MAHASISWA BARU',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            isEdit
                                ? 'Perbarui Informasi Mahasiswa'
                                : 'Tambah Informasi Mahasiswa',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 6),

                          const Text(
                            'Lengkapi informasi mahasiswa melalui formulir berikut.',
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
                      'Identitas dan informasi dasar mahasiswa.',
                      Icons.person_outline,
                    ),

                    input(
                      'NIM',
                      nim,
                      keyboardType: TextInputType.number,
                      icon: Icons.badge_outlined,
                    ),

                    input(
                      'Nama Mahasiswa',
                      nama,
                      icon: Icons.person,
                    ),

                    dropdownJenisKelamin(),

                    input(
                      'Tempat Lahir',
                      tempatLahir,
                      icon: Icons.location_on_outlined,
                    ),

                    inputTanggalLahir(),

                    dropdownGolonganDarah(),

                    const Divider(height: 30),

                    sectionTitle(
                      'Informasi Akademik',
                      'Informasi program studi mahasiswa.',
                      Icons.school_outlined,
                    ),

                    input(
                      'Program Studi ID',
                      programStudi,
                      keyboardType: TextInputType.number,
                      icon: Icons.account_balance_outlined,
                    ),

                    const Divider(height: 30),

                    sectionTitle(
                      'Informasi Kontak',
                      'Informasi email dan nomor telepon mahasiswa.',
                      Icons.contact_mail_outlined,
                    ),

                    input(
                      'Email',
                      email,
                      keyboardType: TextInputType.emailAddress,
                      icon: Icons.email_outlined,
                    ),

                    input(
                      'Nomor HP',
                      nomorHp,
                      keyboardType: TextInputType.phone,
                      icon: Icons.phone_outlined,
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
                                  : 'TAMBAH MAHASISWA',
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
