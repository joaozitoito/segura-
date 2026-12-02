-- SEGURA! — tudo que você troca no jogo fica aqui.

return {
	-- Servidor local (pasta server/). Deixe "Allow HTTP Requests" ligado.
	ServerUrl = "http://localhost:3000/events",
	PollSeconds = 0.5,

	-- Seu @ (domingo: marca d'água e CTA usam isto)
	Handle = "@seuperfil",
	JoinText = "COMENTE SEU NICK DO ROBLOX PRA ENTRAR!",

	-- Ônibus e rodada
	BusSpeed = 70, -- velocidade da paisagem (studs/s)
	RoundMinSeconds = 30, -- a rodada termina numa freada
	RoundMaxSeconds = 60,

	-- Entrada (câmera em quem entrou)
	FocusSeconds = 6,
	MaxFocusQueue = 4, -- se entrar muita gente junto, só os últimos ganham câmera

	-- Segurar e soltar
	LetGoChancePerSecond = 0.03, -- chance de cada um soltar a mão, por segundo
	RegrabMinSeconds = 3, -- quem soltou segura de novo depois disso (se não frear antes)
	RegrabMaxSeconds = 8,
	FlySeconds = 4, -- quanto tempo o corpo voa antes de sumir

	-- Freadas. holdersFlyChance = chance de quem está SEGURANDO voar também.
	-- Quem soltou sempre voa.
	Brakes = {
		leve = { holdersFlyChance = 0.15, force = 70 },
		forte = { holdersFlyChance = 0.5, force = 110 },
	},
	RoundBrake = "leve", -- freada do fim de cada rodada
	FullBusBrake = "forte", -- força usada pra tirar o mais antigo quando lota
}
