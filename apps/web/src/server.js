import express from 'express';

const app = express();
const PORT = Number(process.env.PORT) || 3551;
const HOST = '0.0.0.0';

app.set('trust proxy', 1);

app.use(express.json());

app.get('/', (req, res) => {
  res.send('Serwer Express działa!');
});

app.listen(PORT, HOST, () => {
  console.log(`Serwer Express nasłuchuje na http://${HOST}:${PORT}`);
});