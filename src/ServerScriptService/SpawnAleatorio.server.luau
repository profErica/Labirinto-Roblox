-- ============================================================
-- SCRIPT: SpawnAleatorio
-- TIPO: Script normal (roda no SERVIDOR)
-- LOCAL: ServerScriptService
--
-- O QUE FAZ: Quando cada jogador entra na partida,
-- escolhe uma célula aberta aleatória do grid do labirinto
-- e teleporta o personagem para lá.
--
-- POR QUE SERVIDOR?
-- Mover personagens é uma ação física que precisa acontecer
-- no servidor. Se feito no cliente, o servidor não reconhece
-- a nova posição e o jogador "volta" para o spawn original.
-- ============================================================

-- ── SERVIÇOS ────────────────────────────────────────────────
local Players = game:GetService("Players")
-- Players: gerencia todos os jogadores da partida.
-- Usamos para detectar quando alguém entra no jogo.


-- ── DADOS DO LABIRINTO ──────────────────────────────────────
-- require() carrega o ModuleScript e retorna a tabela
-- que ele exporta. Como é o mesmo módulo, é a mesma
-- tabela que o GerarLabirinto preencheu — sem recriar nada.
local Dados = require(game.ReplicatedStorage:WaitForChild("DadosLabirinto"))

-- O GerarLabirinto roda ao mesmo tempo que este script.
-- Precisamos esperar ele terminar de preencher o grid
-- antes de tentar ler. O loop abaixo fica verificando
-- a cada 0.1 segundos até o grid estar disponível.
while Dados.grid == nil do
	task.wait(0.1)
	-- task.wait() é a versão moderna do wait() no Roblox.
	-- Pausa o script por X segundos sem travar o servidor.
end

-- A partir daqui o grid está pronto e podemos usar!
local grid    = Dados.grid
local offsetX = Dados.offsetX
local offsetZ = Dados.offsetZ
local yChao   = Dados.yChao

-- Mesmas configurações do GerarLabirinto
-- (precisamos para converter coordenada de grid → mundo)
local LINHAS  = Dados.LINHAS
local COLUNAS = Dados.COLUNAS
local CELULA  = Dados.CELULA

--os.clock(): Ele retorna o tempo decorrido, em segundos, 
--desde que o ambiente Lua (o motor do Roblox) foi iniciado, com precisão de microssegundos.
-- Esse tempo é relativo ao computador/servidor onde o script está rodando. Se for um
-- LocalScript, é o tempo da máquina do jogador; se for um Script no servidor, 
-- é o tempo da máquina do servidor Roblox. 
math.randomseed(os.clock() * 1000) -- Multiplica por 1000 para transformar o tempo em um número inteiro e único.
-- ============================================================
-- COLETA TODAS AS CÉLULAS ABERTAS DO GRID
-- Uma célula aberta tem valor 1 no grid (corredor).
-- Célula fechada tem valor 0 (parede).
-- ============================================================
local celulasAbertas = Dados.obterCelulasAbertas()

