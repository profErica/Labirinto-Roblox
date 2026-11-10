-- ============================================================
-- EsferasControle (ServerScript em ServerScriptService)
-- Responsabilidade: spawnar, animar e coletar esferas neon pink
-- ============================================================

local workspace         = game.Workspace
local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Dados     = require(game.ReplicatedStorage:WaitForChild("DadosLabirinto"))
local eventoHUD = ReplicatedStorage:WaitForChild("AtualizarEsferas")

-- ============================================================
-- CONFIGURAÇÕES
-- ============================================================

local ESFERAS_POR_JOGADOR  = 5
local ALTURA_FLUTUACAO     = 4
local VELOCIDADE_FLUTUAR   = 0.8
local AMPLITUDE_FLUTUAR     = 0.9
local PERCENTUAL_DEVOLUCAO = 0.5
local CELULA               = Dados.CELULA

-- Configurações do Respawn
local TEMPO_RESPAWN_MIN      = 45
local TEMPO_RESPAWN_MAX      = 90
local DISTANCIA_MINIMA_SPAWN = 12

local contadorEsferas = 0

-- ============================================================
-- ESPERA O LABIRINTO TERMINAR
-- ============================================================

local grid, offsetX, offsetZ, yChao

repeat
	task.wait(0.1)

	grid    = Dados.grid
	offsetX = Dados.offsetX
	offsetZ = Dados.offsetZ
	yChao   = Dados.yChao

until grid ~= nil
	and offsetX ~= nil
	and offsetZ ~= nil
	and yChao ~= nil

local celulasAbertas = Dados.obterCelulasAbertas()

-- Embaralha
for i = #celulasAbertas, 2, -1 do
	local j = math.random(i)
	celulasAbertas[i], celulasAbertas[j] =
		celulasAbertas[j], celulasAbertas[i]
end

-- ============================================================
-- ESCOLHE POSIÇÕES COM DISTÂNCIA MÍNIMA
-- ============================================================

local function distanciaCelulas(a, b)
	return math.abs(a.l - b.l) + math.abs(a.c - b.c)
end

local posicoesEscolhidas = {}
local tentativaDistancia = 12

local quantidadeInicial =
	#Players:GetPlayers() * ESFERAS_POR_JOGADOR

while #posicoesEscolhidas < quantidadeInicial
	and tentativaDistancia >= 2 do

	for _, celula in ipairs(celulasAbertas) do

		if #posicoesEscolhidas >= quantidadeInicial then break end

		local jaEscolhida = false

		for _, escolhida in ipairs(posicoesEscolhidas) do
			if escolhida.l == celula.l
				and escolhida.c == celula.c then

				jaEscolhida = true
				break
			end
		end

		if not jaEscolhida then

			local podeUsar = true

			for _, escolhida in ipairs(posicoesEscolhidas) do
				if distanciaCelulas(celula, escolhida)
					< tentativaDistancia then

					podeUsar = false
					break
				end
			end

			if podeUsar then
				table.insert(posicoesEscolhidas, celula)
			end
		end
	end

	tentativaDistancia -= 1
end

-- ============================================================
-- ESTADO
-- ============================================================

local pasta = workspace:WaitForChild("Labirinto")

local esferasAtivas  = {}
local esferasTocadas = {}
local esferasNoMapa  = 0

-- Declarações antecipadas
local aoTocar
local agendarRespawn
local criarEsferaEmLinhaColuna

-- ============================================================
-- LIMITE DE ESFERAS NORMAIS
-- ============================================================

local function obterLimiteEsferas()
	return #Players:GetPlayers() * ESFERAS_POR_JOGADOR
end

-- ============================================================
-- 1. AGENDAR RESPAWN DE NOVA ESFERA
-- ============================================================

