local HamburguerForca = {}

local QUANTIDADE_GOLPES = 5

function HamburguerForca.Usar(player)

    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid") 

    if not hum or hum.Health <= 0 then
        return
    end

    local golpesAtuais = player:GetAttribute("GolpesLetais") or 0

    player:SetAttribute("GolpesLetais", golpesAtuais + QUANTIDADE_GOLPES)

    print("🍔 " .. player.Name .. " ganhou 5 golpes letais!")

end

return HamburguerForca