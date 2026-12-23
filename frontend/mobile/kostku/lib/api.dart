import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class KosInfo {
  final String nama;
  final String alamat;
  final String kontakWhatsApp;
  final String whatsapp;
  final String telepon;
  final String namaPengelola;
  final String jamKunjung;
  final List<String> aturan;
  final String deskripsi;
  final int tanggalJatuhTempo;
  final String bank;
  final String nomorRekening;
  final String atasNama;

  const KosInfo({
    required this.nama,
    required this.alamat,
    required this.kontakWhatsApp,
    required this.whatsapp,
    required this.telepon,
    required this.namaPengelola,
    required this.jamKunjung,
    required this.aturan,
    required this.deskripsi,
    this.tanggalJatuhTempo = 10,
    this.bank = 'BCA',
    this.nomorRekening = '',
    this.atasNama = '',
  });

  factory KosInfo.fromJson(Map<String, dynamic> j) {
    final rek = j['rekening'] is Map ? j['rekening'] as Map : const {};
    return KosInfo(
      nama: (j['nama'] ?? 'KostKu').toString(),
      alamat: (j['alamat'] ?? '').toString(),
      kontakWhatsApp: (j['kontakWhatsApp'] ?? j['telepon'] ?? '').toString(),
      whatsapp: (j['whatsapp'] ?? '').toString(),
      telepon: (j['telepon'] ?? '').toString(),
      namaPengelola: (j['namaPengelola'] ?? '').toString(),
      jamKunjung: (j['jamKunjung'] ?? '').toString(),
      aturan: (j['aturan'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      deskripsi: (j['deskripsi'] ?? '').toString(),
      tanggalJatuhTempo: (j['tanggalJatuhTempo'] as num?)?.toInt() ?? 10,
      bank: (rek['bank'] ?? 'BCA').toString(),
      nomorRekening: (rek['nomorRekening'] ?? '').toString(),
      atasNama: (rek['atasNama'] ?? '').toString(),
    );
  }
}

class KamarModel {
  final int id;
  final String kode;
  final int lantai;
  final String luas;
  final String tipe;
  final int harga;
  final List<String> fasilitas;
  final String status;
  final String deskripsi;
  final List<String> foto;
  final List<String> aturanKost;
  final Map<String, dynamic>? kontakPengelola;

  const KamarModel({
    required this.id,
    required this.kode,
    required this.lantai,
    required this.luas,
    required this.tipe,
    required this.harga,
    required this.fasilitas,
    required this.status,
    required this.deskripsi,
    required this.foto,
    this.aturanKost = const [],
    this.kontakPengelola,
  });

  factory KamarModel.fromJson(Map<String, dynamic> j) {
    return KamarModel(
      id: (j['id'] as num?)?.toInt() ?? 0,
      kode: (j['kode'] ?? j['nomor'] ?? '').toString(),
      lantai: (j['lantai'] as num?)?.toInt() ?? 1,
      luas: (j['luas'] ?? '').toString(),
      tipe: (j['tipe'] ?? 'Standard').toString(),
      harga: (j['harga'] as num?)?.toInt() ?? 0,
      fasilitas: (j['fasilitas'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      status: (j['status'] ?? 'tersedia').toString(),
      deskripsi: (j['deskripsi'] ?? '').toString(),
      foto: (j['foto'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      aturanKost: (j['aturanKost'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      kontakPengelola: j['kontakPengelola'] is Map<String, dynamic>
          ? j['kontakPengelola'] as Map<String, dynamic>
          : null,
    );
  }
}

class UserModel {
  final int id;
  final String role;
  final String nama;
  final String email;
  final String noHp;

  const UserModel({
    required this.id,
    required this.role,
    required this.nama,
    required this.email,
    required this.noHp,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) {
    return UserModel(
      id: (j['id'] as num?)?.toInt() ?? 0,
      role: (j['role'] ?? 'penghuni').toString(),
      nama: (j['nama'] ?? '').toString(),
      email: (j['email'] ?? '').toString(),
      noHp: (j['noHp'] ?? j['no_hp'] ?? '').toString(),
    );
  }
}

class DasborModel {
  final int kamarTotal;
  final int kamarTerisi;
  final int kamarKosong;
  final int totalPemasukan;
  final int jumlahPenunggak;
  final int menungguVerifikasi;
  final int tiketTotal;
  final int tiketPending;
  final int tiketDiproses;
  final int tiketSelesai;
  final int pengajuanMenunggu;

  const DasborModel({
    required this.kamarTotal,
    required this.kamarTerisi,
    required this.kamarKosong,
    required this.totalPemasukan,
    required this.jumlahPenunggak,
    required this.menungguVerifikasi,
    required this.tiketTotal,
    required this.tiketPending,
    required this.tiketDiproses,
    required this.tiketSelesai,
    this.pengajuanMenunggu = 0,
  });

  factory DasborModel.fromJson(Map<String, dynamic> j) {
    final k = j['kamar'] is Map ? j['kamar'] as Map : const {};
    final u = j['keuangan'] is Map ? j['keuangan'] as Map : const {};
    final t = j['tiket'] is Map ? j['tiket'] as Map : const {};
    final p = j['pengajuan'] is Map ? j['pengajuan'] as Map : const {};
    return DasborModel(
      kamarTotal: (k['total'] as num?)?.toInt() ?? 0,
      kamarTerisi: (k['terisi'] as num?)?.toInt() ?? 0,
      kamarKosong: (k['kosong'] as num?)?.toInt() ?? 0,
      totalPemasukan: (u['totalPemasukan'] as num?)?.toInt() ?? 0,
      jumlahPenunggak: (u['jumlahPenunggak'] as num?)?.toInt() ?? 0,
      menungguVerifikasi: (u['pembayaranMenungguVerifikasi'] as num?)?.toInt() ?? 0,
      tiketTotal: (t['total'] as num?)?.toInt() ?? 0,
      tiketPending: (t['pending'] as num?)?.toInt() ?? 0,
      tiketDiproses: (t['diproses'] as num?)?.toInt() ?? 0,
      tiketSelesai: (t['selesai'] as num?)?.toInt() ?? 0,
      pengajuanMenunggu: (p['menunggu'] as num?)?.toInt() ?? 0,
    );
  }
}

class NotifikasiModel {
  final int id;
  final String tipe;
  final String judul;
  final String isi;
  bool dibaca;
  final String createdAt;

  NotifikasiModel({
    required this.id,
    required this.tipe,
    required this.judul,
    required this.isi,
    required this.dibaca,
    required this.createdAt,
  });

  factory NotifikasiModel.fromJson(Map<String, dynamic> j) {
    return NotifikasiModel(
      id: (j['id'] as num?)?.toInt() ?? 0,
      tipe: (j['tipe'] ?? 'info').toString(),
      judul: (j['judul'] ?? '').toString(),
      isi: (j['isi'] ?? '').toString(),
      dibaca: j['dibaca'] == true,
      createdAt: (j['createdAt'] ?? '').toString(),
    );
  }
}

class PickedImageFile {
  final String name;
  final Uint8List bytes;

  const PickedImageFile({required this.name, required this.bytes});
}

class KostkuApi {
  static String baseUrl = _resolveInitialBaseUrl();
  static String? token;

  static String _resolveInitialBaseUrl() {
    const envUrl = String.fromEnvironment('API_URL');
    if (envUrl.isNotEmpty) {
      return envUrl
          .replaceAll(RegExp(r'/+$'), '')
          .replaceAll(RegExp(r'/api/v1$'), '');
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  static String aset(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    final clean = path.startsWith('/') ? path.substring(1) : path;
    return '$baseUrl/$clean';
  }

  static String rupiah(num nominal) {
    final s = nominal.round().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final posFromEnd = s.length - i;
      buf.write(s[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) buf.write('.');
    }
    return 'Rp $buf';
  }

  static String formatTanggal(String? iso) {
    if (iso == null || iso.isEmpty) return '-';
    final d = DateTime.tryParse(iso);
    if (d == null) return iso;
    const bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${d.day} ${bulan[d.month - 1]} ${d.year}';
  }

  static Future<PickedImageFile?> pickImage() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'gif'],
      withData: true,
    );
    if (res == null || res.files.isEmpty) return null;
    final f = res.files.first;
    if (f.bytes == null) return null;
    return PickedImageFile(name: f.name, bytes: f.bytes!);
  }

  static MediaType _imageMediaType(String filename) {
    final lower = filename.toLowerCase();
    if (lower.endsWith('.png')) return MediaType('image', 'png');
    if (lower.endsWith('.webp')) return MediaType('image', 'webp');
    if (lower.endsWith('.gif')) return MediaType('image', 'gif');
    return MediaType('image', 'jpeg');
  }

  static String _qs(Map<String, String?> params) {
    final entries = <String>[];
    params.forEach((k, v) {
      if (v != null && v.isNotEmpty) {
        entries.add('${Uri.encodeQueryComponent(k)}=${Uri.encodeQueryComponent(v)}');
      }
    });
    return entries.isEmpty ? '' : '?${entries.join('&')}';
  }

  static Future<dynamic> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1$path');
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=utf-8',
      if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final encoded = body != null ? jsonEncode(body) : null;
    late http.Response res;
    switch (method) {
      case 'POST':
        res = await http.post(uri, headers: headers, body: encoded).timeout(const Duration(seconds: 10));
        break;
      case 'PUT':
        res = await http.put(uri, headers: headers, body: encoded).timeout(const Duration(seconds: 10));
        break;
      case 'PATCH':
        res = await http.patch(uri, headers: headers, body: encoded).timeout(const Duration(seconds: 10));
        break;
      case 'DELETE':
        res = await http.delete(uri, headers: headers).timeout(const Duration(seconds: 10));
        break;
      default:
        res = await http.get(uri, headers: headers).timeout(const Duration(seconds: 10));
    }

    final decoded = res.body.isNotEmpty ? jsonDecode(res.body) : <String, dynamic>{};

    if (res.statusCode < 200 ||
        res.statusCode >= 300 ||
        (decoded is Map && (decoded['status'] == false || decoded['success'] == false))) {
      final msg = (decoded is Map && decoded['message'] != null)
          ? decoded['message'].toString()
          : 'Permintaan gagal (${res.statusCode})';
      throw Exception(msg);
    }
    return decoded is Map ? decoded['data'] : decoded;
  }

  static Future<dynamic> _multipart(
    String path, {
    Map<String, String>? fields,
    String fileField = 'foto',
    PickedImageFile? file,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1$path');
    final req = http.MultipartRequest('POST', uri);
    if (token != null && token!.isNotEmpty) {
      req.headers['Authorization'] = 'Bearer $token';
    }
    if (fields != null) {
      req.fields.addAll(fields);
    }
    if (file != null) {
      req.files.add(
        http.MultipartFile.fromBytes(
          fileField,
          file.bytes,
          filename: file.name,
          contentType: _imageMediaType(file.name),
        ),
      );
    }
    final streamed = await req.send().timeout(const Duration(seconds: 15));
    final bodyStr = await streamed.stream.bytesToString();
    final decoded = bodyStr.isNotEmpty ? jsonDecode(bodyStr) : <String, dynamic>{};
    if (streamed.statusCode < 200 ||
        streamed.statusCode >= 300 ||
        (decoded is Map && (decoded['status'] == false || decoded['success'] == false))) {
      final msg = (decoded is Map && decoded['message'] != null)
          ? decoded['message'].toString()
          : 'Unggah gagal (${streamed.statusCode})';
      throw Exception(msg);
    }
    return decoded is Map ? decoded['data'] : decoded;
  }

  // ===== Publik & Auth =====
  static Future<KosInfo> getKos() async {
    final data = await _request('GET', '/kos') as Map<String, dynamic>;
    return KosInfo.fromJson(data);
  }

  static Future<List<KamarModel>> getKamarTersedia() async {
    final data = await _request('GET', '/kamar?status=kosong') as List;
    return data.map((e) => KamarModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<List<KamarModel>> getSemuaKamar([String? status]) async {
    final data = await _request('GET', '/kamar${_qs({'status': status})}') as List;
    return data.map((e) => KamarModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<KamarModel> getKamarDetail(int id) async {
    final data = await _request('GET', '/kamar/$id') as Map<String, dynamic>;
    return KamarModel.fromJson(data);
  }

  static Future<(UserModel, String)> login(String email, String password) async {
    final data = await _request(
      'POST',
      '/auth/login',
      body: {'email': email, 'password': password},
    ) as Map<String, dynamic>;
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    final jwt = (data['token'] ?? '').toString();
    token = jwt;
    return (user, jwt);
  }

  static Future<UserModel> register({
    required String nama,
    required String email,
    required String password,
    String? noHp,
    String role = 'calon_penghuni',
  }) async {
    final data = await _request(
      'POST',
      '/auth/register',
      body: {
        'nama': nama,
        'email': email,
        'password': password,
        'noHp': noHp ?? '',
        'role': role,
      },
    ) as Map<String, dynamic>;
    return UserModel.fromJson(data);
  }

  static Future<UserModel> getMe() async {
    final data = await _request('GET', '/auth/me') as Map<String, dynamic>;
    return UserModel.fromJson(data);
  }

  // ===== Notifikasi (Semua role login) =====
  static Future<List<NotifikasiModel>> getNotifikasi() async {
    final data = await _request('GET', '/notifikasi/saya') as List;
    return data.map((e) => NotifikasiModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<int> getNotifikasiBelumDibaca() async {
    final data = await _request('GET', '/notifikasi/belum-dibaca') as Map<String, dynamic>;
    return (data['belumDibaca'] as num?)?.toInt() ?? 0;
  }

  static Future<void> bacaNotifikasi(int id) async {
    await _request('PATCH', '/notifikasi/$id/baca');
  }

  static Future<void> bacaSemuaNotifikasi() async {
    await _request('PATCH', '/notifikasi/baca-semua');
  }

  // ===== Endpoint Pengelola =====
  static Future<DasborModel> getDasbor() async {
    final data = await _request('GET', '/dasbor') as Map<String, dynamic>;
    return DasborModel.fromJson(data);
  }

  static Future<void> createKamar({
    required String kode,
    required int lantai,
    required String luas,
    required String tipe,
    required int harga,
    required String status,
    required List<String> fasilitas,
    required String deskripsi,
    PickedImageFile? foto,
  }) async {
    if (foto != null) {
      await _multipart(
        '/kamar',
        fileField: 'foto',
        file: foto,
        fields: {
          'kode': kode,
          'lantai': lantai.toString(),
          'luas': luas,
          'tipe': tipe,
          'harga': harga.toString(),
          'status': status,
          'fasilitas': jsonEncode(fasilitas),
          'deskripsi': deskripsi,
        },
      );
    } else {
      await _request(
        'POST',
        '/kamar',
        body: {
          'kode': kode,
          'lantai': lantai,
          'luas': luas,
          'tipe': tipe,
          'harga': harga,
          'status': status,
          'fasilitas': fasilitas,
          'deskripsi': deskripsi,
        },
      );
    }
  }

  static Future<void> updateKamar(int id, Map<String, dynamic> body) async {
    await _request('PUT', '/kamar/$id', body: body);
  }

  static Future<List<String>> uploadFotoKamar(int id, PickedImageFile foto) async {
    final data = await _multipart('/kamar/$id/foto', fileField: 'foto', file: foto) as Map<String, dynamic>;
    return (data['foto'] as List?)?.map((e) => e.toString()).toList() ?? const [];
  }

  static Future<void> deleteKamar(int id) async {
    await _request('DELETE', '/kamar/$id');
  }

  static Future<List<Map<String, dynamic>>> getPenghuni({bool tanpaSewa = false}) async {
    final data = await _request('GET', '/penghuni${tanpaSewa ? '?tanpaSewa=true' : ''}') as List;
    return data.cast<Map<String, dynamic>>();
  }

  static Future<List<Map<String, dynamic>>> getSewa([String? status]) async {
    final data = await _request('GET', '/sewa${_qs({'status': status})}') as List;
    return data.cast<Map<String, dynamic>>();
  }

  static Future<void> createSewa(Map<String, dynamic> body) async {
    await _request('POST', '/sewa', body: body);
  }

  static Future<void> akhiriSewa(int id) async {
    await _request('PATCH', '/sewa/$id/akhiri', body: {});
  }

  static Future<List<Map<String, dynamic>>> getTagihan({String? periode, String? status}) async {
    final data = await _request('GET', '/tagihan${_qs({'periode': periode, 'status': status})}') as List;
    return data.cast<Map<String, dynamic>>();
  }

  static Future<Map<String, dynamic>> getTagihanDetail(int id) async {
    final data = await _request('GET', '/tagihan/$id') as Map<String, dynamic>;
    return data;
  }

  static Future<Map<String, dynamic>> generateTagihan(String periode) async {
    final data = await _request('POST', '/tagihan/generate', body: {'periode': periode}) as Map<String, dynamic>;
    return data;
  }

  static Future<List<Map<String, dynamic>>> getPenunggak() async {
    final data = await _request('GET', '/tagihan/penunggak') as List;
    return data.cast<Map<String, dynamic>>();
  }

  static Future<List<Map<String, dynamic>>> getPembayaran([String? status]) async {
    final data = await _request('GET', '/pembayaran${_qs({'status': status})}') as List;
    return data.cast<Map<String, dynamic>>();
  }

  static Future<void> verifikasiPembayaran(int id, String keputusan, {String? catatan}) async {
    await _request(
      'PATCH',
      '/pembayaran/$id/verifikasi',
      body: {'keputusan': keputusan, if (catatan != null) 'catatan': catatan},
    );
  }

  static Future<List<Map<String, dynamic>>> getTiket({String? status, String? kategori}) async {
    final data = await _request('GET', '/tiket${_qs({'status': status, 'kategori': kategori})}') as List;
    return data.cast<Map<String, dynamic>>();
  }

  static Future<Map<String, dynamic>> getTiketDetail(int id) async {
    final data = await _request('GET', '/tiket/$id') as Map<String, dynamic>;
    return data;
  }

  static Future<void> updateStatusTiket(int id, String status, {String? catatan}) async {
    await _request(
      'PATCH',
      '/tiket/$id/status',
      body: {'status': status, if (catatan != null && catatan.isNotEmpty) 'catatan': catatan},
    );
  }

  static Future<void> updateKos(Map<String, dynamic> body) async {
    await _request('PUT', '/kos', body: body);
  }

  // ===== Endpoint Penghuni =====
  static Future<List<Map<String, dynamic>>> getTagihanSaya() async {
    final data = await _request('GET', '/tagihan/saya') as List;
    return data.cast<Map<String, dynamic>>();
  }

  static Future<void> uploadBuktiPembayaran({
    required int tagihanId,
    required PickedImageFile bukti,
    required int jumlah,
    required String metode,
    String? catatan,
  }) async {
    await _multipart(
      '/tagihan/$tagihanId/pembayaran',
      fileField: 'bukti',
      file: bukti,
      fields: {
        'jumlah': jumlah.toString(),
        'metode': metode,
        if (catatan != null && catatan.isNotEmpty) 'catatan': catatan,
      },
    );
  }

  static Future<List<Map<String, dynamic>>> getPembayaranSaya() async {
    final data = await _request('GET', '/pembayaran/saya') as List;
    return data.cast<Map<String, dynamic>>();
  }

  static Future<List<Map<String, dynamic>>> getTiketSaya([String? status]) async {
    final data = await _request('GET', '/tiket/saya${_qs({'status': status})}') as List;
    return data.cast<Map<String, dynamic>>();
  }

  static Future<void> createTiket({
    required String kategori,
    required String judul,
    required String deskripsi,
    int? kamarId,
    PickedImageFile? foto,
  }) async {
    await _multipart(
      '/tiket',
      fileField: 'foto',
      file: foto,
      fields: {
        'kategori': kategori,
        'judul': judul,
        'deskripsi': deskripsi,
        if (kamarId != null) 'kamarId': kamarId.toString(),
      },
    );
  }

  // ===== Pengajuan Hunian =====
  static Future<Map<String, dynamic>> createPengajuan({
    required int kamarId,
    String? tanggalMasuk,
    String? catatan,
  }) async {
    final data = await _request(
      'POST',
      '/pengajuan',
      body: {
        'kamarId': kamarId,
        if (tanggalMasuk != null && tanggalMasuk.isNotEmpty) 'tanggalMasuk': tanggalMasuk,
        if (catatan != null && catatan.isNotEmpty) 'catatan': catatan,
      },
    ) as Map<String, dynamic>;
    return data;
  }

  static Future<List<Map<String, dynamic>>> getPengajuanSaya() async {
    final data = await _request('GET', '/pengajuan/saya') as List;
    return data.cast<Map<String, dynamic>>();
  }

  static Future<List<Map<String, dynamic>>> getPengajuan({String? status, int? kamarId}) async {
    final data = await _request(
      'GET',
      '/pengajuan${_qs({'status': status, 'kamarId': kamarId?.toString()})}',
    ) as List;
    return data.cast<Map<String, dynamic>>();
  }

  static Future<Map<String, dynamic>> prosesPengajuan(
    int id,
    String keputusan, {
    String? catatan,
    int? hargaDisepakati,
    int? deposit,
    String? tanggalMasuk,
  }) async {
    final data = await _request(
      'PATCH',
      '/pengajuan/$id/keputusan',
      body: {
        'keputusan': keputusan,
        if (catatan != null && catatan.isNotEmpty) 'catatan': catatan,
        if (hargaDisepakati != null) 'hargaDisepakati': hargaDisepakati,
        if (deposit != null) 'deposit': deposit,
        if (tanggalMasuk != null && tanggalMasuk.isNotEmpty) 'tanggalMasuk': tanggalMasuk,
      },
    ) as Map<String, dynamic>;
    return data;
  }
}
