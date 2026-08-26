-- ============================================================
-- EsferasControle (ServerScript em ServerScriptService)
-- Responsabilidade: spawnar, animar e coletar esferas neon pink
-- ============================================================

local workspace         = game.Workspace
local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Dados    = require(game.ReplicatedStorage:WaitForChild("DadosLabirinto"))
local eventoHUD = ReplicatedStorage:WaitForChild("AtualizarEsferas")

-- ============================================================
-- CONFIGURAÇÕES
-- ============================================================
local TOTAL_ESFERAS        = 50
local ALTURA_FLUTUACAO     = 4
local VELOCIDADE_FLUTUAR   = 0.8
local AMPLITUDE_FLUTUAR    = 0.9
local PERCENTUAL_DEVOLUCAO = 0.5
local CELULA               = Dados.CELULA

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
until grid ~= nil and offsetX ~= nil and offsetZ ~= nil and yChao ~= nil

local celulasAbertas = Dados.obterCelulasAbertas()

-- Embaralha
for i = #celulasAbertas, 2, -1 do
	local j = math.random(i)
	celulasAbertas[i], celulasAbertas[j] = celulasAbertas[j], celulasAbertas[i]
end

-- ============================================================
-- ESCOLHE POSIÇÕES COM DISTÂNCIA MÍNIMA
-- ============================================================
local function distanciaCelulas(a, b)
	return math.abs(a.l - b.l) + math.abs(a.c - b.c)
end

local posicoesEscolhidas = {}
local tentativaDistancia = 12

while #posicoesEscolhidas < TOTAL_ESFERAS and tentativaDistancia >= 2 do
	for _, celula in ipairs(celulasAbertas) do
		if #posicoesEscolhidas >= TOTAL_ESFERAS then break end
		local jaEscolhida = false
		for _, escolhida in ipairs(posicoesEscolhidas) do
			if escolhida.l == celula.l and escolhida.c == celula.c then
				jaEscolhida = true
				break
			end
		end
		
		if not jaEscolhida then
			local podeUsar = true
			for _, escolhida in ipairs(posicoesEscolhidas) do
				if distanciaCelulas(celula, escolhida) < tentativaDistancia then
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
local pasta        = workspace:WaitForChild("Labirinto")
local esferasAtivas  = {}
local esferasTocadas = {}
local esferasRestantes = 0
local TOTAL_ESFERAS_REAL = 0

-- ============================================================
-- 1. aoTocar (declarada primeiro pois criarEsferaEspecial usa ela)
-- ============================================================
local function aoTocar(esfera, outraParte, valor)
	valor = valor or 1
	if esferasTocadas[esfera] then return end

	local personagem = outraParte.Parent
	if not personagem then return end

	local jogador = Players:GetPlayerFromCharacter(personagem)
	if not jogador then return end

	Dados.coletarEsfera(jogador.UserId, valor)

	esferasTocadas[esfera] = true
	esferasRestantes -= 1

	for i, dados in ipairs(esferasAtivas) do
		if dados.parte == esfera then
			table.remove(esferasAtivas, i)
			break
		end
	end

	local somColeta = Instance.new("Sound")
	somColeta.SoundId = "rbxassetid://137826451494699"
	somColeta.Parent  = esfera
	somColeta:Play()
	game:GetService("Debris"):AddItem(somColeta, 2)
	esfera:Destroy()

	local coletadasPorEste = Dados.statusJogadores[jogador.UserId].esferasColetadas
	eventoHUD:FireAllClients(esferasRestantes, TOTAL_ESFERAS_REAL, jogador.UserId, coletadasPorEste)
end

-- ============================================================
-- 2. criarEsfera normal
-- ============================================================
local function criarEsfera(linha, coluna, indice)
	local x = (coluna - 1 + 0.5) * CELULA + offsetX
	local z = -(linha - 1) * CELULA + offsetZ
	local y = yChao + ALTURA_FLUTUACAO

	local posicaoAlvo = Vector3.new(x, y, z)

	local params = OverlapParams.new()
	params.FilterDescendantsInstances = {pasta}
	params.FilterType = Enum.RaycastFilterType.Include

	local partesNaParede = workspace:GetPartBoundsInBox(CFrame.new(posicaoAlvo), Vector3.new(2, 2, 2), params)

	if #partesNaParede == 0 then
		local esfera = Instance.new("Part")
		esfera.Name      = "Esfera_" .. indice
		esfera.Shape     = Enum.PartType.Ball
		esfera.Size      = Vector3.new(1.2, 1.2, 1.2)
		esfera.Position  = posicaoAlvo
		esfera.Anchored  = true
		esfera.CanCollide = false
		esfera.Material  = Enum.Material.Neon
		esfera.BrickColor = BrickColor.new("Hot pink")
		esfera.Parent    = pasta

		local luz = Instance.new("PointLight")
		luz.Color      = Color3.fromRGB(255, 20, 147)
		luz.Brightness = 2
		luz.Range      = 14
		luz.Parent     = esfera

		local entrada = {
			parte  = esfera,
			baseY  = y,
			offset = math.random() * math.pi * 2,
			valor  = 1
		}
		table.insert(esferasAtivas, entrada)
	else
		warn("[Esferas] Posição descartada por colisão com parede em: ", linha, coluna)
	end
