local SoundService = game:GetService("SoundService")

local musica = SoundService:WaitForChild("wrong_turn")
local echo = SoundService:WaitForChild("ECHO")

musica:Play()
echo:Play()