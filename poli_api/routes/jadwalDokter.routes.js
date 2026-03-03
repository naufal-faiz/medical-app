const express = require("express");
const router = express.Router();
const jadwalDokterController = require("../controllers/jadwalDokterController");

router.get('/', jadwalDokterController.getAll)
router.get('/dokter/:dokter_id', jadwalDokterController.getByDokter)
router.get('/:id', jadwalDokterController.getById)
router.get('/search/:row', jadwalDokterController.getByName)
router.post('/', jadwalDokterController.create)
// router.put('/:id', jadwalDokterController.update)
router.delete('/:id', jadwalDokterController.delete)

module.exports = router