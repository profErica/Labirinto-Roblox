local SoundService = game:GetService("SoundService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer

-- 1. Referência ao som (garanta que o arquivo .model.json tenha esse nome)
local gong = SoundService:WaitForChild("echo_gong") --som da esfera

-- Configurações do Som
gong.Looped = true
gong.Volume = 0
gong:Play()

-- Configurações de Distância
local DISTANCIA_MAXIMA = 30 -- A partir de 30 studs você começa a ouvir o gong
local VOLUME_MAXIMO = 0.8    -- Volume quando você estiver em cima da esfera

-- ── LOOP DE PROXIMIDADE ──────────────────────────────────────
RunService.Heartbeat:Connect(function()
	local personagem = player.Character
	local hrp = personagem and personagem:FindFirstChild("HumanoidRootPart")
	
	if not hrp then 
		gong.Volume = 0
		return 
	end

	local menorDistancia = DISTANCIA_MAXIMA
	local encontrouEsfera = false

	-- Percorre a pasta onde as esferas são spawnadas
	-- (Baseado no seu script anterior, elas ficam no Workspace.Labirinto)
	local pastaLabirinto = workspace:FindFirstChild("Labirinto")
	if pastaLabirinto then
		for _, objeto in ipairs(pastaLabirinto:GetChildren()) do
			-- Verifica se o objeto é uma esfera (pelo nome ou classe)
			if objeto.Name:sub(1, 6) == "Esfera" then
				local distancia = (hrp.Position - objeto.Position).Magnitude
				
				if distancia < menorDistancia then
					menorDistancia = distancia
					encontrouEsfera = true
				end
			end
		end
	end

	-- ── CALCULO DO VOLUME ──────────────────────────────────────
	if encontrouEsfera then
		-- Inverte a distância: menor distância = maior volume
		-- math.clamp garante que o valor não passe dos limites (0 a 1)
		local intensidadeBase = 1 - (menorDistancia / DISTANCIA_MAXIMA)

         -- Cálculo Exponencial (torna o som muito mais baixo de longe)
    -- Elevando ao quadrado (^2), o som cai muito mais rápido com a distância
    local intensidadeQuadrada = math.pow(intensidadeBase, 2) 


		gong.Volume = math.clamp(intensidadeQuadrada * VOLUME_MAXIMO, 0, VOLUME_MAXIMO)
	else
		-- Nenhuma esfera por perto (mais longe que 30 studs)
		gong.Volume = 0
	end
end)