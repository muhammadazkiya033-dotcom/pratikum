import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/mahasiswa.dart';
import '../models/dosen.dart';

class ApiService {
  static const String baseUrl =
      'https://laraweb.tik-pnl.my.id/api';

  static String? token;

  // ==============================
  // HEADER API
  // ==============================

  static Map<String, String> get headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null)
          'Authorization': 'Bearer $token',
      };

  // ==============================
  // MEMBACA RESPONS API
  // ==============================

  static Map<String, dynamic> _parsePage(
    String responseBody,
  ) {
    final result = jsonDecode(responseBody);

    if (result is List) {
      return {
        'data': result,
        'current_page': 1,
        'last_page': 1,
      };
    }

    if (result is Map) {
      dynamic data;
      dynamic currentPage;
      dynamic lastPage;

      final meta = result['meta'];

      if (result['data'] is List) {
        data = result['data'];

        currentPage = result['current_page'] ??
            (meta is Map ? meta['current_page'] : null);

        lastPage = result['last_page'] ??
            (meta is Map ? meta['last_page'] : null);
      } else if (result['data'] is Map) {
        final nested = result['data'];

        if (nested['data'] is List) {
          data = nested['data'];

          final nestedMeta = nested['meta'];

          currentPage = nested['current_page'] ??
              result['current_page'] ??
              (nestedMeta is Map
                  ? nestedMeta['current_page']
                  : null) ??
              (meta is Map ? meta['current_page'] : null);

          lastPage = nested['last_page'] ??
              result['last_page'] ??
              (nestedMeta is Map
                  ? nestedMeta['last_page']
                  : null) ??
              (meta is Map ? meta['last_page'] : null);
        }
      }

      if (data is List) {
        return {
          'data': data,
          'current_page':
              int.tryParse(currentPage?.toString() ?? '') ?? 1,
          'last_page':
              int.tryParse(lastPage?.toString() ?? '') ?? 1,
        };
      }
    }

    throw Exception('Format respons API tidak dikenali');
  }

  // ==============================
  // MENGAMBIL SEMUA HALAMAN API
  // ==============================

  static Future<List<dynamic>> _getAllPages({
    required String endpoint,
  }) async {
    final List<dynamic> semuaData = [];

    int halaman = 1;
    int halamanTerakhir = 1;

    do {
      final uri = Uri.parse('$baseUrl/$endpoint').replace(
        queryParameters: {
          'page': halaman.toString(),
        },
      );

      final response = await http.get(
        uri,
        headers: headers,
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Gagal mengambil data $endpoint: ${response.body}',
        );
      }

      final hasil = _parsePage(response.body);

      final List<dynamic> dataHalaman = hasil['data'];

      semuaData.addAll(dataHalaman);

      halamanTerakhir = hasil['last_page'] as int;
      final halamanSekarang = hasil['current_page'] as int;

      // Mencegah perulangan jika API mengembalikan halaman yang sama.
      if (halamanSekarang >= halamanTerakhir) {
        break;
      }

      halaman = halamanSekarang + 1;

    } while (halaman <= halamanTerakhir);

    return semuaData;
  }

  // ==============================
  // CRUD MAHASISWA
  // ==============================

  // MENAMPILKAN DAN MENCARI MAHASISWA
  // Pencarian: NIM, nama, dan email

  static Future<List<Mahasiswa>> getMahasiswa({
    String search = '',
  }) async {
    final data = await _getAllPages(
      endpoint: 'mahasiswa',
    );

    final semuaMahasiswa = data
        .map((item) => Mahasiswa.fromJson(item))
        .toList();

    if (search.trim().isEmpty) {
      return semuaMahasiswa;
    }

    final keyword = search.trim().toLowerCase();

    return semuaMahasiswa.where((mahasiswa) {
      return mahasiswa.nim.toString().toLowerCase().contains(keyword) ||
          mahasiswa.nama.toString().toLowerCase().contains(keyword) ||
          mahasiswa.email.toString().toLowerCase().contains(keyword);
    }).toList();
  }

  // TAMBAH MAHASISWA

  static Future<void> tambahMahasiswa(
    Mahasiswa mahasiswa,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/mahasiswa'),
      headers: headers,
      body: jsonEncode(mahasiswa.toJson()),
    );

    if (response.statusCode != 201 &&
        response.statusCode != 200) {
      throw Exception(
        'Gagal menambahkan mahasiswa: ${response.body}',
      );
    }
  }

  // EDIT MAHASISWA

  static Future<void> editMahasiswa(
    int id,
    Mahasiswa mahasiswa,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/mahasiswa/$id'),
      headers: headers,
      body: jsonEncode(mahasiswa.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mengedit mahasiswa: ${response.body}',
      );
    }
  }

  // HAPUS MAHASISWA

  static Future<void> hapusMahasiswa(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/mahasiswa/$id'),
      headers: headers,
    );

    if (response.statusCode != 200 &&
        response.statusCode != 204) {
      throw Exception(
        'Gagal menghapus mahasiswa: ${response.body}',
      );
    }
  }

  // ==============================
  // CRUD DOSEN
  // ==============================

  // MENAMPILKAN DAN MENCARI DOSEN
  // Pencarian: NIP, NIDN, dan nama

  static Future<List<Dosen>> getDosen({
    String search = '',
  }) async {
    final data = await _getAllPages(
      endpoint: 'dosen',
    );

    final semuaDosen = data
        .map((item) => Dosen.fromJson(item))
        .toList();

    if (search.trim().isEmpty) {
      return semuaDosen;
    }

    final keyword = search.trim().toLowerCase();

    return semuaDosen.where((dosen) {
      return dosen.nip.toString().toLowerCase().contains(keyword) ||
          dosen.nidn.toString().toLowerCase().contains(keyword) ||
          dosen.namaLengkap.toString().toLowerCase().contains(keyword);
    }).toList();
  }

  // TAMBAH DOSEN

  static Future<void> tambahDosen(
    Dosen dosen,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/dosen'),
      headers: headers,
      body: jsonEncode(dosen.toJson()),
    );

    if (response.statusCode != 201 &&
        response.statusCode != 200) {
      throw Exception(
        'Gagal menambahkan dosen: ${response.body}',
      );
    }
  }

  // EDIT DOSEN

  static Future<void> editDosen(
    int id,
    Dosen dosen,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/dosen/$id'),
      headers: headers,
      body: jsonEncode(dosen.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mengedit dosen: ${response.body}',
      );
    }
  }

  // HAPUS DOSEN

  static Future<void> hapusDosen(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/dosen/$id'),
      headers: headers,
    );

    if (response.statusCode != 200 &&
        response.statusCode != 204) {
      throw Exception(
        'Gagal menghapus dosen: ${response.body}',
      );
    }
  }
}