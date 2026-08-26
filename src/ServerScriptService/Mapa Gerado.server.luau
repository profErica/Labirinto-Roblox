
local workspace = game.Workspace

local pasta = workspace:FindFirstChild("Labirinto") or Instance.new("Folder", workspace)
pasta.Name = "Labirinto"

-- ── Lê o SpawnLocation ANTES de mover qualquer coisa ───────
local spawnPart = workspace:WaitForChild("SpawnLocation")

-- ── Configurações finais ───────────────────────────────────
local Dados = require(game.ReplicatedStorage:WaitForChild("DadosLabirinto"))

local LINHAS    = Dados.LINHAS
local COLUNAS   = Dados.COLUNAS
local CELULA    = Dados.CELULA
local ALTURA    = Dados.ALTURA
local ESPESSURA = Dados.ESPESSURA

-- ── yChao e Referência de Posição ───────────────────────────────
local yChao    = spawnPart.Position.Y - 0.5
local spawnPos = spawnPart.Position

spawnPart.Transparency = 1
spawnPart.CanCollide = false

-- ── Offset: Essencial para alinhar o Grid ao Mundo ──────
-- Centro X da col 2: (2-1+0.5)*CELULA = 7.5
local entradaLocalX = (2 - 1 + 0.5) * CELULA
local entradaLocalZ = 0

local offsetX = spawnPos.X - entradaLocalX
local offsetZ = spawnPos.Z - entradaLocalZ + CELULA

-- ============================================================
-- TEXTURAS DAS PAREDES
-- Aqui definimos várias imagens que podem aparecer no labirinto
-- ============================================================
local texturas = { 
	-- "rbxassetid://4728187944", -- black marble
	--"rbxassetid://109246074257010", --image
	--"rbxassetid://140577396738237",
	"rbxassetid://87602570667969" --tijolo ciano
	--"rbxassetid://11767993300", -- rust labirinto
	--"rbxassetid://13992742855",  -- blood
	--"rbxassetid://11767964195"
	--11159507365  --doors
	--11291899491 -- half-life
	--12787953173 --tiles075
}

