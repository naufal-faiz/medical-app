const db = require("../config/database");

exports.getAll = async (req, res) => {
    const [rows] = await db.query(`
        SELECT k.*, 
        DATE_FORMAT(k.tanggal, '%Y-%m-%d') AS tanggal,
        d.nama AS nama_dokter, 
        p.nama_poli, 
        ps.nama AS nama_pasien 
        FROM kunjungan k 
        JOIN dokter d ON k.dokter_id = d.id 
        JOIN poli p ON k.poli_id = p.id 
        JOIN pasien ps ON k.pasien_id = ps.id 
        ORDER BY k.tanggal DESC, k.jam ASC`);
    res.json(rows);
};

exports.getById = async (req, res) => {
    const { id } = req.params;
    const [rows] = await db.query("SELECT *, DATE_FORMAT(tanggal, '%Y-%m-%d') AS tanggal FROM kunjungan WHERE id = ?", [id]);

    if (rows.length === 0) {
        return res.status(404).json({ message: "Data kunjungan tidak ditemukan!" });
    }
    res.json(rows[0]);
}

exports.getByAdminData = async (req, res) => {
    try {
        const { row } = req.params;
        const { tanggal, poli } = req.query;

        let sql = `
            SELECT k.*, d.nama AS nama_dokter, 
            p.nama_poli, 
            ps.nama AS nama_pasien, 
            DATE_FORMAT(k.tanggal, '%Y-%m-%d') AS tanggal 
            FROM kunjungan k 
            JOIN dokter d ON k.dokter_id = d.id 
            JOIN poli p ON k.poli_id = p.id 
            JOIN pasien ps ON k.pasien_id = ps.id 
            WHERE (d.nama LIKE ? OR ps.nama LIKE ?)`;

        const params = [`%${row}%`, `%${row}%`];

        if (tanggal) {
            sql += ` AND k.tanggal = ?`;
            params.push(tanggal);
        }

        if (poli) {
            sql += ` AND p.nama_poli = ?`;
            params.push(poli);
        }

        sql += ` ORDER BY k.tanggal ASC, k.jam ASC`;

        const [rows] = await db.query(sql, params);

        res.json(rows)
    } catch (err) {
        res.status(500).json({ message: "Server error", error: err.message });
    }
}

exports.getByDokterData = async (req, res) => {
    try {
        const { row } = req.params;
        const { tanggal, poli } = req.query;

        let sql = `
            SELECT k.*, 
            p.nama_poli, 
            ps.nama AS nama_pasien, 
            DATE_FORMAT(k.tanggal, '%Y-%m-%d') AS tanggal 
            FROM kunjungan k 
            JOIN poli p ON k.poli_id = p.id 
            JOIN pasien ps ON k.pasien_id = ps.id 
            WHERE ps.nama LIKE ?`;

        const params = [`%${row}%`];

        if (tanggal) {
            sql += ` AND k.tanggal = ?`;
            params.push(tanggal);
        }

        if (poli) {
            sql += ` AND p.nama_poli = ?`;
            params.push(poli);
        }

        sql += ` ORDER BY k.tanggal ASC, k.jam ASC`;

        const [rows] = await db.query(sql, params);

        res.json(rows)
    } catch (err) {
        res.status(500).json({ message: "Server error", error: err.message })
    }
}

exports.create = async (req, res) => {
    const { pasien_id, dokter_id, poli_id, tanggal, jam } = req.body;

    if (!pasien_id || !dokter_id || !poli_id || !tanggal || !jam) {
        return res.status(400).json({ message: "Data kunjungan tidak lengkap! Pastikan Dokter sudah dipilih." });
    }

    const [cek] = await db.query(`SELECT id FROM kunjungan WHERE pasien_id = ? AND tanggal = ? AND status != 'dibatalkan'`, [pasien_id, tanggal]);
    if (cek.length > 0) {
        return res.status(400).json({ message: "Pasien sudah memiliki kunjungan pada tanggal tersebut!" });
    }

    const [[{ max_antrian }]] = await db.query(
        `SELECT MAX(nomor_antrian) AS max_antrian FROM kunjungan WHERE dokter_id = ? AND tanggal = ?`,
        [dokter_id, tanggal]
    );
    const nomor_antrian = (max_antrian || 0) + 1;

    await db.query(
        `INSERT INTO kunjungan (pasien_id, dokter_id, poli_id, tanggal, jam, nomor_antrian) VALUES (?, ?, ?, ?, ?, ?)`,
        [pasien_id, dokter_id, poli_id, tanggal, jam, nomor_antrian]
    );

    res.json({ message: "Kunjungan berhasil dibuat!", nomor_antrian });
};

exports.getAntrianDokterHariIni = async (req, res) => {
    const { dokter_id } = req.params;

    const [rows] = await db.query(
        `SELECT *, DATE_FORMAT(tanggal, '%Y-%m-%d') AS tanggal FROM kunjungan WHERE dokter_id = ? AND tanggal = CURDATE() AND status = 'antrian' ORDER BY nomor_antrian ASC`,
        [dokter_id]
    );
    res.json(rows);
};

exports.mulaiPemeriksaan = async (req, res) => {
    const { id } = req.params;

    const [result] = await db.query(
        `UPDATE kunjungan SET status = 'pemeriksaan' WHERE id = ? AND status = 'antrian'`,
        [id]
    );

    if (result.affectedRows === 0) {
        return res.status(400).json({ message: "Kunjungan tidak valid" });
    }

    res.json({ message: "Pemeriksaan dimulai" });
};

exports.selesaiPemeriksaan = async (req, res) => {
    const { id } = req.params;

    const [result] = await db.query(
        `UPDATE kunjungan SET status = 'selesai' WHERE id = ? AND status = 'pemeriksaan'`,
        [id]
    );

    if (result.affectedRows === 0) {
        res.status(400).json({ message: "Kunjungan belum dalam pemeriksaan" });
    }
    res.json({ message: "Pemeriksaan selesai" });
};

exports.batal = async (req, res) => {
    const { id } = req.params;

    const [result] = await db.query(
        `UPDATE kunjungan SET status = 'dibatalkan' WHERE id = ? AND status = 'antrian'`,
        [id]
    );

    if (result.affectedRows === 0) {
        return res.status(400).json({ message: "Gagal membatalkan kunjungan" });
    }
    res.json({ message: "Kunjungan berhasil dibatalkan" });
};

exports.autoBatalkan = async () => {
    try {
        const [result] = await db.query(`
            UPDATE kunjungan k
            JOIN jadwal_dokter j 
            ON k.dokter_id = j.dokter_id 
            SET k.status = 'dibatalkan'
            WHERE k.tanggal = CURDATE()
            AND k.status IN ('antrian')
            AND CURTIME() > j.jam_selesai
        `);
            if(result.affectedRows > 0) {
                console.log(`⏱ ${result.affectedRows} kunjungan otomatis dibatalkan`)
            }
    } catch (err) {
        console.error("Auto cancel error:", err.message)
    }
};