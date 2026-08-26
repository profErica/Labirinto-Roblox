-- ============================================================
-- MODULE: DadosPerseguidores
-- Coloque em: ServerScriptService ou ReplicatedStorage > Modulos
-- ============================================================

local DadosPerseguidores = {

	-- ── CONFIGURAÇÃO DE ONDAS ───────────────────────────────
	INTERVALO_ENTRE_ONDAS = 120,  -- segundos de paz entre ondas
	DURACAO_ONDA          = 45,   -- segundos que os perseguidores ficam ativos
	TEMPO_ALERTA          = 5,    -- segundos de alerta ANTES de spawnar
	TEMPO_ARMA			  = 80,   -- arma aparece 80s após início da paz
	
	-- ── CONFIGURAÇÃO DE BATALHA ─────────────────────────────
	GOLPES_PARA_MATAR     = 3,    -- cliques para matar o perseguidor
	DANO_PERSEGUIDOR      = 34,   -- cada toque tira 34 de vida (3 toques = morte)
	NOME_MODEL_ARMA       = "Espada",  -- nome do model no ReplicatedStorage
	
	-- ── CONFIGURAÇÃO DE QUANTIDADE ──────────────────────────
	QUANTIDADE_PERSEGUIDORES = 20, -- quantos spawnam por onda (máx recomendado: 15)

	-- ── PONTUAÇÃO ───────────────────────────────────────────
	perseguidoresMortos   = 0,    -- contador global

	-- ── CONFIGURAÇÃO DE MOVIMENTO ───────────────────────────
	VELOCIDADE_PATRULHA   = 10,   -- velocidade caminhando (WalkSpeed)
	VELOCIDADE_PERSEGUIR  = 20,   -- velocidade ao detectar jogador
	RAIO_DETECCAO         = 20,   -- studs — raio para perceber o jogador
	RAIO_DANO             = 4,    -- studs — raio para matar/penalizar o jogador
	PASSO_PATRULHA        = 5,    -- a cada quantos segundos troca de célula-alvo

	-- ── NOME DO MODEL NO WORKSPACE/REPLICATEDSTORAGE ────────
	-- Coloque o Model do personagem em ReplicatedStorage
	-- e escreva o nome exato aqui:
	NOME_MODEL_PERSEGUIDOR = "Perseguidor",

	-- ── PASTA ONDE OS PERSEGUIDORES FICAM NO WORKSPACE ──────
	NOME_PASTA_ATIVOS = "PerseguidoresAtivos",

	-- ── ESTADO INTERNO (não mexa) ───────────────────────────
	perseguidoresAtivos = {},  -- { model, humanoid, rootPart, alvo }
	ondaAtiva           = false,
}

-- ── Registra um perseguidor na lista interna ────────────────
function DadosPerseguidores.registrar(model, humanoid, rootPart)
	table.insert(DadosPerseguidores.perseguidoresAtivos, {
		model     = model,
		humanoid  = humanoid,
		rootPart  = rootPart,
		alvo      = nil,   -- jogador sendo perseguido (ou nil = patrulha)
	})
end

-- ── Remove todos da lista interna ───────────────────────────
function DadosPerseguidores.limparLista()
	DadosPerseguidores.perseguidoresAtivos = {}
end

-- ── Retorna a lista de ativos ────────────────────────────────
function DadosPerseguidores.obterAtivos()
	return DadosPerseguidores.perseguidoresAtivos
end

return DadosPerseguidores
