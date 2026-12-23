import 'package:flutter/material.dart';
import 'api.dart';
import 'ui_widgets.dart';

class PengelolaDashboardScreen extends StatefulWidget {
  final UserModel user;
  final VoidCallback onLogout;
  final VoidCallback onBackToLanding;

  const PengelolaDashboardScreen({
    super.key,
    required this.user,
    required this.onLogout,
    required this.onBackToLanding,
  });

  @override
  State<PengelolaDashboardScreen> createState() => _PengelolaDashboardScreenState();
}

class _PengelolaDashboardScreenState extends State<PengelolaDashboardScreen> {
  // 0:Ringkasan, 1:Kamar, 2:Sewa, 3:Tagihan, 4:Pembayaran, 5:Tiket, 6:Info Kos, 7:Lainnya
  int _tab = 0;
  int _prevTab = 0;
  int _unreadNotif = 0;

  DasborModel? _dasbor;
  bool _memuatDasbor = true;

  // 1. Kamar
  List<KamarModel> _kamarList = const [];
  bool _memuatKamar = false;
  String _filterKamarStatus = '';

  // 2. Sewa, Pengajuan & Penghuni
  int _subSewa = 0; // 0: Pengajuan Hunian, 1: Kontrak Sewa, 2: Akun Penghuni
  String _filterPengajuanStatus = 'menunggu';
  String _filterSewaStatus = 'aktif';
  List<Map<String, dynamic>> _pengajuanList = const [];
  List<Map<String, dynamic>> _sewaList = const [];
  List<Map<String, dynamic>> _penghuniList = const [];
  bool _memuatSewa = false;

  // Tagihan pribadi (jika akun juga punya tagihan belum bayar)
  List<Map<String, dynamic>> _tagihanPribadi = const [];
  KosInfo? _kosInfo;

  // 3. Tagihan & Penunggak
  int _subTagihan = 0; // 0: Semua Tagihan, 1: Penunggak
  String _filterTagihanStatus = '';
  late final TextEditingController _periodeCtrl;
  bool _terbitkanMemuat = false;
  List<Map<String, dynamic>> _tagihanList = const [];
  List<Map<String, dynamic>> _penunggakList = const [];
  bool _memuatTagihan = false;

  // 4. Pembayaran
  String _filterBayarStatus = 'menunggu';
  List<Map<String, dynamic>> _pembayaranList = const [];
  bool _memuatBayar = false;

  // 5. Tiket
  String _filterTiketStatus = '';
  String _filterTiketKategori = '';
  List<Map<String, dynamic>> _tiketList = const [];
  bool _memuatTiket = false;

  // 6. Info Kos
  bool _memuatKos = false;
  bool _simpanKosMemuat = false;
  final TextEditingController _kosNamaCtrl = TextEditingController();
  final TextEditingController _kosPengelolaCtrl = TextEditingController();
  final TextEditingController _kosWaCtrl = TextEditingController();
  final TextEditingController _kosTelpCtrl = TextEditingController();
  final TextEditingController _kosJamCtrl = TextEditingController();
  final TextEditingController _kosTempoCtrl = TextEditingController(text: '10');
  final TextEditingController _kosAlamatCtrl = TextEditingController();
  final TextEditingController _kosDeskripsiCtrl = TextEditingController();
  final TextEditingController _kosBankCtrl = TextEditingController();
  final TextEditingController _kosNorekCtrl = TextEditingController();
  final TextEditingController _kosAtasNamaCtrl = TextEditingController();
  final TextEditingController _kosAturanCtrl = TextEditingController();

