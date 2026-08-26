-- LOCAL: StarterPlayerScripts | NOME: VisualCheckpoints
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- RemoteEvents (vêm do seu script de servidor)
local remoteCriar = ReplicatedStorage:WaitForChild("CriarCheckpoints")
local remoteAtivado = ReplicatedStorage:WaitForChild("CheckpointAtivado")
local remoteReativar = ReplicatedStorage:WaitForChild("ReativarCheckpoint")

-- ID da imagem (exatamente como você pediu)
local ASSET_ID = "rbxassetid://131169990162105"

-- Tabela para guardar as Parts e dados de animação
local listaCheckpoints = {} 

-- ============================================================
-- CONFIGURAÇÕES DE ANIMAÇÃO
-- ============================================================
local ALTURA_FLUTUAR = 3.5      -- Quão alto ele flutua do chão (em studs)
local AMPLITUDE_SENO = 0.6      -- Quão "longo" é o movimento de sobe-e-desce
local VELOCIDADE_SENO = 1.2     -- Quão rápido ele sobe e desce
local VELOCIDADE_ROTACAO = 0.5  -- Velocidade do giro (em radianos por segundo)

-- ============================================================
-- FUNÇÃO: atualizarVisual
-- Muda a aparência (Neon vs SmoothPlastic) baseada no estado
-- ============================================================
local function atualizarVisual(part, ativado)
	-- Atualiza todos os Decals (frente e verso)
	for _, decal in ipairs(part:GetChildren()) do
		if decal:IsA("Decal") then
			decal.Transparency = ativado and 1 or 0
		end
	end

	if ativado then
		part.Transparency = 0.95
		part.Material = Enum.Material.SmoothPlastic
		part.BrickColor = BrickColor.new("Mid gray")
	else
		part.Transparency = 1
		part.Material = Enum.Material.Neon
		part.BrickColor = BrickColor.new("Lime green")
	end
end

-- ============================================================
-- EVENTO: CriarCheckpoints
-- Cria as Parts visuais, adiciona Decal e registra para animação
-- ============================================================
remoteCriar.OnClientEvent:Connect(function(dadosCheckpoints)
	-- Limpa checkpoints antigos se houver (ex: se o player relogar no mesmo servidor)
	for _, dados in ipairs(listaCheckpoints) do
		dados.part:Destroy()
	end
	listaCheckpoints = {}

	for i, dados in ipairs(dadosCheckpoints) do
		-- 1. Cria a Parte
		local cp = Instance.new("Part")
		cp.Name = "CP_" .. i
		cp.Size = Vector3.new(4, 4, 0.05) -- Uma base fina
		cp.Position = dados.posicao -- Começa na posição base sorteada
		cp.Anchored = true
		cp.CanCollide = false
		cp.Parent = workspace:WaitForChild("Labirinto") -- Certifique-se que essa pasta existe

		-- 2. Cria o Visual (Decal)
		local decalFrente = Instance.new("Decal")
		decalFrente.Texture = ASSET_ID
		decalFrente.Face = Enum.NormalId.Front
		decalFrente.Parent = cp

		local decalVerso = Instance.new("Decal")
		decalVerso.Texture = ASSET_ID
		decalVerso.Face = Enum.NormalId.Back
		decalVerso.Parent = cp
		
		-- 3. Define aparência inicial
		atualizarVisual(cp, dados.ativado)

		-- 4. Registra na tabela para animação no RunService
		table.insert(listaCheckpoints, {
			part = cp,
			dadosServer = dados, -- Guarda ref para saber se está ativado
			offsetAnima = math.random() * math.pi * 2, -- Começa em ponto diferente da seno
			baseY = dados.posicao.Y,
			baseX = dados.posicao.X,  -- ← salva X fixo
			baseZ = dados.posicao.Z,  -- ← salva Z fixo
			rotacaoAtual = 0,     
		})

		local indiceLocal = i  -- captura o índice antes do loop mudar
		-- 5. Detecta o Toque (só no cliente)
		cp.Touched:Connect(function(hit)
			local personagem = hit.Parent
			if personagem:FindFirstChild("Humanoid") then
				local dadosCp = listaCheckpoints[indiceLocal]
				if dadosCp and not dadosCp.dadosServer.ativado then
					dadosCp.dadosServer.ativado = true
					atualizarVisual(cp, true)
					remoteAtivado:FireServer(indiceLocal)
				end
			end
		end)
	end
end)

-- ============================================================
-- EVENTO: ReativarCheckpoint
-- Quando o status muda, o servidor manda reativar o brilho
-- ============================================================
remoteReativar.OnClientEvent:Connect(function(indice)
	for _, dados in ipairs(listaCheckpoints) do
		if dados.part.Name == "CP_" .. indice then
			dados.dadosServer.ativado = false -- Reseta o estado local
			atualizarVisual(dados.part, false) -- Faz brilhar novamente
			break
		end
	end
end)

-- ============================================================
-- ANIMAÇÃO (RUNSERVICE)
-- Roda a cada frame para fazer flutuar e girar de vagar
-- ============================================================
RunService.RenderStepped:Connect(function(dt)
	local tempo = tick()
	for _, dados in ipairs(listaCheckpoints) do
		if dados.part and dados.part.Parent then
			if not dados.dadosServer.ativado then

				-- Incrementa rotação real por frame
				dados.rotacaoAtual += VELOCIDADE_ROTACAO * dt

				-- Flutuação
				local novoY = dados.baseY + ALTURA_FLUTUAR 
					+ (math.sin(tempo * VELOCIDADE_SENO 
						+ dados.offsetAnima) * AMPLITUDE_SENO)

				-- Aplica com base fixa X e Z
				dados.part.CFrame = 
					CFrame.new(dados.baseX, novoY, dados.baseZ)
					* CFrame.Angles(0, dados.rotacaoAtual, 0)
			end
		end
	end
end)