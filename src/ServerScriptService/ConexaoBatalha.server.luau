-- ============================================================
-- Script: ConexaoBatalha (ServerScriptService)
-- ============================================================

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GerenciadorArmas = require(game.ServerScriptService.GerenciadorArmas)
local eventoGolpe = ReplicatedStorage:WaitForChild("GolpeEspada")

-- Esse script ouve o pedido do cliente e executa no servidor
eventoGolpe.OnServerEvent:Connect(function(jogador, perseguidorAlvo)
	GerenciadorArmas.registrarGolpe(jogador, perseguidorAlvo)
end)