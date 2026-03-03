const express = require('express')
const router = express.Router()
const poliController = require("../controllers/poliController")

router.get('/', poliController.getAll)
router.get('/aktif', poliController.getPoliAktif)
router.get('/:id', poliController.getById)
router.get('/search/:row', poliController.getByName)
router.post('/', poliController.create)
router.put('/:id', poliController.update)
router.delete('/:id', poliController.delete)

module.exports = router