agendarRespawn = function()

	local tempoEspera = math.random(
		TEMPO_RESPAWN_MIN,
		TEMPO_RESPAWN_MAX
	)

	task.delay(tempoEspera, function()

		-- ====================================================
		-- NOVO CONTROLE:
		-- antes de criar uma esfera, verifica o limite atual
		-- ====================================================

		local limiteEsferas = obterLimiteEsferas()

		if esferasNoMapa >= limiteEsferas then
			print(
				"🔴 [Respawn] Limite atingido:",
				esferasNoMapa,
				"/",
				limiteEsferas
			)

			return
		end

		local celulas = Dados.obterCelulasAbertas()

		-- Embaralha a busca por novas posições
		for i = #celulas, 2, -1 do
			local j = math.random(i)

			celulas[i], celulas[j] =
				celulas[j], celulas[i]
		end

		-- Mapeia posições ativas atuais
		local posOcupadas = {}

		for _, dados in ipairs(esferasAtivas) do

			if dados.parte
				and dados.parte.Parent then

				table.insert(
					posOcupadas,
					dados.parte.Position
				)
			end
		end

		-- Procura uma posição válida
		for _, celula in ipairs(celulas) do

			local x = (celula.c - 1 + 0.5)* CELULA + offsetX
			local z = -(celula.l - 1) * CELULA + offsetZ
			local posVector = Vector3.new(x, yChao + ALTURA_FLUTUACAO, z)

			-- Verifica distância das esferas existentes
			local distanciaValida = true

			for _, posAtiva in ipairs(posOcupadas) do
				if (posVector - posAtiva).Magnitude
					< (DISTANCIA_MINIMA_SPAWN * CELULA) then

					distanciaValida = false
					break
				end
			end

			if distanciaValida then

				local novaEsfera =
					criarEsferaEmLinhaColuna(
						celula.l,
						celula.c,
						tick()
					)

				if novaEsfera then

					-- A própria função de criação
					-- já atualizou esferasNoMapa.

					for _, jogador in ipairs(Players:GetPlayers()) do

						local status =
							Dados.statusJogadores[jogador.UserId]

						local minhasColetadas =	status 	and status.esferasColetadas	or 0

						eventoHUD:FireClient(
							jogador,
							esferasNoMapa,
							minhasColetadas
						)
					end

					break
				end
			end
		end
	end)
end

-- ============================================================
-- 2. aoTocar (Coleta)
-- ============================================================

aoTocar = function(
	esfera,
	outraParte,
	valor,
	ehEspecial
)

	valor = valor or 1

	if esferasTocadas[esfera] then return end

	local personagem = outraParte.Parent

	if not personagem then return end
	
	local jogador =	Players:GetPlayerFromCharacter(personagem)

	if not jogador then	return	end

	-- Entrega a esfera ao jogador
	Dados.coletarEsfera(jogador.UserId,	valor)
	esferasTocadas[esfera] = true

	-- Remove do contador
	esferasNoMapa -= 1

	-- Remove da lista de esferas ativas
	for i, dados in ipairs(esferasAtivas) do
		if dados.parte == esfera then

			table.remove(esferasAtivas,	i)
			break
		end
	end

	-- Som da coleta
	local somColeta = Instance.new("Sound")

	somColeta.SoundId = "rbxassetid://137826451494699"
	somColeta.Parent = esfera
	somColeta:Play()
	game:GetService("Debris"):AddItem(somColeta, 2)
	esfera:Destroy()

	-- Atualiza HUD de todos
	for _, jogadorAtual in ipairs(Players:GetPlayers()) do

		local status =	Dados.statusJogadores[jogadorAtual.UserId]
		local minhasColetadas =	status	and status.esferasColetadas or 0

		eventoHUD:FireClient(
			jogadorAtual,
			esferasNoMapa,
			minhasColetadas
		)
	end

	-- Apenas esferas normais geram respawn
	if not ehEspecial then
		agendarRespawn()
	end
end

-- ============================================================
-- 3. CRIAR ESFERA NORMAL
-- ============================================================

