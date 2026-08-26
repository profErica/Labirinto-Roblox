-- ============================================================
-- MODULE: GerenciadorArmas
-- TIPO: ModuleScript
-- LOCAL: ServerScriptService
--
-- O QUE FAZ:
-- Spawna armas aleatoriamente no labirinto antes de cada onda
-- de perseguidores. Controla quem pegou a arma, atualiza a
-- seta bússola nos clientes e remove as armas no fim da onda.
-- ============================================================

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Dados     = require(game.ReplicatedStorage.DadosLabirinto)
local DadosPers = require(game.ReplicatedStorage.DadosPerseguidores)

-- RemoteEvents
local eventoArma    = ReplicatedStorage:WaitForChild("AtualizarBatalha")
local eventoPontos  = ReplicatedStorage:WaitForChild("AtualizarPerseguidoresMortos")

local GerenciadorArmas = {}

-- ── Estado interno ───────────────────────────────────────────
local armasAtivas = {}       -- { model, posicao, ocupada }
local jogadoresArmados = {}  -- [userId] = true/false

-- ============================================================
-- UTILITÁRIOS
-- ============================================================

-- Escolhe células abertas longe dos perseguidores ativos
local function escolherCelulasArma(quantidade)
	local celulas    = Dados.obterCelulasAbertas()
	local escolhidas = {}
	local posOcupadas = {}

	-- Pega posições dos jogadores online
	local posJogadores = {}
	for _, jogador in ipairs(Players:GetPlayers()) do
		local char = jogador.Character
		if char then
			local root = char:FindFirstChild("HumanoidRootPart")
			if root then
				table.insert(posJogadores, root.Position)
			end
		end
	end

	-- Ordena células por proximidade aos jogadores (mais perto primeiro)
	table.sort(celulas, function(a, b)
		local distA, distB = math.huge, math.huge
		for _, pos in ipairs(posJogadores) do
			distA = math.min(distA, (a.posicao - pos).Magnitude)
			distB = math.min(distB, (b.posicao - pos).Magnitude)
		end
		return distA < distB
	end)

	-- Pega células entre 30 e 80 studs do jogador (nem no pé, nem longe demais)
	for _, cel in ipairs(celulas) do
		local distMin = math.huge
		for _, pos in ipairs(posJogadores) do
			distMin = math.min(distMin, (cel.posicao - pos).Magnitude)
		end

		if distMin >= 30 and distMin <= 80 then
			if Dados.posicaoEhValida(cel.posicao, posOcupadas, 8) then
				table.insert(escolhidas, cel)
				table.insert(posOcupadas, cel.posicao)
				if #escolhidas >= quantidade then break end
			end
		end
	end

	-- Fallback: se não achou nada no raio, pega a mais próxima disponível
	if #escolhidas == 0 then
		for _, cel in ipairs(celulas) do
			if Dados.posicaoEhValida(cel.posicao, posOcupadas, 8) then
				table.insert(escolhidas, cel)
				if #escolhidas >= quantidade then break end
			end
		end
	end

	return escolhidas
end

-- Retorna a arma disponível mais próxima de uma posição
local function armaMaisProxima(posicao)
	local melhor     = nil
	local melhorDist = math.huge

	for _, arma in ipairs(armasAtivas) do
		if not arma.ocupada then
			local dist = (posicao - arma.posicao).Magnitude
			if dist < melhorDist then
				melhorDist = dist
				melhor     = arma
			end
		end
	end

	return melhor
end

-- Atualiza a seta bússola para todos os jogadores
local function atualizarSetas()
	for _, jogador in ipairs(Players:GetPlayers()) do
		-- Jogador armado não precisa de seta
		if not jogadoresArmados[jogador.UserId] then
			local char = jogador.Character
			if char then
				local root = char:FindFirstChild("HumanoidRootPart")
				if root then
					local arma = armaMaisProxima(root.Position)
					if arma then
						-- Manda posição da arma mais próxima para o cliente
						-- O cliente vai calcular a direção e mostrar a seta
						eventoArma:FireClient(jogador, "seta", arma.posicao)
					end
				end
			end
		end
	end
end

-- ============================================================
-- SPAWN DAS ARMAS
-- ============================================================

