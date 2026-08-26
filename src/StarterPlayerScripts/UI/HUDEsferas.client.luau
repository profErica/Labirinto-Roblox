-- ============================================================
-- LocalScript: HUDEsferas
-- Coloque em: StarterPlayerScripts
-- ============================================================

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ── Cria a GUI ───────────────────────────────────────────────
local screenGui = Instance.new("ScreenGui")
screenGui.Name         = "HUDEsferas"
screenGui.ResetOnSpawn = false
screenGui.Parent       = playerGui

-- Fundo escuro no canto superior esquerdo
local frame = Instance.new("Frame")
frame.Size                   = UDim2.fromScale(0.18, 0.1)
frame.Position               = UDim2.fromScale(0.01, 0.01)
frame.BackgroundColor3       = Color3.fromRGB(0, 0, 0)
frame.BackgroundTransparency = 0.4
frame.BorderSizePixel        = 0
frame.Parent                 = screenGui

-- Arredonda o fundo
local canto = Instance.new("UICorner")
canto.CornerRadius = UDim.new(0.15, 0)
canto.Parent       = frame

-- Layout para empilhar as duas linhas
local layout = Instance.new("UIListLayout")
layout.FillDirection  = Enum.FillDirection.Vertical
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.VerticalAlignment   = Enum.VerticalAlignment.Center
layout.Padding        = UDim.new(0.05, 0)
layout.Parent         = frame

-- ── Título ───────────────────────────────────────────────────
local labelTitulo = Instance.new("TextLabel")
labelTitulo.Size                   = UDim2.fromScale(1, 0.3)
labelTitulo.BackgroundTransparency = 1
labelTitulo.TextColor3             = Color3.fromRGB(255, 20, 147)
labelTitulo.TextScaled             = true
labelTitulo.Font                   = Enum.Font.GothamBold
labelTitulo.Text                   = "🔴 ESFERAS"
labelTitulo.Parent                 = frame

-- ── Label Global (total do mapa) ─────────────────────────────
local labelGlobal = Instance.new("TextLabel")
labelGlobal.Size                 = UDim2.fromScale(1, 0.3)
labelGlobal.BackgroundTransparency = 1
labelGlobal.TextColor3           = Color3.fromRGB(255, 255, 255)
labelGlobal.TextScaled           = true
labelGlobal.Font                 = Enum.Font.GothamBold
labelGlobal.Text                 = "🌐 ? / ?"
labelGlobal.Parent               = frame

-- ── Label Individual (coletadas por você) ────────────────────
local labelIndividual = Instance.new("TextLabel")
labelIndividual.Size                 = UDim2.fromScale(1, 0.3)
labelIndividual.BackgroundTransparency = 1
labelIndividual.TextColor3           = Color3.fromRGB(255, 20, 147) -- pink igual às esferas
labelIndividual.TextScaled           = true
labelIndividual.Font                 = Enum.Font.Gotham
labelIndividual.Text                 = "👉 Você: 0"
labelIndividual.Parent               = frame

--task.spawn executa uma função imediatamente, a biblioteca task serve
-- para coordenar o tempo e a ordem de execução do código sem travar o sistema principal,
--mas em paralelo, para que o restante do script continue rodando sem esperar por ela.
-- ── Som de proximidade das esferas ───────────────────────────
-- task.spawn cria uma corrotina — roda em paralelo sem travar o resto do script
-- É como um funcionário separado que fica checando uma coisa em loop
task.spawn(function()
	-- Cria o som uma vez só, fora do loop (mais eficiente)
	local somProximidade = Instance.new("Sound")
	somProximidade.SoundId = "rbxassetid://131214081591328"
	somProximidade.Looped = true   -- fica tocando enquanto estiver perto
	somProximidade.Volume = 0      -- começa mudo, aumentamos ao chegar perto
	somProximidade.Parent = workspace

	while true do
		-- Task.wait faz uma pausa cronometrada dentro de um script antes de ir para a próxima linha.
		task.wait(1) -- checa a cada 1 segundo (não precisa ser mais rápido)

		-- player.Character pode ser nil se o jogador morreu
		-- o "and" aqui é um atalho: só continua se Character existir
		local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")

		if hrp then
			local maisProximo = math.huge -- começa com distância "infinita"

			-- Percorre todos os filhos da pasta Labirinto
			for _, esfera in ipairs(workspace.Labirinto:GetChildren()) do
				-- sub(1,6) pega as 6 primeiras letras do nome — checa se começa com "Esfera"
				if esfera.Name:sub(1, 6) == "Esfera" then
					local dist = (hrp.Position - esfera.Position).Magnitude
					if dist < maisProximo then
						maisProximo = dist -- guarda a menor distância encontrada
					end
				end
			end

			-- Quanto mais perto, mais alto o volume (máximo 1, mínimo 0)
			-- math.clamp garante que o valor fica entre 0 e 1
			if maisProximo < 20 then
				somProximidade.Volume = math.clamp(1 - (maisProximo / 20), 0, 1)
				if not somProximidade.IsPlaying then
					somProximidade:Play()
				end
			else
				-- Longe de tudo — silencia
				somProximidade.Volume = 0
				somProximidade:Stop()
			end
		end
	end
end)

-- ── Escuta o evento do servidor ──────────────────────────────
-- OnClientEvent dispara toda vez que o servidor chamar FireAllClients
-- Os parâmetros chegam na mesma ordem que foram enviados
local eventoHUD = ReplicatedStorage:WaitForChild("AtualizarEsferas")
eventoHUD.OnClientEvent:Connect(function(restantes, total, quemColetou, quantosColetou)
	-- Atualiza o global — todo mundo vê o mesmo número
	labelGlobal.Text = "🌐 " .. restantes .. " / " .. total

	-- player.UserId é o ID único do jogador — nunca muda, mesmo trocando o nome
	-- Só atualiza o individual se FOI VOCÊ quem coletou
	if quemColetou == player.UserId then
		labelIndividual.Text = "💗 Você: " .. quantosColetou
	end
end)