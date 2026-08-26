-- ============================================================
-- SCRIPT: EfeitoVitrine
-- TIPO: Script normal
-- LOCAL: ServerScriptService
--
-- O QUE FAZ:
-- Quando uma arma spawna no labirinto, adiciona:
-- • Luz do chão iluminando a arma (igual ao spawn do jogador)
-- • Rotação suave da arma
-- • Brilho neon pulsando
-- • Tudo some ao ser coletada
-- ============================================================

local RunService        = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Monitora a pasta de armas ativas no Workspace
-- Quando uma arma aparecer, aplica os efeitos
local function aplicarEfeitos(arma)
	-- Espera o PrimaryPart existir
	local primaryPart = arma:FindFirstChild("Handle") or arma.PrimaryPart
	if not primaryPart then return end

	-- ── Luz do chão ─────────────────────────────────────────
	local cilindro = Instance.new("Part")
	cilindro.Name         = "LuzChao"
	cilindro.Shape        = Enum.PartType.Cylinder
	cilindro.Size         = Vector3.new(0.3, 5, 5)
	cilindro.Orientation  = Vector3.new(0, 0, 90)
	cilindro.Position     = primaryPart.Position - Vector3.new(0, 2.5, 0)
	cilindro.Anchored     = true
	cilindro.CanCollide   = false
	cilindro.Material     = Enum.Material.Neon
	cilindro.Color        = Color3.fromRGB(255, 220, 0)  -- amarelo igual à seta
	cilindro.Parent       = arma

	-- Luz pontual subindo da base
	local luz = Instance.new("PointLight")
	luz.Color      = Color3.fromRGB(255, 220, 0)
	luz.Brightness = 3
	luz.Range      = 16
	luz.Parent     = cilindro

	-- ── Partículas subindo ───────────────────────────────────
	local particulas = Instance.new("ParticleEmitter")
	particulas.Texture          = "rbxassetid://266543268"
	particulas.Shape            = Enum.ParticleEmitterShape.Cylinder
	particulas.ShapeStyle       = Enum.ParticleEmitterShapeStyle.Volume
	particulas.EmissionDirection = Enum.NormalId.Right
	particulas.Rate             = 30
	particulas.Speed            = NumberRange.new(1, 3)
	particulas.Lifetime         = NumberRange.new(1, 4)
	particulas.SpreadAngle      = Vector2.new(0, 0)
	particulas.Acceleration     = Vector3.new(0, 8, 0)
	particulas.LightEmission    = 1
	particulas.LightInfluence   = 0
	particulas.Brightness       = 4
	particulas.Size             = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(0.2, 0.1),
		NumberSequenceKeypoint.new(1, 0),
	})
	particulas.Transparency     = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})
	particulas.Color            = ColorSequence.new(Color3.fromRGB(255, 220, 0))
	particulas.Parent           = cilindro

	-- ── Rotação da arma ──────────────────────────────────────
	-- Ancora a arma e gira suavemente usando Heartbeat
	primaryPart.Anchored = true

	local anguloAtual = 0
	local posBase     = primaryPart.Position
	local conexao

	conexao = RunService.Heartbeat:Connect(function(dt)
		-- Se a arma foi destruída (coletada), para o loop
		if not arma or not arma.Parent then
			conexao:Disconnect()
			return
		end

		anguloAtual = anguloAtual + 60 * dt  -- 60 graus por segundo
		primaryPart.CFrame = CFrame.new(posBase)
			* CFrame.Angles(0, math.rad(anguloAtual), 0)
	end)

	-- ── Pulso de brilho ──────────────────────────────────────
	-- Alterna o brilho da luz para dar efeito de pulsação
	task.spawn(function()
		while arma and arma.Parent do
			luz.Brightness = 5
			task.wait(0.6)
			if not arma.Parent then break end
			luz.Brightness = 2
			task.wait(0.6)
		end
	end)
end

-- ── Monitora a pasta ArmasAtivas ─────────────────────────────
-- Quando uma arma for adicionada, aplica os efeitos
local function monitorarPasta(pasta)
	pasta.ChildAdded:Connect(function(filho)
		task.wait(0.1)  -- pequena pausa para o clone terminar de montar
		aplicarEfeitos(filho)
	end)
end

-- Espera a pasta existir (é criada pelo GerenciadorArmas ao spawnar)
task.spawn(function()
	while true do
		local pasta = workspace:FindFirstChild("ArmasAtivas")
		if pasta then
			monitorarPasta(pasta)
			-- Aplica em armas que já existam na pasta
			for _, filho in ipairs(pasta:GetChildren()) do
				aplicarEfeitos(filho)
			end
			break
		end
		task.wait(1)
	end
end)