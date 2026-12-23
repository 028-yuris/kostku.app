const express = require('express');
const { penghuni, kamar, users, pengajuan, buatNotifikasi } = require('../data/mock');
const { syncUsersFromDb, updateUserRoleInDb } = require('../data/db');
const { authenticate, authorize } = require('../middleware/auth');

const router = express.Router();

/**
 * GET /api/v1/sewa
 * Fitur: Daftar sewa
 * Akses: Pengelola
 * Query params: ?status=aktif (opsional)
 */
router.get('/', authenticate, authorize('pengelola'), async (req, res) => {
  await syncUsersFromDb(users);
  const { status } = req.query;

  let hasil = penghuni.map((s) => {
    const user = users.find((u) => u.id === s.userId);
    const room = kamar.find((k) => k.id === s.kamarId);

    return {
      ...s,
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
            tipe: room.tipe,
            harga: room.harga,
            status: room.status,
          }
        : null,
    };
  });

  if (status) {
    hasil = hasil.filter((s) => s.status.toLowerCase() === status.trim().toLowerCase());
  }

  return res.status(200).json({
    status: true,
    success: true,
    message: 'Data sewa berhasil diambil',
    data: hasil,
  });
});

/**
 * POST /api/v1/sewa
 * Fitur 10: Menempatkan penghuni ke kamar
 * Akses: Pengelola
 * Efek:
 *  - Buat data sewa baru berstatus 'aktif'
 *  - Ubah role user menjadi 'penghuni' (di memori & database MySQL)
 *  - Status kamar berubah menjadi 'terisi'
 *  - Otomatis selesaikan/tolak pengajuan menunggu lain untuk kamar yang sama
 */
