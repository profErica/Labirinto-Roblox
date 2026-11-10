
local EscudoIgnis = {}

function EscudoIgnis.Usar(player)

    -- Obtém o personagem atual do jogador.
    local char = player.Character

    -- Procura o Humanoid, responsável pela vida do personagem.
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    -- Verifica se o personagem existe e está vivo.
    if not char or not hum or hum.Health <= 0 then
        return
    end

    -- Impede que o jogador ative o escudo novamente
    -- enquanto o efeito já estiver ativo.
    if player:GetAttribute("EscudoIgnisAtivo") then
        return
    end

    -- Registra que o jogador ativou o escudo.
    player:SetAttribute("EscudoIgnisAtivo", true)

    print("🔥🛡️ " .. player.Name .. " ativou o Escudo Ignis!")

end

return EscudoIgnis
--Uma observação: por enquanto, o atributo EscudoIgnisAtivo apenas indica que o escudo está ligado. Ele ainda não bloqueia dano nem incinera adversários.
