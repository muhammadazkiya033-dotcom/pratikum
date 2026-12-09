class Dosen {
  final int? id;
  final String? nidn;
  final String? nip;
  final String? tmt;
  final String? namaLengkap;
  final int? pangkatId;
  final String? jenisKelamin;
  final String? foto;
  final int? kelompokBidangKeahlianId;
  final String? keahlian;
  final String? jabatanFungsional;
  final String? status;
  final int? userId;
  final int? programStudiId;

  Dosen({
    this.id,
    this.nidn,
    this.nip,
    this.tmt,
    this.namaLengkap,
    this.pangkatId,
    this.jenisKelamin,
    this.foto,
    this.kelompokBidangKeahlianId,
    this.keahlian,
    this.jabatanFungsional,
    this.status,
    this.userId,
    this.programStudiId,
  });

  factory Dosen.fromJson(Map<String, dynamic> json) {
    return Dosen(
      id: json['id'] == null
          ? null
          : int.tryParse(json['id'].toString()),
      nidn: json['nidn']?.toString(),
      nip: json['nip']?.toString(),
      tmt: json['tmt']?.toString(),
      namaLengkap: json['nama_lengkap']?.toString(),
      pangkatId: json['pangkat_id'] == null
          ? null
          : int.tryParse(json['pangkat_id'].toString()),
   jenisKelamin: json['jenis_kelamin'] == true ||
        json['jenis_kelamin']?.toString() == '1'
    ? 'Laki-laki'
    : json['jenis_kelamin'] == false ||
            json['jenis_kelamin']?.toString() == '0'
        ? 'Perempuan'
        : json['jenis_kelamin']?.toString(),
      foto: json['foto']?.toString(),
      kelompokBidangKeahlianId:
          json['kelompok_bidang_keahlian_id'] == null
              ? null
              : int.tryParse(
                  json['kelompok_bidang_keahlian_id'].toString(),
                ),
      keahlian: json['keahlian']?.toString(),
      jabatanFungsional:
          json['jabatan_fungsional']?.toString(),
      status: json['status']?.toString(),
      userId: json['user_id'] == null
          ? null
          : int.tryParse(json['user_id'].toString()),
      programStudiId: json['program_studi_id'] == null
          ? null
          : int.tryParse(json['program_studi_id'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nidn': nidn,
      'nip': nip,
      'tmt': tmt,
      'nama_lengkap': namaLengkap,
      'pangkat_id': pangkatId,
      'jenis_kelamin': jenisKelamin,
      'foto': foto,
      'kelompok_bidang_keahlian_id':
          kelompokBidangKeahlianId,
      'keahlian': keahlian,
      'jabatan_fungsional': jabatanFungsional,
      'status': status,
      'user_id': userId,
      'program_studi_id': programStudiId,
    };
  }
}