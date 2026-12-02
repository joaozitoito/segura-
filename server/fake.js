// Modo de teste: simula comentários, likes e presentes de todas as faixas.
const NICKS = ['builderman', 'Roblox', 'Shedletsky', 'Telamon', 'Stickmasterluke', 'Linkmon99', 'kreekcraft', 'Sabrinamakesgames'];
const TIKTOKERS = ['ana.lu_22', 'zezinho.games', 'mari_tt', 'pedrao777', 'bia.roblox'];
const GIFTS = [['Rosa', 1], ['Coração', 5], ['Rosquinha', 30], ['Chapéu', 99], ['Dinheiro', 500], ['Leão', 1000]];
const pick = (a) => a[Math.floor(Math.random() * a.length)];

export function start({ comment, like, gift }) {
  // metade comenta o nick do Roblox (avatar real), metade comenta outra coisa (avatar padrão)
  setInterval(() => {
    const user = pick(TIKTOKERS) + Math.floor(Math.random() * 100);
    comment(user, Math.random() < 0.5 ? pick(NICKS) : pick(['kkkkk', 'entrei', 'segura!!']));
  }, 2500);
  setInterval(() => like(Math.floor(Math.random() * 15)), 300);
  let i = 0;
  setInterval(() => { const [name, coins] = GIFTS[i++ % GIFTS.length]; gift(pick(TIKTOKERS), name, coins); }, 8000);
}