criarEsferaEmLinhaColuna = function(linha, coluna, indice)

	local x = (coluna - 1 + 0.5) * CELULA + offsetX
	local z = -(linha - 1)* CELULA + offsetZ
	local y = yChao	+ ALTURA_FLUTUACAO
	local posicaoAlvo =	Vector3.new(x, y, z)

	-- Verifica se existe parede na posição
	local params = OverlapParams.new()

	params.FilterDescendantsInstances = {pasta}
	params.FilterType =	Enum.RaycastFilterType.Include
	local partesNaParede =
		workspace:GetPartBoundsInBox(
			CFrame.new(posicaoAlvo),
			Vector3.new(2, 2, 2),
			params
		)

	if #partesNaParede > 0 then

		warn(
			"[Esferas] Posição descartada por colisão com parede em:",
			linha,
			coluna
		)

		return nil
	end

	-- Cria a esfera
	local esfera = Instance.new("Part")

	esfera.Name = "Esfera_" .. indice
	esfera.Shape =	Enum.PartType.Ball
	esfera.Size = Vector3.new(1.2, 1.2,	1.2)
	esfera.Position = posicaoAlvo
	esfera.Anchored = true
	esfera.CanCollide = false
	esfera.Material = Enum.Material.Neon
	esfera.BrickColor =	BrickColor.new("Hot pink")
	esfera.Parent =	pasta

	-- Luz
	local luz =	Instance.new("PointLight")
	luz.Color =	Color3.fromRGB(255,20,147)
	luz.Brightness = 2
	luz.Range = 14
	luz.Parent = esfera

	-- Registra a esfera
	local entrada = {parte = esfera, baseY = y,	offset = math.random() * math.pi * 2, valor = 1}
	table.insert(esferasAtivas,	entrada)

	-- ========================================================
	-- IMPORTANTE:
	-- somente aqui o contador é aumentado.
	-- Quem chama esta função NÃO aumenta novamente.
	-- ========================================================

	esferasNoMapa += 1

	-- Conecta coleta
	esfera.Touched:Connect(function(outraParte)
		aoTocar(esfera,	outraParte,	1, false)
	end)

	return esfera
end

-- ============================================================
-- 4. CRIAR ESFERA ESPECIAL
-- ============================================================

local function criarEsferaEspecial()

	local celulas =	Dados.obterCelulasAbertas()

	for i = #celulas, 2, -1 do
		local j =math.random(1, i)
		celulas[i], celulas[j] =
			celulas[j], celulas[i]
	end

	local posOcupadas = {}

	for _, dados in ipairs(esferasAtivas) do
		if dados.parte	and dados.parte.Parent then
			table.insert(posOcupadas, dados.parte.Position)
		end
	end

	for _, cel in ipairs(celulas) do

		if Dados.posicaoEhValida(cel.posicao, posOcupadas, 15) then
			contadorEsferas += 1

			local esfera = Instance.new("Part")
			esfera.Name = "EsferaEspecial_"	.. contadorEsferas
			esfera.Shape = Enum.PartType.Ball
			esfera.Size =
				Vector3.new(
					1.2,
					1.2,
					1.2
				)
			esfera.Position = cel.posicao
			esfera.Anchored = true
			esfera.CanCollide =	false
			esfera.Material =Enum.Material.Neon
			esfera.Color =	Color3.fromRGB(255,150,180)
			esfera.Parent =	pasta

			-- Luz
			local luz =	Instance.new("PointLight")
			luz.Color =	Color3.fromRGB(255,150,180)
			luz.Brightness = 6
			luz.Range = 14
			luz.Parent = esfera

			-- Registra
			local entrada = {
				parte = esfera,
				baseY =	cel.posicao.Y,
				offset = math.random()* math.pi	* 2, 
				especial = true, 
				valor = 2
			}

			table.insert(esferasAtivas,	entrada)

			esferasNoMapa += 1

			-- Coleta da esfera especial
			esfera.Touched:Connect(function(outraParte)
					aoTocar(
						esfera,
						outraParte,
						2,
						true
					)
				end
			)

			return
		end
	end
end

-- ============================================================
-- 5. DEVOLVER ESFERAS APÓS MORTE
-- ============================================================

local function devolverEsferas(jogador)
	local status =Dados.statusJogadores[jogador.UserId]

	if not status then return end

	local coletadas = status.esferasColetadas

	if coletadas <= 0 then return end

	local quantidade =
		math.max(1,
			math.floor(
				coletadas
				* PERCENTUAL_DEVOLUCAO
			)
		)

	status.esferasColetadas = 0
	status.mudouStatus = true

	for i = 1, quantidade do
		criarEsferaEspecial()
	end

	esferasNoMapa =	#esferasAtivas

	-- Atualiza HUD
	for _, jogadorAtual in ipairs(Players:GetPlayers()) do

		local statusAtual =	Dados.statusJogadores[jogadorAtual.UserId]
		local minhasColetadas =	statusAtual	and statusAtual.esferasColetadas or 0

		eventoHUD:FireClient(
			jogadorAtual,
			esferasNoMapa,
			minhasColetadas
		)
	end
