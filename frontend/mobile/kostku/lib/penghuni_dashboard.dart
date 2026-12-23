import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'api.dart';
import 'ui_widgets.dart';

class PenghuniDashboardScreen extends StatefulWidget {
  final UserModel user;
  final VoidCallback onLogout;
  final VoidCallback onBackToLanding;

  const PenghuniDashboardScreen({
    super.key,
    required this.user,
    required this.onLogout,
    required this.onBackToLanding,
  });

  @override
  State<PenghuniDashboardScreen> createState() => _PenghuniDashboardScreenState();
}

class _PenghuniDashboardScreenState extends State<PenghuniDashboardScreen> {
  int _tab = 0; // 0:Ringkasan, 1:Tagihan, 2:Pembayaran, 3:Tiket, 4:Info Kos
  int _unreadNotif = 0;

  bool _memuat = true;
  bool _memuatTiket = false;
  List<Map<String, dynamic>> _tagihanList = const [];
  List<Map<String, dynamic>> _pembayaranList = const [];
  List<Map<String, dynamic>> _tiketList = const [];
  List<KamarModel> _kamarList = const [];
  KosInfo? _kos;

  String _filterTagihanStatus = '';
  String _filterBayarStatus = '';
  String _filterTiketStatus = '';

  @override
  void initState() {
    super.initState();
    _muatSemua();
  }

  Future<void> _muatNotifCount() async {
    try {
      final n = await KostkuApi.getNotifikasiBelumDibaca();
      if (mounted) setState(() => _unreadNotif = n);
    } catch (_) {}
  }

