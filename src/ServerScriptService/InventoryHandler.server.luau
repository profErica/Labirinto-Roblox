-- ============================================================
-- Script: InventoryHandler (ServerScriptService) Esse script inicializa o inventário
-- ============================================================

local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

-- Usar script.Parent garante que ele ache o módulo na mesma pasta
local InventoryManager = require(script.Parent:WaitForChild("InventoryManager"))

Players.PlayerAdded:Connect(function(player)
	InventoryManager.Criar(player)
end)

Players.PlayerRemoving:Connect(function(player)
	InventoryManager.Limpar(player)
end)