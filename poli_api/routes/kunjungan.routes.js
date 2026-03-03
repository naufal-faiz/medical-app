const express = require('express')
const router = express.Router()
const kunjunganController = require('../controllers/kunjunganController')

router.get('/', kunjunganController.getAll)
router.get('/:id', kunjunganController.getById)
router.get('/search/:row', kunjunganController.getByAdminData)
router.get('/dokter/search/:row', kunjunganController.getByDokterData)
router.get('/dokter/:dokter_id/antrian', kunjunganController.getAntrianDokterHariIni)
router.post('/', kunjunganController.create)
router.put('/:id/mulai', kunjunganController.mulaiPemeriksaan)
router.put('/:id/selesai', kunjunganController.selesaiPemeriksaan)
router.put('/:id/batal', kunjunganController.batal)

module.exports = router