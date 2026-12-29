return function(parent)
	local output = Instance.new("AudioDeviceOutput")
	output.Parent = parent
	local sounds = {}
	local volume = 0.34
	for name, id in { Reload = "138248399002834", Pulse = "115842676995967", Chime = "93529351909119" } do
		local s = Instance.new("AudioPlayer")
		s.Name = name
		s.Asset = "rbxassetid://" .. id
		s.Volume = volume
		s.Parent = parent
		local wire = Instance.new("Wire")
		wire.SourceInstance = s
		wire.TargetInstance = output
		wire.Parent = s
		sounds[name] = s
	end
	local function play(name, scale)
		local s = sounds[name]
		if not s then
			return
		end
		s.Volume = volume * (scale or 1)
		s.TimePosition = 0
		s:Play()
	end
	return play
end
