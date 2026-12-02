# SEGURA!

Jogo de Roblox feito só para live no TikTok. Ônibus lotado: quem comenta entra com o avatar, segura no corrimão, e na freada quem soltou voa de ragdoll.

## Como rodar

1. **Servidor** (precisa do Node 20+):
   ```bash
   cd server
   npm install
   npm run fake    # teste sem live: simula comentários, likes e presentes
   npm start       # live de verdade (precisa estar ao vivo)
   ```
2. **Jogo**: na raiz do projeto, `rojo serve`. No Roblox Studio, conecte pelo plugin do Rojo e aperte **Play**.
   - O projeto já liga **Allow HTTP Requests**. Se aparecer "sem conexão com o servidor" no Output, confira em Game Settings > Security.
3. **Tela 9:16**: no Studio, aba Test > Device, crie um dispositivo 1080 x 1920 e use ele no Play. No OBS, capture a janela do Studio.

## O que trocar

- `src/shared/Config.lua` (jogo): seu @, texto de entrada, velocidade, tempo da rodada, tempo de câmera em quem entra, chance de soltar a mão e força das freadas.
- `server/config.json` (servidor): `tiktokUser` = o @ da live (sem o @), `port` = porta (troque também em `ServerUrl` no Config.lua).

## Como funciona

- Comentário: entra no ônibus. O jogo tenta usar a primeira palavra do comentário como nick do Roblox, depois o @ do TikTok. Sem achar, entra com avatar padrão. A câmera mostra a pessoa por ~6 s com o custo do avatar em Robux e uma nota.
- Ônibus lotado: o mais antigo voa para dar lugar.
- De vez em quando alguém solta a mão (nome fica vermelho). No fim de cada rodada (30 a 60 s) o ônibus freia: quem soltou voa, e quem segura tem uma chance de voar também.
- Likes e presentes já chegam no jogo; a Barra de Caos e os efeitos de presente vêm no domingo.
- O servidor grava `server/lives.csv` com o total de comentários, likes e presentes de cada live.

## Arquivos

```
src/shared/Config.lua          configuração do jogo
src/shared/RagdollPhysics.lua  ragdoll (do ragdoll-downhill-simulator)
src/server/Main.server.luau    lê os eventos e roda as rodadas
src/server/Bus.luau            ônibus, rua e paisagem
src/server/Passengers.luau     avatares, segurar/soltar, voar
src/client/Camera.client.luau  câmera e HUD
server/                        servidor Node (index.js, fake.js, config.json)
```

A biblioteca do TikTok (`tiktok-live-connector`) não é oficial e está travada na versão 2.5.0.
