class Mahasiswa {
  final int id;
  final String nim;
  final String nama;
  final int? programStudiId;
  final String? email;
  final String? nomorHp;
  final bool? jenisKelamin;
  final String? tempatLahir;
  final String? tanggalLahir;
  final String? golonganDarah;

  Mahasiswa({
    required this.id,
    required this.nim,
    required this.nama,
    this.programStudiId,
    this.email,
    this.nomorHp,
    this.jenisKelamin,
    this.tempatLahir,
    this.tanggalLahir,
    this.golonganDarah,
  });

  // Mengubah JSON dari Laravel menjadi objek Mahasiswa
  factory Mahasiswa.fromJson(Map<String, dynamic> json) {
    final jk = json['jenis_kelamin'];

    bool? jenisKelamin;

    if (jk != null) {
      if (jk is bool) {
        jenisKelamin = jk;
      } else if (jk is num) {
        jenisKelamin = jk != 0;
      } else {
        final value = jk.toString().toLowerCase();

        if (value == 'true' || value == '1') {
          jenisKelamin = true;
        } else if (value == 'false' || value == '0') {
          jenisKelamin = false;
        }
      }
    }

    return Mahasiswa(
      id: int.tryParse(json['id'].toString()) ?? 0,
      nim: json['nim']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      programStudiId: json['program_studi_id'] == null
          ? null
          : int.tryParse(
              json['program_studi_id'].toString(),
            ),
      email: json['email']?.toString(),
      nomorHp: json['nomor_hp']?.toString(),
      jenisKelamin: jenisKelamin,
      tempatLahir: json['tempat_lahir']?.toString(),
      tanggalLahir: json['tanggal_lahir']?.toString(),
      golonganDarah: json['golongan_darah']?.toString(),
    );
  }

  // Mengubah objek Mahasiswa menjadi JSON untuk dikirim ke Laravel
  Map<String, dynamic> toJson() {
    return {
      'nim': nim,
      'nama': nama,
      'program_studi_id': programStudiId,
      'email': email,
      'nomor_hp': nomorHp,
      'jenis_kelamin': jenisKelamin,
      'tempat_lahir': tempatLahir,
      'tanggal_lahir': tanggalLahir,
      'golongan_darah': golonganDarah,
    };
  }
}