router.post('/', authenticate, authorize('pengelola'), async (req, res) => {
  await syncUsersFromDb(users);
  const { userId, kamarId, tanggalMasuk, hargaDisepakati, deposit, tanggalSelesai } = req.body;

  if (!userId || !kamarId) {
    return res.status(400).json({
      status: false,
      success: false,
      message: 'userId dan kamarId wajib diisi',
    });
  }

  const uId = parseInt(userId, 10);
  const kId = parseInt(kamarId, 10);

  const targetUser = users.find((u) => u.id === uId);
  if (!targetUser) {
    return res.status(404).json({
      status: false,
      success: false,
      message: 'Pengguna tidak ditemukan',
    });
  }

  const targetKamar = kamar.find((k) => k.id === kId);
  if (!targetKamar) {
    return res.status(404).json({
      status: false,
      success: false,
      message: 'Kamar tidak ditemukan',
    });
  }

  // Validasi: kamar tidak boleh terisi atau perawatan
  const kamarStatus = (targetKamar.status || '').toLowerCase();
  if (kamarStatus === 'terisi') {
    return res.status(409).json({
      status: false,
      success: false,
      message: 'Kamar sudah terisi oleh penghuni lain',
    });
  }
  if (kamarStatus === 'perawatan') {
    return res.status(409).json({
      status: false,
      success: false,
      message: 'Kamar sedang dalam masa perawatan',
    });
  }

  // Validasi: user belum punya sewa aktif
  const existingActive = penghuni.find((s) => s.userId === uId && s.status === 'aktif');
  if (existingActive) {
    return res.status(409).json({
      status: false,
      success: false,
      message: 'Pengguna sudah memiliki sewa aktif pada kamar lain',
    });
  }

  const nowStr = new Date().toISOString().split('T')[0];
  const tglMulai = tanggalMasuk ? String(tanggalMasuk).trim() : nowStr;
  const nominalDisepakati = hargaDisepakati !== undefined ? Number(hargaDisepakati) : targetKamar.harga;

  const newId = penghuni.length > 0 ? Math.max(...penghuni.map((s) => s.id)) + 1 : 1;

  const newSewa = {
    id: newId,
    userId: uId,
    kamarId: kId,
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

  // Efek 1: status kamar menjadi terisi
  targetKamar.status = 'terisi';

  // Efek 2: ubah role user menjadi 'penghuni' (di memori & database MySQL)
  if (targetUser.role !== 'pengelola') {
    targetUser.role = 'penghuni';
    await updateUserRoleInDb(uId, 'penghuni');
  }

  // Efek 3: sinkronisasi pengajuan menunggu untuk kamar ini / user ini
  const nowIso = new Date().toISOString();
  const kodeKamar = targetKamar.kode || targetKamar.nomor || String(kId);
  pengajuan.forEach((p) => {
    if (p.status !== 'menunggu') return;
    if (p.kamarId === kId && p.userId === uId) {
      p.status = 'disetujui';
      p.catatanPengelola = 'Penempatan kamar telah disetujui pengelola';
      p.updatedAt = nowIso;
    } else if (p.kamarId === kId) {
      p.status = 'ditolak';
      p.catatanPengelola = 'Kamar telah ditempati oleh penghuni lain yang dipilih pengelola';
      p.updatedAt = nowIso;
      buatNotifikasi(
        p.userId,
        'pengajuan',
        'Pengajuan Hunian Ditolak',
        `Pengajuan hunian Anda untuk Kamar ${kodeKamar} ditolak karena kamar telah ditempati penghuni lain.`,
        { pengajuanId: p.id, kamarId: kId, status: 'ditolak' }
      );
    } else if (p.userId === uId) {
      p.status = 'ditolak';
      p.catatanPengelola = `Anda telah ditempatkan di Kamar ${kodeKamar}`;
      p.updatedAt = nowIso;
    }
  });

  buatNotifikasi(
    uId,
    'sewa',
    'Penempatan Kamar Berhasil',
    `Anda telah ditempatkan di Kamar ${kodeKamar}. Status akun Anda sekarang adalah Penghuni.`,
    { sewaId: newId, kamarId: kId }
  );

  return res.status(201).json({
    status: true,
    success: true,
    message: 'Penghuni berhasil ditempatkan ke kamar',
    data: {
      sewa: newSewa,
      kamar: targetKamar,
      user: {
        id: targetUser.id,
        nama: targetUser.nama,
        email: targetUser.email,
        role: targetUser.role,
      },
    },
  });
});

/**
 * PATCH /api/v1/sewa/:id/akhiri
 * Fitur: Mengakhiri sewa
 * Akses: Pengelola
 * Efek:
 *  - Mengisi tanggalSelesai, status sewa menjadi 'selesai'
 *  - Kamar kembali kosong ('tersedia')
 *  - Role user berubah kembali menjadi 'calon_penghuni' (jika tidak punya sewa aktif lain)
 */
router.patch('/:id/akhiri', authenticate, authorize('pengelola'), async (req, res) => {
  await syncUsersFromDb(users);
  const id = parseInt(req.params.id, 10);
  const sewaItem = penghuni.find((s) => s.id === id);

  if (!sewaItem) {
    return res.status(404).json({
      status: false,
      success: false,
      message: 'Data sewa tidak ditemukan',
    });
  }

  const { tanggalSelesai } = req.body;
  const nowStr = new Date().toISOString().split('T')[0];

  // 1. Perbarui data sewa
  sewaItem.tanggalSelesai = tanggalSelesai ? String(tanggalSelesai).trim() : nowStr;
  sewaItem.status = 'selesai';

  // 2. Efek: Kamar kembali kosong ('tersedia')
  const room = kamar.find((k) => k.id === sewaItem.kamarId);
  if (room) {
    room.status = 'tersedia';
  }

  // 3. Efek: Ubah role user kembali menjadi 'calon_penghuni' jika tidak ada sewa aktif lain
  const hasOtherActive = penghuni.some((s) => s.userId === sewaItem.userId && s.status === 'aktif');
  const targetUser = users.find((u) => u.id === sewaItem.userId);
  if (!hasOtherActive && targetUser && targetUser.role !== 'pengelola') {
    targetUser.role = 'calon_penghuni';
    await updateUserRoleInDb(targetUser.id, 'calon_penghuni');
  }

  const kodeKamar = room ? (room.kode || room.nomor) : String(sewaItem.kamarId);
  buatNotifikasi(
    sewaItem.userId,
    'sewa',
    'Masa Sewa Diakhiri',
    `Kontrak sewa Anda di Kamar ${kodeKamar} telah diakhiri oleh pengelola. Status akun Anda kini kembali menjadi Calon Penghuni.`,
    { sewaId: sewaItem.id, kamarId: sewaItem.kamarId }
  );

  return res.status(200).json({
    status: true,
    success: true,
    message: 'Sewa berhasil diakhiri, kamar kembali berstatus tersedia dan status akun berubah menjadi calon penghuni',
    data: {
      sewa: sewaItem,
      kamar: room || null,
      user: targetUser
        ? {
            id: targetUser.id,
            nama: targetUser.nama,
            email: targetUser.email,
            role: targetUser.role,
          }
        : null,
    },
  });
});

module.exports = router;