  static String _defaultPeriode() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _periodeCtrl = TextEditingController(text: _defaultPeriode());
    _muatRingkasan();
  }

  @override
  void dispose() {
    _periodeCtrl.dispose();
    _kosNamaCtrl.dispose();
    _kosPengelolaCtrl.dispose();
    _kosWaCtrl.dispose();
    _kosTelpCtrl.dispose();
    _kosJamCtrl.dispose();
    _kosTempoCtrl.dispose();
    _kosAlamatCtrl.dispose();
    _kosDeskripsiCtrl.dispose();
    _kosBankCtrl.dispose();
    _kosNorekCtrl.dispose();
    _kosAtasNamaCtrl.dispose();
    _kosAturanCtrl.dispose();
    super.dispose();
  }

  void _geserPeriode(int deltaBulan) {
    final parts = _periodeCtrl.text.trim().split('-');
    DateTime base = DateTime.now();
    if (parts.length == 2) {
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      if (y != null && m != null && m >= 1 && m <= 12) {
        base = DateTime(y, m);
      }
    }
    final next = DateTime(base.year, base.month + deltaBulan);
    _periodeCtrl.text = '${next.year}-${next.month.toString().padLeft(2, '0')}';
  }

  void _pilihTab(int index, {int? fromTab}) {
    setState(() {
      if (index == 2 || index == 5 || index == 6) {
        _prevTab = fromTab ?? (_tab == 0 || _tab == 7 ? _tab : 7);
      }
      _tab = index;
    });
    switch (index) {
      case 0:
        _muatRingkasan();
        break;
      case 1:
        _muatKamar();
        break;
      case 2:
        _muatSewa();
        break;
      case 3:
        _muatTagihan();
        break;
      case 4:
        _muatPembayaran();
        break;
      case 5:
        _muatTiket();
        break;
      case 6:
        _muatInfoKos();
        break;
      case 7:
        _muatRingkasan();
        break;
    }
  }

  int get _navIndex {
    return switch (_tab) {
      0 => 0,
      1 => 1,
      3 => 2,
      4 => 3,
      _ => 4,
    };
  }

  Future<void> _muatNotifCount() async {
    try {
      final n = await KostkuApi.getNotifikasiBelumDibaca();
      if (mounted) setState(() => _unreadNotif = n);
    } catch (_) {}
  }

  Future<void> _muatRingkasan() async {
    if (_dasbor == null) setState(() => _memuatDasbor = true);
    try {
      final res = await Future.wait([
        KostkuApi.getDasbor(),
        KostkuApi.getNotifikasiBelumDibaca(),
        KostkuApi.getTagihanSaya(),
        KostkuApi.getKos(),
      ]);
      if (!mounted) return;
      setState(() {
        _dasbor = res[0] as DasborModel;
        _unreadNotif = res[1] as int;
        _tagihanPribadi = res[2] as List<Map<String, dynamic>>;
        _kosInfo = res[3] as KosInfo;
        _memuatDasbor = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _memuatDasbor = false);
      showToast(context, pesanGalat(e), error: true);
    }
  }

  Future<void> _muatKamar() async {
    setState(() => _memuatKamar = true);
    try {
      final list = await KostkuApi.getSemuaKamar(
        _filterKamarStatus.isEmpty ? null : _filterKamarStatus,
      );
      if (!mounted) return;
      setState(() {
        _kamarList = list;
        _memuatKamar = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _memuatKamar = false);
      showToast(context, pesanGalat(e), error: true);
    }
  }

  Future<void> _muatSewa() async {
    setState(() => _memuatSewa = true);
    try {
      final res = await Future.wait([
        KostkuApi.getPengajuan(status: _filterPengajuanStatus.isEmpty ? null : _filterPengajuanStatus),
        KostkuApi.getSewa(_filterSewaStatus.isEmpty ? null : _filterSewaStatus),
        KostkuApi.getPenghuni(),
      ]);
      if (!mounted) return;
      setState(() {
        _pengajuanList = res[0];
        _sewaList = res[1];
        _penghuniList = res[2];
        _memuatSewa = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _memuatSewa = false);
      showToast(context, pesanGalat(e), error: true);
    }
  }

  Future<void> _muatTagihan() async {
    setState(() => _memuatTagihan = true);
    try {
      final res = await Future.wait([
        KostkuApi.getTagihan(status: _filterTagihanStatus.isEmpty ? null : _filterTagihanStatus),
        KostkuApi.getPenunggak(),
      ]);
      if (!mounted) return;
      setState(() {
        _tagihanList = res[0];
        _penunggakList = res[1];
        _memuatTagihan = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _memuatTagihan = false);
      showToast(context, pesanGalat(e), error: true);
    }
  }

  Future<void> _muatPembayaran() async {
    setState(() => _memuatBayar = true);
    try {
      final list = await KostkuApi.getPembayaran(
        _filterBayarStatus.isEmpty ? null : _filterBayarStatus,
      );
      if (!mounted) return;
      setState(() {
        _pembayaranList = list;
        _memuatBayar = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _memuatBayar = false);
      showToast(context, pesanGalat(e), error: true);
    }
  }

  Future<void> _muatTiket() async {
    setState(() => _memuatTiket = true);
    try {
      final list = await KostkuApi.getTiket(
        status: _filterTiketStatus.isEmpty ? null : _filterTiketStatus,
        kategori: _filterTiketKategori.isEmpty ? null : _filterTiketKategori,
      );
      if (!mounted) return;
      setState(() {
        _tiketList = list;
        _memuatTiket = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _memuatTiket = false);
      showToast(context, pesanGalat(e), error: true);
    }
  }

  Future<void> _muatInfoKos() async {
    setState(() => _memuatKos = true);
    try {
      final k = await KostkuApi.getKos();
      if (!mounted) return;
      setState(() {
        _kosNamaCtrl.text = k.nama;
        _kosPengelolaCtrl.text = k.namaPengelola;
        _kosWaCtrl.text = k.kontakWhatsApp;
        _kosTelpCtrl.text = k.telepon;
        _kosJamCtrl.text = k.jamKunjung;
        _kosTempoCtrl.text = k.tanggalJatuhTempo.toString();
        _kosAlamatCtrl.text = k.alamat;
        _kosDeskripsiCtrl.text = k.deskripsi;
        _kosBankCtrl.text = k.bank;
        _kosNorekCtrl.text = k.nomorRekening;
        _kosAtasNamaCtrl.text = k.atasNama;
        _kosAturanCtrl.text = k.aturan.join('\n');
        _memuatKos = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _memuatKos = false);
      showToast(context, pesanGalat(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubPage = _tab == 2 || _tab == 5 || _tab == 6;
    final header = switch (_tab) {
      1 => ('Kelola Kamar', '${_kamarList.length} kamar ditampilkan'),
      2 => ('Penghuni & Sewa', '${_sewaList.length} kontrak · ${_penghuniList.length} akun'),
      3 => ('Tagihan & Penunggak', '${_penunggakList.length} penunggak'),
      4 => ('Verifikasi Bayar', '${_pembayaranList.length} data'),
      5 => ('Tiket Kerusakan', '${_tiketList.length} laporan'),
      6 => ('Pengaturan Kos', 'Profil, rekening & aturan'),
      7 => ('Menu Pengelola', 'Fitur pengelolaan lainnya'),
      _ => ('Panel Pengelola', widget.user.nama),
    };

    final pendingBayar = _dasbor?.menungguVerifikasi ?? 0;
    final pendingPengajuan = _dasbor?.pengajuanMenunggu ?? 0;
    final pendingTiket = (_dasbor?.tiketPending ?? 0) + (_dasbor?.tiketDiproses ?? 0);
    final pendingLainnya = pendingTiket + pendingPengajuan;
    final tagihanPribadiAktif = _tagihanPribadi.where(isTagihanBelumBayar).toList();

    Widget? fab;
    if (_tab == 1) {
      fab = FloatingActionButton.extended(
        onPressed: () => _bukaFormKamar(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Kamar'),
      );
    } else if (_tab == 2) {
      fab = FloatingActionButton.extended(
        onPressed: _bukaModalTempatkanSewa,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Tempatkan'),
      );
    }

    return Scaffold(
      appBar: buildDashboardAppBar(
        context: context,
        title: header.$1,
        subtitle: header.$2,
        user: widget.user,
        unreadCount: _unreadNotif,
        onOpenNotif: () => showNotifikasiSheet(context: context, onChanged: _muatNotifCount),
        onLogout: widget.onLogout,
        onBackToLanding: widget.onBackToLanding,
        onBack: isSubPage ? () => _pilihTab(_prevTab) : null,
      ),
      body: Column(
        children: [
          if (tagihanPribadiAktif.isNotEmpty)
            TagihanPeringatanBanner(
              tagihanAktif: tagihanPribadiAktif,
              margin: const EdgeInsets.fromLTRB(14, 10, 14, 4),
              onTap: () => showTagihanTunggakanSheet(
                context: context,
                tagihanList: _tagihanPribadi,
                kos: _kosInfo,
                onPaid: _muatRingkasan,
              ),
            ),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: fab,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (idx) {
          switch (idx) {
            case 0:
              _pilihTab(0);
              break;
            case 1:
              _pilihTab(1);
              break;
            case 2:
              _pilihTab(3);
              break;
            case 3:
              _pilihTab(4);
              break;
            case 4:
              _pilihTab(7);
              break;
          }
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Ringkasan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.bed_outlined),
            selectedIcon: Icon(Icons.bed_rounded),
            label: 'Kamar',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Tagihan',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingBayar > 0,
              backgroundColor: kAccent,
              label: Text('$pendingBayar'),
              child: const Icon(Icons.payments_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingBayar > 0,
              backgroundColor: kAccent,
              label: Text('$pendingBayar'),
              child: const Icon(Icons.payments_rounded),
            ),
            label: 'Bayar',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingLainnya > 0,
              backgroundColor: kBrand,
              label: Text('$pendingLainnya'),
              child: const Icon(Icons.grid_view_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingLainnya > 0,
              backgroundColor: kBrand,
              label: Text('$pendingLainnya'),
              child: const Icon(Icons.grid_view_rounded),
            ),
            label: 'Lainnya',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_tab) {
      case 1:
        return _buildKamarTab();
      case 2:
        return _buildSewaTab();
      case 3:
        return _buildTagihanTab();
      case 4:
        return _buildPembayaranTab();
      case 5:
        return _buildTiketTab();
      case 6:
        return _buildInfoKosTab();
      case 7:
        return _buildLainnyaTab();
      default:
        return _buildRingkasanTab();
    }
  }

  // ==================== 0. RINGKASAN ====================
  Widget _buildRingkasanTab() {
    if (_memuatDasbor && _dasbor == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final d = _dasbor;
    return RefreshIndicator(
      onRefresh: _muatRingkasan,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          GradientBanner(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, ${widget.user.nama} 👋',
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Pantau okupansi kamar, pemasukan, penunggak, dan laporan kerusakan hari ini.',
                  style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.35),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (d != null) ...[
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.2,
              children: [
                MetricCard(
                  icon: Icons.bed_outlined,
                  label: 'Okupansi Kamar',
                  value: '${d.kamarTerisi} / ${d.kamarTotal}',
                  sub: '${d.kamarKosong} kamar tersedia',
                  subColor: kSuccess,
                  onTap: () => _pilihTab(1),
                ),
                MetricCard(
                  icon: Icons.payments_outlined,
                  iconColor: kAccent,
                  label: 'Pemasukan',
                  value: KostkuApi.rupiah(d.totalPemasukan),
                  valueColor: kBrand,
                  sub: '${d.menungguVerifikasi} perlu verifikasi',
                  subColor: d.menungguVerifikasi > 0 ? kAccent : kMuted,
                  onTap: () => _pilihTab(4),
                ),
                MetricCard(
                  icon: Icons.warning_amber_rounded,
                  iconColor: d.jumlahPenunggak > 0 ? kDanger : kSuccess,
                  label: 'Penunggak',
                  value: '${d.jumlahPenunggak}',
                  valueColor: d.jumlahPenunggak > 0 ? kDanger : kSuccess,
                  sub: 'Lewat jatuh tempo',
                  onTap: () {
                    _subTagihan = 1;
                    _pilihTab(3);
                  },
                ),
                MetricCard(
                  icon: Icons.build_outlined,
                  label: 'Tiket Masalah',
                  value: '${d.tiketTotal}',
                  sub: '${d.tiketPending} pending · ${d.tiketDiproses} proses',
                  onTap: () => _pilihTab(5, fromTab: 0),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const SectionHeader(title: 'Menu Cepat', subtitle: 'Akses fitur pengelolaan kos'),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.05,
              children: [
                _quickTile(Icons.bed_outlined, 'Kamar', () => _pilihTab(1)),
                _quickTile(
                  Icons.people_outline_rounded,
                  'Penghuni & Sewa',
                  () => _pilihTab(2, fromTab: 0),
                  badge: d.pengajuanMenunggu,
                ),
                _quickTile(Icons.receipt_long_outlined, 'Tagihan', () => _pilihTab(3)),
                _quickTile(
                  Icons.fact_check_outlined,
                  'Verifikasi',
                  () => _pilihTab(4),
                  badge: d.menungguVerifikasi,
                ),
                _quickTile(
                  Icons.build_outlined,
                  'Tiket',
                  () => _pilihTab(5, fromTab: 0),
                  badge: d.tiketPending,
                ),
                _quickTile(Icons.settings_outlined, 'Info Kos', () => _pilihTab(6, fromTab: 0)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _quickTile(IconData icon, String label, VoidCallback onTap, {int badge = 0}) {
    return AppCard(
      padding: const EdgeInsets.all(10),
      onTap: onTap,
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(color: kBrand.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
                  child: Icon(icon, color: kBrand, size: 22),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, height: 1.2),
                ),
              ],
            ),
          ),
          if (badge > 0)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(999)),
                child: Text('$badge', style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w800)),
              ),
            ),
        ],
      ),
    );
  }

  // ==================== 7. MENU LAINNYA ====================
  Widget _buildLainnyaTab() {
    final pendingTiket = (_dasbor?.tiketPending ?? 0) + (_dasbor?.tiketDiproses ?? 0);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        const SectionHeader(
          title: 'Pengelolaan Lainnya',
          subtitle: 'Penghuni, laporan kerusakan, dan profil kos',
        ),
        const SizedBox(height: 12),
        _menuRow(
          icon: Icons.people_outline_rounded,
          title: 'Penghuni & Kontrak Sewa',
          subtitle: 'Pengajuan hunian, penempatan kamar & masa sewa',
          badge: _dasbor?.pengajuanMenunggu ?? 0,
          onTap: () => _pilihTab(2, fromTab: 7),
        ),
        _menuRow(
          icon: Icons.build_outlined,
          title: 'Tiket Laporan Kerusakan',
          subtitle: 'Tangani keluhan & perbaikan fasilitas kamar',
          badge: pendingTiket,
          onTap: () => _pilihTab(5, fromTab: 7),
        ),
        _menuRow(
          icon: Icons.settings_outlined,
          title: 'Pengaturan Info Kos',
          subtitle: 'Profil kos, kontak pengelola, rekening & aturan',
          onTap: () => _pilihTab(6, fromTab: 7),
        ),
        const SizedBox(height: 8),
        _menuRow(
          icon: Icons.storefront_outlined,
          title: 'Lihat Katalog Publik',
          subtitle: 'Pratinjau halaman yang dilihat calon penghuni',
          onTap: widget.onBackToLanding,
        ),
      ],
    );
  }

  Widget _menuRow({
    required IconData icon,
    required String title,
    required String subtitle,
    int badge = 0,
    required VoidCallback onTap,
  }) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: kBrand.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: kBrand),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 12.5, color: kMuted)),
              ],
            ),
          ),
          if (badge > 0) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(999)),
              child: Text('$badge', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 6),
          ],
          const Icon(Icons.chevron_right_rounded, color: Colors.black26),
        ],
      ),
    );
  }

  // ==================== 1. KELOLA KAMAR ====================
  Widget _buildKamarTab() {
    return RefreshIndicator(
      onRefresh: _muatKamar,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
        children: [
          const SectionHeader(
            title: 'Kelola Data Kamar',
            subtitle: 'Tambah, ubah, unggah foto, atau hapus kamar',
          ),
          const SizedBox(height: 12),
          FilterChipBar<String>(
            options: const [
              ('', 'Semua'),
              ('tersedia', 'Tersedia'),
              ('terisi', 'Terisi'),
              ('perawatan', 'Perawatan'),
            ],
            selected: _filterKamarStatus,
            onSelected: (v) {
              setState(() => _filterKamarStatus = v);
              _muatKamar();
            },
          ),
          const SizedBox(height: 14),
          if (_memuatKamar)
            const LoadingBox()
          else if (_kamarList.isEmpty)
            EmptyState(
              icon: Icons.bed_outlined,
              title: 'Belum ada kamar',
              message: 'Tidak ada kamar pada filter ini.',
              actionLabel: 'Tambah Kamar',
              onAction: () => _bukaFormKamar(),
            )
          else
            ..._kamarList.map((k) => _buildOwnerKamarCard(k)),
        ],
      ),
    );
  }

  Widget _buildOwnerKamarCard(KamarModel k) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.zero,
      onTap: () => _bukaFotoDetailKamar(k),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 155,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                NetImage(k.foto.isNotEmpty ? KostkuApi.aset(k.foto.first) : '', iconSize: 40),
                Positioned(
                  top: 10,
                  left: 10,
                  child: PillTag(k.tipe, bg: Colors.white, fg: kBrand),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: statusBadge(k.status),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('Kamar ${k.kode}', style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
                    ),
                    Text(
                      '${KostkuApi.rupiah(k.harga)}/bln',
                      style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900, color: kBrand),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text('Lantai ${k.lantai}${k.luas.isNotEmpty ? ' · ${k.luas}' : ''}', style: const TextStyle(fontSize: 13, color: kMuted)),
                if (k.deskripsi.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(k.deskripsi, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: kMuted)),
                ],
                if (k.fasilitas.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: k.fasilitas.take(4).map((f) => PillTag(f)).toList(),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 42)),
                        onPressed: () => _bukaFormKamar(edit: k),
                        icon: const Icon(Icons.edit_outlined, size: 17),
                        label: const Text('Ubah'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          backgroundColor: kCream,
                          foregroundColor: kInk,
                          minimumSize: const Size(0, 42),
                        ),
                        onPressed: () => _bukaFotoDetailKamar(k),
                        icon: const Icon(Icons.photo_library_outlined, size: 17),
                        label: const Text('Foto'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.outlined(
                      tooltip: 'Hapus kamar',
                      style: IconButton.styleFrom(
                        minimumSize: const Size(42, 42),
                        foregroundColor: kDanger,
                        side: BorderSide(color: Colors.red.shade200),
                      ),
                      onPressed: () => _hapusKamar(k),
                      icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _hapusKamar(KamarModel k) async {
    final ok = await konfirmasiDialog(
      context,
      judul: 'Hapus Kamar ${k.kode}?',
      isi: 'Kamar yang sedang terisi sewa aktif tidak dapat dihapus.',
      labelYa: 'Hapus',
      berbahaya: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!ok) return;
    try {
      await KostkuApi.deleteKamar(k.id);
      if (!mounted) return;
      showToast(context, 'Kamar ${k.kode} berhasil dihapus.');
      _muatKamar();
      _muatRingkasan();
    } catch (e) {
      if (!mounted) return;
      showToast(context, pesanGalat(e), error: true);
    }
  }

  Future<void> _bukaFormKamar({KamarModel? edit}) async {
    final kodeCtrl = TextEditingController(text: edit?.kode ?? '');
    final lantaiCtrl = TextEditingController(text: (edit?.lantai ?? 1).toString());
    final luasCtrl = TextEditingController(text: edit?.luas ?? '3x4 m');
    final hargaCtrl = TextEditingController(text: (edit?.harga ?? 1200000).toString());
    final fasCtrl = TextEditingController(text: edit != null ? edit.fasilitas.join(', ') : 'Kasur, Lemari, Wi-Fi');
    final deskCtrl = TextEditingController(text: edit?.deskripsi ?? '');
    String tipe = edit?.tipe ?? 'Standard';
    String status = edit?.status ?? 'tersedia';
    PickedImageFile? pickedFoto;
    bool menyimpan = false;
    String? err;

    await showAppSheet(
      context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return AppSheet(
              title: edit == null ? 'Tambah Kamar Baru' : 'Ubah Kamar ${edit.kode}',
              subtitle: 'Lengkapi data kamar dan fasilitas',
              footer: SheetActions(
                primaryLabel: menyimpan ? 'Menyimpan…' : 'Simpan Kamar',
                loading: menyimpan,
                onPrimary: () async {
                  if (kodeCtrl.text.trim().isEmpty) {
                    setModal(() => err = 'Kode kamar wajib diisi.');
                    return;
                  }
                  setModal(() {
                    menyimpan = true;
                    err = null;
                  });
                  final fasList = fasCtrl.text
                      .split(',')
                      .map((e) => e.trim())
                      .where((e) => e.isNotEmpty)
                      .toList();
                  try {
                    if (edit == null) {
                      await KostkuApi.createKamar(
                        kode: kodeCtrl.text.trim(),
                        lantai: int.tryParse(lantaiCtrl.text) ?? 1,
                        luas: luasCtrl.text.trim(),
                        tipe: tipe,
                        harga: int.tryParse(hargaCtrl.text) ?? 0,
                        status: status,
                        fasilitas: fasList,
                        deskripsi: deskCtrl.text.trim(),
                        foto: pickedFoto,
                      );
                    } else {
                      await KostkuApi.updateKamar(edit.id, {
                        'kode': kodeCtrl.text.trim(),
                        'lantai': int.tryParse(lantaiCtrl.text) ?? 1,
                        'luas': luasCtrl.text.trim(),
                        'tipe': tipe,
                        'harga': int.tryParse(hargaCtrl.text) ?? 0,
                        'status': status,
                        'fasilitas': fasList,
                        'deskripsi': deskCtrl.text.trim(),
                      });
                      if (pickedFoto != null) {
                        await KostkuApi.uploadFotoKamar(edit.id, pickedFoto!);
                      }
                    }
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    if (!mounted) return;
                    showToast(context, edit == null ? 'Kamar ditambahkan.' : 'Kamar diperbarui.');
                    _muatKamar();
                    _muatRingkasan();
                  } catch (e) {
                    setModal(() {
                      menyimpan = false;
                      err = pesanGalat(e);
                    });
                  }
                },
              ),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: kodeCtrl,
                        textCapitalization: TextCapitalization.characters,
                        decoration: formDecoration('Kode Kamar'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: lantaiCtrl,
                        keyboardType: TextInputType.number,
                        decoration: formDecoration('Lantai'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: ['Standard', 'Deluxe', 'VIP'].contains(tipe) ? tipe : 'Standard',
                        decoration: formDecoration('Tipe'),
                        items: const [
                          DropdownMenuItem(value: 'Standard', child: Text('Standard')),
                          DropdownMenuItem(value: 'Deluxe', child: Text('Deluxe')),
                          DropdownMenuItem(value: 'VIP', child: Text('VIP')),
                        ],
                        onChanged: (v) => setModal(() => tipe = v ?? 'Standard'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: TextField(controller: luasCtrl, decoration: formDecoration('Luas'))),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: hargaCtrl,
                        keyboardType: TextInputType.number,
                        decoration: formDecoration('Harga / bln'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: ['tersedia', 'terisi', 'perawatan'].contains(status) ? status : 'tersedia',
                        decoration: formDecoration('Status'),
                        items: const [
                          DropdownMenuItem(value: 'tersedia', child: Text('Tersedia')),
                          DropdownMenuItem(value: 'terisi', child: Text('Terisi')),
                          DropdownMenuItem(value: 'perawatan', child: Text('Perawatan')),
                        ],
                        onChanged: (v) => setModal(() => status = v ?? 'tersedia'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(controller: fasCtrl, decoration: formDecoration('Fasilitas (pisahkan koma)')),
                const SizedBox(height: 12),
                TextField(controller: deskCtrl, maxLines: 2, decoration: formDecoration('Deskripsi')),
                const SizedBox(height: 12),
                PhotoPickerTile(
                  label: edit == null ? 'Foto Kamar (opsional)' : 'Tambah Foto Kamar (opsional)',
                  file: pickedFoto,
                  onPick: () async {
                    final img = await KostkuApi.pickImage();
                    if (img != null) setModal(() => pickedFoto = img);
                  },
                  onClear: () => setModal(() => pickedFoto = null),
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

    kodeCtrl.dispose();
    lantaiCtrl.dispose();
    luasCtrl.dispose();
    hargaCtrl.dispose();
    fasCtrl.dispose();
    deskCtrl.dispose();
  }

  Future<void> _bukaFotoDetailKamar(KamarModel k) async {
    KamarModel detail = k;
    bool mengunggah = false;
    bool started = false;

    await showAppSheet(
      context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            if (!started) {
              started = true;
              KostkuApi.getKamarDetail(k.id).then((d) {
                if (ctx.mounted) setModal(() => detail = d);
              }).catchError((_) {});
            }

            return AppSheet(
              title: 'Kamar ${detail.kode} · ${detail.tipe}',
              subtitle: 'Lantai ${detail.lantai} · ${detail.luas} · ${KostkuApi.rupiah(detail.harga)}/bln',
              footer: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _bukaFormKamar(edit: detail);
                },
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Ubah Data Kamar'),
              ),
              children: [
                if (detail.foto.isNotEmpty) ...[
                  SizedBox(
                    height: 155,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: detail.foto.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) {
                        final url = KostkuApi.aset(detail.foto[i]);
                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => showImageZoomDialog(context, url, title: 'Foto Kamar ${detail.kode}'),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: SizedBox(width: 210, height: 155, child: NetImage(url)),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                OutlinedButton.icon(
                  onPressed: mengunggah
                      ? null
                      : () async {
                          final img = await KostkuApi.pickImage();
                          if (img == null) return;
                          setModal(() => mengunggah = true);
                          try {
                            final fotos = await KostkuApi.uploadFotoKamar(detail.id, img);
                            setModal(() {
                              detail = KamarModel(
                                id: detail.id,
                                kode: detail.kode,
                                lantai: detail.lantai,
                                luas: detail.luas,
                                tipe: detail.tipe,
                                harga: detail.harga,
                                fasilitas: detail.fasilitas,
                                status: detail.status,
                                deskripsi: detail.deskripsi,
                                foto: fotos,
                                aturanKost: detail.aturanKost,
                                kontakPengelola: detail.kontakPengelola,
                              );
                              mengunggah = false;
                            });
                            if (mounted) showToast(context, 'Foto berhasil diunggah.');
                            _muatKamar();
                          } catch (e) {
                            setModal(() => mengunggah = false);
                            if (mounted) showToast(context, pesanGalat(e), error: true);
                          }
                        },
                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                  label: Text(mengunggah ? 'Mengunggah…' : 'Unggah Foto Kamar'),
                ),
                if (detail.deskripsi.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(detail.deskripsi, style: const TextStyle(fontSize: 14, height: 1.45)),
                ],
                if (detail.fasilitas.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Text('Fasilitas', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: detail.fasilitas.map((f) => PillTag(f)).toList(),
                  ),
                ],
              ],
            );
          },
        );
      },
    );
  }

  // ==================== 2. PENGHUNI, PENGAJUAN & SEWA ====================
  Widget _buildSewaTab() {
    return RefreshIndicator(
      onRefresh: _muatSewa,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
        children: [
          const SectionHeader(
            title: 'Penghuni & Kontrak Sewa',
            subtitle: 'Kelola pengajuan hunian, tempatkan penghuni, atau akhiri sewa',
          ),
          const SizedBox(height: 12),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: 0, label: Text('Pengajuan (${_pengajuanList.length})')),
              ButtonSegment(value: 1, label: Text('Kontrak (${_sewaList.length})')),
              ButtonSegment(value: 2, label: Text('Akun (${_penghuniList.length})')),
            ],
            selected: {_subSewa},
            onSelectionChanged: (s) => setState(() => _subSewa = s.first),
          ),
          if (_subSewa == 0) ...[
            const SizedBox(height: 10),
            FilterChipBar<String>(
              options: const [
                ('menunggu', 'Menunggu'),
                ('disetujui', 'Disetujui'),
                ('ditolak', 'Ditolak'),
                ('', 'Semua'),
              ],
              selected: _filterPengajuanStatus,
              onSelected: (v) {
                setState(() => _filterPengajuanStatus = v);
                _muatSewa();
              },
            ),
          ] else if (_subSewa == 1) ...[
            const SizedBox(height: 10),
            FilterChipBar<String>(
              options: const [('aktif', 'Aktif'), ('selesai', 'Selesai'), ('', 'Semua')],
              selected: _filterSewaStatus,
              onSelected: (v) {
                setState(() => _filterSewaStatus = v);
                _muatSewa();
              },
            ),
          ],
          const SizedBox(height: 14),
          if (_memuatSewa)
            const LoadingBox()
          else if (_subSewa == 0)
            if (_pengajuanList.isEmpty)
              const EmptyState(
                icon: Icons.how_to_reg_outlined,
                title: 'Belum ada pengajuan hunian',
                message: 'Permintaan hunian dari calon penghuni akan tampil di sini.',
              )
            else
              ..._pengajuanList.map(_buildPengajuanCard)
          else if (_subSewa == 1)
            if (_sewaList.isEmpty)
              EmptyState(
                icon: Icons.vpn_key_outlined,
                title: 'Tidak ada kontrak sewa',
                message: 'Belum ada data sewa pada filter ini.',
                actionLabel: 'Tempatkan Penghuni',
                onAction: _bukaModalTempatkanSewa,
              )
            else
              ..._sewaList.map((s) {
                final u = s['user'] is Map ? s['user'] as Map : const {};
                final k = s['kamar'] is Map ? s['kamar'] as Map : const {};
                final status = (s['status'] ?? 'aktif').toString();
                return AppCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              (u['nama'] ?? s['nama'] ?? 'Penghuni').toString(),
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                            ),
                          ),
                          statusBadge(status),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Kamar ${k['kode'] ?? s['kamarId']} · ${KostkuApi.rupiah((s['hargaDisepakati'] as num?) ?? 0)}/bln',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kBrand),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Masa sewa: ${KostkuApi.formatTanggal(s['tanggalMulai']?.toString())} – ${KostkuApi.formatTanggal(s['tanggalSelesai']?.toString())}',
                        style: const TextStyle(fontSize: 13, color: kMuted),
                      ),
                      if (status == 'aktif') ...[
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 40),
                              foregroundColor: kDanger,
                              side: BorderSide(color: Colors.red.shade200),
                            ),
                            onPressed: () async {
                              final ok = await konfirmasiDialog(
                                context,
                                judul: 'Akhiri Sewa?',
                                isi: 'Kamar akan kembali tersedia dan status akun penghuni akan berubah menjadi Calon Penghuni.',
                                labelYa: 'Akhiri Sewa',
                                berbahaya: true,
                                icon: Icons.person_off_outlined,
                              );
                              if (!ok) return;
                              try {
                                await KostkuApi.akhiriSewa((s['id'] as num).toInt());
                                if (!mounted) return;
                                showToast(context, 'Sewa diakhiri. Status akun kembali menjadi Calon Penghuni.');
                                _muatSewa();
                                _muatRingkasan();
                              } catch (e) {
                                if (mounted) showToast(context, pesanGalat(e), error: true);
                              }
                            },
                            icon: const Icon(Icons.logout_rounded, size: 16),
                            label: const Text('Akhiri Sewa'),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              })
          else if (_penghuniList.isEmpty)
            const EmptyState(icon: Icons.people_outline, title: 'Belum ada akun penghuni')
          else
            ..._penghuniList.map((p) {
              final k = p['kamar'] is Map ? p['kamar'] as Map : null;
              return AppCard(
                margin: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: kBrand.withValues(alpha: 0.12),
                      child: Text(
                        (p['nama'] ?? 'P').toString().isNotEmpty ? (p['nama'] ?? 'P').toString()[0].toUpperCase() : 'P',
                        style: const TextStyle(color: kBrand, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text((p['nama'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                          Text('${p['email'] ?? ''} · ${p['noHp'] ?? '-'}', style: const TextStyle(fontSize: 12.5, color: kMuted)),
                          const SizedBox(height: 4),
                          Text(
                            k != null ? 'Menghuni Kamar ${k['kode']} (${k['tipe']})' : 'Belum menempati kamar',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: k != null ? kSuccess : kMuted),
                          ),
                        ],
                      ),
                    ),
                    statusBadge((p['role'] ?? 'penghuni').toString()),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildPengajuanCard(Map<String, dynamic> p) {
    final u = p['user'] is Map ? p['user'] as Map : const {};
    final k = p['kamar'] is Map ? p['kamar'] as Map : const {};
    final status = (p['status'] ?? 'menunggu').toString();
    final menunggu = status == 'menunggu';
    final jumlahPengaju = (p['jumlahPengajuKamar'] as num?)?.toInt() ?? 1;
    final catatan = (p['catatan'] ?? '').toString();
    final catatanPengelola = (p['catatanPengelola'] ?? '').toString();

    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      borderColor: menunggu ? kAccent.withValues(alpha: 0.35) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  (u['nama'] ?? 'Calon Penghuni').toString(),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
              ),
              statusBadge(status),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '${u['email'] ?? ''} · ${(u['noHp'] ?? '').toString().isNotEmpty ? u['noHp'] : '-'}',
            style: const TextStyle(fontSize: 12.5, color: kMuted),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              PillTag(
                'Kamar ${k['kode'] ?? p['kamarId']} · ${k['tipe'] ?? ''}',
                bg: kBrand.withValues(alpha: 0.1),
                fg: kBrand,
                icon: Icons.bed_outlined,
              ),
              if (k['harga'] != null)
                PillTag('${KostkuApi.rupiah((k['harga'] as num?) ?? 0)}/bln'),
              if (menunggu && jumlahPengaju > 1)
                PillTag(
                  '$jumlahPengaju pengaju kamar ini',
                  bg: const Color(0xFFFFF7ED),
                  fg: kAccent,
                  icon: Icons.groups_outlined,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Rencana masuk: ${KostkuApi.formatTanggal(p['tanggalMasuk']?.toString())} · Diajukan ${KostkuApi.formatTanggal(p['createdAt']?.toString())}',
            style: const TextStyle(fontSize: 12.5, color: kMuted),
          ),
          if (catatan.isNotEmpty) ...[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: kCream, borderRadius: BorderRadius.circular(10)),
              child: Text('Catatan pengaju: $catatan', style: const TextStyle(fontSize: 12.5)),
            ),
          ],
          if (!menunggu && catatanPengelola.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('Keputusan: $catatanPengelola', style: const TextStyle(fontSize: 12.5, color: kMuted)),
          ],
          if (menunggu) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      foregroundColor: kDanger,
                      side: BorderSide(color: Colors.red.shade300),
                    ),
                    onPressed: () => _bukaDialogTolakPengajuan(p),
                    icon: const Icon(Icons.close_rounded, size: 17),
                    label: const Text('Tolak'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: kSuccess,
                      minimumSize: const Size(0, 42),
                    ),
                    onPressed: () => _bukaModalSetujuiPengajuan(p),
                    icon: const Icon(Icons.check_rounded, size: 17),
                    label: const Text('Setujui & Tempatkan'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _bukaModalSetujuiPengajuan(Map<String, dynamic> p) async {
    final u = p['user'] is Map ? p['user'] as Map : const {};
    final k = p['kamar'] is Map ? p['kamar'] as Map : const {};
    final jumlahPengaju = (p['jumlahPengajuKamar'] as num?)?.toInt() ?? 1;

    final hargaCtrl = TextEditingController(text: ((k['harga'] as num?)?.toInt() ?? 0).toString());
    final depositCtrl = TextEditingController(text: '0');
    DateTime tglMasuk = DateTime.tryParse((p['tanggalMasuk'] ?? '').toString()) ?? DateTime.now();
    final masukCtrl = TextEditingController(text: formatIsoDate(tglMasuk));
    final catatanCtrl = TextEditingController();
    bool memproses = false;
    String? err;

    await showAppSheet(
      context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return AppSheet(
              title: 'Setujui Pengajuan Hunian',
              subtitle: '${u['nama'] ?? 'Calon Penghuni'} → Kamar ${k['kode'] ?? p['kamarId']}',
              footer: SheetActions(
                primaryLabel: memproses ? 'Memproses…' : 'Setujui & Tempatkan',
                primaryColor: kSuccess,
                loading: memproses,
                onPrimary: () async {
                  setModal(() {
                    memproses = true;
                    err = null;
                  });
                  try {
                    await KostkuApi.prosesPengajuan(
                      (p['id'] as num).toInt(),
                      'disetujui',
                      hargaDisepakati: int.tryParse(hargaCtrl.text) ?? ((k['harga'] as num?)?.toInt() ?? 0),
                      deposit: int.tryParse(depositCtrl.text) ?? 0,
                      tanggalMasuk: masukCtrl.text.trim(),
                      catatan: catatanCtrl.text.trim(),
                    );
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    if (!mounted) return;
                    showToast(
                      context,
                      'Pengajuan disetujui! ${u['nama'] ?? 'User'} kini berstatus Penghuni.',
                    );
                    _muatSewa();
                    _muatRingkasan();
                  } catch (e) {
                    setModal(() {
                      memproses = false;
                      err = pesanGalat(e);
                    });
                  }
                },
              ),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: kCream, borderRadius: BorderRadius.circular(14)),
                  child: Text(
                    jumlahPengaju > 1
                        ? 'Status ${u['nama'] ?? 'calon penghuni'} akan berubah menjadi Penghuni. ${jumlahPengaju - 1} pengajuan lain untuk kamar ini akan otomatis ditolak (status mereka tetap Calon Penghuni).'
                        : 'Status ${u['nama'] ?? 'calon penghuni'} akan berubah menjadi Penghuni dan kamar akan berstatus Terisi.',
                    style: const TextStyle(fontSize: 13, color: kInk, height: 1.35),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: hargaCtrl,
                        keyboardType: TextInputType.number,
                        decoration: formDecoration('Harga Disepakati'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: depositCtrl,
                        keyboardType: TextInputType.number,
                        decoration: formDecoration('Deposit'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: masukCtrl,
                  readOnly: true,
                  onTap: () async {
                    final picked = await pilihTanggal(ctx, awal: tglMasuk, judul: 'Pilih Tanggal Masuk');
                    if (picked != null) {
                      setModal(() {
                        tglMasuk = picked;
                        masukCtrl.text = formatIsoDate(picked);
                      });
                    }
                  },
                  decoration: formDecoration('Tanggal Masuk', icon: Icons.calendar_today_outlined),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: catatanCtrl,
                  decoration: formDecoration('Catatan untuk Penghuni (opsional)'),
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

    hargaCtrl.dispose();
    depositCtrl.dispose();
    masukCtrl.dispose();
    catatanCtrl.dispose();
  }

  Future<void> _bukaDialogTolakPengajuan(Map<String, dynamic> p) async {
    final u = p['user'] is Map ? p['user'] as Map : const {};
    final alasanCtrl = TextEditingController();
    bool memproses = false;
    String? err;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('Tolak Pengajuan Hunian', style: TextStyle(color: kDanger)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Tolak pengajuan dari ${u['nama'] ?? 'calon penghuni'}? Status akunnya tetap Calon Penghuni.'),
              const SizedBox(height: 12),
              TextField(
                controller: alasanCtrl,
                maxLines: 2,
                decoration: formDecoration('Alasan penolakan (opsional)'),
              ),
              if (err != null) ...[
                const SizedBox(height: 8),
                Text(err!, style: const TextStyle(fontSize: 12.5, color: kDanger)),
              ],
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: kDanger, minimumSize: const Size(96, 44)),
              onPressed: memproses
                  ? null
                  : () async {
                      setDialog(() {
                        memproses = true;
                        err = null;
                      });
                      try {
                        await KostkuApi.prosesPengajuan(
                          (p['id'] as num).toInt(),
                          'ditolak',
                          catatan: alasanCtrl.text.trim(),
                        );
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        if (!mounted) return;
                        showToast(context, 'Pengajuan ditolak.');
                        _muatSewa();
                        _muatRingkasan();
                      } catch (e) {
                        setDialog(() {
                          memproses = false;
                          err = pesanGalat(e);
                        });
                      }
                    },
              child: Text(memproses ? 'Memproses…' : 'Tolak'),
            ),
          ],
        ),
      ),
    );
    alasanCtrl.dispose();
  }

  Future<void> _bukaModalTempatkanSewa() async {
    try {
      final res = await Future.wait([
        KostkuApi.getPenghuni(tanpaSewa: true),
        KostkuApi.getSemuaKamar('kosong'),
      ]);
      final calon = res[0] as List<Map<String, dynamic>>;
      final kamarKosong = res[1] as List<KamarModel>;
      if (!mounted) return;

      if (calon.isEmpty || kamarKosong.isEmpty) {
        showToast(
          context,
          calon.isEmpty ? 'Semua akun penghuni sudah memiliki sewa aktif.' : 'Tidak ada kamar kosong saat ini.',
          error: true,
        );
        return;
      }

      int userId = (calon.first['id'] as num).toInt();
      int kamarId = kamarKosong.first.id;
      final hargaCtrl = TextEditingController(text: kamarKosong.first.harga.toString());
      final depositCtrl = TextEditingController(text: '0');
      DateTime tglMasuk = DateTime.now();
      final masukCtrl = TextEditingController(text: formatIsoDate(tglMasuk));
      bool menyimpan = false;
      String? err;

      await showAppSheet(
        context,
        builder: (ctx) {
          return StatefulBuilder(
            builder: (ctx, setModal) {
              return AppSheet(
                title: 'Tempatkan Penghuni',
                subtitle: 'Buat kontrak sewa baru untuk kamar tersedia',
                footer: SheetActions(
                  primaryLabel: menyimpan ? 'Memproses…' : 'Simpan Sewa',
                  loading: menyimpan,
                  onPrimary: () async {
                    setModal(() {
                      menyimpan = true;
                      err = null;
                    });
                    try {
                      await KostkuApi.createSewa({
                        'userId': userId,
                        'kamarId': kamarId,
                        'hargaDisepakati': int.tryParse(hargaCtrl.text) ?? 0,
                        'deposit': int.tryParse(depositCtrl.text) ?? 0,
                        'tanggalMasuk': masukCtrl.text.trim(),
                      });
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                      if (!mounted) return;
                      showToast(context, 'Penghuni berhasil ditempatkan.');
                      _muatSewa();
                      _muatRingkasan();
                    } catch (e) {
                      setModal(() {
                        menyimpan = false;
                        err = pesanGalat(e);
                      });
                    }
                  },
                ),
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: userId,
                    isExpanded: true,
                    decoration: formDecoration('Pilih Penghuni / Calon'),
                    items: calon
                        .map(
                          (c) => DropdownMenuItem<int>(
                            value: (c['id'] as num).toInt(),
                            child: Text('${c['nama']} (${c['email']})', overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setModal(() => userId = v ?? userId),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: kamarId,
                    isExpanded: true,
                    decoration: formDecoration('Pilih Kamar Tersedia'),
                    items: kamarKosong
                        .map(
                          (k) => DropdownMenuItem<int>(
                            value: k.id,
                            child: Text('Kamar ${k.kode} · ${k.tipe} (${KostkuApi.rupiah(k.harga)})'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      final found = kamarKosong.firstWhere((x) => x.id == v, orElse: () => kamarKosong.first);
                      setModal(() {
                        kamarId = v;
                        hargaCtrl.text = found.harga.toString();
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: hargaCtrl,
                          keyboardType: TextInputType.number,
                          decoration: formDecoration('Harga Disepakati'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: depositCtrl,
                          keyboardType: TextInputType.number,
                          decoration: formDecoration('Deposit'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: masukCtrl,
                    readOnly: true,
                    onTap: () async {
                      final picked = await pilihTanggal(ctx, awal: tglMasuk, judul: 'Pilih Tanggal Masuk');
                      if (picked != null) {
                        setModal(() {
                          tglMasuk = picked;
                          masukCtrl.text = formatIsoDate(picked);
                        });
                      }
                    },
                    decoration: formDecoration(
                      'Tanggal Masuk',
                      icon: Icons.calendar_today_outlined,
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

      hargaCtrl.dispose();
      depositCtrl.dispose();
      masukCtrl.dispose();
    } catch (e) {
      if (mounted) showToast(context, pesanGalat(e), error: true);
    }
  }

  // ==================== 3. TAGIHAN & PENUNGGAK ====================
  Widget _buildTagihanTab() {
    return RefreshIndicator(
      onRefresh: _muatTagihan,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          const SectionHeader(
            title: 'Tagihan & Penunggak',
            subtitle: 'Terbitkan tagihan bulanan otomatis untuk sewa aktif',
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Terbitkan Tagihan Bulanan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    IconButton.outlined(
                      tooltip: 'Bulan sebelumnya',
                      style: IconButton.styleFrom(
                        minimumSize: const Size(44, 48),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      onPressed: () => setState(() => _geserPeriode(-1)),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _periodeCtrl,
                        textAlign: TextAlign.center,
                        decoration: formDecoration('Periode (YYYY-MM)', hint: '2026-11'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.outlined(
                      tooltip: 'Bulan berikutnya',
                      style: IconButton.styleFrom(
                        minimumSize: const Size(44, 48),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      onPressed: () => setState(() => _geserPeriode(1)),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: _terbitkanMemuat
                      ? null
                      : () async {
                          final p = _periodeCtrl.text.trim();
                          if (p.isEmpty) return;
                          setState(() => _terbitkanMemuat = true);
                          try {
                            final res = await KostkuApi.generateTagihan(p);
                            if (!mounted) return;
                            setState(() => _terbitkanMemuat = false);
                            showToast(
                              context,
                              'Periode ${res['periode']}: ${res['totalDibuat']} dibuat, ${res['totalDilewati']} dilewati.',
                            );
                            _muatTagihan();
                            _muatRingkasan();
                          } catch (e) {
                            if (!mounted) return;
                            setState(() => _terbitkanMemuat = false);
                            showToast(context, pesanGalat(e), error: true);
                          }
                        },
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: Text(_terbitkanMemuat ? 'Menerbitkan…' : 'Terbitkan Tagihan'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: 0, label: Text('Semua (${_tagihanList.length})')),
              ButtonSegment(value: 1, label: Text('Penunggak (${_penunggakList.length})')),
            ],
            selected: {_subTagihan},
            onSelectionChanged: (s) => setState(() => _subTagihan = s.first),
          ),
          if (_subTagihan == 0) ...[
            const SizedBox(height: 10),
            FilterChipBar<String>(
              options: const [
                ('', 'Semua'),
                ('belum_bayar', 'Belum Bayar'),
                ('menunggu_verifikasi', 'Menunggu Verifikasi'),
                ('lunas', 'Lunas'),
              ],
              selected: _filterTagihanStatus,
              onSelected: (v) {
                setState(() => _filterTagihanStatus = v);
                _muatTagihan();
              },
            ),
          ],
          const SizedBox(height: 14),
          if (_memuatTagihan)
            const LoadingBox()
          else if (_subTagihan == 0)
            if (_tagihanList.isEmpty)
              const EmptyState(icon: Icons.receipt_long_outlined, title: 'Tidak ada tagihan pada filter ini')
            else
              ..._tagihanList.map((t) {
                final u = t['user'] is Map ? t['user'] as Map : const {};
                final k = t['kamar'] is Map ? t['kamar'] as Map : const {};
                return AppCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  onTap: () => _bukaDetailTagihan((t['id'] as num).toInt()),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (u['nama'] ?? 'User #${t['userId']}').toString(),
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Kamar ${k['kode'] ?? t['kamarId']} · Periode ${t['periode']}',
                              style: const TextStyle(fontSize: 13, color: kMuted),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              KostkuApi.rupiah((t['nominal'] as num?) ?? 0),
                              style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900, color: kBrand),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          statusBadge((t['status'] ?? '').toString()),
                          const SizedBox(height: 8),
                          Text(
                            'Tempo ${KostkuApi.formatTanggal(t['jatuhTempo']?.toString())}',
                            style: const TextStyle(fontSize: 12, color: kMuted),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              })
          else if (_penunggakList.isEmpty)
            const EmptyState(
              icon: Icons.check_circle_outline_rounded,
              title: 'Tidak ada penunggak saat ini',
              message: 'Semua tagihan yang jatuh tempo sudah dibayarkan.',
            )
          else
            ..._penunggakList.map((p) {
              return AppCard(
                margin: const EdgeInsets.only(bottom: 10),
                borderColor: Colors.red.shade200,
                onTap: () => _bukaDetailTagihan((p['tagihanId'] as num).toInt()),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  (p['namaPenghuni'] ?? 'Penghuni').toString(),
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
                                ),
                              ),
                              const SizedBox(width: 8),
                              PillTag('Telat ${p['hariTerlambat']} hr', bg: Colors.red.shade50, fg: kDanger),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text('Kamar ${p['kamar']} · Periode ${p['periode']}', style: const TextStyle(fontSize: 13, color: kMuted)),
                          const SizedBox(height: 6),
                          Text(
                            KostkuApi.rupiah((p['nominal'] as num?) ?? 0),
                            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900, color: kDanger),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Colors.black26),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Future<void> _bukaDetailTagihan(int id) async {
    try {
      final d = await KostkuApi.getTagihanDetail(id);
      if (!mounted) return;
      final u = d['user'] is Map ? d['user'] as Map : const {};
      final k = d['kamar'] is Map ? d['kamar'] as Map : const {};
      final bayarList = (d['pembayaran'] as List?)?.cast<Map<String, dynamic>>() ?? const [];

      await showAppSheet(
        context,
        builder: (ctx) => AppSheet(
          title: 'Tagihan ${d['periode']}',
          subtitle: '${u['nama'] ?? ''} · Kamar ${k['kode'] ?? d['kamarId']}',
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: kCream, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  KvRow('Nominal', KostkuApi.rupiah((d['nominal'] as num?) ?? 0), valueColor: kBrand),
                  KvRow('Jatuh Tempo', KostkuApi.formatTanggal(d['jatuhTempo']?.toString())),
                  KvRow('Status', labelStatus((d['status'] ?? '').toString())),
                ],
              ),
            ),
            if (bayarList.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Riwayat Percobaan Pembayaran', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              ...bayarList.map(
                (b) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${b['metode']} · ${KostkuApi.formatTanggal(b['tanggalBayar']?.toString())}',
                          style: const TextStyle(fontSize: 13.5),
                        ),
                      ),
                      statusBadge((b['status'] ?? '').toString()),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    } catch (e) {
      if (mounted) showToast(context, pesanGalat(e), error: true);
    }
  }

  // ==================== 4. VERIFIKASI PEMBAYARAN ====================
  Widget _buildPembayaranTab() {
    return RefreshIndicator(
      onRefresh: _muatPembayaran,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          const SectionHeader(
            title: 'Verifikasi Pembayaran',
            subtitle: 'Ketuk item untuk memeriksa & perbesar bukti transfer',
          ),
          const SizedBox(height: 12),
          FilterChipBar<String>(
            options: const [
              ('menunggu', 'Menunggu'),
              ('diterima', 'Diterima'),
              ('ditolak', 'Ditolak'),
              ('', 'Semua'),
            ],
            selected: _filterBayarStatus,
            onSelected: (v) {
              setState(() => _filterBayarStatus = v);
              _muatPembayaran();
            },
          ),
          const SizedBox(height: 14),
          if (_memuatBayar)
            const LoadingBox()
          else if (_pembayaranList.isEmpty)
            const EmptyState(
              icon: Icons.fact_check_outlined,
              title: 'Tidak ada data pembayaran',
              message: 'Belum ada pembayaran pada filter ini.',
            )
          else
            ..._pembayaranList.map((p) {
              final fotoUrl = KostkuApi.aset(p['buktiFoto']?.toString());
              return AppCard(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                onTap: () => _bukaDetailPembayaran(p),
                child: Row(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        if (fotoUrl.isNotEmpty) {
                          showImageZoomDialog(context, fotoUrl);
                        } else {
                          _bukaDetailPembayaran(p);
                        }
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 60,
                          height: 60,
                          child: NetImage(fotoUrl, icon: Icons.receipt_long_outlined, iconSize: 26),
                        ),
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
                                  (p['namaPenghuni'] ?? 'User #${p['userId']}').toString(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                ),
                              ),
                              const SizedBox(width: 6),
                              statusBadge((p['status'] ?? '').toString()),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text('Kamar ${p['kamar'] ?? '-'} · ${p['periode'] ?? '-'}', style: const TextStyle(fontSize: 12.5, color: kMuted)),
                          const SizedBox(height: 4),
                          Text(
                            KostkuApi.rupiah((p['nominal'] as num?) ?? 0),
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: kBrand),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Colors.black26),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Future<void> _bukaDetailPembayaran(Map<String, dynamic> p) async {
    final fotoUrl = KostkuApi.aset(p['buktiFoto']?.toString());
    final status = (p['status'] ?? '').toString().toLowerCase();
    final menunggu = status == 'menunggu' || status == 'pending';
    bool memproses = false;
    String? err;

    await showAppSheet(
      context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return AppSheet(
              title: 'Detail Pembayaran',
              subtitle: '${p['namaPenghuni'] ?? 'Penghuni'} · Kamar ${p['kamar'] ?? '-'}',
              footer: menunggu
                  ? Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: kDanger,
                              side: BorderSide(color: Colors.red.shade300),
                            ),
                            onPressed: memproses
                                ? null
                                : () {
                                    Navigator.pop(ctx);
                                    _bukaDialogTolakPembayaran((p['id'] as num).toInt());
                                  },
                            icon: const Icon(Icons.close_rounded, size: 18),
                            label: const Text('Tolak'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(backgroundColor: kSuccess),
                            onPressed: memproses
                                ? null
                                : () async {
                                    setModal(() {
                                      memproses = true;
                                      err = null;
                                    });
                                    try {
                                      await KostkuApi.verifikasiPembayaran(
                                        (p['id'] as num).toInt(),
                                        'diterima',
                                        catatan: 'Pembayaran valid dan telah diverifikasi',
                                      );
                                      if (!ctx.mounted) return;
                                      Navigator.pop(ctx);
                                      if (!mounted) return;
                                      showToast(context, 'Pembayaran diterima & tagihan lunas.');
                                      _muatPembayaran();
                                      _muatRingkasan();
                                    } catch (e) {
                                      setModal(() {
                                        memproses = false;
                                        err = pesanGalat(e);
                                      });
                                    }
                                  },
                            icon: memproses
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : const Icon(Icons.check_rounded, size: 18),
                            label: Text(memproses ? 'Memproses…' : 'Terima Pembayaran'),
                          ),
                        ),
                      ],
                    )
                  : null,
              children: [
                if (fotoUrl.isNotEmpty) ...[
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => showImageZoomDialog(context, fotoUrl),
                    child: Stack(
                      children: [
                        Container(
                          height: 180,
                          width: double.infinity,
                          decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(16)),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: NetImage(fotoUrl, fit: BoxFit.contain, icon: Icons.receipt_long_outlined),
                          ),
                        ),
                        Positioned(
                          right: 10,
                          bottom: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.72),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.zoom_in_rounded, color: Colors.white, size: 16),
                                SizedBox(width: 4),
                                Text('Perbesar / Zoom', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: kCream, borderRadius: BorderRadius.circular(16)),
                  child: Column(
                    children: [
                      KvRow('Status', labelStatus(status)),
                      KvRow('Nominal', KostkuApi.rupiah((p['nominal'] as num?) ?? 0), valueColor: kBrand),
                      KvRow('Periode', (p['periode'] ?? '-').toString()),
                      KvRow('Metode', (p['metode'] ?? '-').toString()),
                      KvRow('Tanggal Bayar', KostkuApi.formatTanggal(p['tanggalBayar']?.toString())),
                    ],
                  ),
                ),
                if (p['catatan'] != null && p['catatan'].toString().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  AppCard(
                    color: Colors.grey.shade50,
                    padding: const EdgeInsets.all(12),
                    child: Text('Catatan: ${p['catatan']}', style: const TextStyle(fontSize: 13.5)),
                  ),
                ],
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
  }

  Future<void> _bukaDialogTolakPembayaran(int id) async {
    final alasanCtrl = TextEditingController();
    String? err;
    bool memproses = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('Tolak Pembayaran', style: TextStyle(color: kDanger)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: alasanCtrl,
                maxLines: 3,
                decoration: formDecoration('Alasan penolakan (wajib)'),
              ),
              if (err != null) ...[
                const SizedBox(height: 8),
                Text(err!, style: const TextStyle(fontSize: 12.5, color: kDanger)),
              ],
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: kDanger, minimumSize: const Size(96, 44)),
              onPressed: memproses
                  ? null
                  : () async {
                      if (alasanCtrl.text.trim().isEmpty) {
                        setDialog(() => err = 'Alasan penolakan wajib diisi.');
                        return;
                      }
                      setDialog(() {
                        memproses = true;
                        err = null;
                      });
                      try {
                        await KostkuApi.verifikasiPembayaran(id, 'ditolak', catatan: alasanCtrl.text.trim());
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        if (!mounted) return;
                        showToast(context, 'Pembayaran ditolak.');
                        _muatPembayaran();
                        _muatRingkasan();
                      } catch (e) {
                        setDialog(() {
                          memproses = false;
                          err = pesanGalat(e);
                        });
                      }
                    },
              child: Text(memproses ? 'Memproses…' : 'Tolak'),
            ),
          ],
        ),
      ),
    );
    alasanCtrl.dispose();
  }

  // ==================== 5. TIKET KERUSAKAN ====================
  Widget _buildTiketTab() {
    return RefreshIndicator(
      onRefresh: _muatTiket,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          const SectionHeader(
            title: 'Tiket Laporan Kerusakan',
            subtitle: 'Tangani keluhan penghuni (pending → diproses → selesai)',
          ),
          const SizedBox(height: 12),
          FilterChipBar<String>(
            options: const [
              ('', 'Semua'),
              ('pending', 'Pending'),
              ('diproses', 'Diproses'),
              ('selesai', 'Selesai'),
            ],
            selected: _filterTiketStatus,
            onSelected: (v) {
              setState(() => _filterTiketStatus = v);
              _muatTiket();
            },
          ),
          const SizedBox(height: 8),
          FilterChipBar<String>(
            selectedColor: kBrandDark,
            options: const [
              ('', 'Semua Kategori'),
              ('air', 'Air'),
              ('listrik', 'Listrik'),
              ('elektronik', 'Elektronik'),
              ('fasilitas', 'Fasilitas'),
              ('kebersihan', 'Kebersihan'),
              ('lainnya', 'Lainnya'),
            ],
            selected: _filterTiketKategori,
            onSelected: (v) {
              setState(() => _filterTiketKategori = v);
              _muatTiket();
            },
          ),
          const SizedBox(height: 14),
          if (_memuatTiket)
            const LoadingBox()
          else if (_tiketList.isEmpty)
            const EmptyState(icon: Icons.build_circle_outlined, title: 'Tidak ada tiket pada filter ini')
          else
            ..._tiketList.map((t) {
              final status = (t['status'] ?? 'pending').toString();
              return AppCard(
                margin: const EdgeInsets.only(bottom: 12),
                onTap: () => _bukaDetailTiket(t),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        PillTag((t['kategori'] ?? 'fasilitas').toString().toUpperCase(), fg: kBrand),
                        const Spacer(),
                        statusBadge(status),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text((t['judul'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(
                      '${t['pelapor'] ?? 'Penghuni'} · Kamar ${t['kamar'] ?? '-'} · ${KostkuApi.formatTanggal(t['tanggalLapor']?.toString())}',
                      style: const TextStyle(fontSize: 12.5, color: kMuted),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      (t['deskripsi'] ?? '').toString(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13.5, height: 1.35),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 42)),
                          onPressed: () => _bukaDetailTiket(t),
                          child: const Text('Detail'),
                        ),
                        if (status == 'pending' || status == 'diproses') ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: status == 'pending' ? kBrand : kSuccess,
                                minimumSize: const Size(0, 42),
                              ),
                              onPressed: () => _majukanTiket(
                                (t['id'] as num).toInt(),
                                status == 'pending' ? 'diproses' : 'selesai',
                                status == 'pending'
                                    ? 'Laporan sedang ditindaklanjuti'
                                    : 'Perbaikan telah selesai dikerjakan',
                              ),
                              child: Text(status == 'pending' ? 'Proses Laporan' : 'Tandai Selesai'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Future<void> _majukanTiket(int id, String nextStatus, String catatan) async {
    try {
      await KostkuApi.updateStatusTiket(id, nextStatus, catatan: catatan);
      if (!mounted) return;
      showToast(context, 'Status tiket diubah ke ${labelStatus(nextStatus)}.');
      _muatTiket();
      _muatRingkasan();
    } catch (e) {
      if (mounted) showToast(context, pesanGalat(e), error: true);
    }
  }

  Future<void> _bukaDetailTiket(Map<String, dynamic> awal) async {
    Map<String, dynamic> detail = awal;
    bool started = false;
    final catatanCtrl = TextEditingController();

    await showAppSheet(
      context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            if (!started) {
              started = true;
              KostkuApi.getTiketDetail((awal['id'] as num).toInt()).then((d) {
                if (ctx.mounted) setModal(() => detail = d);
              }).catchError((_) {});
            }
            final status = (detail['status'] ?? 'pending').toString();
            final fotoUrl = KostkuApi.aset(detail['foto']?.toString());
            final riwayat = (detail['riwayat'] as List?)?.cast<Map<String, dynamic>>() ?? const [];

            return AppSheet(
              title: (detail['judul'] ?? '').toString(),
              subtitle: '${detail['pelapor'] ?? ''} · Kamar ${detail['kamar'] ?? '-'}',
              footer: status != 'selesai'
                  ? FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: status == 'pending' ? kBrand : kSuccess),
                      onPressed: () async {
                        final next = status == 'pending' ? 'diproses' : 'selesai';
                        Navigator.pop(ctx);
                        await _majukanTiket(
                          (detail['id'] as num).toInt(),
                          next,
                          catatanCtrl.text.trim(),
                        );
                      },
                      child: Text('Ubah Status ke ${status == 'pending' ? 'Diproses' : 'Selesai'}'),
                    )
                  : null,
              children: [
                Row(
                  children: [
                    PillTag((detail['kategori'] ?? 'fasilitas').toString().toUpperCase(), fg: kBrand),
                    const SizedBox(width: 8),
                    statusBadge(status),
                  ],
                ),
                if (fotoUrl.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => showImageZoomDialog(context, fotoUrl, title: 'Foto Kerusakan'),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(height: 180, width: double.infinity, child: NetImage(fotoUrl)),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Text((detail['deskripsi'] ?? '').toString(), style: const TextStyle(fontSize: 14.5, height: 1.45)),
                const SizedBox(height: 16),
                const Text('Riwayat Status', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                if (riwayat.isEmpty)
                  const Text('Belum ada catatan penanganan.', style: TextStyle(fontSize: 13, color: kMuted))
                else
                  ...riwayat.map(
                    (r) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: kCream, borderRadius: BorderRadius.circular(14)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              statusBadge((r['status'] ?? '').toString()),
                              Text(KostkuApi.formatTanggal(r['tanggal']?.toString()), style: const TextStyle(fontSize: 12, color: kMuted)),
                            ],
                          ),
                          if ((r['catatan'] ?? '').toString().isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text((r['catatan'] ?? '').toString(), style: const TextStyle(fontSize: 13.5)),
                          ],
                        ],
                      ),
                    ),
                  ),
                if (status != 'selesai') ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: catatanCtrl,
                    decoration: formDecoration('Catatan penanganan (opsional)'),
                  ),
                ],
              ],
            );
          },
        );
      },
    );
    catatanCtrl.dispose();
  }

  // ==================== 6. PENGATURAN INFO KOS ====================
  Widget _buildInfoKosTab() {
    if (_memuatKos) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: _muatInfoKos,
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          const SectionHeader(
            title: 'Pengaturan Info Kos',
            subtitle: 'Perbarui profil kos, kontak, rekening, dan aturan kos',
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Profil Kos', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: kBrand)),
                const SizedBox(height: 12),
                TextField(controller: _kosNamaCtrl, decoration: formDecoration('Nama Kos')),
                const SizedBox(height: 12),
                TextField(controller: _kosPengelolaCtrl, decoration: formDecoration('Nama Pengelola')),
                const SizedBox(height: 12),
                TextField(controller: _kosAlamatCtrl, decoration: formDecoration('Alamat Lengkap')),
                const SizedBox(height: 12),
                TextField(controller: _kosDeskripsiCtrl, maxLines: 2, decoration: formDecoration('Deskripsi Kos')),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Kontak & Jadwal', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: kBrand)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _kosWaCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: formDecoration('No. WhatsApp'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _kosTelpCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: formDecoration('Telepon'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: TextField(controller: _kosJamCtrl, decoration: formDecoration('Jam Kunjung'))),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _kosTempoCtrl,
                        keyboardType: TextInputType.number,
                        decoration: formDecoration('Tgl Jatuh Tempo'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Rekening Pembayaran', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: kBrand)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: TextField(controller: _kosBankCtrl, decoration: formDecoration('Bank'))),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _kosNorekCtrl,
                        keyboardType: TextInputType.number,
                        decoration: formDecoration('No. Rekening'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(controller: _kosAtasNamaCtrl, decoration: formDecoration('Atas Nama')),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tata Tertib', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: kBrand)),
                const SizedBox(height: 12),
                TextField(
                  controller: _kosAturanCtrl,
                  maxLines: 4,
                  decoration: formDecoration('Aturan Kos (satu baris per aturan)'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: _simpanKosMemuat
                ? null
                : () async {
                    setState(() => _simpanKosMemuat = true);
                    try {
                      await KostkuApi.updateKos({
                        'nama': _kosNamaCtrl.text.trim(),
                        'namaPengelola': _kosPengelolaCtrl.text.trim(),
                        'kontakWhatsApp': _kosWaCtrl.text.trim(),
                        'telepon': _kosTelpCtrl.text.trim(),
                        'jamKunjung': _kosJamCtrl.text.trim(),
                        'tanggalJatuhTempo': int.tryParse(_kosTempoCtrl.text) ?? 10,
                        'alamat': _kosAlamatCtrl.text.trim(),
                        'deskripsi': _kosDeskripsiCtrl.text.trim(),
                        'rekening': {
                          'bank': _kosBankCtrl.text.trim(),
                          'nomorRekening': _kosNorekCtrl.text.trim(),
                          'atasNama': _kosAtasNamaCtrl.text.trim(),
                        },
                        'aturan': _kosAturanCtrl.text
                            .split('\n')
                            .map((e) => e.trim())
                            .where((e) => e.isNotEmpty)
                            .toList(),
                      });
                      if (!mounted) return;
                      setState(() => _simpanKosMemuat = false);
                      showToast(context, 'Pengaturan kos berhasil disimpan.');
                    } catch (e) {
                      if (!mounted) return;
                      setState(() => _simpanKosMemuat = false);
                      showToast(context, pesanGalat(e), error: true);
                    }
                  },
            child: Text(_simpanKosMemuat ? 'Menyimpan…' : 'Simpan Pengaturan'),
          ),
        ],
      ),
    );
  }
}
