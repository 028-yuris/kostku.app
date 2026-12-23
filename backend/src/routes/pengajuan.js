const express = require('express');
const { pengajuan, kamar, users, penghuni, buatNotifikasi } = require('../data/mock');
const { syncUsersFromDb, updateUserRoleInDb } = require('../data/db');
const { authenticate, authorize } = require('../middleware/auth');

const router = express.Router();

const isKamarTersedia = (k) => {
  const s = (k?.status || '').toLowerCase();
  return s === 'tersedia' || s === 'kosong';
};

const formatPengajuan = (p) => {
  const user = users.find((u) => u.id === p.userId);
  const room = kamar.find((k) => k.id === p.kamarId);
  const jumlahPengajuKamar = pengajuan.filter(
    (x) => x.kamarId === p.kamarId && x.status === 'menunggu'
  ).length;

  return {
    ...p,
    jumlahPengajuKamar,
    user: user
      ? {
          id: user.id,
          nama: user.nama,
          email: user.email,
          noHp: user.noHp,
          role: user.role,
        }
      : null,
    kamar: room
      ? {
          id: room.id,
          kode: room.kode || room.nomor,
          nomor: room.nomor || room.kode,
          lantai: room.lantai,
          luas: room.luas,
          tipe: room.tipe,
          harga: room.harga,
          status: room.status,
          foto: room.foto || [],
        }
      : null,
  };
};

/**
 * POST /api/v1/pengajuan
 * Fitur: Calon penghuni mengajukan hunian untuk kamar yang masih tersedia
 * Akses: User login non-pengelola
 * Aturan:
 *  - Siapapun (non-pengelola) yang belum punya sewa aktif dapat mengajukan selama kamar tersedia
 *  - Beberapa orang dapat mengajukan kamar yang sama secara bersamaan
 *  - Satu user tidak boleh memiliki lebih dari 1 pengajuan berstatus 'menunggu' untuk kamar yang sama
 */
router.post('/', authenticate, async (req, res) => {
  await syncUsersFromDb(users);

  if (req.user.role === 'pengelola') {
    return res.status(403).json({
      status: false,
      success: false,
      message: 'Akun pengelola tidak dapat mengajukan hunian kamar',
    });
  }

  const { kamarId, tanggalMasuk, catatan } = req.body;
  const kId = parseInt(kamarId, 10);
  if (!kId) {
    return res.status(400).json({
      status: false,
      success: false,
      message: 'kamarId wajib diisi',
    });
  }

  const room = kamar.find((k) => k.id === kId);
  if (!room) {
    return res.status(404).json({
      status: false,
      success: false,
      message: 'Kamar tidak ditemukan',
    });
  }

  if (!isKamarTersedia(room)) {
    return res.status(409).json({
      status: false,
      success: false,
      message: 'Kamar sudah tidak tersedia untuk diajukan',
    });
  }

  const activeRental = penghuni.find((s) => s.userId === req.user.id && s.status === 'aktif');
  if (activeRental) {
    return res.status(409).json({
      status: false,
      success: false,
      message: 'Anda sudah memiliki sewa kamar aktif saat ini',
    });
  }

  const duplicatePending = pengajuan.find(
    (p) => p.userId === req.user.id && p.kamarId === kId && p.status === 'menunggu'
  );
  if (duplicatePending) {
    return res.status(409).json({
      status: false,
      success: false,
      message: 'Anda sudah mengajukan hunian untuk kamar ini dan sedang menunggu keputusan pengelola',
    });
  }

  const nowIso = new Date().toISOString();
  const nowDate = nowIso.split('T')[0];
  const newId = pengajuan.length > 0 ? Math.max(...pengajuan.map((p) => p.id)) + 1 : 1;

  const item = {
    id: newId,
    userId: req.user.id,
    kamarId: kId,
    tanggalMasuk: tanggalMasuk ? String(tanggalMasuk).trim() : nowDate,
    catatan: catatan ? String(catatan).trim() : '',
    status: 'menunggu',
    catatanPengelola: null,
    createdAt: nowIso,
    updatedAt: nowIso,
  };

  pengajuan.push(item);

  const kodeKamar = room.kode || room.nomor || String(kId);
  const pengelolaUsers = users.filter((u) => u.role === 'pengelola');
  pengelolaUsers.forEach((p) => {
    buatNotifikasi(
      p.id,
      'pengajuan',
      'Pengajuan Hunian Baru',
      `${req.user.nama} mengajukan hunian untuk Kamar ${kodeKamar}.`,
      { pengajuanId: newId, kamarId: kId, userId: req.user.id }
    );
  });

  return res.status(201).json({
    status: true,
    success: true,
    message: `Pengajuan hunian untuk Kamar ${kodeKamar} berhasil dikirim`,
    data: formatPengajuan(item),
  });
});

