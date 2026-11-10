
local EspadaLegendaria = {}

local GOLPES_LETAIS = 5

function EspadaLegendaria.Usar(player)

    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    --char → representa o personagem inteiro do jogador.
    --hum → representa o Humanoid, um objeto dentro do personagem que controla aspectos como vida, velocidade, salto e movimento.
    -- Verifica se o personagem existe e está vivo.
    if not char or not hum or hum.Health <= 0 then
        return
    end

    -- Registra que o jogador está usando a espada.
    player:SetAttribute("EspadaLegendariaEquipada", true)

    -- Informa quantos golpes letais a espada oferece.
    player:SetAttribute("GolpesLetaisEspada", GOLPES_LETAIS)

    print("⚔️ " .. player.Name .. " equipou a Espada Lendária!")
end

return EspadaLegendaria
