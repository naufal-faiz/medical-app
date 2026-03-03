const db = require("../config/database");

exports.getAll = async (req, res) => {
  try {
    const [rows] = await db.query("SELECT * FROM dokter ORDER BY nama ASC");
    res.json(rows);
  } catch (error) {
    res.status(500).json({ message: "Server error", error: error.message });
  }
};

exports.getById = async (req, res) => {
  try {
    const { id } = req.params;
    const [rows] = await db.query("SELECT * FROM dokter WHERE id = ?", [id]);
    if (rows.length === 0) {
      return res.status(404).json({ message: "Dokter tidak ditemukan!" });
    }
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ message: "Server error", error: error.message });
  }
};

exports.getByPoli = async (req, res) => {
  try {
    const { poli_id } = req.params;
    const [rows] = await db.query("SELECT * FROM dokter WHERE poli_id = ?", [
      poli_id,
    ]);
    res.json(rows);
  } catch (error) {
    res.status(500).json({ message: "Server error", error: error.message });
  }
};

exports.getAvailable = async (req, res) => {
  try {
    const { poli_id, tanggal, jam } = req.query;

    if (!poli_id || !tanggal || !jam) {
      return res.status(400).json({ message: "Parameter poli_id, tanggal, dan jam wajib diisi!" });
    }

    const hariIndo = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
    const date = new Date(tanggal);

    if (isNaN(date.getTime())) {
      return res.status(400).json({ message: "Format tanggal tidak valid" });
    }

    const hari = hariIndo[date.getDay()];

    const [rows] = await db.query(
      `SELECT d.id, d.nama, jd.jam_mulai, jd.jam_selesai
       FROM dokter d
       JOIN jadwal_dokter jd ON d.id = jd.dokter_id
       WHERE d.poli_id = ? 
       AND d.status = 'aktif'
       AND jd.hari = ?
       AND (
          (jd.jam_selesai > jd.jam_mulai AND ? BETWEEN jd.jam_mulai AND jd.jam_selesai) OR
          (jd.jam_selesai <= jd.jam_mulai AND ? >= jd.jam_mulai)
        )`,
      [poli_id, hari, jam, jam]
    );

    res.json(rows);
  } catch (error) {
    res.status(500).json({ message: "Server error", error: error.message });
  }
};

exports.getByName = async (req, res) => {
  try {
    const { row } = req.params;
    const [rows] = await db.query(
      `
      SELECT * FROM dokter
      WHERE nama LIKE ? ORDER BY nama ASC
    `,
      [`%${row}%`]
    );
    if (rows.length === 0) {
      return res.status(404).json({ message: "Dokter tidak ditemukan!" })
    }
    res.json(rows)
  } catch (err) {
    res.status(500).json({ message: "Server error", error: err.message });
  }
}

exports.create = async (req, res) => {
  const {
    nama,
    sip,
    no_hp,
    tanggal_lahir,
    jenis_kelamin,
    poli_id,
    password,
    status
  } = req.body;

  try {
    await db.query(
      `INSERT INTO dokter 
       (nama, sip, no_hp, tanggal_lahir, jenis_kelamin, poli_id, password, status)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        nama,
        sip,
        no_hp,
        tanggal_lahir,
        jenis_kelamin,
        poli_id,
        password,
        status
      ]
    );
    res.json({ message: "Data berhasil ditambahkan!" });
  } catch (err) {
    if (err.code === "ER_DUP_ENTRY") {
      return res
        .status(400)
        .json({ message: "Data ada yang sudah terdaftar" });
    }
    res.status(500).json({ message: "Server error", error: err.message });
  }
};

exports.update = async (req, res) => {
  const { id } = req.params;
  const {
    nama,
    sip,
    no_hp,
    tanggal_lahir,
    jenis_kelamin,
    poli_id,
    password,
    status
  } = req.body;

  try {
    const [result] = await db.query(
      `UPDATE dokter SET nama = ?, sip = ?, no_hp = ?, tanggal_lahir = ?, jenis_kelamin = ?, poli_id = ?, password = ?, status = ? WHERE id = ?`,
      [
        nama,
        sip,
        no_hp,
        tanggal_lahir,
        jenis_kelamin,
        poli_id,
        password,
        status,
        id,
      ]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ message: "Dokter tidak ditemukan!" });
    }

    res.json({ message: "Dokter berhasil diupdate!" });
  } catch (err) {
    res.status(500).json({ message: "Server error", error: err.message });
  }
}

exports.delete = async (req, res) => {
  const { id } = req.params;
  try {
    const [result] = await db.query("DELETE FROM dokter WHERE id = ?", [id]);
    if (result.affectedRows === 0) {
      return res.status(404).json({ message: "Dokter tidak ditemukan!" });
    }
    res.json({ message: "Dokter berhasil dihapus!" });
  } catch (err) {
    res.status(500).json({ message: "Server error", error: err.message });
  }
}