/**
 * GET /api/v1/pengajuan/saya
 * Fitur: Daftar pengajuan hunian milik user yang login
 * Akses: Semua user yang login
 */
router.get('/saya', authenticate, async (req, res) => {
  await syncUsersFromDb(users);

  const list = pengajuan
    .filter((p) => p.userId === req.user.id)
    .map(formatPengajuan)
    .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt) || b.id - a.id);

  return res.status(200).json({
    status: true,
    success: true,
    message: 'Data pengajuan hunian saya berhasil diambil',
    data: list,
  });
});

/**
 * GET /api/v1/pengajuan
 * Fitur: Daftar semua pengajuan hunian untuk dikelola pemilik kos
 * Akses: Pengelola
 * Query params: ?status=menunggu&kamarId=4 (opsional)
 */
router.get('/', authenticate, authorize('pengelola'), async (req, res) => {
  await syncUsersFromDb(users);
  const { status, kamarId } = req.query;

  let list = pengajuan.map(formatPengajuan);

  if (status) {
    const st = String(status).trim().toLowerCase();
    list = list.filter((p) => (p.status || '').toLowerCase() === st);
  }
  if (kamarId) {
    const kId = parseInt(kamarId, 10);
    if (kId) list = list.filter((p) => p.kamarId === kId);
  }

  list.sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt) || b.id - a.id);

  return res.status(200).json({
    status: true,
    success: true,
    message: 'Data pengajuan hunian berhasil diambil',
    data: list,
  });
});

/**
 * PATCH /api/v1/pengajuan/:id/keputusan
 * Fitur: Pengelola menyetujui atau menolak pengajuan hunian
 * Akses: Pengelola
 * Body: { keputusan: 'disetujui' | 'ditolak', catatan?, hargaDisepakati?, deposit?, tanggalMasuk?, tanggalSelesai? }
 * Efek jika disetujui:
 *  - Calon penghuni terpilih dibuatkan kontrak sewa aktif & status kamar menjadi 'terisi'
 *  - Role calon penghuni terpilih berubah menjadi 'penghuni' (di memori & database MySQL)
 *  - Semua pengajuan 'menunggu' lain untuk kamar yang sama OTOMATIS ditolak & role mereka tetap 'calon_penghuni'
 */
