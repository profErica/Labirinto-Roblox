-- ============================================================
-- SCRIPT: GerarCheckpoints
--
-- O QUE FAZ:
-- 1. Sorteia 6 posições únicas por jogador para checkpoints
-- 2. Salva as posições no DadosLabirinto
-- 3. Dispara um RemoteEvent para o cliente criar os visuais
--    (o visual é LOCAL — só o dono vê seus checkpoints)
-- 4. Detecta quando o jogador atravessa o checkpoint (via
--    RemoteEvent vindo do cliente) e salva o progresso
-- 5. Observa mudanças de status e reativa checkpoints
-- ============================================================

-- ── SERVIÇOS ────────────────────────────────────────────────
local Players          = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- ── MÓDULO DE DADOS ─────────────────────────────────────────
local Dados = require(ReplicatedStorage:WaitForChild("DadosLabirinto"))

-- ── AGUARDA O GRID ESTAR PRONTO ─────────────────────────────
while Dados.grid == nil do
	task.wait(0.1)
end

-- ── REMOTE EVENTS ───────────────────────────────────────────
-- CriarCheckpoints: servidor → cliente (envia posições)
-- CheckpointAtivado: cliente → servidor (jogador atravessou)
-- ReativarCheckpoint: servidor → cliente (reativa visual)

local function obterOuCriarRemote(nome, tipo)
	local existente = ReplicatedStorage:FindFirstChild(nome)
	if existente then return existente end
	local novo = Instance.new(tipo)
	novo.Name   = nome
	novo.Parent = ReplicatedStorage
	return novo
end

local remoteCriar    = obterOuCriarRemote("CriarCheckpoints",   "RemoteEvent")
local remoteAtivado  = obterOuCriarRemote("CheckpointAtivado",  "RemoteEvent")
local remoteReativar = obterOuCriarRemote("ReativarCheckpoint", "RemoteEvent")

-- ── CONFIGURAÇÕES ────────────────────────────────────────────
local TOTAL_CHECKPOINTS  = 8
local DISTANCIA_MINIMA   = 25  -- studs entre checkpoints e spawn

-- ════════════════════════════════════════════════════════════
-- FUNÇÃO: sortearCheckpoints
-- Escolhe 8 células abertas para um jogador, garantindo
-- que fiquem longe do spawn e entre si.
-- ════════════════════════════════════════════════════════════
local function sortearCheckpoints(userId)
	local celulas   = Dados.obterCelulasAbertas()
	local posicoes  = {}         -- posições já escolhidas
	local resultado = {}         -- lista final de checkpoints

	-- Inclui o spawn do jogador como posição bloqueada
	-- para evitar checkpoint no mesmo lugar do spawn
	if Dados.spawnsJogadores[userId] then
		table.insert(posicoes, Dados.spawnsJogadores[userId])
	end

	-- Embaralha as células para aleatoriedade
	for i = #celulas, 2, -1 do
		local j = math.random(1, i)
		celulas[i], celulas[j] = celulas[j], celulas[i]
	end

	for _, celula in ipairs(celulas) do
		if #resultado >= TOTAL_CHECKPOINTS then break end

		if Dados.posicaoEhValida(celula.posicao, posicoes, DISTANCIA_MINIMA) then
			table.insert(posicoes, celula.posicao)
			table.insert(resultado, {
				posicao = celula.posicao,
				ativado = false,   -- false = brilhando (não ativado ainda)
			})
		end
	end

	return resultado
end


