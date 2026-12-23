/**
 * Data Mock Kostku
 * Digunakan sebagai sumber data (in-memory database) untuk testing Postman, Emulator, dan Web.
 */

const initialUsers = [
  { id: 1, role: 'pengelola', nama: 'Hendra Wijaya', email: 'hendra@kostku.test', noHp: '081234567890', password: 'password123' },
  { id: 2, role: 'penghuni', nama: 'Alya Putri', email: 'alya@kostku.test', noHp: '081211110001', password: 'password123' },
  { id: 3, role: 'penghuni', nama: 'Bima Saputra', email: 'bima@kostku.test', noHp: '081211110002', password: 'password123' },
  { id: 4, role: 'penghuni', nama: 'Citra Dewi', email: 'citra@kostku.test', noHp: '081211110003', password: 'password123' },
  { id: 5, role: 'calon_penghuni', nama: 'Doni Pratama', email: 'doni@kostku.test', noHp: '081211110004', password: 'password123' },
];

const initialKamar = [
  {
    id: 1,
    kode: '101',
    nomor: '101',
    lantai: 1,
    luas: '3x4 m',
    tipe: 'Standard',
    harga: 1200000,
    fasilitas: ['Kasur Single', 'Lemari Pakaian', 'Wi-Fi', 'Kamar Mandi Luar'],
    status: 'terisi',
    deskripsi: 'Kamar lantai 1 dengan sirkulasi udara baik dan dekat dengan dapur bersama.',
    foto: ['https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?w=600']
  },
  {
    id: 2,
    kode: '102',
    nomor: '102',
    lantai: 1,
    luas: '3.5x4 m',
    tipe: 'Deluxe',
    harga: 1600000,
    fasilitas: ['AC', 'Kasur Springbed', 'Lemari Pakaian', 'Meja Belajar', 'Wi-Fi', 'Kamar Mandi Dalam'],
    status: 'terisi',
    deskripsi: 'Kamar deluxe dengan kamar mandi dalam dan pendingin ruangan AC.',
    foto: ['https://images.unsplash.com/photo-1598928506311-c55ded91a20c?w=600']
  },
  {
    id: 3,
    kode: '201',
    nomor: '201',
    lantai: 2,
    luas: '3.5x4 m',
    tipe: 'Deluxe',
    harga: 1600000,
    fasilitas: ['AC', 'Kasur Springbed', 'Lemari Pakaian', 'Meja Belajar', 'Wi-Fi', 'Kamar Mandi Dalam'],
    status: 'terisi',
    deskripsi: 'Kamar deluxe lantai 2 dengan pencahayaan alami yang luas.',
    foto: ['https://images.unsplash.com/photo-1598928506311-c55ded91a20c?w=600']
  },
  {
    id: 4,
    kode: '202',
    nomor: '202',
    lantai: 2,
    luas: '4x5 m',
    tipe: 'VIP',
    harga: 2000000,
    fasilitas: ['AC', 'Water Heater', 'Smart TV', 'Kasur Queen', 'Kamar Mandi Dalam', 'Balkon Pribadi', 'Wi-Fi'],
    status: 'tersedia',
    deskripsi: 'Kamar VIP paling luas dengan balkon pribadi dan fasilitas lengkap.',
    foto: ['https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?w=600']
  },
  {
    id: 5,
    kode: '203',
    nomor: '203',
    lantai: 2,
    luas: '3x4 m',
    tipe: 'Standard',
    harga: 1200000,
    fasilitas: ['Kasur Single', 'Lemari Pakaian', 'Wi-Fi', 'Kamar Mandi Luar'],
    status: 'tersedia',
    deskripsi: 'Kamar standard nyaman dan tenang di lantai 2.',
    foto: ['https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?w=600']
  },
];

const initialPenghuni = [
  {
    id: 1,
    userId: 2,
    kamarId: 1,
    nama: 'Alya Putri',
    noHp: '081211110001',
    hargaDisepakati: 1200000,
    tanggalMulai: '2026-01-01',
    tanggalSelesai: '2026-12-31',
    status: 'aktif'
  },
  {
    id: 2,
    userId: 3,
    kamarId: 2,
    nama: 'Bima Saputra',
    noHp: '081211110002',
    hargaDisepakati: 1600000,
    tanggalMulai: '2026-02-01',
    tanggalSelesai: '2026-12-31',
    status: 'aktif'
  },
  {
    id: 3,
    userId: 4,
    kamarId: 3,
    nama: 'Citra Dewi',
    noHp: '081211110003',
    hargaDisepakati: 1600000,
    tanggalMulai: '2026-03-01',
    tanggalSelesai: '2026-12-31',
    status: 'aktif'
  },
];

