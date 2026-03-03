const express = require('express')
const router = express.Router()
const rekamMedisController = require('../controllers/rekamMedisController')

router.get('/', rekamMedisController.getAll)
router.get('/:id', rekamMedisController.getById)
router.get('/pasien/:id', rekamMedisController.getByPasien)
router.post('/', rekamMedisController.create)

module.exports = router