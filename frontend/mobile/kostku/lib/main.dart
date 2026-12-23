import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'api.dart';
import 'pengelola_dashboard.dart';
import 'penghuni_dashboard.dart';
import 'ui_widgets.dart';

void main() {
  runApp(const KostkuApp());
}

class MyApp extends KostkuApp {
  const MyApp({super.key});
}

class KostkuApp extends StatelessWidget {
  const KostkuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KostKu',
      debugShowCheckedModeBanner: false,
      theme: buildKostkuTheme(),
      // Bungkus agar tetap proporsional layaknya layar HP meski dibuka di Chrome/desktop
      builder: (context, child) {
        return ColoredBox(
          color: const Color(0xFFEFE5D8),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: ClipRect(child: child ?? const SizedBox.shrink()),
            ),
          ),
        );
      },
      home: const LandingScreen(),
    );
  }
}

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  // 0: Beranda, 1: Cari, 2: Info, 3: Akun
  int _navIndex = 0;

  KosInfo? _kos;
  List<KamarModel> _semuaKamar = const [];
  bool _memuat = true;
  String? _galat;

  // Filter & pencarian
  final TextEditingController _kataCtrl = TextEditingController();
  final FocusNode _kataFocus = FocusNode();
  String _kata = '';
  int _hargaMaks = 0;
  String _tipe = '';
  bool _termurah = false;

  // Auth state
  UserModel? _user;
  bool _showDashboard = false;
  bool _isRegisterMode = false;
  bool _authMemuat = false;
  bool _lihatPassword = false;
  String? _authGalat;
  final TextEditingController _namaCtrl = TextEditingController();
  final TextEditingController _noHpCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  String _roleRegister = 'calon_penghuni';

  // Data khusus user login (peringatan tagihan/tunggakan & pengajuan hunian)
  List<Map<String, dynamic>> _tagihanSaya = const [];
  List<Map<String, dynamic>> _pengajuanSaya = const [];

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  @override
  void dispose() {
    _kataCtrl.dispose();
    _kataFocus.dispose();
    _namaCtrl.dispose();
    _noHpCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _muatData() async {
    setState(() {
      _memuat = _kos == null;
      _galat = null;
    });
    try {
      final results = await Future.wait([
        KostkuApi.getKos(),
        KostkuApi.getKamarTersedia(),
      ]);
      if (!mounted) return;
      setState(() {
        _kos = results[0] as KosInfo;
        _semuaKamar = results[1] as List<KamarModel>;
        _memuat = false;
      });
      if (_user != null) {
        await _muatStatusUser();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _galat = pesanGalat(e);
        _memuat = false;
      });
    }
  }

  Future<void> _muatStatusUser() async {
    if (_user == null) return;
    try {
      final results = await Future.wait([
        KostkuApi.getMe(),
        KostkuApi.getTagihanSaya(),
        KostkuApi.getPengajuanSaya(),
      ]);
      if (!mounted) return;
      setState(() {
        _user = results[0] as UserModel;
        _tagihanSaya = results[1] as List<Map<String, dynamic>>;
        _pengajuanSaya = results[2] as List<Map<String, dynamic>>;
      });
    } catch (_) {}
  }

  List<Map<String, dynamic>> get _tagihanBelumBayar => _tagihanSaya.where(isTagihanBelumBayar).toList();

  Future<void> _bukaTagihanTunggakan() async {
    await showTagihanTunggakanSheet(
      context: context,
      tagihanList: _tagihanSaya,
      kos: _kos,
      onPaid: _muatStatusUser,
    );
    await _muatStatusUser();
  }

  List<String> get _daftarTipe {
    final s = <String>{};
    for (final k in _semuaKamar) {
      if (k.tipe.isNotEmpty) s.add(k.tipe);
    }
    return s.toList();
  }

  List<int> get _daftarHarga {
    final s = <int>{};
    for (final k in _semuaKamar) {
      if (k.harga > 0) s.add(k.harga);
    }
    final list = s.toList()..sort();
    return list;
  }

  int get _hargaTermurah => _daftarHarga.isEmpty ? 0 : _daftarHarga.first;

  bool get _terfilter => _kata.trim().isNotEmpty || _hargaMaks > 0 || _tipe.isNotEmpty || _termurah;

  List<KamarModel> get _hasilKamar {
    final q = _kata.trim().toLowerCase();
    var r = _semuaKamar.where((k) {
      if (_tipe.isNotEmpty && k.tipe != _tipe) return false;
      if (_hargaMaks > 0 && k.harga > _hargaMaks) return false;
      if (q.isNotEmpty) {
        final teks = [
          k.kode,
          k.tipe,
          k.deskripsi,
          'lantai ${k.lantai}',
          _kos?.alamat ?? '',
          ...k.fasilitas,
        ].join(' ').toLowerCase();
        if (!teks.contains(q)) return false;
      }
      return true;
    }).toList();
    if (_termurah) {
      r.sort((a, b) => a.harga.compareTo(b.harga));
    }
    return r;
  }

  void _resetFilter() {
    setState(() {
      _kata = '';
      _kataCtrl.clear();
      _hargaMaks = 0;
      _tipe = '';
      _termurah = false;
    });
  }

  void _toast(String msg, {bool error = false}) => showToast(context, msg, error: error);

  Future<void> _salinTeks(String label, String nilai) async {
    if (nilai.trim().isEmpty) {
      _toast('$label belum tersedia.', error: true);
      return;
    }
    await Clipboard.setData(ClipboardData(text: nilai));
    _toast('$label disalin: $nilai');
  }

  void _bukaTabCari({bool fokus = false}) {
    setState(() => _navIndex = 1);
    if (fokus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _kataFocus.requestFocus();
      });
    }
  }

  void _bukaAkun({bool daftar = false, String? role}) {
    setState(() {
      _isRegisterMode = daftar;
      if (role != null) _roleRegister = role;
      _authGalat = null;
      _navIndex = 3;
    });
  }

  // ==================== DETAIL KAMAR ====================
  Future<void> _bukaDetailKamar(KamarModel awal) async {
    KamarModel detail = awal;
    bool memuatDetail = true;
    bool started = false;
    int halamanFoto = 0;

    await showAppSheet(
      context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            if (!started) {
              started = true;
              KostkuApi.getKamarDetail(awal.id).then((d) {
                if (ctx.mounted) {
                  setModalState(() {
                    detail = d;
                    memuatDetail = false;
                  });
                }
              }).catchError((_) {
                if (ctx.mounted) setModalState(() => memuatDetail = false);
              });
            }

            final wa = (detail.kontakPengelola?['whatsapp'] ?? _kos?.whatsapp ?? '').toString();
            final telp = (detail.kontakPengelola?['telepon'] ?? _kos?.telepon ?? '').toString();
            final aturan = detail.aturanKost.isNotEmpty ? detail.aturanKost : (_kos?.aturan ?? const <String>[]);
            final sudahAjukan = _pengajuanSaya.any(
              (p) => (p['kamarId'] as num?)?.toInt() == detail.id && (p['status'] ?? '').toString() == 'menunggu',
            );
            final kamarTersedia = detail.status.toLowerCase() == 'tersedia' || detail.status.toLowerCase() == 'kosong';

            return AppSheet(
              header: SizedBox(
                height: 230,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: detail.foto.isEmpty
                          ? const NetImage('', iconSize: 48)
                          : PageView.builder(
                              itemCount: detail.foto.length,
                              onPageChanged: (i) => setModalState(() => halamanFoto = i),
                              itemBuilder: (_, i) => NetImage(KostkuApi.aset(detail.foto[i]), iconSize: 48),
                            ),
                    ),
                    if (detail.foto.length > 1)
                      Positioned(
                        bottom: 12,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(detail.foto.length, (i) {
                            final aktif = i == halamanFoto;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: aktif ? 18 : 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: aktif ? Colors.white : Colors.white54,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            );
                          }),
                        ),
                      ),
                  ],
                ),
              ),
              contentPadding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              footer: Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: (!kamarTersedia || sudahAjukan)
                          ? null
                          : () {
                              Navigator.pop(ctx);
                              _mulaiAjukanHunian(detail);
                            },
                      icon: Icon(
                        sudahAjukan ? Icons.hourglass_top_rounded : Icons.home_work_outlined,
                        size: 20,
                      ),
                      label: Text(
                        !kamarTersedia
                            ? 'Kamar Tidak Tersedia'
                            : sudahAjukan
                                ? 'Menunggu Persetujuan'
                                : 'Ajukan Hunian',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.outlined(
                    tooltip: 'Salin nomor telepon',
                    style: IconButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: kBrand,
                      side: const BorderSide(color: kBrand),
                    ),
                    onPressed: () => _salinTeks('No. telepon pengelola', telp),
                    icon: const Icon(Icons.call_outlined),
                  ),
                ],
              ),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kamar ${detail.kode}',
                            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: kInk),
                          ),
                          const SizedBox(height: 2),
                          Text(_kos?.nama ?? 'KostKu', style: const TextStyle(fontSize: 13.5, color: kMuted)),
                        ],
                      ),
                    ),
                    statusBadge(detail.status),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    PillTag(detail.tipe, icon: Icons.workspace_premium_outlined, bg: kBrand.withValues(alpha: 0.1), fg: kBrand),
                    PillTag('Lantai ${detail.lantai}', icon: Icons.layers_outlined),
                    if (detail.luas.isNotEmpty) PillTag(detail.luas, icon: Icons.straighten_rounded),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: kCream, borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      const Text('Harga sewa', style: TextStyle(fontSize: 13.5, color: kMuted)),
                      const Spacer(),
                      Text(
                        KostkuApi.rupiah(detail.harga),
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: kBrand),
                      ),
                      const Text(' /bulan', style: TextStyle(fontSize: 13, color: kMuted)),
                    ],
                  ),
                ),
                if (detail.deskripsi.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Deskripsi', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(detail.deskripsi, style: const TextStyle(fontSize: 14, color: kInk, height: 1.5)),
                ],
                if (detail.fasilitas.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Fasilitas', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: detail.fasilitas
                        .map((f) => PillTag(f, icon: Icons.check_circle_outline_rounded, fg: kBrandDark))
                        .toList(),
                  ),
                ],
                if (aturan.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Aturan Kos', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  ...aturan.map(
                    (a) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(Icons.rule_rounded, size: 16, color: kBrand),
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(a, style: const TextStyle(fontSize: 13.5, color: kInk, height: 1.4))),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                const Text('Kontak Pengelola', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                IconInfoRow(icon: Icons.person_outline_rounded, label: 'Pengelola', value: _kos?.namaPengelola ?? '-'),
                IconInfoRow(
                  icon: Icons.chat_outlined,
                  label: 'WhatsApp',
                  value: wa.isNotEmpty ? wa : telp,
                  trailing: (wa.isNotEmpty || telp.isNotEmpty)
                      ? IconButton(
                          tooltip: 'Salin WhatsApp',
                          onPressed: () => _salinTeks('No. WhatsApp pengelola', wa.isNotEmpty ? wa : telp),
                          icon: const Icon(Icons.copy_rounded, size: 18, color: kBrand),
                        )
                      : null,
                ),
                if ((_kos?.jamKunjung ?? '').isNotEmpty)
                  IconInfoRow(icon: Icons.schedule_rounded, label: 'Jam kunjung', value: _kos!.jamKunjung),
                if (memuatDetail)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: LinearProgressIndicator(minHeight: 2),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  // ==================== AJUKAN HUNIAN ====================
  Future<void> _mulaiAjukanHunian(KamarModel kamar) async {
    if (_user == null) {
      _bukaAkun(daftar: false);
      _toast('Silakan masuk atau daftar sebagai calon penghuni untuk mengajukan hunian.');
      return;
    }
    if (_user!.role == 'pengelola') {
      _toast('Akun pemilik/pengelola kos tidak dapat mengajukan hunian.', error: true);
      return;
    }
    if (_user!.role == 'penghuni') {
      _toast('Anda sudah berstatus penghuni aktif saat ini.', error: true);
      return;
    }

    DateTime tglMasuk = DateTime.now();
    final tglCtrl = TextEditingController(text: formatIsoDate(tglMasuk));
    final catatanCtrl = TextEditingController();
    bool mengirim = false;
    String? err;

    await showAppSheet(
      context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return AppSheet(
              title: 'Ajukan Hunian',
              subtitle: 'Kamar ${kamar.kode} · ${kamar.tipe} · ${KostkuApi.rupiah(kamar.harga)}/bln',
              footer: SheetActions(
                primaryLabel: mengirim ? 'Mengirim…' : 'Kirim Pengajuan',
                loading: mengirim,
                onPrimary: () async {
                  setModal(() {
                    mengirim = true;
                    err = null;
                  });
                  try {
                    await KostkuApi.createPengajuan(
                      kamarId: kamar.id,
                      tanggalMasuk: tglCtrl.text.trim(),
                      catatan: catatanCtrl.text.trim(),
                    );
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    if (!mounted) return;
                    _toast('Pengajuan hunian Kamar ${kamar.kode} berhasil dikirim. Menunggu persetujuan pemilik kos.');
                    await _muatStatusUser();
                  } catch (e) {
                    setModal(() {
                      mengirim = false;
                      err = pesanGalat(e);
                    });
                  }
                },
              ),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: kCream, borderRadius: BorderRadius.circular(16)),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline_rounded, color: kBrand, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Pengajuan Anda akan ditinjau oleh pemilik kos. Jika disetujui, status akun Anda akan otomatis berubah menjadi Penghuni.',
                          style: TextStyle(fontSize: 13, color: kInk, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: tglCtrl,
                  readOnly: true,
                  onTap: () async {
                    final picked = await pilihTanggal(ctx, awal: tglMasuk, judul: 'Rencana Tanggal Masuk');
                    if (picked != null) {
                      setModal(() {
                        tglMasuk = picked;
                        tglCtrl.text = formatIsoDate(picked);
                      });
                    }
                  },
                  decoration: formDecoration('Rencana Tanggal Masuk', icon: Icons.calendar_today_outlined),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: catatanCtrl,
                  maxLines: 3,
                  decoration: formDecoration(
                    'Catatan untuk Pemilik Kos (opsional)',
                    hint: 'Contoh: Ingin mulai menempati awal bulan depan',
                  ),
                ),
                if (err != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12)),
                    child: Text(err!, style: TextStyle(fontSize: 13, color: Colors.red.shade800)),
                  ),
                ],
              ],
            );
          },
        );
      },
    );
    tglCtrl.dispose();
    catatanCtrl.dispose();
  }

  // ==================== AUTENTIKASI ====================
  Future<void> _kirimAuth() async {
    FocusScope.of(context).unfocus();
    final email = _emailCtrl.text.trim();
    final password = _passCtrl.text;
    final nama = _namaCtrl.text.trim();
    if (email.isEmpty || password.isEmpty || (_isRegisterMode && nama.isEmpty)) {
      setState(() => _authGalat = 'Mohon lengkapi seluruh kolom wajib.');
      return;
    }
    if (!email.contains('@')) {
      setState(() => _authGalat = 'Format email tidak valid.');
      return;
    }
    setState(() {
      _authMemuat = true;
      _authGalat = null;
    });
    try {
      if (_isRegisterMode) {
        await KostkuApi.register(
          nama: nama,
          email: email,
          password: password,
          noHp: _noHpCtrl.text.trim(),
          role: _roleRegister,
        );
      }
      final (loggedUser, _) = await KostkuApi.login(email, password);
      UserModel verified = loggedUser;
      try {
        verified = await KostkuApi.getMe();
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _user = verified;
        _authMemuat = false;
        _passCtrl.clear();
        if (verified.role == 'pengelola' || verified.role == 'penghuni') {
          _showDashboard = true;
        }
      });
      await _muatStatusUser();
      _toast(
        _isRegisterMode
            ? 'Registrasi berhasil. Selamat datang, ${verified.nama}!'
            : 'Selamat datang kembali, ${verified.nama}!',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _authGalat = pesanGalat(e);
        _authMemuat = false;
      });
    }
  }

  void _keluar() {
    setState(() {
      _user = null;
      _showDashboard = false;
      _navIndex = 0;
      _tagihanSaya = const [];
      _pengajuanSaya = const [];
      KostkuApi.token = null;
    });
    _muatData();
    _toast('Anda telah keluar.');
  }

  Future<void> _konfirmasiKeluar() async {
    final ok = await konfirmasiDialog(
      context,
      judul: 'Keluar dari akun?',
      isi: 'Anda perlu masuk kembali untuk mengakses dashboard.',
      labelYa: 'Keluar',
      berbahaya: true,
      icon: Icons.logout_rounded,
    );
    if (ok) _keluar();
  }

  // ==================== BUILD ====================
  @override
  Widget build(BuildContext context) {
    if (_showDashboard && _user != null) {
      void kembali() {
        setState(() => _showDashboard = false);
        _muatData();
      }

      if (_user!.role == 'pengelola') {
        return PengelolaDashboardScreen(user: _user!, onLogout: _keluar, onBackToLanding: kembali);
      } else if (_user!.role == 'penghuni') {
        return PenghuniDashboardScreen(user: _user!, onLogout: _keluar, onBackToLanding: kembali);
      }
    }

    final butuhData = _navIndex != 3;
    final content = !butuhData
        ? _buildAkunTab()
        : _memuat
            ? const Center(child: CircularProgressIndicator())
            : _galat != null && _kos == null
                ? _buildErrorView()
                : _buildCurrentTab();

    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          if (_user != null && _tagihanBelumBayar.isNotEmpty)
            TagihanPeringatanBanner(
              tagihanAktif: _tagihanBelumBayar,
              onTap: _bukaTagihanTunggakan,
              margin: const EdgeInsets.fromLTRB(14, 10, 14, 4),
            ),
          Expanded(child: content),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (idx) {
          FocusScope.of(context).unfocus();
          setState(() => _navIndex = idx);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          const NavigationDestination(
            icon: Icon(Icons.search_rounded),
            selectedIcon: Icon(Icons.manage_search_rounded),
            label: 'Cari',
          ),
          const NavigationDestination(
            icon: Icon(Icons.info_outline_rounded),
            selectedIcon: Icon(Icons.info_rounded),
            label: 'Info',
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: _user != null ? 'Profil' : 'Akun',
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final judul = switch (_navIndex) {
      1 => 'Cari Kamar',
      2 => 'Info & Bantuan',
      3 => _user != null ? 'Profil Saya' : (_isRegisterMode ? 'Daftar Akun' : 'Masuk'),
      _ => 'KostKu',
    };
    return AppBar(
      toolbarHeight: 64,
      titleSpacing: 16,
      title: Row(
        children: [
          kostkuLogo(),
          const SizedBox(width: 10),
          Text(
            judul,
            style: TextStyle(
              color: _navIndex == 0 ? kBrand : kInk,
              fontWeight: FontWeight.w900,
              fontSize: 20,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
      actions: [
        if (_user != null) ...[
          if (_user!.role == 'pengelola' || _user!.role == 'penghuni')
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
                onPressed: () => setState(() => _showDashboard = true),
                icon: const Icon(Icons.dashboard_outlined, size: 18),
                label: const Text('Dashboard'),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => setState(() => _navIndex = 3),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: kBrand,
                child: Text(
                  _user!.nama.isNotEmpty ? _user!.nama[0].toUpperCase() : 'U',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
        ] else if (_navIndex != 3)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              onPressed: () => _bukaAkun(),
              child: const Text('Masuk'),
            ),
          ),
      ],
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(color: kBrand.withValues(alpha: 0.08), shape: BoxShape.circle),
              child: const Icon(Icons.cloud_off_rounded, size: 40, color: kBrand),
            ),
            const SizedBox(height: 16),
            const Text(
              'Gagal memuat data kos',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: kInk),
            ),
            const SizedBox(height: 6),
            Text(
              '$_galat',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: kMuted, height: 1.4),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _muatData,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentTab() {
    switch (_navIndex) {
      case 1:
        return _buildCariKosTab();
      case 2:
        return _buildInfoTab();
      default:
        return _buildBerandaTab();
    }
  }

  // ==================== TAB 0: BERANDA ====================
  Widget _buildBerandaTab() {
    final kos = _kos!;
    final hasil = _hasilKamar;
    return RefreshIndicator(
      onRefresh: _muatData,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          GradientBanner(
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 16, color: Colors.white70),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        kos.alamat.isNotEmpty ? kos.alamat : kos.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Temukan Kos Nyaman',
                  style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, height: 1.15),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_semuaKamar.length} kamar siap huni di ${kos.nama}',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(height: 16),
                // Search bar palsu -> membuka tab Cari
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _bukaTabCari(fokus: true),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      child: Row(
                        children: [
                          const Icon(Icons.search_rounded, color: kBrand),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _kata.isNotEmpty ? _kata : 'Cari fasilitas, tipe, lantai…',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 14.5, color: _kata.isNotEmpty ? kInk : Colors.black45),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(10)),
                            child: const Icon(Icons.tune_rounded, size: 18, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _heroStat(Icons.meeting_room_outlined, '${_semuaKamar.length}', 'Tersedia'),
                    const SizedBox(width: 8),
                    _heroStat(
                      Icons.sell_outlined,
                      _hargaTermurah > 0 ? _ringkasRupiah(_hargaTermurah) : '-',
                      'Mulai /bln',
                    ),
                    const SizedBox(width: 8),
                    _heroStat(Icons.schedule_rounded, kos.jamKunjung.isNotEmpty ? kos.jamKunjung : '-', 'Jam kunjung'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_daftarTipe.isNotEmpty)
            FilterChipBar<String>(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              options: [('', 'Semua'), ..._daftarTipe.map((t) => (t, t))],
              selected: _tipe,
              onSelected: (v) => setState(() => _tipe = v),
            ),
          SectionHeader(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
            title: _terfilter ? 'Hasil Pencarian' : 'Kamar Tersedia',
            subtitle: '${hasil.length} kamar ditemukan',
            trailing: TextButton(
              onPressed: () => _bukaTabCari(),
              child: const Text('Lihat semua'),
            ),
          ),
          if (hasil.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildEmptyKamar(),
            )
          else
            ...hasil.map(
              (k) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: _buildKamarCardBesar(k),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: _buildCaraKerjaSection(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: _buildCtaCard(kos),
          ),
        ],
      ),
    );
  }

  String _ringkasRupiah(int n) {
    if (n >= 1000000) {
      final jt = n / 1000000;
      return 'Rp ${jt.toStringAsFixed(jt == jt.roundToDouble() ? 0 : 1).replaceAll('.', ',')}jt';
    }
    if (n >= 1000) return 'Rp ${(n / 1000).round()}rb';
    return KostkuApi.rupiah(n);
  }

  Widget _heroStat(IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: Colors.white),
            const SizedBox(height: 6),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w800),
            ),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
          ],
        ),
      ),
    );
  }

  // ==================== TAB 1: CARI ====================
  Widget _buildCariKosTab() {
    final hasil = _hasilKamar;
    final hargaItems = <DropdownMenuItem<int>>[
      const DropdownMenuItem(value: 0, child: Text('Semua harga')),
      ..._daftarHarga.map((h) => DropdownMenuItem(value: h, child: Text('≤ ${KostkuApi.rupiah(h)}'))),
    ];
    final tipeItems = <DropdownMenuItem<String>>[
      const DropdownMenuItem(value: '', child: Text('Semua tipe')),
      ..._daftarTipe.map((t) => DropdownMenuItem(value: t, child: Text(t))),
    ];

    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            children: [
              TextField(
                controller: _kataCtrl,
                focusNode: _kataFocus,
                textInputAction: TextInputAction.search,
                onChanged: (v) => setState(() => _kata = v),
                onSubmitted: (_) => FocusScope.of(context).unfocus(),
                decoration: InputDecoration(
                  hintText: 'Cari fasilitas, tipe, lantai…',
                  prefixIcon: const Icon(Icons.search_rounded, color: kBrand),
                  fillColor: kCream.withValues(alpha: 0.6),
                  suffixIcon: _kata.isNotEmpty
                      ? IconButton(
                          tooltip: 'Hapus',
                          onPressed: () => setState(() {
                            _kata = '';
                            _kataCtrl.clear();
                          }),
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      key: ValueKey('harga-$_hargaMaks'),
                      initialValue: _daftarHarga.contains(_hargaMaks) ? _hargaMaks : 0,
                      isExpanded: true,
                      decoration: formDecoration('Harga maks.', icon: Icons.sell_outlined),
                      items: hargaItems,
                      onChanged: (v) => setState(() => _hargaMaks = v ?? 0),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      key: ValueKey('tipe-$_tipe'),
                      initialValue: _daftarTipe.contains(_tipe) ? _tipe : '',
                      isExpanded: true,
                      decoration: formDecoration('Tipe', icon: Icons.category_outlined),
                      items: tipeItems,
                      onChanged: (v) => setState(() => _tipe = v ?? ''),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${hasil.length} kamar ditemukan',
                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                ),
              ),
              FilterChip(
                label: const Text('Termurah'),
                avatar: Icon(Icons.swap_vert_rounded, size: 18, color: _termurah ? Colors.white : kBrand),
                selected: _termurah,
                showCheckmark: false,
                selectedColor: kBrand,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: _termurah ? Colors.white : kInk,
                ),
                shape: StadiumBorder(side: BorderSide(color: _termurah ? kBrand : kBrand.withValues(alpha: 0.25))),
                onSelected: (v) => setState(() => _termurah = v),
              ),
              if (_terfilter)
                TextButton(onPressed: _resetFilter, child: const Text('Reset')),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _muatData,
            child: hasil.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(16),
                    children: [_buildEmptyKamar()],
                  )
                : ListView.separated(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                    itemCount: hasil.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _buildKamarTile(hasil[i]),
                  ),
          ),
        ),
      ],
    );
  }

  // ==================== TAB 2: INFO & BANTUAN ====================
  Widget _buildInfoTab() {
    final kos = _kos!;
    final wa = kos.whatsapp.isNotEmpty ? kos.whatsapp : kos.telepon;
    return RefreshIndicator(
      onRefresh: _muatData,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          AppCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    kostkuLogo(size: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(kos.nama, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 2),
                          Text(kos.alamat, style: const TextStyle(fontSize: 13.5, color: kMuted, height: 1.3)),
                        ],
                      ),
                    ),
                  ],
                ),
                if (kos.deskripsi.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(kos.deskripsi, style: const TextStyle(fontSize: 14, height: 1.45)),
                ],
                const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider()),
                IconInfoRow(icon: Icons.person_outline_rounded, label: 'Pengelola', value: kos.namaPengelola),
                IconInfoRow(icon: Icons.chat_outlined, label: 'WhatsApp / Telepon', value: wa),
                IconInfoRow(icon: Icons.schedule_rounded, label: 'Jam kunjung', value: kos.jamKunjung),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _salinTeks('No. WhatsApp', wa),
                        icon: const Icon(Icons.chat_outlined, size: 20),
                        label: const Text('Salin WA'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _salinTeks('No. telepon', kos.telepon),
                        icon: const Icon(Icons.call_outlined, size: 20),
                        label: const Text('Salin Telepon'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildCaraKerjaSection(),
          if (kos.aturan.isNotEmpty) ...[
            const SizedBox(height: 20),
            const SectionHeader(title: 'Aturan & Tata Tertib'),
            const SizedBox(height: 10),
            AppCard(
              child: Column(
                children: [
                  for (int i = 0; i < kos.aturan.length; i++)
                    Padding(
                      padding: EdgeInsets.only(bottom: i == kos.aturan.length - 1 ? 0 : 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: kBrand.withValues(alpha: 0.1), shape: BoxShape.circle),
                            child: Text('${i + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: kBrand)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(kos.aturan[i], style: const TextStyle(fontSize: 14, height: 1.4))),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          _buildCtaCard(kos),
        ],
      ),
    );
  }

  // ==================== TAB 3: AKUN ====================
  Widget _buildAkunTab() {
    if (_user != null) return _buildProfil(_user!);

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      children: [
        Center(child: kostkuLogo(size: 64)),
        const SizedBox(height: 14),
        Text(
          _isRegisterMode ? 'Buat Akun Baru' : 'Selamat Datang 👋',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: kInk),
        ),
        const SizedBox(height: 4),
        Text(
          _isRegisterMode
              ? 'Daftar sebagai calon penghuni atau pemilik kos.'
              : 'Masuk untuk mengelola tagihan, pembayaran & laporan.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: kMuted),
        ),
        const SizedBox(height: 20),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('Masuk'), icon: Icon(Icons.login_rounded, size: 18)),
            ButtonSegment(value: true, label: Text('Daftar'), icon: Icon(Icons.person_add_alt_rounded, size: 18)),
          ],
          selected: {_isRegisterMode},
          onSelectionChanged: (s) => setState(() {
            _isRegisterMode = s.first;
            _authGalat = null;
          }),
        ),
        const SizedBox(height: 18),
        AppCard(
          padding: const EdgeInsets.all(18),
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_isRegisterMode) ...[
                  TextField(
                    controller: _namaCtrl,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                    decoration: formDecoration('Nama lengkap', icon: Icons.badge_outlined),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _noHpCtrl,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.telephoneNumber],
                    decoration: formDecoration('No. HP (opsional)', icon: Icons.phone_outlined),
                  ),
                  const SizedBox(height: 14),
                  const Text('Daftar sebagai', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: kMuted)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _roleOption('calon_penghuni', Icons.person_outline_rounded, 'Calon Penghuni', 'Pencari kamar kos'),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _roleOption('pengelola', Icons.home_work_outlined, 'Pemilik Kos', 'Pemilik / pengelola kos'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  decoration: formDecoration('Email', icon: Icons.mail_outline_rounded),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passCtrl,
                  obscureText: !_lihatPassword,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onSubmitted: (_) => _authMemuat ? null : _kirimAuth(),
                  decoration: formDecoration(
                    'Password',
                    icon: Icons.lock_outline_rounded,
                    suffix: IconButton(
                      tooltip: _lihatPassword ? 'Sembunyikan' : 'Tampilkan',
                      onPressed: () => setState(() => _lihatPassword = !_lihatPassword),
                      icon: Icon(_lihatPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                    ),
                  ),
                ),
                if (_authGalat != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade100),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.error_outline_rounded, size: 20, color: Colors.red.shade700),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(_authGalat!, style: TextStyle(fontSize: 13.5, color: Colors.red.shade800)),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  onPressed: _authMemuat ? null : _kirimAuth,
                  child: _authMemuat
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                        )
                      : Text(_isRegisterMode ? 'Daftar Sekarang' : 'Masuk'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: TextButton(
            onPressed: () => setState(() {
              _isRegisterMode = !_isRegisterMode;
              _authGalat = null;
            }),
            child: Text(_isRegisterMode ? 'Sudah punya akun? Masuk' : 'Belum punya akun? Daftar'),
          ),
        ),
      ],
    );
  }

  Widget _roleOption(String value, IconData icon, String title, String sub) {
    final aktif = _roleRegister == value;
    return Material(
      color: aktif ? kBrand.withValues(alpha: 0.08) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: aktif ? kBrand : Colors.grey.shade300, width: aktif ? 1.6 : 1),
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        onTap: () => setState(() => _roleRegister = value),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: aktif ? kBrand : kMuted),
                  const Spacer(),
                  Icon(
                    aktif ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                    size: 20,
                    color: aktif ? kBrand : Colors.black26,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(title, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: aktif ? kBrand : kInk)),
              Text(sub, style: const TextStyle(fontSize: 12, color: kMuted)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfil(UserModel u) {
    final punyaDashboard = u.role == 'pengelola' || u.role == 'penghuni';
    return RefreshIndicator(
      onRefresh: _muatStatusUser,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          GradientBanner(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Text(
                    u.nama.isNotEmpty ? u.nama[0].toUpperCase() : 'U',
                    style: const TextStyle(color: kBrand, fontSize: 24, fontWeight: FontWeight.w900),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(u.nama, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(u.email, style: const TextStyle(color: Colors.white70, fontSize: 13.5)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(999)),
                        child: Text(
                          labelStatus(u.role),
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              children: [
                IconInfoRow(icon: Icons.mail_outline_rounded, label: 'Email', value: u.email),
                IconInfoRow(icon: Icons.phone_outlined, label: 'No. HP', value: u.noHp.isNotEmpty ? u.noHp : '-'),
              ],
            ),
          ),
          if (_tagihanSaya.isNotEmpty) ...[
            const SizedBox(height: 14),
            AppCard(
              onTap: _bukaTagihanTunggakan,
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: (_tagihanBelumBayar.isNotEmpty ? kDanger : kBrand).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.receipt_long_outlined,
                      color: _tagihanBelumBayar.isNotEmpty ? kDanger : kBrand,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Tagihan & Tunggakan Saya', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                        Text(
                          _tagihanBelumBayar.isNotEmpty
                              ? '${_tagihanBelumBayar.length} tagihan belum dibayar · Ketuk untuk bayar'
                              : '${_tagihanSaya.length} riwayat tagihan',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: _tagihanBelumBayar.isNotEmpty ? kDanger : kMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Colors.black26),
                ],
              ),
            ),
          ],
          if (_pengajuanSaya.isNotEmpty) ...[
            const SizedBox(height: 18),
            const SectionHeader(
              title: 'Pengajuan Hunian Saya',
              subtitle: 'Status permintaan kamar yang pernah Anda ajukan',
            ),
            const SizedBox(height: 10),
            ..._pengajuanSaya.map((p) {
              final k = p['kamar'] is Map ? p['kamar'] as Map : const {};
              final st = (p['status'] ?? 'menunggu').toString();
              final catatanPengelola = (p['catatanPengelola'] ?? '').toString();
              return AppCard(
                margin: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Kamar ${k['kode'] ?? p['kamarId']} · ${k['tipe'] ?? ''}',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                          ),
                        ),
                        statusBadge(st),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Rencana masuk: ${KostkuApi.formatTanggal(p['tanggalMasuk']?.toString())}',
                      style: const TextStyle(fontSize: 12.5, color: kMuted),
                    ),
                    if (catatanPengelola.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: kCream, borderRadius: BorderRadius.circular(10)),
                        child: Text(catatanPengelola, style: const TextStyle(fontSize: 12.5, color: kInk)),
                      ),
                    ],
                  ],
                ),
              );
            }),
          ],
          const SizedBox(height: 16),
          if (punyaDashboard) ...[
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: () => setState(() => _showDashboard = true),
              icon: const Icon(Icons.dashboard_outlined),
              label: Text(u.role == 'pengelola' ? 'Buka Dashboard Pengelola' : 'Buka Dashboard Penghuni'),
            ),
            const SizedBox(height: 10),
          ],
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: kDanger,
              side: BorderSide(color: Colors.red.shade200),
            ),
            onPressed: _konfirmasiKeluar,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  // ==================== KOMPONEN ====================
  Widget _buildEmptyKamar() {
    return EmptyState(
      icon: Icons.search_off_rounded,
      title: _semuaKamar.isEmpty ? 'Belum ada kamar kosong' : 'Tidak ada kamar yang cocok',
      message: _semuaKamar.isEmpty
          ? 'Semua kamar sedang terisi. Silakan hubungi pengelola untuk info terbaru.'
          : 'Coba ubah kata kunci atau filter pencarian Anda.',
      actionLabel: _terfilter ? 'Reset filter' : null,
      onAction: _terfilter ? _resetFilter : null,
    );
  }

  // Kartu kamar besar untuk Beranda
  Widget _buildKamarCardBesar(KamarModel k) {
    final shownFasilitas = k.fasilitas.take(3).toList();
    final sisa = k.fasilitas.length - shownFasilitas.length;

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => _bukaDetailKamar(k),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 170,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                NetImage(k.foto.isNotEmpty ? KostkuApi.aset(k.foto.first) : '', iconSize: 44),
                Positioned(
                  top: 10,
                  left: 10,
                  child: PillTag(k.tipe, bg: Colors.white, fg: kBrand, icon: Icons.workspace_premium_outlined),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: PillTag(labelStatus(k.status), bg: kSuccess, fg: Colors.white),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Kamar ${k.kode}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 2),
                          Text(
                            'Lantai ${k.lantai}${k.luas.isNotEmpty ? ' · ${k.luas}' : ''}',
                            style: const TextStyle(fontSize: 13, color: kMuted),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          KostkuApi.rupiah(k.harga),
                          style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900, color: kBrand),
                        ),
                        const Text('per bulan', style: TextStyle(fontSize: 12, color: kMuted)),
                      ],
                    ),
                  ],
                ),
                if (shownFasilitas.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      ...shownFasilitas.map((f) => PillTag(f)),
                      if (sisa > 0) PillTag('+$sisa lainnya', fg: kMuted),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // List tile horizontal ringkas untuk tab Cari
  Widget _buildKamarTile(KamarModel k) {
    return AppCard(
      padding: const EdgeInsets.all(10),
      onTap: () => _bukaDetailKamar(k),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 96,
              height: 96,
              child: NetImage(k.foto.isNotEmpty ? KostkuApi.aset(k.foto.first) : ''),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Kamar ${k.kode}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
                      ),
                    ),
                    PillTag(k.tipe, bg: kBrand.withValues(alpha: 0.1), fg: kBrand),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'Lantai ${k.lantai}${k.luas.isNotEmpty ? ' · ${k.luas}' : ''}',
                  style: const TextStyle(fontSize: 13, color: kMuted),
                ),
                const SizedBox(height: 3),
                Text(
                  k.fasilitas.join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, color: kMuted),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      KostkuApi.rupiah(k.harga),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: kBrand),
                    ),
                    const Text(' /bln', style: TextStyle(fontSize: 12, color: kMuted)),
                    const Spacer(),
                    const Icon(Icons.chevron_right_rounded, color: Colors.black26),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCaraKerjaSection() {
    const langkah = [
      (Icons.search_rounded, 'Cari Kos', 'Pilih kamar sesuai fasilitas & anggaran.'),
      (Icons.chat_outlined, 'Survei & Kontak', 'Hubungi pengelola via WhatsApp/telepon.'),
      (Icons.vpn_key_outlined, 'Bayar & Huni', 'Daftar akun, bayar tagihan, mulai huni.'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Cara Kerja', subtitle: 'Tiga langkah mudah untuk mulai ngekos'),
        const SizedBox(height: 10),
        for (int i = 0; i < langkah.length; i++)
          AppCard(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(color: kBrand.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
                  child: Icon(langkah[i].$1, color: kBrand),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${i + 1}. ${langkah[i].$2}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text(langkah[i].$3, style: const TextStyle(fontSize: 13, color: kMuted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildCtaCard(KosInfo kos) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: kBrandDark,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.home_work_outlined, color: Colors.white, size: 30),
          const SizedBox(height: 10),
          const Text(
            'Daftarkan Kos Anda',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          const Text(
            'Kelola kamar, penghuni, tagihan & laporan kerusakan dalam satu aplikasi.',
            style: TextStyle(color: Colors.white70, fontSize: 13.5, height: 1.4),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: _user != null ? () => setState(() => _navIndex = 3) : () => _bukaAkun(daftar: true, role: 'pengelola'),
            child: Text(_user != null ? 'Lihat Profil' : 'Mulai Sekarang'),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: Colors.white24, height: 1),
          ),
          Text(
            '${kos.nama} · ${kos.alamat}',
            style: const TextStyle(color: Colors.white60, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
