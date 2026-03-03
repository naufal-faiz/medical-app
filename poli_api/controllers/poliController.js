const db = require("../config/database");

function getHariSekarang() {
  const hari = [
    'Minggu',
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu'
  ];
  // Mengambil hari sesuai zona waktu Asia/Jakarta (WIB)
  const date = new Date(new Date().toLocaleString("en-US", { timeZone: "Asia/Jakarta" }));
  return hari[date.getDay()];
}

function getJamSekarang() {
  // Mengambil jam (HH:MM:SS) sesuai zona waktu Asia/Jakarta (WIB)
  const date = new Date(new Date().toLocaleString("en-US", { timeZone: "Asia/Jakarta", hour12: false }));
  return date.toTimeString().slice(0, 8);
}


exports.getAll = async (req, res) => {
  try {
    const hari = getHariSekarang();
    const jam = getJamSekarang();

    // Query ini mengecek status secara Real-Time
    // Poli dianggap 'aktif' HANYA JIKA:
    // 1. Status master poli 'aktif'
    // 2. Ada dokter yang statusnya 'aktif'
    // 3. Ada jadwal dokter di hari ini DAN jam sekarang masuk dalam range jadwal
    const [rows] = await db.query(`
      SELECT 
        p.id, 
        p.nama_poli, 
        CASE 
          WHEN p.status = 'nonaktif' THEN 'nonaktif' -- Jika admin menutup paksa, maka tutup
          WHEN EXISTS (
            SELECT 1 
            FROM jadwal_dokter jd
            JOIN dokter d ON d.id = jd.dokter_id
            WHERE d.poli_id = p.id 
            AND d.status = 'aktif' 
            AND jd.hari = ? 
            AND (
              (jd.jam_selesai > jd.jam_mulai AND ? BETWEEN jd.jam_mulai AND jd.jam_selesai) OR
              (jd.jam_selesai <= jd.jam_mulai AND ? >= jd.jam_mulai)
            )
          ) THEN 'aktif'
          ELSE 'nonaktif'
        END AS status
      FROM poli p ORDER BY status ASC
    `, [hari, jam, jam]);

    res.json(rows);
  } catch (error) {
    res.status(500).json({ message: "Server error", error: error.message });
  }
};

exports.getPoliAktif = async (req, res) => {
  // Fungsi ini sebenarnya sudah tercover oleh logika getAll di atas,
  // tapi kita sesuaikan agar konsisten mengembalikan poli yang benar-benar buka saja.
  try {
    const hari = getHariSekarang();
    const jam = getJamSekarang();

    const [rows] = await db.query(
      `
      SELECT 
        p.id,
        p.nama_poli,
        'aktif' as status
      FROM poli p
      JOIN dokter d 
        ON d.poli_id = p.id 
        AND d.status = 'aktif'
      JOIN jadwal_dokter jd 
        ON jd.dokter_id = d.id
        AND jd.hari = ?
        AND (
          (jd.jam_selesai > jd.jam_mulai AND ? BETWEEN jd.jam_mulai AND jd.jam_selesai) OR
          (jd.jam_selesai <= jd.jam_mulai AND ? >= jd.jam_mulai)
        )
      WHERE p.status = 'aktif'
      GROUP BY p.id
  `,
      [hari, jam, jam]
    );
    res.json(rows);
  } catch (error) {
    res.status(500).json({ message: "Server error", error: error.message });
  }
};

exports.getById = async (req, res) => {
  try {
    const { id } = req.params;
    const [rows] = await db.query("SELECT * FROM poli WHERE id = ?", [id]);
    if (rows.length === 0) {
      return res.status(404).json({ message: "Poli tidak ditemukan!" });
    }
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ message: "Server error", error: error.message });
  }
};

exports.getByName = async (req, res) => {
  try {
    const hari = getHariSekarang();
    const jam = getJamSekarang();
    const {row} = req.params

    // Query ini mengecek status secara Real-Time
    // Poli dianggap 'aktif' HANYA JIKA:
    // 1. Status master poli 'aktif'
    // 2. Ada dokter yang statusnya 'aktif'
    // 3. Ada jadwal dokter di hari ini DAN jam sekarang masuk dalam range jadwal
    const [rows] = await db.query(`
      SELECT 
        p.id, 
        p.nama_poli, 
        CASE 
          WHEN p.status = 'nonaktif' THEN 'nonaktif' -- Jika admin menutup paksa, maka tutup
          WHEN EXISTS (
            SELECT 1 
            FROM jadwal_dokter jd
            JOIN dokter d ON d.id = jd.dokter_id
            WHERE d.poli_id = p.id 
            AND d.status = 'aktif' 
            AND jd.hari = ? 
            AND (
              (jd.jam_selesai > jd.jam_mulai AND ? BETWEEN jd.jam_mulai AND jd.jam_selesai) OR
              (jd.jam_selesai <= jd.jam_mulai AND ? >= jd.jam_mulai)
            )
          ) THEN 'aktif'
          ELSE 'nonaktif'
        END AS status
      FROM poli p WHERE p.nama_poli LIKE ? ORDER BY status ASC
    `, [hari, jam, jam, `%${row}%`]);

    res.json(rows);
  } catch (error) {
    res.status(500).json({ message: "Server error", error: error.message });
  }
}

exports.create = async (req, res) => {
  try {
    const { nama_poli } = req.body;
    await db.query("INSERT INTO poli (nama_poli) VALUES (?)", [nama_poli]);
    res.json({ message: "Poli berhasil ditambahkan!" });
  } catch (error) {
    res.status(500).json({ message: "Server error", error: error.message });
  }
};

exports.update = async (req, res) => {
  try {
    const { id } = req.params;
    const { nama_poli } = req.body;
    const [result] = await db.query("UPDATE poli SET nama_poli = ? WHERE id = ?", [nama_poli, id]);
    if (result.affectedRows === 0) {
      return res.status(404).json({ message: "Poli tidak ditemukan!" });
    }
    res.json({ message: "Poli berhasil diupdate!" });
  } catch (error) {
    res.status(500).json({ message: "Server error", error: error.message });
  }
};

exports.delete = async (req, res) => {
  const { id } = req.params;
  try {
    const [result] = await db.query("DELETE FROM poli WHERE id = ?", [id]);
    if (result.affectedRows === 0) {
      return res.status(404).json({ message: "Poli tidak ditemukan!" });
    }
    res.json({ message: "Poli berhasil dihapus!" });
  } catch (error) {
    if (error.code === 'ER_ROW_IS_REFERENCED_2') {
      return res.status(400).json({ message: "Gagal menghapus: Poli ini masih digunakan oleh data Dokter atau Kunjungan." });
    }
    res.status(500).json({ message: "Internal Server Error", error: error.message });
  }
};