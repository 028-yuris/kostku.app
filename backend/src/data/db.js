const path = require('path');

// Muat backend/.env (DB_HOST, DB_PORT, DB_USER, DB_PASSWORD, DB_NAME)
try {
  process.loadEnvFile(path.join(__dirname, '..', '..', '.env'));
} catch {
  /* .env opsional */
}

let pool = null;

function getPool() {
  if (!pool) {
    const mysql = require('mysql2/promise');
    pool = mysql.createPool({
      host: process.env.DB_HOST || 'localhost',
      port: Number(process.env.DB_PORT || 3306),
      user: process.env.DB_USER || 'root',
      password: process.env.DB_PASSWORD || '',
      database: process.env.DB_NAME || 'kostku_db',
      waitForConnections: true,
      connectionLimit: 5,
    });
  }
  return pool;
}

async function syncUsersFromDb(usersCache) {
  try {
    const [rows] = await getPool().query('SELECT id, nama, email, no_hp, role FROM users ORDER BY id ASC');
    for (const row of rows) {
      const synced = {
        id: row.id,
        role: row.role,
        nama: row.nama,
        email: row.email,
        noHp: row.no_hp || '',
      };
      const idx = usersCache.findIndex((u) => u.id === synced.id);
      if (idx >= 0) usersCache[idx] = { ...usersCache[idx], ...synced };
      else usersCache.push(synced);
    }
  } catch (err) {
    console.error('[db] Gagal sinkronisasi users:', err.message);
  }
}

async function updateUserRoleInDb(userId, role) {
  try {
    await getPool().query('UPDATE users SET role = ? WHERE id = ?', [role, Number(userId)]);
  } catch (err) {
    console.error('[db] Gagal memperbarui role user:', err.message);
  }
}

module.exports = { getPool, syncUsersFromDb, updateUserRoleInDb };
