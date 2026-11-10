
local PocaoVelocidade = {}

local VELOCIDADE_POCAO = 32
local DURACAO_POCAO = 30

local efeitosAtivos = {} 

function PocaoVelocidade.Usar(player)
    if efeitosAtivos[player] then
        return
    end

    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if not hum or hum.Health <= 0 then
        return
    end

    local velOriginal = hum.WalkSpeed

    efeitosAtivos[player] = true
    hum.WalkSpeed = VELOCIDADE_POCAO

    print("⚡ " .. player.Name .. " usou poção!")

    task.delay(DURACAO_POCAO, function()
        if hum.Parent and hum.Health > 0 then
            hum.WalkSpeed = velOriginal
        end

        efeitosAtivos[player] = nil

        print("🐢 Efeito da poção de " .. player.Name .. " acabou.")
    end)
end

return PocaoVelocidade
