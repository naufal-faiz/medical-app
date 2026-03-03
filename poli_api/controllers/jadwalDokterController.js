const db = require("../config/database");

function getHariSekarang() {
  const hari = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
  const date = new Date(new Date().toLocaleString("en-US", { timeZone: "Asia/Jakarta" }));
  return hari[date.getDay()];
}

function getJamSekarang() {
  const date = new Date(new Date().toLocaleString("en-US", { timeZone: "Asia/Jakarta", hour12: false }));
  return date.toTimeString().slice(0, 8);
}

exports.getAll = async (req, res) => {
  try {
    const hariSekarang = getHariSekarang();
    const jamSekarang = getJamSekarang();
    const { hari, search } = req.query;

    let sql = `SELECT 
        jd.id,
        d.nama AS nama_dokter,
        p.nama_poli,
        jd.hari,
        jd.jam_mulai,
        jd.jam_selesai,
        CASE 
          WHEN d.status = 'aktif' AND jd.hari = ? AND (
            (jd.jam_selesai > jd.jam_mulai AND ? BETWEEN jd.jam_mulai AND jd.jam_selesai) OR
            (jd.jam_selesai <= jd.jam_mulai AND ? >= jd.jam_mulai)
          ) THEN 'sedang praktek'
          ELSE 'tidak praktek'
        END AS status_saat_ini -- Status Real-time (User)
      FROM jadwal_dokter jd
      JOIN dokter d ON d.id = jd.dokter_id
      JOIN poli p ON p.id = d.poli_id`;

    const params = [hariSekarang, jamSekarang, jamSekarang];
    const conditions = [];

    if (hari) {
      conditions.push("jd.hari = ?");
      params.push(hari);
    }

    if (search) {
      conditions.push("(d.nama LIKE ? OR p.nama_poli LIKE ?)");
      params.push(`%${search}%`);
      params.push(`%${search}%`);
    }

    if (conditions.length > 0) {
      sql += " WHERE " + conditions.join(" AND ");
    }

    sql += " ORDER BY jd.hari, jd.jam_mulai";

    const [rows] = await db.query(sql, params);
    res.json(rows);
  } catch (error) {
    res.status(500).json({ message: "Server error", error: error.message });
  }
};

exports.getByName = async (req, res) => {
  try {
    const hariSekarang = getHariSekarang();
    const jamSekarang = getJamSekarang();
    const {row} = req.params
    const {hari} = req.query

    let sql = `SELECT 
        jd.id,
        d.nama AS nama_dokter,
        p.nama_poli,
        jd.hari,
        jd.jam_mulai,
        jd.jam_selesai,
        CASE 
          WHEN d.status = 'aktif' AND jd.hari = ? AND (
            (jd.jam_selesai > jd.jam_mulai AND ? BETWEEN jd.jam_mulai AND jd.jam_selesai) OR
            (jd.jam_selesai <= jd.jam_mulai AND ? >= jd.jam_mulai)
          ) THEN 'sedang praktek'
          ELSE 'tidak praktek'
        END AS status_saat_ini -- Status Real-time (User)
      FROM jadwal_dokter jd
      JOIN dokter d ON d.id = jd.dokter_id
      JOIN poli p ON p.id = d.poli_id WHERE (d.nama LIKE ? OR p.nama_poli LIKE ?)`;

    const params = [hariSekarang, jamSekarang, jamSekarang, `%${row}%`, `%${row}%`];

    if (hari) {
      sql += " AND jd.hari = ?";
      params.push(hari);
    }

    sql += " ORDER BY jd.hari, jd.jam_mulai";

    const [rows] = await db.query(sql, params);
    res.json(rows);
  } catch (error) {
    res.status(500).json({ message: "Server error", error: error.message });
  }
}

exports.getByDokter = async (req, res) => {
  try {
    const { dokter_id } = req.params;
    const [rows] = await db.query(
      "SELECT * FROM jadwal_dokter WHERE dokter_id = ?",
      [dokter_id]
    );
    res.json(rows);
  } catch (error) {
    res.status(500).json({ message: "Server error", error: error.message });
  }
};

exports.getById = async (req, res) => {
  try {
    const { id } = req.params;
    const [rows] = await db.query("SELECT * FROM jadwal_dokter WHERE id = ?", [
      id,
    ]);

    if (rows.length === 0) {
      return res.status(404).json({ message: "Jadwal dokter tidak ditemukan!" });
    }
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ message: "Server error", error: error.message });
  }
};

exports.create = async (req, res) => {
  try {
    const { dokter_id, hari, jam_mulai, jam_selesai } = req.body;

    const [[dokter]] = await db.query(`SELECT * FROM dokter WHERE id = ? AND status = 'aktif'`, [
      dokter_id,
    ]);

    if (!dokter) {
      return res.status(400).json({ message: "Dokter tidak ditemukan atau tidak aktif!" });
    }

    // Cek Bentrok Jadwal (Overlap Logic)
    // Jadwal baru bentrok jika: (StartBaru < EndLama) DAN (EndBaru > StartLama)
    const [[bentrok]] = await db.query(
      `SELECT id FROM jadwal_dokter 
       WHERE dokter_id = ? 
       AND hari = ? 
       AND jam_mulai < ? 
       AND jam_selesai > ?`,
      [dokter_id, hari, jam_selesai, jam_mulai]
    );

    if (bentrok) {
      return res.status(400).json({ message: "Jadwal bentrok dengan jadwal yang sudah ada!" });
    }

    await db.query(
      `INSERT INTO jadwal_dokter (dokter_id, hari, jam_mulai, jam_selesai) 
       VALUES (?, ?, ?, ?)`,
      [dokter_id, hari, jam_mulai, jam_selesai]
    );
    res.json({ message: "Jadwal dokter berhasil ditambahkan!" });
  } catch (error) {
    res.status(500).json({ message: "Server error", error: error.message });
  }
};

// exports.update = async (req, res) => {
//   try {
//     const { id } = req.params;
//     const { dokter_id, hari, jam_mulai, jam_selesai } = req.body;
//     const [result] = await db.query(
//       `UPDATE jadwal_dokter SET 
//        dokter_id = ?, 
//        hari = ?, 
//        jam_mulai = ?, 
//        jam_selesai = ?
//        WHERE id = ?`,
//       [dokter_id, hari, jam_mulai, jam_selesai, id]
//     );
//     if (result.affectedRows === 0) {
//       return res.status(404).json({ message: "Jadwal dokter tidak ditemukan!" });
//     }
//     res.json({ message: "Jadwal dokter berhasil diupdate!" });
//   } catch (error) {
//     res.status(500).json({ message: "Server error", error: error.message });
//   }
// };

exports.delete = async (req, res) => {
  try {
    const { id } = req.params;
    const [result] = await db.query("DELETE FROM jadwal_dokter WHERE id = ?", [id]);
    if (result.affectedRows === 0) {
      return res.status(404).json({ message: "Jadwal dokter tidak ditemukan!" });
    }
    res.json({ message: "Jadwal dokter berhasil dihapus!" });
  } catch (error) {
    res.status(500).json({ message: "Server error", error: error.message });
  }
};