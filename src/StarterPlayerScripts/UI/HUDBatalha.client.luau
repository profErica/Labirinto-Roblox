-- ============================================================
-- LocalScript: HUDBatalha (StarterPlayerScripts)
-- ============================================================
local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService") -- NOVO: Para teclas

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local eventoArma   = ReplicatedStorage:WaitForChild("AtualizarBatalha")
local eventoPontos = ReplicatedStorage:WaitForChild("AtualizarPerseguidoresMortos")
local golpeEvento  = ReplicatedStorage:WaitForChild("GolpeEspada")

local estaArmado      = false
local posicaoArmaAlvo = nil
local setaModel       = nil
local templateSeta    = ReplicatedStorage:WaitForChild("SetaBussola")

-- ── Configuração de Teclas ───────────────────────────────────
local TECLA_ATAQUE = Enum.KeyCode.F -- Mude para E, Q ou o que desejar

-- Função para atacar com o teclado
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if estaArmado and input.KeyCode == TECLA_ATAQUE then
		-- Dispara o evento de golpe para o servidor
		golpeEvento:FireServer()
	end
end)

-- ── Lógica da Seta (Melhorada para não sumir) ─────────────────
local function criarSeta()
	if setaModel then setaModel:Destroy() end
	setaModel = templateSeta:Clone()
	setaModel.Parent = workspace
end

local function removerSeta()
	if setaModel then
		setaModel:Destroy()
		setaModel = nil
	end
end

task.spawn(function()
	while true do
		task.wait(0.1)
		if setaModel and posicaoArmaAlvo and not estaArmado then
			local char = player.Character
			--[ if char then
				--local root = char:FindFirstChild("HumanoidRootPart")
				--if root then
					--local frente  = root.CFrame.LookVector
					--local posicao = root.Position + frente * 3 + Vector3.new(0, 1, 0)
					--local direcao = (posicaoArmaAlvo - root.Position) * Vector3.new(1, 0, 1)
					--setaModel:SetPrimaryPartCFrame(
					--	CFrame.new(posicao) * CFrame.Angles(0, math.atan2(direcao.X, direcao.Z) + math.pi/2, 0)
					--)
				--end
			--end --]
		elseif setaModel and (estaArmado or not posicaoArmaAlvo) then
			removerSeta()
		end
	end
end)

-- ── GUI Batalha ──────────────────────────────────────────────
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "HUDBatalha"; 
screenGui.ResetOnSpawn = false; 
screenGui.Parent = playerGui

local frameBatalha = Instance.new("Frame")
frameBatalha.Size = UDim2.fromScale(0.25, 0.15);
frameBatalha.Position = UDim2.fromScale(0.375, 0.82)
frameBatalha.BackgroundColor3 = Color3.fromRGB(20, 20, 20);
frameBatalha.Visible = false;
frameBatalha.Parent = screenGui
Instance.new("UICorner", frameBatalha).CornerRadius = UDim.new(0.1, 0)

local layout = Instance.new("UIListLayout", frameBatalha)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center; layout.Padding = UDim.new(0.05, 0)

-- Barra de Vida Jogador
local labelVida = Instance.new("TextLabel", frameBatalha)
labelVida.Size = UDim2.fromScale(1, 0.2); labelVida.Text = "❤️ SUA VIDA"; labelVida.TextColor3 = Color3.new(1,1,1); labelVida.TextScaled = true; labelVida.BackgroundTransparency = 1

local fundoVida = Instance.new("Frame", frameBatalha)
fundoVida.Size = UDim2.fromScale(0.9, 0.15); fundoVida.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
local barraVida = Instance.new("Frame", fundoVida)
barraVida.Size = UDim2.fromScale(1, 1); 
barraVida.BackgroundColor3 = Color3.new(0, 1, 0)

-- Barra de Vida Inimigo (Dano)
local labelDano = Instance.new("TextLabel", frameBatalha)
labelDano.Size = UDim2.fromScale(1, 0.2); labelDano.Text = "⚔️ VIDA DO INIMIGO"; labelDano.TextColor3 = Color3.new(1,1,1); labelDano.TextScaled = true; labelDano.BackgroundTransparency = 1

local fundoDano = Instance.new("Frame", frameBatalha)
fundoDano.Size = UDim2.fromScale(0.9, 0.15); fundoDano.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
local barraDano = Instance.new("Frame", fundoDano)
barraDano.Size = UDim2.fromScale(1, 1); barraDano.BackgroundColor3 = Color3.new(1, 0, 0) -- Vida cheia no início

-- Label Tecla
local labelTecla = Instance.new("TextLabel", frameBatalha)
labelTecla.Size = UDim2.fromScale(1, 0.2); labelTecla.Text = "Pressione [F] para Atacar"; labelTecla.TextColor3 = Color3.new(1,1,0); labelTecla.TextScaled = true; labelTecla.BackgroundTransparency = 1

-- ── Funções de Atualização ───────────────────────────────────
local function atualizarVida()
	local char = player.Character
	if char and char:FindFirstChild("Humanoid") then
		local hum = char.Humanoid
		local escala = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
		TweenService:Create(barraVida, TweenInfo.new(0.3), {Size = UDim2.fromScale(escala, 1)}):Play()
	end
end

eventoArma.OnClientEvent:Connect(function(tipo, valor)
	if tipo == "seta" then
		posicaoArmaAlvo = valor
		if not estaArmado then criarSeta() end
	elseif tipo == "armado" then
		estaArmado = valor
		frameBatalha.Visible = valor
		if valor then
			removerSeta()
			task.spawn(function()
				while estaArmado do atualizarVida(); task.wait(0.2) end
			end)
		end
	elseif tipo == "danoPerseguidor" then
		-- VALOR aqui deve ser a PORCENTAGEM de vida atual do inimigo (0 a 1)
		TweenService:Create(barraDano, TweenInfo.new(0.2), {Size = UDim2.fromScale(valor, 1)}):Play()
	elseif tipo == "removerSeta" then
		removerSeta()
		posicaoArmaAlvo = nil
	end
end)

-- Comemoração
local labelComemorar = Instance.new("TextLabel", screenGui)
labelComemorar.Size = UDim2.fromScale(0.6, 0.1); labelComemorar.Position = UDim2.fromScale(0.2, 0.3)
labelComemorar.TextColor3 = Color3.new(1, 0.8, 0); labelComemorar.TextScaled = true; labelComemorar.BackgroundTransparency = 1; labelComemorar.Visible = false

eventoPontos.OnClientEvent:Connect(function(total, nomeQueMatou)
	if nomeQueMatou == player.Name then
		TweenService:Create(barraDano, TweenInfo.new(0.3), {Size = UDim2.fromScale(1, 1)}):Play() 
		labelComemorar.Text = "🗡️ VOCÊ DERROTOU O PERSEGUIDOR!"
		labelComemorar.Visible = true
		task.delay(3, function() labelComemorar.Visible = false end)
	end
end)