const initialTagihan = [
  {
    id: 1,
    sewaId: 1,
    userId: 2,
    kamarId: 1,
    periode: '2026-10',
    bulan: 'Oktober 2026',
    nominal: 1200000,
    jatuhTempo: '2026-10-10',
    status: 'lunas',
    catatan: 'Tagihan sewa kamar 101 Oktober 2026'
  },
  {
    id: 2,
    sewaId: 2,
    userId: 3,
    kamarId: 2,
    periode: '2026-10',
    bulan: 'Oktober 2026',
    nominal: 1600000,
    jatuhTempo: '2026-10-10',
    status: 'menunggu_verifikasi',
    catatan: 'Tagihan sewa kamar 102 Oktober 2026'
  },
  {
    id: 3,
    sewaId: 3,
    userId: 4,
    kamarId: 3,
    periode: '2026-10',
    bulan: 'Oktober 2026',
    nominal: 1600000,
    jatuhTempo: '2026-10-05',
    status: 'belum_lunas',
    catatan: 'Tagihan sewa kamar 201 Oktober 2026 (Menunggak)'
  },
  {
    id: 4,
    sewaId: 1,
    userId: 2,
    kamarId: 1,
    periode: '2026-11',
    bulan: 'November 2026',
    nominal: 1200000,
    jatuhTempo: '2026-11-10',
    status: 'belum_lunas',
    catatan: 'Tagihan sewa kamar 101 November 2026'
  },
];

const initialPembayaran = [
  {
    id: 1,
    tagihanId: 1,
    userId: 2,
    nominal: 1200000,
    metode: 'Transfer Bank BCA',
    buktiFoto: 'https://placehold.co/600x800/png?text=Bukti+Transfer+Alya',
    tanggalBayar: '2026-10-08T09:30:00Z',
    status: 'diterima',
    catatan: 'Pembayaran valid dan telah diverifikasi'
  },
  {
    id: 2,
    tagihanId: 2,
    userId: 3,
    nominal: 1600000,
    metode: 'Transfer Bank Mandiri',
    buktiFoto: 'https://placehold.co/600x800/png?text=Bukti+Transfer+Bima',
    tanggalBayar: '2026-10-10T14:15:00Z',
    status: 'menunggu',
    catatan: 'Menunggu verifikasi pengelola'
  },
];

const initialTiket = [
  {
    id: 1,
    userId: 2,
    kamarId: 1,
    kategori: 'air',
    judul: 'Kran wastafel bocor',
    deskripsi: 'Kran air di wastafel menetes terus dan tidak bisa ditutup rapat.',
    foto: 'https://placehold.co/600x400/png?text=Foto+Kran+Bocor',
    status: 'selesai',
    penanganan: 'Kran diganti baru oleh teknisi pada 13 Oktober 2026',
    riwayat: [
      { status: 'pending', catatan: 'Laporan kerusakan dibuat', tanggal: '2026-10-12T10:00:00Z' },
      { status: 'diproses', catatan: 'Teknisi dijadwalkan datang', tanggal: '2026-10-12T14:00:00Z' },
      { status: 'selesai', catatan: 'Kran diganti baru oleh teknisi pada 13 Oktober 2026', tanggal: '2026-10-13T11:00:00Z' },
    ],
    tanggalLapor: '2026-10-12T10:00:00Z'
  },
  {
    id: 2,
    userId: 3,
    kamarId: 2,
    kategori: 'elektronik',
    judul: 'AC kurang dingin',
    deskripsi: 'AC sudah diatur 16 derajat tapi hembusan angin kurang dingin.',
    foto: 'https://placehold.co/600x400/png?text=Foto+AC',
    status: 'diproses',
    penanganan: 'Jadwal servis pembersihan AC diagendakan besok siang',
    riwayat: [
      { status: 'pending', catatan: 'Laporan kerusakan dibuat', tanggal: '2026-10-25T11:20:00Z' },
      { status: 'diproses', catatan: 'Jadwal servis pembersihan AC diagendakan besok siang', tanggal: '2026-10-25T14:00:00Z' },
    ],
    tanggalLapor: '2026-10-25T11:20:00Z'
  },
  {
    id: 3,
    userId: 4,
    kamarId: 3,
    kategori: 'listrik',
    judul: 'Lampu kamar mandi mati',
    deskripsi: 'Bohlam lampu kamar mandi padam tadi pagi.',
    foto: 'https://placehold.co/600x400/png?text=Foto+Lampu+Mati',
    status: 'pending',
    penanganan: null,
    riwayat: [
      { status: 'pending', catatan: 'Laporan kerusakan dibuat', tanggal: '2026-10-27T08:00:00Z' },
    ],
    tanggalLapor: '2026-10-27T08:00:00Z'
  },
];

const initialNotifikasi = [
  {
    id: 1,
    userId: 2,
    tipe: 'tagihan',
    judul: 'Tagihan Baru Diterbitkan',
    isi: 'Tagihan sewa bulan Oktober 2026 sebesar Rp 1.200.000 telah terbit.',
    ref: { tagihanId: 1 },
    dibaca: true,
    createdAt: '2026-10-01T08:00:00Z',
  },
  {
    id: 2,
    userId: 3,
    tipe: 'tiket',
    judul: 'Tiket Diproses',
    isi: 'Laporan kerusakan AC kurang dingin sedang dijadwalkan untuk perbaikan.',
    ref: { tiketId: 2 },
    dibaca: false,
    createdAt: '2026-10-25T12:00:00Z',
  },
];