router.patch('/:id/keputusan', authenticate, authorize('pengelola'), async (req, res) => {
  await syncUsersFromDb(users);
  const id = parseInt(req.params.id, 10);
  const item = pengajuan.find((p) => p.id === id);

  if (!item) {
    return res.status(404).json({
      status: false,
      success: false,
      message: 'Data pengajuan tidak ditemukan',
    });
  }

  if (item.status !== 'menunggu') {
    return res.status(400).json({
      status: false,
      success: false,
      message: `Pengajuan ini sudah diproses sebelumnya dengan status '${item.status}'`,
    });
  }

  const { keputusan, catatan, hargaDisepakati, deposit, tanggalMasuk, tanggalSelesai } = req.body;
  if (keputusan !== 'disetujui' && keputusan !== 'ditolak') {
    return res.status(400).json({
      status: false,
      success: false,
      message: "Keputusan tidak valid. Gunakan 'disetujui' atau 'ditolak'",
    });
  }

  const nowIso = new Date().toISOString();
  const room = kamar.find((k) => k.id === item.kamarId);
  const targetUser = users.find((u) => u.id === item.userId);
  const kodeKamar = room ? (room.kode || room.nomor) : String(item.kamarId);

  if (keputusan === 'ditolak') {
    item.status = 'ditolak';
    item.catatanPengelola = catatan ? String(catatan).trim() : 'Pengajuan hunian ditolak oleh pengelola';
    item.updatedAt = nowIso;

    buatNotifikasi(
      item.userId,
      'pengajuan',
      'Pengajuan Hunian Ditolak',
      `Pengajuan hunian Anda untuk Kamar ${kodeKamar} ditolak. ${item.catatanPengelola}`,
      { pengajuanId: item.id, kamarId: item.kamarId, status: 'ditolak' }
    );

    return res.status(200).json({
      status: true,
      success: true,
      message: 'Pengajuan hunian ditolak',
      data: { pengajuan: formatPengajuan(item) },
    });
  }

  // Keputusan === 'disetujui'
  if (!room || !isKamarTersedia(room)) {
    return res.status(409).json({
      status: false,
      success: false,
      message: 'Kamar sudah tidak tersedia (terisi atau dalam perawatan)',
    });
  }

  if (!targetUser) {
    return res.status(404).json({
      status: false,
      success: false,
      message: 'Pengguna pengaju tidak ditemukan',
    });
  }

  const existingActive = penghuni.find((s) => s.userId === item.userId && s.status === 'aktif');
  if (existingActive) {
    return res.status(409).json({
      status: false,
      success: false,
      message: 'Calon penghuni ini sudah memiliki sewa kamar aktif lain',
    });
  }

  // 1. Buat kontrak sewa aktif
  const tglMulai = (tanggalMasuk && String(tanggalMasuk).trim()) || item.tanggalMasuk || nowIso.split('T')[0];
  const nominalDisepakati = hargaDisepakati !== undefined ? Number(hargaDisepakati) : room.harga;
  const newSewaId = penghuni.length > 0 ? Math.max(...penghuni.map((s) => s.id)) + 1 : 1;

  const newSewa = {
    id: newSewaId,
    userId: targetUser.id,
    kamarId: room.id,
    nama: targetUser.nama,
    noHp: targetUser.noHp,
    hargaDisepakati: nominalDisepakati,
    deposit: deposit !== undefined ? Number(deposit) : 0,
    tanggalMulai: tglMulai,
    tanggalMasuk: tglMulai,
    tanggalSelesai: tanggalSelesai ? String(tanggalSelesai).trim() : null,
    status: 'aktif',
  };
  penghuni.push(newSewa);

  // 2. Status kamar -> terisi
  room.status = 'terisi';

  // 3. Role user terpilih -> 'penghuni' (di memori & MySQL)
  if (targetUser.role !== 'pengelola') {
    targetUser.role = 'penghuni';
    await updateUserRoleInDb(targetUser.id, 'penghuni');
  }

  // 4. Setujui pengajuan ini
  item.status = 'disetujui';
  item.catatanPengelola = catatan ? String(catatan).trim() : 'Pengajuan disetujui, selamat menempati kamar!';
  item.updatedAt = nowIso;

  buatNotifikasi(
    targetUser.id,
    'pengajuan',
    'Pengajuan Hunian Disetujui',
    `Selamat! Pengajuan hunian Anda untuk Kamar ${kodeKamar} telah disetujui. Status akun Anda kini adalah Penghuni.`,
    { pengajuanId: item.id, kamarId: room.id, sewaId: newSewaId, status: 'disetujui' }
  );

  // 5. Otomatis tolak semua pengajuan 'menunggu' lain untuk kamar yang sama (role mereka TETAP calon_penghuni)
  let jumlahOtomatisDitolak = 0;
  pengajuan.forEach((other) => {
    if (other.id === item.id || other.status !== 'menunggu') return;
    if (other.kamarId === room.id) {
      other.status = 'ditolak';
      other.catatanPengelola = 'Kamar telah ditempati oleh penghuni lain yang dipilih pengelola';
      other.updatedAt = nowIso;
      jumlahOtomatisDitolak++;
      buatNotifikasi(
        other.userId,
        'pengajuan',
        'Pengajuan Hunian Ditolak',
        `Pengajuan hunian Anda untuk Kamar ${kodeKamar} ditolak otomatis karena kamar telah ditempati penghuni lain.`,
        { pengajuanId: other.id, kamarId: room.id, status: 'ditolak' }
      );
    } else if (other.userId === targetUser.id) {
      // Pengajuan lain milik user yang baru diterima di kamar ini juga ditutup
      other.status = 'ditolak';
      other.catatanPengelola = `Anda telah diterima di Kamar ${kodeKamar}`;
      other.updatedAt = nowIso;
    }
  });

  return res.status(200).json({
    status: true,
    success: true,
    message: `Pengajuan disetujui. ${targetUser.nama} kini menghuni Kamar ${kodeKamar}${jumlahOtomatisDitolak > 0 ? ` dan ${jumlahOtomatisDitolak} pengajuan lain otomatis ditolak` : ''}.`,
    data: {
      pengajuan: formatPengajuan(item),
      sewa: newSewa,
      kamar: room,
      user: {
        id: targetUser.id,
        nama: targetUser.nama,
        email: targetUser.email,
        role: targetUser.role,
      },
      jumlahOtomatisDitolak,
    },
  });
});

module.exports = router;
