const db = require('../config/database')

exports.getAll = async (req, res) => {
    const [rows] = await db.query('SELECT * FROM rekam_medis ORDER BY tanggal ASC')
    res.json(rows)
}

exports.getById = async (req, res) => {
    const { id } = req.params
    const [rows] = await db.query('SELECT * FROM rekam_medis WHERE id = ?', [id])

    if (rows.length === 0) {
        return res.status(404).json({ message: 'Rekam medis pasien tidak ditemukan!' })
    }
    res.json(rows[0])
}

exports.getByPasien = async (req, res) => {
    const { id } = req.params
    const [rows] = await db.query('SELECT rekam_medis.* FROM rekam_medis JOIN kunjungan ON rekam_medis.kunjungan_id = kunjungan.id WHERE kunjungan.pasien_id = ? ORDER BY rekam_medis.tanggal DESC', [id])
    res.json(rows)
}

exports.create = async (req, res) => {
    const {
        kunjungan_id, keluhan, diagnosa, tindakan, resep
    } = req.body

    const [[kunjungan]] = await db.query("SELECT status, tanggal FROM kunjungan WHERE id = ?", [kunjungan_id])

    if (!kunjungan) {
        return res.status(404).json({ message: "Kunjungan tidak ditemukan!" })
    }

    if (kunjungan.status == "antrian") {
        return res.status(400).json({ message: "Pasien belum selesai melakukan pemeriksaan" })
    }

    await db.query(`INSERT INTO rekam_medis (kunjungan_id, keluhan, diagnosa, tindakan, resep, tanggal) VALUES (?, ?, ?, ?, ?, ?)`,
        [kunjungan_id, keluhan, diagnosa, tindakan, resep, kunjungan.tanggal])

    res.json({ message: "Rekam medis pasien berhasil ditambahkan!" })
}