const initialPengajuan = [];

const initialInfoKos = {
  nama: 'Kostku Babarsari',
  alamat: 'Jl. Babarsari No. 42, Sleman, D.I. Yogyakarta',
  kontakWhatsApp: '081234567890',
  whatsapp: 'https://wa.me/6281234567890',
  telepon: '081234567890',
  namaPengelola: 'Hendra Wijaya',
  jamKunjung: '08:00 - 21:00 WIB',
  aturan: [
    'Dilarang merokok di dalam kamar ber-AC.',
    'Tamu lawan jenis dilarang menginap.',
    'Jam tenang berlaku mulai pukul 22:00 WIB.',
    'Menjaga kebersihan area bersama (dapur & tempat jemur).',
  ],
  rekening: {
    bank: 'BCA',
    nomorRekening: '1234567890',
    atasNama: 'Hendra Wijaya',
  },
  tanggalJatuhTempo: 10,
  deskripsi: 'Kos eksklusif dan nyaman di dekat kampus dengan fasilitas lengkap dan keamanan 24 jam.',
};

const aturanKost = initialInfoKos.aturan;

const kontakPengelola = {
  nama: initialInfoKos.namaPengelola,
  telepon: initialInfoKos.telepon,
  whatsapp: initialInfoKos.whatsapp,
  alamat: initialInfoKos.alamat,
};

const infoKos = {
  ...initialInfoKos,
  aturan: [...initialInfoKos.aturan],
  rekening: { ...initialInfoKos.rekening },
};

// Data mutable in-memory
const users = [...initialUsers];
const kamar = [...initialKamar];
const penghuni = [...initialPenghuni];
const tagihan = [...initialTagihan];
const pembayaran = [...initialPembayaran];
const tiket = [...initialTiket];
const notifikasi = [...initialNotifikasi];
const pengajuan = [...initialPengajuan];

// Helper pembuat notifikasi
const buatNotifikasi = (userId, tipe, judul, isi, ref = null) => {
  const newNotifikasi = {
    id: notifikasi.length > 0 ? notifikasi[notifikasi.length - 1].id + 1 : 1,
    userId: Number(userId),
    tipe: tipe || 'info',
    judul,
    isi,
    ref: ref !== undefined ? ref : null,
    dibaca: false,
    createdAt: new Date().toISOString(),
  };

  notifikasi.push(newNotifikasi);
  return newNotifikasi;
};

// Fungsi untuk me-reset data ke kondisi awal
const resetMockData = () => {
  users.length = 0;
  users.push(...initialUsers);

  kamar.length = 0;
  kamar.push(...initialKamar.map((k) => ({
    ...k,
    foto: Array.isArray(k.foto) ? [...k.foto] : (k.foto ? [k.foto] : []),
    fasilitas: Array.isArray(k.fasilitas) ? [...k.fasilitas] : [],
  })));

  penghuni.length = 0;
  penghuni.push(...initialPenghuni.map((p) => ({ ...p })));

  tagihan.length = 0;
  tagihan.push(...initialTagihan.map((t) => ({ ...t })));

  pembayaran.length = 0;
  pembayaran.push(...initialPembayaran.map((p) => ({ ...p })));

  tiket.length = 0;
  tiket.push(...initialTiket.map((t) => ({ ...t })));

  notifikasi.length = 0;
  notifikasi.push(...initialNotifikasi);

  pengajuan.length = 0;
  pengajuan.push(...initialPengajuan.map((p) => ({ ...p })));

  Object.assign(infoKos, {
    ...initialInfoKos,
    aturan: [...initialInfoKos.aturan],
    rekening: { ...initialInfoKos.rekening },
  });

  return {
    usersCount: users.length,
    kamarCount: kamar.length,
    penghuniCount: penghuni.length,
    tagihanCount: tagihan.length,
    pembayaranCount: pembayaran.length,
    tiketCount: tiket.length,
    notifikasiCount: notifikasi.length,
  };
};

module.exports = {
  // Entitas utama
  users,
  kamar,
  penghuni,
  tagihan,
  pembayaran,
  tiket,
  notifikasi,
  pengajuan,
  infoKos,
  kos: infoKos,
  aturanKost,
  kontakPengelola,

  // Alias bahasa Inggris untuk fleksibilitas
  rooms: kamar,
  tenants: penghuni,
  sewa: penghuni,
  leases: penghuni,
  bills: tagihan,
  payments: pembayaran,
  tickets: tiket,
  notifications: notifikasi,

  // Helper
  buatNotifikasi,
  resetMockData,
};