function GerenciadorArmas.spawnar()
	while Dados.grid == nil do
		task.wait(0.1)
	end

	local template = ReplicatedStorage:FindFirstChild(DadosPers.NOME_MODEL_ARMA)
	if not template then
		warn("[Armas] Model '" .. DadosPers.NOME_MODEL_ARMA .. "' não encontrado em ReplicatedStorage!")
		return
	end

	local pasta = workspace:FindFirstChild("ArmasAtivas")
		or (function()
			local p = Instance.new("Folder")
			p.Name   = "ArmasAtivas"
			p.Parent = workspace
			return p
		end)()

	local quantidade = math.max(1, #Players:GetPlayers())
	local celulas    = escolherCelulasArma(quantidade)

	for _, cel in ipairs(celulas) do		
		local clone = template:Clone()

		for _, s in ipairs(clone:GetDescendants()) do
			if s:IsA("Script") or s:IsA("LocalScript") then
				s.Disabled = true
			end
		end

		clone.Parent = pasta

		if clone.PrimaryPart then
			clone:SetPrimaryPartCFrame(CFrame.new(cel.posicao))
		else
			warn("[Armas] Espada sem PrimaryPart definido!")
		end

		-- Efeito neon
		for _, parte in ipairs(clone:GetDescendants()) do
			if parte:IsA("BasePart") then
				parte.Material = Enum.Material.Neon
			end
		end

		-- ── DEBUG: esfera vermelha marca a posição da célula ──
		local debug = Instance.new("Part")
		debug.Name        = "DEBUG_ArmaPos"
		debug.Size        = Vector3.new(2, 2, 2)
		debug.Position    = cel.posicao
		debug.BrickColor  = BrickColor.new("Bright red")
		debug.Anchored    = true
		debug.CanCollide  = false
		debug.Material    = Enum.Material.Neon
		debug.Parent      = workspace
		-- ─────────────────────────────────────────────────────

		local entrada = { model = clone, posicao = cel.posicao, ocupada = false }
		table.insert(armasAtivas, entrada)

		clone.PrimaryPart = clone.PrimaryPart or clone:FindFirstChildOfClass("BasePart")
		if clone.PrimaryPart then
			clone.PrimaryPart.Touched:Connect(function(outraParte)
				local personagem = outraParte.Parent
				local jogador    = Players:GetPlayerFromCharacter(personagem)
				if not jogador then return end
				if jogadoresArmados[jogador.UserId] then return end
				if entrada.ocupada then return end

				local humanoid = personagem:FindFirstChildOfClass("Humanoid")
				if not humanoid then return end

				entrada.ocupada                  = true
				jogadoresArmados[jogador.UserId] = true

				-- Cria a versão FUNCIONAL da espada (scripts ativos) pro jogador
				local toolJogador = template:Clone()
				toolJogador.Parent = jogador.Backpack
				humanoid:EquipTool(toolJogador)

				-- Limpa a espada se o jogador morrer com ela equipada
				local conexaoMorte
				conexaoMorte = humanoid.Died:Connect(function()
					GerenciadorArmas.desarmarJogador(jogador)
				end)

				eventoArma:FireClient(jogador, "armado", true)
				clone:Destroy() -- remove só a versão decorativa do labirinto				
			end)
		end
	end

	for _, jogador in ipairs(Players:GetPlayers()) do
		local char = jogador.Character
		if char then
			local root = char:FindFirstChild("HumanoidRootPart")
			if root then
				local arma = armaMaisProxima(root.Position)
				if arma then
					eventoArma:FireClient(jogador, "seta", arma.posicao)
				end
			end
		end
	end

	task.spawn(function()
		while #armasAtivas > 0 do
			atualizarSetas()
			task.wait(0.5)
		end
	end)
end

function GerenciadorArmas.desarmarJogador(jogador)
	jogadoresArmados[jogador.UserId] = nil

	local char = jogador.Character
	local toolChar = char and char:FindFirstChildOfClass("Tool")
	if toolChar then toolChar:Destroy() end

	local backpack = jogador:FindFirstChildOfClass("Backpack")
	local toolBackpack = backpack and backpack:FindFirstChildOfClass("Tool")
	if toolBackpack then toolBackpack:Destroy() end
	eventoArma:FireClient(jogador, "armado", false)
end

-- ============================================================
-- REGISTRAR GOLPE NO PERSEGUIDOR
-- Chamado pelo cliente via RemoteEvent quando clica
-- ============================================================

function GerenciadorArmas.registrarGolpe(jogador, perseguidor)
	if not jogadoresArmados[jogador.UserId] then return end

	local char = jogador.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local rootPers = perseguidor and perseguidor:FindFirstChild("HumanoidRootPart")

	if not root or not rootPers then return end
	if (root.Position - rootPers.Position).Magnitude > 20 then return end -- margem de segurança

	local hum = perseguidor:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end

	-- Dano: tira 1/3 da vida
	local dano = hum.MaxHealth / DadosPers.GOLPES_PARA_MATAR
	hum.Health = math.max(0, hum.Health - dano)

	-- BARRA DE VIDA (0 a 1): Enviamos a porcentagem de vida RESTANTE
	local vidaRestante = hum.Health / hum.MaxHealth
	eventoArma:FireClient(jogador, "danoPerseguidor", vidaRestante)

	if hum.Health <= 0 then
		DadosPers.perseguidoresMortos += 1
		--GerenciadorArmas.desarmarJogador(jogador)
		eventoPontos:FireAllClients(DadosPers.perseguidoresMortos, jogador.Name)
		--eventoArma:FireClient(jogador, "armado", false)
		perseguidor:Destroy() -- Remove o corpo do perseguidor
	end
end

-- ============================================================
-- REMOVER ARMAS (fim da onda)
-- ============================================================

function GerenciadorArmas.remover()
	for userId in pairs(jogadoresArmados) do
		local jogador = Players:GetPlayerByUserId(userId)
		if jogador then
			GerenciadorArmas.desarmarJogador(jogador)
		end
	end

	local pasta = workspace:FindFirstChild("ArmasAtivas")
	if pasta then pasta:Destroy() end
	armasAtivas      = {}
	jogadoresArmados = {}

	for _, jogador in ipairs(Players:GetPlayers()) do
		eventoArma:FireClient(jogador, "removerSeta", true)
	end
end

-- ============================================================
-- VERIFICA SE JOGADOR ESTÁ ARMADO (usado pelo GerenciadorPerseguidores)
-- ============================================================

function GerenciadorArmas.estaArmado(userId)
	return jogadoresArmados[userId] == true
end

return GerenciadorArmas