end

-- ============================================================
-- 6. CRIAR ESFERAS PARA NOVO JOGADOR
-- ============================================================

local function criarEsferasParaNovoJogador()

	local celulas =	Dados.obterCelulasAbertas()

	-- Embaralha as células
	for i = #celulas, 2, -1 do
		local j =math.random(i)
		celulas[i], celulas[j] =
			celulas[j], celulas[i]
	end

	local posOcupadas = {}

	-- Guarda posições já ocupadas
	for _, dados in ipairs(esferasAtivas) do

		if dados.parte	and dados.parte.Parent then
			table.insert(posOcupadas, dados.parte.Position)
		end
	end

	local criadas = 0

	for _, celula in ipairs(celulas) do
		if criadas >= ESFERAS_POR_JOGADOR then	break end

		local x = (celula.c - 1 + 0.5) * CELULA + offsetX
		local z = -(celula.l - 1) * CELULA + offsetZ
		local posicao =	Vector3.new(x, yChao + ALTURA_FLUTUACAO, z)
		local distanciaValida = true

		for _, posOcupada in ipairs(posOcupadas) do
			if (posicao - posOcupada).Magnitude	< (DISTANCIA_MINIMA_SPAWN * CELULA) then
				distanciaValida = false
				break
			end
		end

		if distanciaValida then
			local esfera = criarEsferaEmLinhaColuna(celula.l, celula.c,	tick() + criadas)
			if esfera then
				criadas += 1
				-- A função de criação já incrementou
				-- esferasNoMapa.
				table.insert(posOcupadas, posicao)
			end
		end
	end

	print(
		"🔴 [Esferas] Novo jogador:",
		criadas,
		"esferas criadas."
	)
end

-- ============================================================
-- PLAYER ADDED
-- ============================================================

Players.PlayerAdded:Connect(function(jogador)

		-- 1. Garante que o jogador seja registrado no módulo imediatamente!
	Dados.inicializarStatusJogador(jogador.UserId)
	task.delay(1, function()

		criarEsferasParaNovoJogador()

		-- Atualiza HUD de todos
		for _, jogadorAtual in ipairs(Players:GetPlayers()) do

			local statusAtual =	Dados.statusJogadores[jogadorAtual.UserId]
			local coletadas = statusAtual and statusAtual.esferasColetadas	or 0

			eventoHUD:FireClient(
				jogadorAtual,
				esferasNoMapa,
				coletadas
			)
		end
	end)

	-- Detecta morte
	jogador.CharacterAdded:Connect(function(char)

		local hum =	char:WaitForChild("Humanoid")
		hum.Died:Connect(function()
				devolverEsferas(jogador)

		end)
	end)
end)

-- ============================================================
-- SPAWNA AS ESFERAS INICIAIS
-- ============================================================

for i, pos in ipairs(posicoesEscolhidas) do

	criarEsferaEmLinhaColuna(
		pos.l,
		pos.c,
		i
	)

end

-- A função de criação já contabilizou todas.
esferasNoMapa =	#esferasAtivas

-- Atualiza HUD inicial
for _, jogador in ipairs(Players:GetPlayers()) do

	local status =	Dados.statusJogadores[jogador.UserId]
	local minhasColetadas =	status and status.esferasColetadas or 0

	eventoHUD:FireClient(
		jogador,
		esferasNoMapa,
		minhasColetadas
	)
end

-- ============================================================
-- 7. ANIMAÇÃO DE FLUTUAÇÃO
-- ============================================================

RunService.Heartbeat:Connect(function()

	local t = tick()

	for _, dados in ipairs(	esferasAtivas) do

		if dados.parte
			and dados.parte.Parent then

			local novoY =
				dados.baseY
				+ math.sin(
					t * VELOCIDADE_FLUTUAR
					+ dados.offset
				)
				* AMPLITUDE_FLUTUAR

			dados.parte.Position =
				Vector3.new(
					dados.parte.Position.X,
					novoY,
					dados.parte.Position.Z
				)
		end
	end
end)