require('dotenv').config()
const app = require('./app')
const autoBatalKunjungan = require('./controllers/kunjunganController')

// app.get('/', (req, res) => {
//   res.send('halo bang')
// })

setInterval(() => {
  autoBatalKunjungan.autoBatalkan()
}, 60 * 1000)

app.listen(process.env.PORT, process.env.HOST, () => {
  console.log(`Server running on port http://localhost:${process.env.PORT}`);
});
