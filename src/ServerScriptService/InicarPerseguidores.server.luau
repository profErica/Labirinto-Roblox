
-- ============================================================
-- SCRIPT: IniciarPerseguidores (MODO TESTE ESPADA)
-- ============================================================
--local ReplicatedStorage = game:GetService("ReplicatedStorage")
--local GerenciadorArmas  = require(game.ServerScriptService.GerenciadorArmas)
local Gerenciador = require(game.ServerScriptService.GerenciadorPerseguidores)
task.wait(5) -- espera o labirinto gerar
Gerenciador.iniciar()
-- Spawna as armas direto, sem perseguidores
--GerenciadorArmas.spawnar()
--print("[TESTE] Armas spawnadas! Perseguidores desativados.")

-- Escuta o GolpeEspada e repassa para o GerenciadorArmas
--local eventoGolpe = ReplicatedStorage:WaitForChild("GolpeEspada")
--eventoGolpe.OnServerEvent:Connect(function(jogador, perseguidor)
--	print("[TESTE] Golpe recebido de", jogador.Name, "em", perseguidor)	GerenciadorArmas.registrarGolpe(jogador, perseguidor)
--end)