local ReplicatedStorage = game:GetService("ReplicatedStorage")
local eventoUsar = ReplicatedStorage:FindFirstChild("EventoUsarItem") or Instance.new("RemoteEvent", ReplicatedStorage)
eventoUsar.Name = "EventoUsarItem"

eventoUsar.OnServerEvent:Connect(function(player, nomeItem)
	local char = player.Character
	local hum = char and char:FindFirstChild("Humanoid")
	if not hum then return end

	if nomeItem == "Poção de Velocidade" then
		hum.WalkSpeed = 32 -- Aumenta velocidade
		task.wait(10)      -- Dura 10 segundos
		if hum and hum.Parent then
			hum.WalkSpeed = 16 -- Volta ao normal
		end
	end
end)