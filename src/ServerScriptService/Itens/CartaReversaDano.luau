
local CartaReversaDano = {}

local DURACAO_EFEITO = 40

local jogadoresComEfeito = {}

function CartaReversaDano.Usar(player, alvo)

    -- Verifica se o jogador já está usando a carta.
    if jogadoresComEfeito[player] then
        return
    end

    -- Verifica se o personagem do jogador existe e está vivo.
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if not char or not hum or hum.Health <= 0 then
        return
    end

    -- Verifica se o alvo escolhido é um jogador válido.
    if not alvo or alvo == player then
        return
    end

    local charAlvo = alvo.Character
    local humAlvo = charAlvo and charAlvo:FindFirstChildOfClass("Humanoid")

    if not charAlvo or not humAlvo or humAlvo.Health <= 0 then
        return
    end

    -- Guarda quem será o alvo do efeito.
    jogadoresComEfeito[player] = alvo

    -- Registra o jogador escolhido como alvo.
    player:SetAttribute("CartaReversaDanoAtiva", true)

    print("🔄 " .. player.Name .. " transferiu o dano para " .. alvo.Name)

    -- Aguarda os 40 segundos para encerrar o efeito.
    task.delay(DURACAO_EFEITO, function()

        jogadoresComEfeito[player] = nil

        player:SetAttribute("CartaReversaDanoAtiva", false)

        print("⏳ A Carta Reversa de " .. player.Name .. " acabou!")

    end)
end

-- Permite que outros scripts consultem o alvo do efeito.
function CartaReversaDano.ObterAlvo(player)
    return jogadoresComEfeito[player]
end

return CartaReversaDano
