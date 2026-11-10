-- ============================================================
-- SCRIPT: Gerenciador de Compras (Versão Final)
-- LOCAL: src/ServerScriptService/LojaServer.server.luau
-- ============================================================

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local DadosLoja = require(ReplicatedStorage:WaitForChild("DadosLoja"))
local DadosLabirinto = require(ReplicatedStorage:WaitForChild("DadosLabirinto"))

local eventoCompra = ReplicatedStorage:FindFirstChild("EventoCompra") or Instance.new("RemoteEvent")
eventoCompra.Name = "EventoCompra"
eventoCompra.Parent = ReplicatedStorage

local eventoColetar = ReplicatedStorage:WaitForChild("EventoColetarItem")

-- ── FUNÇÃO AUXILIAR: ENTREGA DE ITENS ────────────────────────
local function entregarItens(player, nomeItem, imagem, quantidade)
	for i = 1, quantidade do
		eventoColetar:FireClient(player, nomeItem, imagem)
	end
	print("📦 [Entrega] " .. quantidade .. "x " .. nomeItem .. " para " .. player.Name)
end

-- ── ESCUTA O CLIQUE NA LOJA (CLIENTE -> SERVIDOR) ───────────
eventoCompra.OnServerEvent:Connect(function(player, nomeItem, quantidade, metodo)
	-- Segurança: Garante números inteiros e positivos
	quantidade = math.max(1, math.floor(quantidade or 1))

	local itemInfo = nil
	for _, item in ipairs(DadosLoja.Itens) do
		if item.Nome == nomeItem then
			itemInfo = item
			break
		end
	end

	if not itemInfo then
		return
	end

	-- CASO 1: COMPRA COM ESFERAS (Processamento Imediato)
	if metodo == "Esfera" then
		local precoTotalEsferas = (itemInfo.PrecoEsferas or 0) * quantidade
		local status = DadosLabirinto.statusJogadores[player.UserId]

		if status and status.esferasColetadas >= precoTotalEsferas then
			-- Sucesso: Desconta e entrega
			DadosLabirinto.coletarEsfera(player.UserId, -precoTotalEsferas)
			entregarItens(player, itemInfo.Nome, itemInfo.Imagem, quantidade)
		else
			warn("⚠️ Saldo de esferas insuficiente para " .. player.Name)
		end

	-- CASO 2: COMPRA COM ROBUX (Abre a janela oficial do Roblox)
	elseif metodo == "Robux" then
		if itemInfo.ProductID and itemInfo.ProductID > 0 then
			-- Nota: O Roblox não permite comprar "X quantidades" de uma vez via PromptProductPurchase
			-- O jogador compra o produto e o script de recebimento trata a entrega.
			MarketplaceService:PromptProductPurchase(player, itemInfo.ProductID)
		else
			warn("⚠️ Item " .. nomeItem .. " não possui ID de Robux configurado.")
		end
	end
end)

-- ── PROCESSAMENTO DE RECEBIMENTO (ROBUX) ─────────────────────
-- Esta parte é obrigatória para compras de Robux funcionarem.
MarketplaceService.ProcessReceipt = function(receiptInfo)
	local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	-- Localiza qual item foi comprado pelo ID do Produto
	local itemComprado = nil
	for _, item in ipairs(DadosLoja.Itens) do
		if item.ProductID == receiptInfo.ProductId then
			itemComprado = item
			break
		end
	end

	if itemComprado then
		-- Entrega o item comprado via Robux
		entregarItens(player, itemComprado.Nome, itemComprado.Imagem, 1)
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	return Enum.ProductPurchaseDecision.NotProcessedYet
end
