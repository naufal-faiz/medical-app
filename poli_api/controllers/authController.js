const db = require('../config/database');

exports.login = async (req, res) => {
    const { username, password } = req.body;

    // 1. Cek Login Admin
    if (username === 'admin' && password === 'admin') {
        req.session.user = {
            role: 'admin',
        }
        return res.json({ message: 'Login successful (admin)', user: { nama: 'Admin', role: 'admin', id: 999999 } });
    }

    // 2. Cek Login Dokter (jika bukan admin atau login admin gagal)
    try {
        const [dokterRows] = await db.query('SELECT * FROM dokter WHERE (sip = ? OR no_hp = ?) AND password = ?', [username, username, password]);
        
        if (dokterRows.length > 0) {
            const dokter = dokterRows[0];
            req.session.user = {
                role: 'dokter',
                dokter_id: dokter.id,
                poli_id: dokter.poli_id,
                nama: dokter.nama,
                identity: dokter.sip,
            }
            return res.json({ message: 'Login successful (dokter)', user: { nama: dokter.nama, role: 'dokter', id: dokter.id, identity: dokter.sip } });
        }

        const [pasienRows] = await db.query('SELECT * FROM pasien WHERE (no_rm = ? OR no_hp = ?) AND password = ?', [username, username, password]);

        if (pasienRows.length > 0) {
            const pasien = pasienRows[0];
            req.session.user = {
                role: 'pasien',
                pasien_id: pasien.id,
                nama: pasien.nama,
                identity: pasien.no_rm,
            }
            return res.json({ message: 'Login successful (pasien)', user: { nama: pasien.nama, role: 'pasien', id: pasien.id, identity: pasien.no_rm } });
        }
    } catch (error) {
        return res.status(500).json({ message: 'Terjadi kesalahan server', error });
    }

    // 3. Jika tidak ada yang cocok
    return res.status(401).json({ message: 'Password atau username salah' });
}

exports.logout = (req, res) => {
    req.session.destroy(() => {
        res.json({ message: 'Logout successful' });
    })
}
