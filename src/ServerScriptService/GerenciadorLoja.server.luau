local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DadosLoja = require(ReplicatedStorage:WaitForChild("DadosLoja"))
local DadosLabirinto = require(ReplicatedStorage:WaitForChild("DadosLabirinto"))
local InventoryManager = require(game.ServerScriptService:WaitForChild("InventoryManager"))

local eventoCompra = Instance.new("RemoteEvent")
eventoCompra.Name = "EventoCompra"
eventoCompra.Parent = ReplicatedStorage

eventoCompra.OnServerEvent:Connect(function(player, nomeItem)
	local infoItem = nil
	for _, item in ipairs(DadosLoja.Itens) do
		if item.Nome == nomeItem then infoItem = item; break end
	end
	
	if not infoItem then return end

	-- 1. Verificar Moedas
	local moedasAtuais = DadosLabirinto.statusJogadores[player.UserId].esferasColetadas
	if moedasAtuais < infoItem.Preco then
		eventoCompra:FireClient(player, "Erro", "Moedas insuficientes!")
		return
	end

	-- 2. Verificar Slots (A parte desafiadora)
	local inventarioAtual = InventoryManager.ObterInventario(player) -- Supõe que retorna uma lista
	local jaPossui = table.find(inventarioAtual, nomeItem)
	
	-- Se NÃO possui o item e o inventário está cheio
	if not jaPossui and #inventarioAtual >= DadosLoja.MAX_SLOTS then
		eventoCompra:FireClient(player, "AvisoSlot", "Mochila cheia! Descarte algo primeiro.")
		return
	end

	-- 3. Finalizar Compra
	DadosLabirinto.coletarEsfera(player.UserId, -infoItem.Preco) -- Desconta moedas
	InventoryManager.AdicionarItem(player, nomeItem)
	
	eventoCompra:FireClient(player, "Sucesso", "Você comprou: " .. nomeItem)
end)