-- ════════════════════════════════════════════════════════════
-- FUNÇÃO: configurarJogador
-- Sorteia e registra os checkpoints quando o jogador entra.
-- ════════════════════════════════════════════════════════════
local function configurarJogador(jogador)
	local userId = jogador.UserId

	-- Espera o spawn estar definido (SpawnAleatorio roda junto)
	local tentativas = 0
	while not Dados.spawnsJogadores[userId] and tentativas < 50 do
		task.wait(0.1)
		tentativas += 1
	end

	-- Só sorteia uma vez por jogador (persiste se reconectar
	-- enquanto o servidor estiver rodando)
	if not Dados.checkpointsJogadores[userId] then
		Dados.checkpointsJogadores[userId] = sortearCheckpoints(userId)
		Dados.inicializarStatusJogador(userId)

		print("[GerarCheckpoints] " .. jogador.Name ..
			" recebeu " .. #Dados.checkpointsJogadores[userId] ..
			" checkpoints.")
	end

	-- Espera o personagem existir para enviar o remote
	local personagem = jogador.Character or jogador.CharacterAdded:Wait()
	personagem:WaitForChild("HumanoidRootPart")

	-- Envia as posições para o cliente criar os visuais
	remoteCriar:FireClient(jogador, Dados.checkpointsJogadores[userId])
end

--COMEÇAR AQUI A AULA DE QUARTAAAAAAAA
-- ════════════════════════════════════════════════════════════
-- FUNÇÃO: observarStatusJogador
-- Loop que verifica se houve mudança de status e reativa
-- o checkpoint esmaecido mais próximo do jogador.
-- ════════════════════════════════════════════════════════════
local function observarStatusJogador(jogador)
	while jogador.Parent do   -- roda enquanto o jogador estiver no jogo
		task.wait(5)           -- verifica a cada 1 segundo

		local userId      = jogador.UserId
		local status      = Dados.statusJogadores[userId]
		local checkpoints = Dados.checkpointsJogadores[userId]
		local personagem  = jogador.Character

		-- SEGURANÇA: Só prossegue se o status E os checkpoints existirem na memória
		if status and checkpoints and status.mudouStatus and personagem then
			local hrp = personagem:FindFirstChild("HumanoidRootPart")
			if hrp then
				-- Aqui chamamos a função que você já tem no DadosLabirinto
				local indice = Dados.reativarCheckpointProximo(userId, hrp.Position)

				if indice then
					-- Avisa o cliente para acender o visual novamente
					remoteReativar:FireClient(jogador, indice)
					print("[GerarCheckpoints] Checkpoint " .. indice .. " reativado para " .. jogador.Name)
				end
			end
		end
	end
end

-- ════════════════════════════════════════════════════════════
-- RECEBE: jogador atravessou um checkpoint (vindo do cliente)
-- indice: qual dos 8 checkpoints foi ativado
-- ════════════════════════════════════════════════════════════
remoteAtivado.OnServerEvent:Connect(function(jogador, indice)
	local userId      = jogador.UserId
	local checkpoints = Dados.checkpointsJogadores[userId]

	if not checkpoints then return end
	if not checkpoints[indice] then return end

	-- Só processa se ainda não estava ativado
	if not checkpoints[indice].ativado then
		Dados.ativarCheckpoint(userId, indice)
		print("[GerarCheckpoints] " .. jogador.Name ..
			" ativou checkpoint " .. indice ..
			" em " .. tostring(checkpoints[indice].posicao))
	end
end)

-- ════════════════════════════════════════════════════════════
-- DETECTA JOGADORES ENTRANDO
-- ════════════════════════════════════════════════════════════
Players.PlayerAdded:Connect(function(jogador)
	configurarJogador(jogador)
	task.spawn(observarStatusJogador, jogador)  -- roda em paralelo

	-- Reenvia checkpoints ao respawnar (visuais são locais,
	-- somem quando o personagem é recriado)
	jogador.CharacterAdded:Connect(function()
		task.wait(0.6)
		if Dados.checkpointsJogadores[jogador.UserId] then
			remoteCriar:FireClient(
				jogador,
				Dados.checkpointsJogadores[jogador.UserId]
			)
		end
	end)
end)

-- Jogadores já conectados (teste no Studio)
for _, jogador in ipairs(Players:GetPlayers()) do
	task.spawn(configurarJogador, jogador)
	task.spawn(observarStatusJogador, jogador)
end