  Future<void> _muatSemua() async {
    if (_tagihanList.isEmpty && _kos == null) {
      setState(() => _memuat = true);
    }
    try {
      final res = await Future.wait([
        KostkuApi.getTagihanSaya(),
        KostkuApi.getPembayaranSaya(),
        KostkuApi.getTiketSaya(_filterTiketStatus.isEmpty ? null : _filterTiketStatus),
        KostkuApi.getNotifikasiBelumDibaca(),
        KostkuApi.getKos(),
        KostkuApi.getSemuaKamar(),
        KostkuApi.getMe(),
      ]);
      if (!mounted) return;
      final latestUser = res[6] as UserModel;
      if (latestUser.role != 'penghuni') {
        showToast(context, 'Status akun Anda kini ${labelStatus(latestUser.role)}.');
        widget.onBackToLanding();
        return;
      }
      setState(() {
        _tagihanList = res[0] as List<Map<String, dynamic>>;
        _pembayaranList = res[1] as List<Map<String, dynamic>>;
        _tiketList = res[2] as List<Map<String, dynamic>>;
        _unreadNotif = res[3] as int;
        _kos = res[4] as KosInfo;
        _kamarList = res[5] as List<KamarModel>;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _memuat = false);
      showToast(context, pesanGalat(e), error: true);
    }
  }

  Future<void> _muatTiketSaja() async {
    setState(() => _memuatTiket = true);
    try {
      final list = await KostkuApi.getTiketSaya(_filterTiketStatus.isEmpty ? null : _filterTiketStatus);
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

  List<Map<String, dynamic>> get _tagihanAktif => _tagihanList.where((t) {
        final s = (t['status'] ?? '').toString().toLowerCase();
        return s == 'belum_bayar' || s == 'belum_lunas';
      }).toList();

  int get _totalNominalAktif =>
      _tagihanAktif.fold(0, (sum, t) => sum + ((t['nominal'] as num?)?.toInt() ?? 0));

  int get _jumlahTerlambat => _tagihanAktif.where((t) => t['terlambat'] == true).length;

  Map<String, dynamic>? get _jatuhTempoTerdekat {
    if (_tagihanAktif.isEmpty) return null;
    final copy = [..._tagihanAktif];
    copy.sort((a, b) => (a['jatuhTempo'] ?? '').toString().compareTo((b['jatuhTempo'] ?? '').toString()));
    return copy.first;
  }

  Future<void> _salinRekening() async {
    final norek = _kos?.nomorRekening ?? '';
    if (norek.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: norek));
    if (mounted) showToast(context, 'Nomor rekening disalin: $norek');
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      ('Panel Penghuni', widget.user.nama),
      ('Tagihan Saya', '${_tagihanAktif.length} tagihan aktif'),
      ('Riwayat Pembayaran', '${_pembayaranList.length} transaksi'),
      ('Tiket Masalah', '${_tiketList.length} laporan'),
      ('Info Kos', _kos?.nama ?? 'KostKu'),
    ];
    final current = titles[_tab];

    return Scaffold(
      appBar: buildDashboardAppBar(
        context: context,
        title: current.$1,
        subtitle: current.$2,
        user: widget.user,
        unreadCount: _unreadNotif,
        onOpenNotif: () => showNotifikasiSheet(context: context, onChanged: _muatNotifCount),
        onLogout: widget.onLogout,
        onBackToLanding: widget.onBackToLanding,
      ),
      body: _memuat && _tagihanList.isEmpty && _kos == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_tagihanAktif.isNotEmpty)
                  TagihanPeringatanBanner(
                    tagihanAktif: _tagihanAktif,
                    margin: const EdgeInsets.fromLTRB(14, 10, 14, 4),
                    onTap: () => showTagihanTunggakanSheet(
                      context: context,
                      tagihanList: _tagihanList,
                      kos: _kos,
                      onPaid: _muatSemua,
                    ),
                  ),
                Expanded(child: _buildBody()),
              ],
            ),
      floatingActionButton: _tab == 3
          ? FloatingActionButton.extended(
              onPressed: _bukaModalBuatTiket,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Lapor Masalah'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (idx) => setState(() => _tab = idx),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Ringkasan',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: _tagihanAktif.isNotEmpty,
              backgroundColor: kAccent,
              label: Text('${_tagihanAktif.length}'),
              child: const Icon(Icons.receipt_long_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: _tagihanAktif.isNotEmpty,
              backgroundColor: kAccent,
              label: Text('${_tagihanAktif.length}'),
              child: const Icon(Icons.receipt_long_rounded),
            ),
            label: 'Tagihan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.payments_outlined),
            selectedIcon: Icon(Icons.payments_rounded),
            label: 'Bayar',
          ),
          const NavigationDestination(
            icon: Icon(Icons.build_outlined),
            selectedIcon: Icon(Icons.build_rounded),
            label: 'Tiket',
          ),
          const NavigationDestination(
            icon: Icon(Icons.info_outline_rounded),
            selectedIcon: Icon(Icons.info_rounded),
            label: 'Info Kos',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_tab) {
      case 1:
        return _buildTagihanSayaTab();
      case 2:
        return _buildPembayaranSayaTab();
      case 3:
        return _buildTiketSayaTab();
      case 4:
        return _buildInfoKosTab();
      default:
        return _buildRingkasanTab();
    }
  }

  // ==================== 0. RINGKASAN PENGHUNI ====================
  Widget _buildRingkasanTab() {
    final terdekat = _jatuhTempoTerdekat;
    final menungguCount = _tagihanList.where((t) => t['status'] == 'menunggu_verifikasi').length;
    final diterimaCount = _pembayaranList.where((p) => p['status'] == 'diterima').length;
    final tkPending = _tiketList.where((t) => t['status'] == 'pending').length;
    final tkProses = _tiketList.where((t) => t['status'] == 'diproses').length;

    return RefreshIndicator(
      onRefresh: _muatSemua,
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
                Text(
                  _kos != null
                      ? '${_kos!.nama} · ${_kos!.alamat}'
                      : 'Pantau tagihan bulanan, pembayaran, dan tiket kerusakan Anda.',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.2,
            children: [
              MetricCard(
                icon: Icons.account_balance_wallet_outlined,
                iconColor: _tagihanAktif.isNotEmpty ? kAccent : kSuccess,
                label: 'Tagihan Aktif',
                value: KostkuApi.rupiah(_totalNominalAktif),
                valueColor: _tagihanAktif.isNotEmpty ? kAccent : kSuccess,
                sub: '${_tagihanAktif.length} aktif${_jumlahTerlambat > 0 ? " ($_jumlahTerlambat telat)" : ""}',
                subColor: _jumlahTerlambat > 0 ? kDanger : kMuted,
                onTap: () => setState(() => _tab = 1),
              ),
              MetricCard(
                icon: Icons.event_available_outlined,
                label: 'Jatuh Tempo',
                value: terdekat != null ? KostkuApi.formatTanggal(terdekat['jatuhTempo']?.toString()) : 'Semua Lunas',
                valueColor: terdekat != null ? kInk : kSuccess,
                sub: terdekat != null ? 'Periode ${terdekat['bulan'] ?? terdekat['periode']}' : '$menungguCount menunggu verifikasi',
                onTap: () => setState(() => _tab = 1),
              ),
              MetricCard(
                icon: Icons.payments_outlined,
                iconColor: kSuccess,
                label: 'Pembayaran',
                value: '${_pembayaranList.length}',
                sub: '$diterimaCount diterima · $menungguCount proses',
                subColor: kSuccess,
                onTap: () => setState(() => _tab = 2),
              ),
              MetricCard(
                icon: Icons.build_outlined,
                label: 'Tiket Laporan',
                value: '${_tiketList.length}',
                sub: '$tkPending pending · $tkProses diproses',
                onTap: () => setState(() => _tab = 3),
              ),
            ],
          ),
          if (terdekat != null) ...[
            const SizedBox(height: 16),
            AppCard(
              borderColor: terdekat['terlambat'] == true ? Colors.red.shade200 : kAccent.withValues(alpha: 0.35),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      statusBadge('Perlu Dibayar'),
                      const Spacer(),
                      if (terdekat['terlambat'] == true)
                        PillTag(
                          'Telat ${terdekat['hariTerlambat']} hari',
                          bg: Colors.red.shade50,
                          fg: kDanger,
                          icon: Icons.warning_amber_rounded,
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Tagihan ${terdekat['bulan'] ?? terdekat['periode']}',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Kamar ${(terdekat['kamar'] is Map ? terdekat['kamar']['kode'] : terdekat['kamarId'])} · Jatuh tempo ${KostkuApi.formatTanggal(terdekat['jatuhTempo']?.toString())}',
                    style: const TextStyle(fontSize: 13, color: kMuted),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    KostkuApi.rupiah((terdekat['nominal'] as num?) ?? 0),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kBrand),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      OutlinedButton(
                        onPressed: () => _bukaDetailTagihanPenghuni((terdekat['id'] as num).toInt()),
                        child: const Text('Detail'),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _bukaModalUnggahBukti(terdekat),
                          icon: const Icon(Icons.upload_file_rounded, size: 18),
                          label: const Text('Unggah Bukti Bayar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          if (_kos != null && _kos!.nomorRekening.isNotEmpty) ...[
            const SizedBox(height: 14),
            AppCard(
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: kBrand.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.account_balance_outlined, color: kBrand),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Rekening Pembayaran Kos', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: kBrand)),
                        const SizedBox(height: 2),
                        Text('${_kos!.bank} · ${_kos!.nomorRekening}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                        Text('a.n. ${_kos!.atasNama}', style: const TextStyle(fontSize: 12.5, color: kMuted)),
                      ],
                    ),
                  ),
                  IconButton.outlined(
                    tooltip: 'Salin nomor rekening',
                    style: IconButton.styleFrom(
                      foregroundColor: kBrand,
                      side: BorderSide(color: kBrand.withValues(alpha: 0.35)),
                    ),
                    onPressed: _salinRekening,
                    icon: const Icon(Icons.copy_rounded, size: 18),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          AppCard(
            onTap: _bukaModalBuatTiket,
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: kAccent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.report_problem_outlined, color: kAccent),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ada kerusakan di kamar?', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                      Text('Buat tiket laporan agar segera ditangani', style: TextStyle(fontSize: 12.5, color: kMuted)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.black26),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 1. TAGIHAN SAYA ====================
  Widget _buildTagihanSayaTab() {
    final tersaring = _tagihanList.where((t) {
      if (_filterTagihanStatus.isEmpty) return true;
      final st = (t['status'] ?? '').toString().toLowerCase();
      if (_filterTagihanStatus == 'belum_bayar') return st == 'belum_bayar' || st == 'belum_lunas';
      return st == _filterTagihanStatus;
    }).toList();

    return RefreshIndicator(
      onRefresh: _muatSemua,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          const SectionHeader(
            title: 'Tagihan Saya',
            subtitle: 'Cek tagihan sewa bulanan & unggah bukti transfer',
          ),
          const SizedBox(height: 12),
          FilterChipBar<String>(
            options: const [
              ('', 'Semua'),
              ('belum_bayar', 'Belum Bayar'),
              ('menunggu_verifikasi', 'Menunggu Verifikasi'),
              ('lunas', 'Lunas'),
            ],
            selected: _filterTagihanStatus,
            onSelected: (v) => setState(() => _filterTagihanStatus = v),
          ),
          const SizedBox(height: 14),
          if (tersaring.isEmpty)
            const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Tidak ada tagihan',
              message: 'Belum ada tagihan pada filter ini.',
            )
          else
            ...tersaring.map((t) {
              final k = t['kamar'] is Map ? t['kamar'] as Map : const {};
              final status = (t['status'] ?? '').toString();
              final bisaBayar = status == 'belum_bayar' || status == 'belum_lunas';

              return AppCard(
                margin: const EdgeInsets.only(bottom: 12),
                onTap: () => _bukaDetailTagihanPenghuni((t['id'] as num).toInt()),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Periode ${t['bulan'] ?? t['periode']}',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                          ),
                        ),
                        statusBadge(status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Kamar ${k['kode'] ?? t['kamarId']} · Tempo ${KostkuApi.formatTanggal(t['jatuhTempo']?.toString())}',
                      style: const TextStyle(fontSize: 13, color: kMuted),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          KostkuApi.rupiah((t['nominal'] as num?) ?? 0),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kBrand),
                        ),
                        const Spacer(),
                        if (t['terlambat'] == true)
                          PillTag('Telat ${t['hariTerlambat']} hr', bg: Colors.red.shade50, fg: kDanger),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(48, 42)),
                          onPressed: () => _bukaDetailTagihanPenghuni((t['id'] as num).toInt()),
                          child: const Text('Detail'),
                        ),
                        if (bisaBayar) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(minimumSize: const Size(48, 42)),
                              onPressed: () => _bukaModalUnggahBukti(t),
                              icon: const Icon(Icons.upload_file_rounded, size: 18),
                              label: const Text('Unggah Bukti'),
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

  Future<void> _bukaDetailTagihanPenghuni(int id) async {
    try {
      final d = await KostkuApi.getTagihanDetail(id);
      if (!mounted) return;
      final k = d['kamar'] is Map ? d['kamar'] as Map : const {};
      final bayarList = (d['pembayaran'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
      final status = (d['status'] ?? '').toString();
      final bisaBayar = status == 'belum_bayar' || status == 'belum_lunas';

      await showAppSheet(
        context,
        builder: (ctx) => AppSheet(
          title: 'Tagihan ${d['bulan'] ?? d['periode']}',
          subtitle: 'Kamar ${k['kode'] ?? d['kamarId']}',
          footer: bisaBayar
              ? FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _bukaModalUnggahBukti(d);
                  },
                  icon: const Icon(Icons.upload_file_rounded, size: 18),
                  label: const Text('Unggah Bukti Bayar'),
                )
              : null,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: kCream, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  KvRow('Nominal', KostkuApi.rupiah((d['nominal'] as num?) ?? 0), valueColor: kBrand),
                  KvRow('Jatuh Tempo', KostkuApi.formatTanggal(d['jatuhTempo']?.toString())),
                  KvRow('Status', labelStatus(status)),
                  if (d['terlambat'] == true)
                    KvRow('Keterlambatan', '${d['hariTerlambat']} hari', valueColor: kDanger),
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

  Future<void> _bukaModalUnggahBukti(Map<String, dynamic> tagihan) async {
    final ok = await showUnggahBuktiSheet(
      context: context,
      tagihan: tagihan,
      kos: _kos,
    );
    if (ok && mounted) {
      showToast(context, 'Bukti transfer berhasil diunggah.');
      _muatSemua();
    }
  }

  // ==================== 2. RIWAYAT PEMBAYARAN ====================
  Widget _buildPembayaranSayaTab() {
    final tersaring = _pembayaranList.where((p) {
      if (_filterBayarStatus.isEmpty) return true;
      final st = (p['status'] ?? '').toString().toLowerCase();
      if (_filterBayarStatus == 'menunggu') return st == 'menunggu' || st == 'pending';
      return st == _filterBayarStatus;
    }).toList();

    return RefreshIndicator(
      onRefresh: _muatSemua,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          const SectionHeader(
            title: 'Riwayat Pembayaran',
            subtitle: 'Daftar bukti transfer beserta status verifikasinya',
          ),
          const SizedBox(height: 12),
          FilterChipBar<String>(
            options: const [
              ('', 'Semua'),
              ('menunggu', 'Menunggu'),
              ('diterima', 'Diterima'),
              ('ditolak', 'Ditolak'),
            ],
            selected: _filterBayarStatus,
            onSelected: (v) => setState(() => _filterBayarStatus = v),
          ),
          const SizedBox(height: 14),
          if (tersaring.isEmpty)
            const EmptyState(
              icon: Icons.payments_outlined,
              title: 'Belum ada riwayat pembayaran',
              message: 'Pembayaran yang Anda kirim akan tampil di sini.',
            )
          else
            ...tersaring.map((p) {
              final fotoUrl = KostkuApi.aset(p['buktiFoto']?.toString());
              return AppCard(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                onTap: () => _bukaDetailPembayaranSaya(p),
                child: Row(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        if (fotoUrl.isNotEmpty) {
                          showImageZoomDialog(context, fotoUrl);
                        } else {
                          _bukaDetailPembayaranSaya(p);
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
                                  'Periode ${p['bulan'] ?? p['periode'] ?? '-'}',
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
                          Text(
                            'Kamar ${p['kamar'] ?? '-'} · ${KostkuApi.formatTanggal(p['tanggalBayar']?.toString())}',
                            style: const TextStyle(fontSize: 12.5, color: kMuted),
                          ),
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

  Future<void> _bukaDetailPembayaranSaya(Map<String, dynamic> p) async {
    final fotoUrl = KostkuApi.aset(p['buktiFoto']?.toString());
    await showAppSheet(
      context,
      builder: (ctx) => AppSheet(
        title: 'Detail Pembayaran',
        subtitle: 'Periode ${p['bulan'] ?? p['periode'] ?? '-'}',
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
                      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.72), borderRadius: BorderRadius.circular(999)),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.zoom_in_rounded, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text('Perbesar', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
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
                KvRow('Status', labelStatus((p['status'] ?? '').toString())),
                KvRow('Nominal', KostkuApi.rupiah((p['nominal'] as num?) ?? 0), valueColor: kBrand),
                KvRow('Periode', (p['bulan'] ?? p['periode'] ?? '-').toString()),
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
              child: Text('Catatan: ${p['catatan']}', style: const TextStyle(fontSize: 13.5, color: kInk)),
            ),
          ],
        ],
      ),
    );
  }

  // ==================== 3. TIKET LAPORAN KERUSAKAN ====================
  Widget _buildTiketSayaTab() {
    return RefreshIndicator(
      onRefresh: _muatSemua,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
        children: [
          const SectionHeader(
            title: 'Tiket Laporan Kerusakan',
            subtitle: 'Laporkan masalah fasilitas kamar atau area umum',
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
              _muatTiketSaja();
            },
          ),
          const SizedBox(height: 14),
          if (_memuatTiket)
            const LoadingBox()
          else if (_tiketList.isEmpty)
            EmptyState(
              icon: Icons.build_circle_outlined,
              title: 'Belum ada tiket laporan',
              message: 'Ketuk tombol Lapor Masalah di bawah jika ada kerusakan fasilitas.',
              actionLabel: 'Buat Laporan',
              onAction: _bukaModalBuatTiket,
            )
          else
            ..._tiketList.map((t) {
              return AppCard(
                margin: const EdgeInsets.only(bottom: 12),
                onTap: () => _bukaDetailTiketPenghuni(t),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        PillTag((t['kategori'] ?? 'fasilitas').toString().toUpperCase(), fg: kBrand),
                        const Spacer(),
                        statusBadge((t['status'] ?? 'pending').toString()),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text((t['judul'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(
                      '${t['kamar'] ?? 'Area Umum'} · ${KostkuApi.formatTanggal(t['tanggalLapor']?.toString())}',
                      style: const TextStyle(fontSize: 12.5, color: kMuted),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      (t['deskripsi'] ?? '').toString(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13.5, color: kInk, height: 1.35),
                    ),
                    if (t['penanganan'] != null && t['penanganan'].toString().isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: kCream, borderRadius: BorderRadius.circular(12)),
                        child: Text('Penanganan: ${t['penanganan']}', style: const TextStyle(fontSize: 12.5)),
                      ),
                    ],
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Future<void> _bukaModalBuatTiket() async {
    String kategori = 'fasilitas';
    int? kamarId;
    final judulCtrl = TextEditingController();
    final deskCtrl = TextEditingController();
    PickedImageFile? foto;
    bool mengirim = false;
    String? err;

    await showAppSheet(
      context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return AppSheet(
              title: 'Buat Laporan Kerusakan',
              subtitle: 'Sertakan detail dan foto agar lebih cepat ditangani',
              footer: SheetActions(
                primaryLabel: mengirim ? 'Mengirim…' : 'Kirim Laporan',
                loading: mengirim,
                onPrimary: () async {
                  if (judulCtrl.text.trim().isEmpty || deskCtrl.text.trim().isEmpty) {
                    setModal(() => err = 'Judul dan deskripsi masalah wajib diisi.');
                    return;
                  }
                  setModal(() {
                    mengirim = true;
                    err = null;
                  });
                  try {
                    await KostkuApi.createTiket(
                      kategori: kategori,
                      judul: judulCtrl.text.trim(),
                      deskripsi: deskCtrl.text.trim(),
                      kamarId: kamarId,
                      foto: foto,
                    );
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    if (!mounted) return;
                    showToast(context, 'Laporan kerusakan berhasil dikirim.');
                    _muatSemua();
                  } catch (e) {
                    setModal(() {
                      mengirim = false;
                      err = pesanGalat(e);
                    });
                  }
                },
              ),
              children: [
                DropdownButtonFormField<String>(
                  initialValue: kategori,
                  decoration: formDecoration('Kategori Masalah'),
                  items: const [
                    DropdownMenuItem(value: 'air', child: Text('Air / Kran')),
                    DropdownMenuItem(value: 'listrik', child: Text('Listrik')),
                    DropdownMenuItem(value: 'elektronik', child: Text('Elektronik')),
                    DropdownMenuItem(value: 'fasilitas', child: Text('Fasilitas')),
                    DropdownMenuItem(value: 'kebersihan', child: Text('Kebersihan')),
                    DropdownMenuItem(value: 'lainnya', child: Text('Lainnya')),
                  ],
                  onChanged: (v) => setModal(() => kategori = v ?? 'fasilitas'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int?>(
                  initialValue: kamarId,
                  isExpanded: true,
                  decoration: formDecoration('Lokasi / Kamar'),
                  items: [
                    const DropdownMenuItem<int?>(value: null, child: Text('Area Umum')),
                    ..._kamarList.map((k) => DropdownMenuItem<int?>(value: k.id, child: Text('Kamar ${k.kode}'))),
                  ],
                  onChanged: (v) => setModal(() => kamarId = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: judulCtrl,
                  textInputAction: TextInputAction.next,
                  decoration: formDecoration('Judul Laporan', hint: 'Contoh: AC kurang dingin'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: deskCtrl,
                  maxLines: 3,
                  decoration: formDecoration('Deskripsi Masalah', hint: 'Jelaskan kondisi kerusakan…'),
                ),
                const SizedBox(height: 12),
                PhotoPickerTile(
                  label: 'Foto Kerusakan (opsional)',
                  hint: 'Bantu pengelola melihat kondisi masalah',
                  file: foto,
                  onPick: () async {
                    final img = await KostkuApi.pickImage();
                    if (img != null) setModal(() => foto = img);
                  },
                  onClear: () => setModal(() => foto = null),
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
    judulCtrl.dispose();
    deskCtrl.dispose();
  }

  Future<void> _bukaDetailTiketPenghuni(Map<String, dynamic> awal) async {
    Map<String, dynamic> detail = awal;
    bool started = false;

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
            final fotoUrl = KostkuApi.aset(detail['foto']?.toString());
            final riwayat = (detail['riwayat'] as List?)?.cast<Map<String, dynamic>>() ?? const [];

            return AppSheet(
              title: (detail['judul'] ?? '').toString(),
              subtitle: '${detail['kamar'] ?? 'Area Umum'} · ${KostkuApi.formatTanggal(detail['tanggalLapor']?.toString())}',
              children: [
                Row(
                  children: [
                    PillTag((detail['kategori'] ?? 'fasilitas').toString().toUpperCase(), fg: kBrand),
                    const SizedBox(width: 8),
                    statusBadge((detail['status'] ?? 'pending').toString()),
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
                const Text('Riwayat Penanganan', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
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
              ],
            );
          },
        );
      },
    );
  }

  // ==================== 4. INFO KOS ====================
  Widget _buildInfoKosTab() {
    final kos = _kos;
    if (kos == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: EmptyState(icon: Icons.info_outline_rounded, title: 'Informasi kos belum tersedia'),
      );
    }
    return RefreshIndicator(
      onRefresh: _muatSemua,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          if (kos.nomorRekening.isNotEmpty) ...[
            GradientBanner(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Rekening Pembayaran Resmi', style: TextStyle(color: Colors.white70, fontSize: 12.5)),
                  const SizedBox(height: 2),
                  Text(kos.bank, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                kos.nomorRekening,
                                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 0.8),
                              ),
                              Text('a.n. ${kos.atasNama}', style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                            ],
                          ),
                        ),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                          onPressed: _salinRekening,
                          icon: const Icon(Icons.copy_rounded, size: 16),
                          label: const Text('Salin'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(kos.nama, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text(kos.alamat, style: const TextStyle(fontSize: 13.5, color: kMuted)),
                const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider()),
                IconInfoRow(icon: Icons.person_outline_rounded, label: 'Pengelola', value: kos.namaPengelola),
                IconInfoRow(
                  icon: Icons.chat_outlined,
                  label: 'Telepon / WhatsApp',
                  value: kos.telepon,
                  trailing: kos.telepon.isNotEmpty
                      ? IconButton(
                          tooltip: 'Salin nomor',
                          onPressed: () async {
                            await Clipboard.setData(ClipboardData(text: kos.telepon));
                            if (mounted) showToast(context, 'Nomor pengelola disalin.');
                          },
                          icon: const Icon(Icons.copy_rounded, size: 18, color: kBrand),
                        )
                      : null,
                ),
                IconInfoRow(icon: Icons.schedule_rounded, label: 'Jam kunjung', value: kos.jamKunjung),
                IconInfoRow(
                  icon: Icons.event_repeat_rounded,
                  label: 'Jatuh tempo bulanan',
                  value: 'Tanggal ${kos.tanggalJatuhTempo} setiap bulan',
                ),
              ],
            ),
          ),
          if (kos.aturan.isNotEmpty) ...[
            const SizedBox(height: 18),
            const SectionHeader(title: 'Aturan & Tata Tertib Kos'),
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
        ],
      ),
    );
  }
}
