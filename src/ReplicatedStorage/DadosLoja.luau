local DadosLoja = {}

DadosLoja.MAX_SLOTS = 8
DadosLoja.TECLA_ABRIR = Enum.KeyCode.L

DadosLoja.Itens = {
	{
		Nome = "Poção de Velocidade",
		Descricao = "Corra como o vento por 30s!",
		PrecoEsferas = 50,
		PrecoRobux = 25,
		Imagem = "rbxassetid://106759861992346",
		ProductID = 3718651181
	},
	{
		Nome = "Hamburguer da força",
		Descricao = "Mate qualquer oponente com apenas 1 golpe! Você recebe 5 golpes letais.",
		PrecoEsferas = 450,
		PrecoRobux = 160,
		Imagem = "rbxassetid://117810772188324",
		ProductID = 3718651363
	},
	{
		Nome = "Poção de invisibilidade",
		Descricao = "Suma por 40s!",
		PrecoEsferas = 40,
		PrecoRobux = 15,
		Imagem = "rbxassetid://136946306454837",
		ProductID = 3718652031
	},
	{
		Nome = "Espada Legendaria",
		Descricao = "Tenha a sua própria espada! Ocupa um espaço fixo no inventário.",
		PrecoEsferas = 1500,
		PrecoRobux = 750,
		Imagem = "rbxassetid://83250632767617",
		ProductID = 3717149044
	},

	{
		Nome = "Carta Reversa Dano",
		Descricao = "Transfira seu dano para um jogador de sua escolha no mapa por 40s",
		PrecoEsferas = 375,
		PrecoRobux = 175,
		Imagem = "rbxassetid://17172449224",
		ProductID = 3718653412
	},

	{
		Nome = "Carta Reversa da Morte",
		Descricao = "Transfira sua morte para quem te matou. Vale apenas com jogadores",
		PrecoEsferas = 950,
		PrecoRobux = 435,
		Imagem = "rbxassetid://7757578227",
		ProductID = 3718655226
	},

	{
		Nome = "Escudo Ignis",
		Descricao = "Envolva-se em uma barreira mística que absorve ataques e incinera qualquer oponente que ousar te atacar",
		PrecoEsferas = 1500,
		PrecoRobux = 750,
		Imagem = "rbxassetid://121188625898828",
		ProductID = 3718655346
	}	
}

return DadosLoja