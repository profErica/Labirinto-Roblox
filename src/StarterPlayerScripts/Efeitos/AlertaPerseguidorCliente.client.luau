-- ============================================================
-- LocalScript : AlertaPerseguidorCliente 
-- Coloque em: StarterPlayerScripts  ou  StarterGui
-- ============================================================

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService     = game:GetService("SoundService")

local player   = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local alertaEvent = ReplicatedStorage:WaitForChild("AlertaPerseguidor")
local Lighting = game:GetService("Lighting")

-- ── Cria a GUI de alerta ─────────────────────────────────────
local screenGui = Instance.new("ScreenGui")
screenGui.Name         = "GuiAlertaPerseguidor"
screenGui.ResetOnSpawn = false
screenGui.Parent       = playerGui

local frame = Instance.new("Frame")
frame.Size            = UDim2.new(1, 0, 0.12, 0)
frame.Position        = UDim2.fromScale(0, 0.44)
frame.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
frame.BackgroundTransparency = 1   -- começa invisível
frame.BorderSizePixel = 0
frame.Parent          = screenGui

local label = Instance.new("TextLabel")
label.Size           		 = UDim2.new(1, 0, 1, 0)
label.BackgroundTransparency = 1
label.TextColor3      		 = Color3.new(1, 1, 1)
label.TextScaled      		 = true
label.Font            		 = Enum.Font.GothamBold
label.Text            		 = "⚠ OS PERSEGUIDORES ESTÃO CHEGANDO! ⚠"
label.Parent          		 = frame
label.Visible          		 = false

local correcao = Instance.new("ColorCorrectionEffect")
correcao.TintColor 	= Color3.fromRGB(255, 74, 74)
correcao.Brightness = 0.1
correcao.Contrast 	= 0
correcao.Saturation = 0
correcao.Enabled 	= false
correcao.Parent 	= Lighting

-- ── Som de alerta ─────────────────────────────────────────────
local somPerseguidor = SoundService:WaitForChild("Night Killer")
somPerseguidor.Looped = true
somPerseguidor.Volume = 0.5 -- 50% do volume

-- ── Função de exibição ────────────────────────────────────────
local function mostrarAlerta(duracaoSegundos)
	-- Mostra a faixa vermelha na tela (0 = opaco, 1 = invisível)
	frame.BackgroundTransparency = 0.3
	label.Visible = true

	-- Pisca a faixa durante o tempo de ALERTA (antes dos perseguidores aparecerem)
	local tempoPassado = 0
	while tempoPassado < duracaoSegundos do		
		frame.BackgroundTransparency = 0.1  -- mais visível
		task.wait(0.4)
		frame.BackgroundTransparency = 0.7 -- mais transparente
		task.wait(0.4)		
		tempoPassado = tempoPassado + 0.8
	end
	
	-- Alerta some da tela
	frame.BackgroundTransparency = 1
	label.Visible = false

	-- Ativa o efeito de cor no Lighting (tinge o AMBIENTE inteiro)
	correcao.Enabled = true --manda uma função rodar em paralelo, sem travar o código principal.
	somPerseguidor:Play()
	task.spawn(function()
		while correcao.Enabled do
			-- Brightness: quanto o vermelho ilumina o ambiente
			-- 0 = sem efeito | 0.02 = muito suave | 0.08 = forte
			correcao.Brightness = 0.03  
			task.wait(1.5)             
			correcao.Brightness = 0     
			task.wait(1.5)              
		end
	end)
end

local fimEvent = ReplicatedStorage:WaitForChild("FimPerseguidores")
fimEvent.OnClientEvent:Connect(function()
	correcao.Enabled = false
	correcao.Brightness = 0
	somPerseguidor:Stop()
end)


alertaEvent.OnClientEvent:Connect(mostrarAlerta)

local eventoMorte = ReplicatedStorage:WaitForChild("AtualizarPerseguidoresMortos")

eventoMorte.OnClientEvent:Connect(function()
	-- Flash rápido vermelho na tela para indicar que alguém morreu
	local flash = Instance.new("Frame")
	flash.Size = UDim2.fromScale(1, 1)
	flash.BackgroundColor3 = Color3.new(1, 0, 0)
	flash.BackgroundTransparency = 0.5
	flash.Parent = playerGui:FindFirstChild("GuiAlertaPerseguidor")

	TweenService:Create(flash, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
	task.delay(0.5, function() flash:Destroy() end)
end)