end

-- ============================================================
-- 3. criarEsferaEspecial (usa aoTocar)
-- ============================================================
local function criarEsferaEspecial()
	local celulas = Dados.obterCelulasAbertas()
	for i = #celulas, 2, -1 do
		local j = math.random(1, i)
		celulas[i], celulas[j] = celulas[j], celulas[i]
	end

	local posOcupadas = {}
	for _, dados in ipairs(esferasAtivas) do
		if dados.parte and dados.parte.Parent then
			table.insert(posOcupadas, dados.parte.Position)
		end
	end

	for _, cel in ipairs(celulas) do
		if Dados.posicaoEhValida(cel.posicao, posOcupadas, 15) then
			contadorEsferas += 1
			local esfera = Instance.new("Part")
			esfera.Name       = "EsferaEspecial_" .. contadorEsferas
			esfera.Shape      = Enum.PartType.Ball
			esfera.Size       = Vector3.new(1.2, 1.2, 1.2)
			esfera.Position   = cel.posicao
			esfera.Anchored   = true
			esfera.CanCollide = false
			esfera.Material   = Enum.Material.Neon
			esfera.Color      = Color3.fromRGB(255, 150, 180)
			esfera.Parent     = pasta

			local luz = Instance.new("PointLight")
			luz.Color      = Color3.fromRGB(255, 150, 180)
			luz.Brightness = 6
			luz.Range      = 14
			luz.Parent     = esfera

			local entrada = {
				parte    = esfera,
				baseY    = cel.posicao.Y,
				offset   = math.random() * math.pi * 2,
				especial = true,
				valor    = 2
			}
			table.insert(esferasAtivas, entrada)

			esfera.Touched:Connect(function(outraParte)
				aoTocar(esfera, outraParte, 2)
			end)

			return
		end
	end
end

-- ============================================================
-- 4. devolverEsferas (usa criarEsferaEspecial)
-- ============================================================
local function devolverEsferas(jogador)
	local status = Dados.statusJogadores[jogador.UserId]
	if not status then return end

	local coletadas = status.esferasColetadas
	if coletadas <= 0 then return end

	local quantidade = math.max(1, math.floor(coletadas * PERCENTUAL_DEVOLUCAO))

	status.esferasColetadas = 0
	status.mudouStatus      = true

	for i = 1, quantidade do
		criarEsferaEspecial()
	end

	eventoHUD:FireAllClients(esferasRestantes, TOTAL_ESFERAS_REAL, jogador.UserId, 0)
end

-- ============================================================
-- 5. Detecta morte dos jogadores
-- ============================================================
Players.PlayerAdded:Connect(function(jogador)
	jogador.CharacterAdded:Connect(function(char)
		local hum = char:WaitForChild("Humanoid")
		hum.Died:Connect(function()
			devolverEsferas(jogador)
		end)
	end)
end)

-- ============================================================
-- SPAWNA AS ESFERAS INICIAIS
-- ============================================================
for i, pos in ipairs(posicoesEscolhidas) do
	criarEsfera(pos.l, pos.c, i)
end

esferasRestantes = #esferasAtivas
TOTAL_ESFERAS_REAL = #esferasAtivas
eventoHUD:FireAllClients(esferasRestantes, TOTAL_ESFERAS_REAL, nil, 0)

-- Conecta toque nas esferas normais
for _, dados in ipairs(esferasAtivas) do
	dados.parte.Touched:Connect(function(outraParte)
		aoTocar(dados.parte, outraParte, dados.valor or 1)
	end)
end

-- ============================================================
-- 6. ANIMAÇÃO DE FLUTUAÇÃO (só animação, nada mais!)
-- ============================================================
RunService.Heartbeat:Connect(function()
	local t = tick()
	for _, dados in ipairs(esferasAtivas) do
		if dados.parte and dados.parte.Parent then
			local novoY = dados.baseY + math.sin(t * VELOCIDADE_FLUTUAR + dados.offset) * AMPLITUDE_FLUTUAR
			dados.parte.Position = Vector3.new(
				dados.parte.Position.X,
				novoY,
				dados.parte.Position.Z
			)
		end
	end
end)
