
local CartaReversaMorte = {}

function CartaReversaMorte.Usar(player)

    -- Obtém o personagem atual do jogador.
    local char = player.Character

    -- Procura o Humanoid, responsável pela vida do personagem.
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    -- Verifica se o personagem existe e está vivo.
    if not char or not hum or hum.Health <= 0 then
        return
    end

    -- Registra que o jogador ativou a carta.
    player:SetAttribute("CartaReversaMorteAtiva", true)

    print("💀 " .. player.Name .. " ativou a Carta Reversa da Morte!")

end

return CartaReversaMorte
--Por enquanto, ela apenas registra a ativação. A lógica de identificar quem matou o jogador e transferir a morte fica para a próxima aula, quando vocês trabalharem com o sistema de combate.