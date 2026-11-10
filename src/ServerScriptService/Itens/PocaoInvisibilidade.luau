
local PocaoInvisibilidade = {}

local DURACAO_POCAO = 40

local efeitosAtivos = {}

function PocaoInvisibilidade.Usar(player)
    if efeitosAtivos[player] then
        return
    end

    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if not char or not hum or hum.Health <= 0 then
        return
    end

    efeitosAtivos[player] = true

   -- Cria uma tabela vazia para guardar a transparência original
-- de cada parte do personagem.
local transparenciasOriginais = {}

-- Percorre todos os objetos que estão dentro do personagem,
-- incluindo partes do corpo, roupas e acessórios.
for _, objeto in ipairs(char:GetDescendants()) do

    -- Verifica se o objeto é uma parte física do personagem,
    -- como cabeça, braços, pernas ou partes de acessórios.
    if objeto:IsA("BasePart") then

        -- Guarda a transparência atual desse objeto na tabela.
        -- A própria peça é usada como referência para encontrá-la depois.
        transparenciasOriginais[objeto] = objeto.Transparency

        -- Define a transparência como 1 (totalmente invisível).
        objeto.Transparency = 1

    -- Verifica se o objeto é uma imagem aplicada ao personagem,
    -- como o rosto (Decal).
    elseif objeto:IsA("Decal") then

        -- Guarda a transparência original da imagem.
        transparenciasOriginais[objeto] = objeto.Transparency

        -- Também deixa a imagem invisível.
        objeto.Transparency = 1
    end
end

    print("👻 " .. player.Name .. " ficou invisível!")

    task.delay(DURACAO_POCAO, function()
        -- Restaura somente se o personagem ainda existir
        for objeto, transparencia in pairs(transparenciasOriginais) do
            if objeto.Parent then
                objeto.Transparency = transparencia
            end
        end

        efeitosAtivos[player] = nil

        print("👀 Invisibilidade de " .. player.Name .. " acabou!")
    end)
end

return PocaoInvisibilidade
