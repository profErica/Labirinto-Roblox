
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local pastaItens = script.Parent:WaitForChild("Itens")

local PocaoVelocidade = require(pastaItens:WaitForChild("PocaoVelocidade"))
local HamburguerForca = require(pastaItens:WaitForChild("HamburguerForca"))
local PocaoInvisibilidade = require(pastaItens:WaitForChild("PocaoInvisibilidade"))
local EspadaLegendaria = require(pastaItens:WaitForChild("EspadaLegendaria"))
local CartaReversaMorte = require(pastaItens:WaitForChild("CartaReversaMorte"))
local CartaReversaDano = require(pastaItens:WaitForChild("CartaReversaDano"))
local EscudoIgnis = require(pastaItens:WaitForChild("EscudoIgnis"))

local eventoUsar = ReplicatedStorage:FindFirstChild("EventoUsarItem")

if not eventoUsar then
    eventoUsar = Instance.new("RemoteEvent")
    eventoUsar.Name = "EventoUsarItem"
    eventoUsar.Parent = ReplicatedStorage
end

local itens = {
    ["Poção de Velocidade"] = PocaoVelocidade,
    ["Hamburguer da força"] = HamburguerForca,
    ["Poção de invisibilidade"] = PocaoInvisibilidade,
    ["Espada Legendaria"] = EspadaLegendaria,
    ["Carta Reversa Dano"] = CartaReversaDano, --essa carta precisa de dois argumentos: item.Usar(player,dano)
    ["Carta Reversa da Morte"] = CartaReversaMorte,
    ["Escudo Ignis"] = EscudoIgnis
}
eventoUsar.OnServerEvent:Connect(function(player, nomeItem)
    if typeof(nomeItem) ~= "string" then
        return
    end

    local item = itens[nomeItem]

    if not item then
        warn("Item inválido solicitado por " .. player.Name)
        return
    end
  
    item.Usar(player)
end)
