-- ============================================================
-- SCRIPT: LuzDoChao
-- TIPO: LocalScript  (roda no computador do jogador, não no servidor)
-- LOCAL: StarterPlayerScripts
-- ============================================================

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")

local jogador = Players.LocalPlayer

-- ── CONFIGURAÇÕES ────────────────────────────────────────────
local COR_CIANO   = Color3.fromRGB(0, 220, 255)
local BRILHO_MIN  = 1.2
local BRILHO_MAX  = 7
local RANGE       = 15
local VELOCIDADE  = 3.5

-- ── ESTADO DA ANIMAÇÃO ───────────────────────────────────────
-- Ficam fora de tudo para o RenderStepped sempre enxergar
-- os objetos atuais, mesmo após respawn.
local spot, halo
local tempoAcumulado = 0
local solucoAtivo    = false
local tempSoluco     = 0

-- ============================================================
-- FUNÇÃO: criarLuzes
-- Recebe um HumanoidRootPart e (re)cria SpotLight + PointLight.
-- Chamada tanto na inicialização quanto no respawn.
-- ============================================================
local function criarLuzes(hrp)
	-- Destrói as luzes antigas caso ainda existam
	-- (segurança extra se a função for chamada inesperadamente)
	if spot then spot:Destroy() end
	if halo then halo:Destroy() end

	spot            = Instance.new("SpotLight")
	spot.Color      = COR_CIANO
	spot.Brightness = BRILHO_MIN
	spot.Range      = RANGE
	spot.Angle      = 55
	spot.Face       = Enum.NormalId.Bottom
	spot.Shadows    = true
	spot.Parent     = hrp

	halo            = Instance.new("PointLight")
	halo.Color      = COR_CIANO
	halo.Brightness = 0.4
	halo.Range      = 7
	halo.Parent     = hrp
end

-- ── INICIALIZAÇÃO ────────────────────────────────────────────
local personagem = jogador.Character or jogador.CharacterAdded:Wait()
local hrp        = personagem:WaitForChild("HumanoidRootPart")

criarLuzes(hrp)
print("✅ LuzDoChao carregou! Jogador: " .. jogador.Name)

-- ── RESPAWN ──────────────────────────────────────────────────
-- CharacterAdded dispara toda vez que um novo personagem nasce.
-- Basta atualizar o hrp e chamar criarLuzes — o RenderStepped
-- já vai encontrar spot/halo atualizados nas variáveis externas.
jogador.CharacterAdded:Connect(function(novoPersonagem)
	hrp = novoPersonagem:WaitForChild("HumanoidRootPart")
	criarLuzes(hrp)
end)

-- ── ANIMAÇÃO: PULSO ELÉTRICO INSTÁVEL ────────────────────────
RunService.RenderStepped:Connect(function(dt)
	-- Guarda contra corrida: se as luzes ainda não existem, pula.
	if not spot or not halo then return end

	tempoAcumulado = tempoAcumulado + dt

	-- Onda senoidal suave → valor entre 0 e 1
	local t          = (math.sin(tempoAcumulado * VELOCIDADE) + 1) / 2
	local brilhoBase = BRILHO_MIN + (BRILHO_MAX - BRILHO_MIN) * t

	-- Disparo aleatório de soluço elétrico
	if not solucoAtivo and math.random() < 0.08 then
		solucoAtivo = true
		tempSoluco  = 0.05 + math.random() * 0.1
	end

	if solucoAtivo then
		tempSoluco = tempSoluco - dt

		-- SpotLight: apaga ou fica instável
		spot.Brightness = math.random() < 0.5 and 0 or 2
		-- Halo: explode para revelar as paredes
		halo.Brightness = math.random() < 0.5 and 25 or 0

		if tempSoluco <= 0 then
			solucoAtivo = false
		end
	else
		-- Estado normal: lanterna focada + halo suave
		spot.Brightness = brilhoBase
		halo.Brightness = brilhoBase * 0.1
	end
end)