print("[SpawnAleatorio] " .. #celulasAbertas .. " células disponíveis para spawn.")

-- ============================================================
-- FUNÇÃO: escolherPosicaoAleatoria
-- Retorna uma posição Vector3 aleatória dentre as células
-- abertas. math.random(min, max) gera um número inteiro
-- aleatório entre min e max (inclusive).
-- ============================================================
local function escolherPosicaoAleatoria()
	local indice = math.random(1, #celulasAbertas)
	-- Escolhe um índice aleatório da lista de células
	return celulasAbertas[indice].posicao
end

-- ============================================================
-- FUNÇÃO: teleportarJogador
-- Recebe o jogador e move o personagem dele para uma
-- posição aleatória no labirinto.
--
-- Por que esperamos o personagem carregar?
-- Quando o jogador entra, o personagem ainda está sendo
-- montado pelo Roblox. Se tentarmos mover antes de existir,
-- o script quebra com erro de "nil".
-- ============================================================
local function teleportarJogador(jogador)

	-- Espera o personagem existir.
	-- jogador.Character → pega se já existir
	-- jogador.CharacterAdded:Wait() → espera se não existir
	local personagem = jogador.Character or jogador.CharacterAdded:Wait()

	-- Espera a parte física principal do personagem existir.
	-- HumanoidRootPart é o "centro" do avatar — é ela
	-- que precisamos mover para teleportar o personagem.
	local hrp = personagem:WaitForChild("HumanoidRootPart")	
	
	-- Salva um spawn fixo só para este jogador
	if not Dados.spawnsJogadores[jogador.UserId] then
		local posicao = escolherPosicaoAleatoria()
		Dados.spawnsJogadores[jogador.UserId] = posicao

		-- Cria um marcador visual no chão
		local marcador = Instance.new("Part")
		marcador.Name = "Checkpoint_" .. jogador.UserId
		marcador.Shape = Enum.PartType.Cylinder			
		
		-- Posição ajustada para a base (já que o cilindro não está deitado)
		marcador.Position = posicao - Vector3.new(0, 2.9, 0)
		marcador.Size = Vector3.new(0.5, 4, 4)
		marcador.Orientation = Vector3.new(0, 0, 90) -- Garante que está "em pé"
		marcador.Anchored = true
		marcador.CanCollide = true -- Mudar para false se for apenas visual
		marcador.Material = Enum.Material.SmoothPlastic
		marcador.Color = Color3.fromRGB(255, 251, 229)
		marcador.Parent = workspace.Labirinto

		-- Luz suave amarelada (mantida igual)
		local luz = Instance.new("PointLight")
		luz.Color = Color3.fromRGB(255, 255, 174)
		luz.Range = 14
		luz.Brightness = 3
		luz.Parent = marcador

		-- Pequenas partículas subindo - DIRETO NA PART
		local particulas = Instance.new("ParticleEmitter")
		particulas.Texture = "rbxassetid://266543268"
		--particulas.Texture = "rbxassetid://89922370"
		
		-- CONFIGURAÇÃO DE FORMA (O que faz espalhar pelo cilindro)
		particulas.Shape = Enum.ParticleEmitterShape.Cylinder
		particulas.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume

		-- Direção e Movimento
		particulas.EmissionDirection = Enum.NormalId.Right
		particulas.Rate = 40
		particulas.Speed = NumberRange.new(1, 3)
		particulas.Lifetime = NumberRange.new(1, 5)

		-- Controle de espalhamento e força para cima
		particulas.SpreadAngle = Vector2.new(0, 0)  -- Garante que não vazem para os lados
		particulas.Acceleration = Vector3.new(0, 10, 0) -- Força/peso maior puxando reto para cima
		particulas.Drag = 3 -- O Drag um pouco maior ajuda a estabilizar o movimento horizontal

		-- Visual
		particulas.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.12),
			NumberSequenceKeypoint.new(0.2, 0.08),
			NumberSequenceKeypoint.new(1, 0)
		})
		particulas.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.2),
			NumberSequenceKeypoint.new(1, 2)
		})
		particulas.Color = ColorSequence.new(Color3.fromRGB(255, 250, 178))
		
		-- CONFIGURAÇÕES DE NEON
		particulas.LightEmission = 1 -- Brilho máximo (efeito neon/aditivo)
		particulas.LightInfluence = 0 -- Ignora a escuridão do ambiente
		particulas.Brightness = 5

		particulas.Parent = marcador
	end

	-- Escolhe uma célula aberta aleatória
	local posicao = Dados.posicaoRespawn(jogador.UserId)

	-- CFrame (Coordinate Frame) representa posição + rotação.
	-- CFrame.new(Vector3) cria um CFrame só com posição,
	-- sem alterar a rotação do personagem.
	-- PivotTo() move o personagem inteiro (não só o HRP),
	-- garantindo que todas as partes se movam juntas.
	personagem:PivotTo(CFrame.new(posicao))

	print("[SpawnAleatorio] " .. jogador.Name .. 
		" spawnado em: " .. tostring(posicao))
end

-- ============================================================
-- DETECTA JOGADORES ENTRANDO NA PARTIDA
-- ============================================================

-- PlayerAdded dispara toda vez que um jogador entra.
-- :Connect() registra a função teleportarJogador para
-- rodar automaticamente quando isso acontecer.
Players.PlayerAdded:Connect(function(jogador)
	teleportarJogador(jogador)

	-- CharacterAdded dispara toda vez que o personagem
	-- deste jogador é criado — inclusive ao respawnar
	-- após morrer. Assim o spawn aleatório funciona
	-- em todas as vidas, não só na primeira.
	jogador.CharacterAdded:Connect(function()
		-- Pequena pausa para o personagem terminar de montar
		task.wait(0.5)
		teleportarJogador(jogador)
	end)
end)


-- ── JOGADORES JÁ CONECTADOS ─────────────────────────────────
-- PlayerAdded não detecta jogadores que já estavam
-- na partida quando o script carregou (raro em produção,
-- mas comum ao testar no Studio com Play Solo).
-- Este loop garante que ninguém fique de fora.
for _, jogador in ipairs(Players:GetPlayers()) do
	teleportarJogador(jogador)
end
