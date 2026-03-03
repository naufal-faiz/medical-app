const express = require('express')
const router = express.Router()
const dokterController = require('../controllers/dokterController')

router.get('/', dokterController.getAll)
router.get('/available', dokterController.getAvailable)
router.get('/poli/:poli_id', dokterController.getByPoli)
router.get('/:id', dokterController.getById)
router.get('/search/:row', dokterController.getByName)
router.post('/', dokterController.create)
router.put('/:id', dokterController.update)
router.delete('/:id', dokterController.delete)

module.exports = router