local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = game.Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- 1. CONTAINER
local screenGui = playerGui:FindFirstChild("MochilaGui") or Instance.new("ScreenGui", playerGui)
screenGui.Name = "MochilaGui"

-- 2. FRAME PRINCIPAL
local inventario = Instance.new("Frame")
inventario.Name = "inventario"
inventario.Position = UDim2.new(0.350962, 0, 0.864353, 0)
inventario.Size = UDim2.new(0.297476, 0, 0.107256, 0)
inventario.BackgroundColor3 = Color3.new(0, 0, 0)
inventario.BackgroundTransparency = 0.6
inventario.Parent = screenGui

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Padding = UDim.new(0, 9)
UIListLayout.FillDirection = Enum.FillDirection.Horizontal
UIListLayout.Parent = inventario

-----------------------------------------------------------
-- 3. FUNÇÃO PARA CRIAR SLOTS RESPEITANDO O DESIGN
-----------------------------------------------------------
local function criarSlot(num)
	local slot = Instance.new("ImageButton")
	slot.Name = "Slot" .. num
	slot.Size = UDim2.new(0.112856, 0, 0.877168, 0)
	slot.BackgroundColor3 = Color3.new(0, 0, 0)
	slot.BackgroundTransparency = 0.65
	slot.Parent = inventario

	-- O NÚMERO FLUTUANTE (Design do Aluno)
	local txtNum = Instance.new("TextLabel")
	txtNum.Name = "NumeroIndicador"
	txtNum.Text = tostring(num)
	txtNum.Size = UDim2.new(0.251194, 0, 0.386452, 0)
	txtNum.Position = UDim2.new(0.367129, 0, -0.173903, 0) -- Posição que flutua na linha
	txtNum.BackgroundTransparency = 1
	txtNum.TextColor3 = Color3.new(1, 1, 1)
	txtNum.Font = Enum.Font.ArialBold
	txtNum.TextScaled = true
	txtNum.Parent = slot

	-- LABEL DE QUANTIDADE (Novo, pequeno no canto)
	local txtQtd = Instance.new("TextLabel")
	txtQtd.Name = "QtdLabel"
	txtQtd.Text = "" -- Começa vazio
	txtQtd.Size = UDim2.new(0.4, 0, 0.4, 0)
	txtQtd.Position = UDim2.new(0.6, 0, 0.6, 0)
	txtQtd.BackgroundTransparency = 1
	txtQtd.TextColor3 = Color3.new(1, 1, 0) -- Amarelo para destacar
	txtQtd.TextXAlignment = Enum.TextXAlignment.Right
	txtQtd.TextScaled = true
	txtQtd.Parent = slot

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = Color3.new(0.44, 0.44, 0.44)
	stroke.Parent = slot

	return slot
end

local i1 = criarSlot(1)
local i2 = criarSlot(2)
local i3 = criarSlot(3)
local i4 = criarSlot(4)
local i5 = criarSlot(5)
local i6 = criarSlot(6)
local i7 = criarSlot(7)
local i8 = criarSlot(8)

local listaDeSlots = {i1, i2, i3, i4, i5, i6, i7, i8}

-- TECLA E (Certifique-se de que o inventario existe no script)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.E then
		print("Tentando abrir mochila...")
		inventario.Visible = not inventario.Visible
	end
end)
-----------------------------------------------------------
-- 4. LÓGICA DE COLETA, QUANTIDADE E USO
-----------------------------------------------------------

-- Criar o evento de usar se não existir
local eventoUsar = ReplicatedStorage:FindFirstChild("EventoUsarItem") or Instance.new("RemoteEvent", ReplicatedStorage)
eventoUsar.Name = "EventoUsarItem"

local function adicionarItem(nomeDoItem, imagemID)
	-- 1. Tenta somar no item que já existe
	for _, slot in ipairs(listaDeSlots) do
		if slot.Image == imagemID then
			local qtdLabel = slot:FindFirstChild("QtdLabel")
			local valorAtual = tonumber(qtdLabel.Text:match("%d+")) or 1
			qtdLabel.Text = "x" .. (valorAtual + 1)
			return
		end
	end

	-- 2. Se não tem, coloca num slot vazio
	for _, slot in ipairs(listaDeSlots) do
		if slot.Image == "" or slot.Image == "rbxassetid://0" then
			slot.Image = imagemID
			slot:SetAttribute("ItemNome", nomeDoItem)
			slot.QtdLabel.Text = "x1"
			return
		end
	end
end 

-- ── LÓGICA PARA CLICAR NO SLOT E USAR O ITEM ──
for _, slot in ipairs(listaDeSlots) do
	slot.MouseButton1Click:Connect(function()
		local nome = slot:GetAttribute("ItemNome")
		if nome and nome ~= "" then
			local qtdLabel = slot:FindFirstChild("QtdLabel")
			local valorAtual = tonumber(qtdLabel.Text:match("%d+")) or 1
			
			-- Avisa o servidor para aplicar o efeito (Velocidade)
			eventoUsar:FireServer(nome)

			-- Diminui a quantidade ou limpa o slot
			if valorAtual > 1 then
				qtdLabel.Text = "x" .. (valorAtual - 1)
			else
				slot.Image = ""
				slot:SetAttribute("ItemNome", "")
				qtdLabel.Text = ""
			end
		end
	end)
end

-- Conecta ao evento de coleta apenas UMA vez
local eventoColeta = ReplicatedStorage:WaitForChild("EventoColetarItem")
eventoColeta.OnClientEvent:Connect(adicionarItem)