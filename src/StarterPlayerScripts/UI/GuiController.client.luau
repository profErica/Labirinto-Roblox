-- 1. SETUP INICIAL
--[[local player = game.Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local mainGui = Instance.new("ScreenGui")
mainGui.Name = "MainGui"
mainGui.ResetOnSpawn = false
mainGui.Parent = playerGui

-- 2. MENU FRAME
local menuFrame = Instance.new("Frame")
menuFrame.Name = "MenuFrame"
menuFrame.Size = UDim2.new(0, 300, 0, 200)
menuFrame.Position = UDim2.new(0.5, -150, 0.5, -100)
menuFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
menuFrame.BorderSizePixel = 0
menuFrame.Parent = mainGui

-- 3. TÍTULO
local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, 0, 0, 60)
title.Position = UDim2.new(0, 0, 0, 10)
title.BackgroundTransparency = 1
title.Text = "Meu Jogo"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 28
title.Parent = menuFrame

-- 4. BOTÃO JOGAR
local playButton = Instance.new("TextButton")
playButton.Name = "PlayButton"
playButton.Size = UDim2.new(0, 160, 0, 50)
playButton.Position = UDim2.new(0.5, -80, 0.5, -25)
playButton.BackgroundColor3 = Color3.fromRGB(0, 170, 85)
playButton.Text = "Jogar"
playButton.TextColor3 = Color3.fromRGB(255, 255, 255)
playButton.Font = Enum.Font.GothamBold
playButton.TextSize = 22
playButton.Parent = menuFrame

-- 5. HUD DE PONTUAÇÃO (começa invisível)
local scoreLabel = Instance.new("TextLabel")
scoreLabel.Name = "ScoreLabel"
scoreLabel.Size = UDim2.new(0, 150, 0, 40)
scoreLabel.Position = UDim2.new(0, 10, 0, 10)
scoreLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
scoreLabel.BackgroundTransparency = 0.3
scoreLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
scoreLabel.Font = Enum.Font.GothamBold
scoreLabel.TextSize = 20
scoreLabel.TextXAlignment = Enum.TextXAlignment.Left
scoreLabel.Text = "Pontos: 0"
scoreLabel.Visible = false
scoreLabel.Parent = mainGui

local pontos = 0

-- 6. BOTÃO +10 PONTOS (agora filho do mainGui, não do menuFrame!)
local addPointsButton = Instance.new("TextButton")
addPointsButton.Name = "AddPointsButton"
addPointsButton.Size = UDim2.new(0, 160, 0, 40)
addPointsButton.Position = UDim2.new(0, 10, 0, 60) -- fica abaixo do scoreLabel
addPointsButton.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
addPointsButton.Text = "+10 Pontos"
addPointsButton.TextColor3 = Color3.fromRGB(255, 255, 255)
addPointsButton.Font = Enum.Font.Gotham
addPointsButton.TextSize = 18
addPointsButton.Visible = false -- começa invisível também
addPointsButton.Parent = mainGui -- pai é o mainGui agora!

-- 7. FUNÇÕES E EVENTOS
local function atualizarPontos(valor)
	pontos += valor
	scoreLabel.Text = "Pontos: " .. pontos
end

local function iniciarJogo()
	menuFrame.Visible = false
	scoreLabel.Visible = true
	addPointsButton.Visible = true -- aparece junto com o HUD
end

playButton.MouseButton1Click:Connect(iniciarJogo)

addPointsButton.MouseButton1Click:Connect(function()
	atualizarPontos(10)
end)]]