const express = require('express');
const cors = require('cors');
const path = require('path');

try {
  process.loadEnvFile(path.join(__dirname, '../.env'));
} catch {
  /* .env opsional */
}

const app = express();
const port = 3000;

// CORS - Mengizinkan origin web (misalnya http://localhost:5173) dan mobile/Postman
app.use(cors({
  origin: (origin, callback) => {
    if (!origin || /^https?:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(origin)) {
      return callback(null, true);
    }
    return callback(null, true);
  },
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
}));

app.use(express.json());
app.use('/uploads', express.static(path.join(__dirname, '../uploads')));
const authRouter = require('./routes/auth');
const kamarRouter = require('./routes/kamar');
const kosRouter = require('./routes/kos');
const penghuniRouter = require('./routes/penghuni');
const sewaRouter = require('./routes/sewa');
const tagihanRouter = require('./routes/tagihan');
const pembayaranRouter = require('./routes/pembayaran');
const tiketRouter = require('./routes/tiket');
const notifikasiRouter = require('./routes/notifikasi');
const dasborRouter = require('./routes/dasbor');
const pengajuanRouter = require('./routes/pengajuan');
const { mulaiSchedulerPengingat } = require('./jobs/pengingatTagihan');

app.use('/api/v1/auth', authRouter);
app.use('/api/v1/kamar', kamarRouter);
app.use('/api/v1/kos', kosRouter);
app.use('/api/v1/penghuni', penghuniRouter);
app.use('/api/v1/sewa', sewaRouter);
app.use('/api/v1/tagihan', tagihanRouter);
app.use('/api/v1/pembayaran', pembayaranRouter);
app.use('/api/v1/tiket', tiketRouter);
app.use('/api/v1/notifikasi', notifikasiRouter);
app.use('/api/v1/dasbor', dasborRouter);
app.use('/api/v1/pengajuan', pengajuanRouter);

// Jalankan scheduler pengingat jatuh tempo
mulaiSchedulerPengingat();

const { resetMockData } = require('./data/mock');

app.get('/api/v1', (_req, res) => {
  res.status(200).json({
    success: true,
    message: 'Kostku API v1',
  });
});

app.post('/api/v1/seed', (_req, res) => {
  const counts = resetMockData();
  res.status(200).json({
    success: true,
    message: 'Database berhasil di-reset ke data awal',
    data: counts,
  });
});

if (require.main === module) {
  app.listen(port, () => {
    console.log(`Server berjalan di http://localhost:${port}`);
  });
}

module.exports = app;