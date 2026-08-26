local DadosLoja = {}

DadosLoja.MAX_SLOTS = 8
DadosLoja.TECLA_ABRIR = Enum.KeyCode.L

DadosLoja.Itens = {
	{
		Nome = "Poção de Velocidade",
		Descricao = "Corra como o vento!",
		PrecoEsferas = 20,
		PrecoRobux = 10,
		Imagem = "rbxassetid://131169990162105"
	},
	{
		Nome = "Item Sem Foto",
		Descricao = "Ainda vou escolher a imagem",
		PrecoEsferas = 15,
		PrecoRobux = 5,
		Imagem = "" -- Se deixar string vazia, o script não dará erro de 'nil'
	}
}

return DadosLoja