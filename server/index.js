// SEGURA! — servidor local: pega a live do TikTok (ou simula com --fake)
// e entrega os eventos pro jogo em GET http://localhost:3000/events.
import http from 'node:http';
import fs from 'node:fs';

const config = JSON.parse(fs.readFileSync(new URL('./config.json', import.meta.url)));
const FAKE = process.argv.includes('--fake');
const MAX_QUEUE = 500; // se o jogo ficar parado, não acumula pra sempre

let queue = [];
let pendingLikes = 0;
const push = (e) => {
  queue.push(e);
  if (queue.length > MAX_QUEUE) queue.shift();
};

// Totais da live -> lives.csv (uma linha por live, regravada a cada 30 s)
const CSV = new URL('./lives.csv', import.meta.url);
const previous = fs.existsSync(CSV) ? fs.readFileSync(CSV, 'utf8') : 'inicio,fim,comentarios,likes,presentes,moedas\n';
const totals = { start: new Date().toISOString(), comments: 0, likes: 0, gifts: 0, coins: 0 };
const saveCsv = () => {
  const t = totals;
  fs.writeFileSync(CSV, previous + `${t.start},${new Date().toISOString()},${t.comments},${t.likes},${t.gifts},${t.coins}\n`);
};
setInterval(saveCsv, 30_000);
for (const sig of ["SIGINT", "SIGTERM"]) process.on(sig, () => { saveCsv(); process.exit(0); });

const comment = (user, text) => { totals.comments++; push({ type: 'comment', user, text }); };
const like = (count) => { totals.likes += count; pendingLikes += count; };
const gift = (user, name, coins) => { totals.gifts++; totals.coins += coins; push({ type: 'gift', user, gift: name, coins }); };

// Likes somados e entregues a cada ~1 s
setInterval(() => {
  if (pendingLikes > 0) push({ type: 'like', count: pendingLikes });
  pendingLikes = 0;
}, 1000);

http.createServer((req, res) => {
  if (req.url !== '/events') { res.writeHead(404).end(); return; }
  res.writeHead(200, { 'Content-Type': 'application/json' }).end(JSON.stringify(queue));
  queue = [];
}).listen(config.port, '127.0.0.1', () => {
  console.log(`[SEGURA] http://localhost:${config.port}/events  (${FAKE ? 'modo FAKE' : 'live @' + config.tiktokUser})`);
});

if (FAKE) {
  (await import('./fake.js')).start({ comment, like, gift });
} else {
  const { TikTokLiveConnection, WebcastEvent } = await import('tiktok-live-connector');
  const connection = new TikTokLiveConnection(config.tiktokUser, {});
  const connect = () => connection.connect()
    .then((s) => console.log(`[SEGURA] conectado na live (sala ${s.roomId})`))
    .catch((err) => { console.log('[SEGURA] não conectou (está ao vivo?). Tentando de novo em 30 s.', err?.message ?? err); setTimeout(connect, 30_000); });

  connection.on(WebcastEvent.CHAT, (d) => comment(d.user?.uniqueId, d.comment));
  connection.on(WebcastEvent.LIKE, (d) => like(d.likeCount ?? 0));
  connection.on(WebcastEvent.GIFT, (d) => {
    const g = d.giftDetails;
    if (g?.giftType === 1 && !d.repeatEnd) return; // sequência em andamento: conta só no fim
    gift(d.user?.uniqueId, g?.giftName, (g?.diamondCount ?? 0) * (d.repeatCount || 1));
  });
  connection.on(WebcastEvent.DISCONNECTED, () => { console.log('[SEGURA] caiu. Reconectando em 10 s.'); setTimeout(connect, 10_000); });
  connect();
}
