local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DadosLoja = require(ReplicatedStorage:WaitForChild("DadosLoja"))
local DadosLabirinto = require(ReplicatedStorage:WaitForChild("DadosLabirinto"))

-- Cria o evento se não existir
local eventoCompra = ReplicatedStorage:FindFirstChild("EventoCompra") or 
		Instance.new("RemoteEvent", ReplicatedStorage)
eventoCompra.Name = "EventoCompra"

eventoCompra.OnServerEvent:Connect(function(player, nomeItem)
	local itemInfo = nil
	for _, item in ipairs(DadosLoja.Itens) do
		if item.Nome == nomeItem then
			itemInfo = item
			break
		end
	end

	if not itemInfo then return end

	-- Verifica se o jogador tem esferas (usando seu sistema DadosLabirinto)
	local status = DadosLabirinto.statusJogadores[player.UserId]
	if status and status.esferasColetadas >= itemInfo.PrecoEsferas then
		
		-- Descontar esferas
		DadosLabirinto.coletarEsfera(player.UserId, -itemInfo.PrecoEsferas)
		
		-- Lógica de entrega do item (exemplo enviando para o inventário que você já tem)
		local eventoColeta = ReplicatedStorage:WaitForChild("EventoColetarItem")
		eventoColeta:FireClient(player, itemInfo.Nome, itemInfo.Imagem)
		
		print(player.Name .. " comprou " .. nomeItem)
	else
		-- Notificar erro ao cliente (opcional)
		warn("Saldo insuficiente para " .. player.Name)
	end
end)