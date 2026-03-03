const db = require("../config/database");

exports.getAll = async (req, res) => {
  const [rows] = await db.query("SELECT * FROM pasien ORDER BY nama ASC");
  res.json(rows);
};

exports.getById = async (req, res) => {
  const { id } = req.params;
  const [rows] = await db.query("SELECT * FROM pasien WHERE id = ?", [id]);

  if (rows.length === 0) {
    return res.status(404).json({ message: "Pasien tidak ditemukan!" });
  }

  res.json(rows[0]);
};

exports.getByName = async (req, res) => {
  try {
    const { row } = req.params;
    const [rows] = await db.query(
      `
      SELECT * FROM pasien
      WHERE nama LIKE ? ORDER BY nama ASC
    `,
      [`%${row}%`]
    );
    if (rows.length === 0) {
      res.status(404).json({ message: "Pasien tidak ditemukan!" });
    }
    res.json(rows)
  } catch (err) {
    res.status(500).json({ message: "Server error", error: err.message });
  }
}

exports.create = async (req, res) => {
  const { nama, nik, no_hp, tanggal_lahir, jenis_kelamin, alamat, password } =
    req.body;

  if (!nama) {
    return res.status(400).json({ message: "Nama wajib diisi!" });
  }

  try {
    // Mengambil angka terbesar dari no_rm (misal RM005 -> diambil 5)
    const [rows] = await db.query("SELECT MAX(CAST(SUBSTRING(no_rm, 3) AS UNSIGNED)) as max_rm FROM pasien");
    const maxRm = rows[0].max_rm || 0; // Jika belum ada data, mulai dari 0
    const no_rm = `RM${String(maxRm + 1).padStart(3, '0')}`; // Generate: RM + (angka+1) dengan padding 0

    await db.query(
      `
    INSERT INTO pasien 
    (no_rm, nama, nik, no_hp, tanggal_lahir, jenis_kelamin, alamat, password)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
  `,
      [no_rm, nama, nik, no_hp, tanggal_lahir, jenis_kelamin, alamat, password]
    );

    res.json({ message: "Pasien berhasil ditambahkan!" });
  } catch (err) {
    if (err.code === "ER_DUP_ENTRY") {
      return res
        .status(400)
        .json({ message: "No RM atau NIK sudah terdaftar" });
    }

    res.status(500).json({ message: "Server error", error: err.message });
  }
};

exports.update = async (req, res) => {
  const { id } = req.params;
  const { nama, nik, no_hp, tanggal_lahir, jenis_kelamin, alamat, password } =
    req.body;

  try {
    const [result] = await db.query(
      `
      UPDATE pasien SET
      nama = ?,
      nik = ?,
      no_hp = ?,
      tanggal_lahir = ?,
      jenis_kelamin = ?,
      alamat = ?,
      password = ?
      WHERE id = ?
    `,
      [nama, nik, no_hp, tanggal_lahir, jenis_kelamin, alamat, password, id]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ message: "Pasien tidak ditemukan!" });
    }
    res.json({ message: "Pasien berhasil diupdate!" });
  } catch (err) {
    if (err.code === "ER_DUP_ENTRY") {
      return res
        .status(400)
        .json({ message: "NIK sudah terdaftar" });
    }
    res.status(500).json({ message: "Server error", error: err.message });
  }
};

exports.delete = async (req, res) => {
  const { id } = req.params;
  const [result] = await db.query("DELETE FROM pasien WHERE id = ?", [id]);
  if (result.affectedRows === 0) {
    return res.status(404).json({ message: "Pasien tidak ditemukan!" });
  }
  res.json({ message: "Pasien berhasil dihapus!" });
};