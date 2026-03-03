const express = require('express')
const cors = require('cors')
const session = require('express-session')
const app = express()

app.use(cors({
    origin: true,
    credentials: true,
}))
app.use(session({
    secret: 'inimypoliohyeah',
    resave: false,
    saveUninitialized: false,
}))
app.use(express.json())

app.use('/api/auth', require('./routes/auth.routes'))
app.use('/api/poli', require('./routes/poli.routes'))
app.use('/api/pasien', require('./routes/pasien.routes'))
app.use('/api/dokter', require('./routes/dokter.routes'))
app.use('/api/jadwal-dokter', require('./routes/jadwalDokter.routes'))
app.use('/api/kunjungan', require('./routes/kunjungan.routes'))
app.use('/api/rekam-medis', require('./routes/rekamMedis.routes'))

module.exports = app