-- Função que aplica textura em TODOS os lados da parede
local function aplicarTextura(parte, tipo)	
	-- Escolhe uma textura baseada no tipo (ou aleatória)
	local texturaEscolhida = texturas[(tipo % #texturas) + 1]

	-- Aplica em todas as faces
	for _, face in pairs(Enum.NormalId:GetEnumItems()) do
		local textura = Instance.new("Texture")
		textura.Texture = texturaEscolhida
		textura.StudsPerTileU = 4
		textura.StudsPerTileV = 4
		textura.Face = face
		textura.Parent = parte
	end
end

-- ── Cria uma Part com offset aplicado ─────────────────────
local function criarParte(pos, size, tipo)
	local p = Instance.new("Part")
	p.Size     = size	
	p.Position = Vector3.new(pos.X + offsetX, pos.Y, pos.Z + offsetZ)	
	p.Anchored = true		
	p.Parent   = pasta
	aplicarTextura(p, tipo or math.random(1, 10))
end

-- ── Matriz (igual etapas anteriores) ──────────────────────
local grid = {}
for l = 1, LINHAS do
	grid[l] = {}
	for c = 1, COLUNAS do
		grid[l][c] = 0
	end
end

-- ── Funções aproveitadas das etapas 3, 4 e 5 ──────────────

local function dentro(l, c)
	return l > 0 and l <= LINHAS and c > 0 and c <= COLUNAS
end

local function vizinhos2(l, c)
	return {{l-2,c,l-1,c},{l+2,c,l+1,c},{l,c-2,l,c-1},{l,c+2,l,c+1}}
end

-- ── Loop do Prim (aproveitado da etapa 4 e 5) ─────────────

math.randomseed(12345)   -- semente fixa = mesmo labirinto sempre
local fronteira = {}

local function adicionarFronteira(l, c)
	for _, v in ipairs(vizinhos2(l, c)) do
		local nl, nc = v[1], v[2]
		if dentro(nl, nc) and grid[nl][nc] == 0 then
			table.insert(fronteira, {nl, nc, l, c})
		end
	end
end

local startL, startC = 4, 2
grid[startL][startC] = 1
adicionarFronteira(startL, startC)

while #fronteira > 0 do
	local idx = math.random(#fronteira)
	local f   = table.remove(fronteira, idx)
	local l, c, pl, pc = f[1], f[2], f[3], f[4]
	if grid[l][c] == 0 then
		grid[l][c] = 1
		grid[(l+pl)//2][(c+pc)//2] = 1
		adicionarFronteira(l, c)
	end
end

grid[2][2] = 1
grid[3][2] = 1

grid[12][2] = 1
grid[13][2] = 1

-- ── Agrupamento ──────────────────

for l = 1, LINHAS do
	local inicio = nil

	for c = 1, COLUNAS do
		if grid[l][c] == 0 then
			if not inicio then inicio = c end
		else
			if inicio then
				local tamanho = c - inicio
				local x = ((inicio - 1) + tamanho / 2) * CELULA
				local z = -(l - 1) * CELULA 				
				local tipoTextura = l -- usa a linha como padrão

				criarParte(
					Vector3.new(x, yChao + ALTURA / 2, z),
					Vector3.new(tamanho * CELULA, ALTURA, ESPESSURA),
					tipoTextura
				)
				inicio = nil
			end
		end
	end

	if inicio then
		local tamanho = COLUNAS - inicio + 1
		local x = ((inicio - 1) + tamanho / 2) * CELULA
		local z = -(l - 1) * CELULA 
		
		criarParte(
			Vector3.new(x, yChao + ALTURA / 2, z),
			Vector3.new(tamanho * CELULA, ALTURA, ESPESSURA)
		)
		
	end
end

-- ── Chão ───────────────────────────────────────────────────

local chao = Instance.new("Part")


chao.Size      = Vector3.new(COLUNAS * CELULA + 10, 1, LINHAS * CELULA + 10)
chao.Position  = Vector3.new(
	(COLUNAS / 2) * CELULA + offsetX,
	yChao - 0.5,
	-(LINHAS / 2) * CELULA - CELULA / 2 + offsetZ
)
chao.Anchored  = true
chao.Material  = Enum.Material.SmoothPlastic
chao.BrickColor= BrickColor.new("Really black")
chao.Parent    = pasta

-- Exporta o grid para outros scripts usarem
local Dados = require(game.ReplicatedStorage:WaitForChild("DadosLabirinto"))

Dados.grid    = grid
Dados.offsetX = offsetX
Dados.offsetZ = offsetZ
Dados.yChao   = yChao

-- ============================================================
-- DEBUG GRID — Etapa 6: COMENTADO
-- Descomente para investigar qualquer posição no labirinto
-- Útil para ajustar entrada, saída ou fechar corredores
-- ============================================================
--[[
local function criarDebugGrid()
	local corLinha = BrickColor.new("Bright red")

	for l = 1, LINHAS + 1 do
		local z = -(l - 1) * CELULA - CELULA / 2
		local p = Instance.new("Part")
		p.Size = Vector3.new(COLUNAS * CELULA, 0.2, 0.2)
		p.Position = Vector3.new((COLUNAS/2)*CELULA + offsetX, yChao + ALTURA + 0.5, z + offsetZ)
		p.Anchored = true; p.CanCollide = false
		p.BrickColor = corLinha; p.Material = Enum.Material.Neon; p.Parent = pasta
	end

	for c = 1, COLUNAS + 1 do
		local x = (c - 1) * CELULA
		local p = Instance.new("Part")
		p.Size = Vector3.new(0.2, 0.2, LINHAS * CELULA)
		p.Position = Vector3.new(x + offsetX, yChao + ALTURA + 0.5, -(LINHAS/2)*CELULA - CELULA/2 + offsetZ)
		p.Anchored = true; p.CanCollide = false
		p.BrickColor = corLinha; p.Material = Enum.Material.Neon; p.Parent = pasta
	end

	for l = 1, LINHAS do
		for c = 1, COLUNAS do
			local x = (c-1)*CELULA + CELULA/2
			local z = -(l-1)*CELULA - CELULA/2
			local p = Instance.new("Part")
			p.Size = Vector3.new(CELULA*2, 0.3, CELULA*2)
			p.Position = Vector3.new(x + offsetX, yChao + ALTURA + 0.6, z + offsetZ)
			p.Anchored = true; p.CanCollide = false; p.Transparency = 1; p.Parent = pasta
			local gui = Instance.new("SurfaceGui")
			gui.Face = Enum.NormalId.Top; gui.AlwaysOnTop = true
			gui.PixelsPerStud = 5; gui.Parent = p
			local label = Instance.new("TextLabel")
			label.Size = UDim2.new(1,0,1,0)
			label.AnchorPoint = Vector2.new(0.5,0.5)
			label.Position = UDim2.new(0.5,0,0.5,0)
			label.BackgroundTransparency = 1
			label.Text = "l="..l.."\nc="..c.."\n["..grid[l][c].."]"
			label.TextColor3 = Color3.new(1,1,0)
			label.TextScaled = false; label.TextSize = 200
			label.Font = Enum.Font.GothamBold; label.Parent = gui
		end
	end
end
criarDebugGrid()
--]]
