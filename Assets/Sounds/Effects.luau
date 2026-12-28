return function(parent)
	local output = Instance.new("AudioDeviceOutput")
	output.Parent = parent
	local sounds = {}
	for name, id in { Reload = "138248399002834", Pulse = "115842676995967", Chime = "93529351909119" } do
		local s = Instance.new("AudioPlayer")
		s.Name = name
		s.Asset = "rbxassetid://" .. id
		s.Volume = 0.34
		s.Parent = parent
		local wire = Instance.new("Wire")
		wire.SourceInstance = s
		wire.TargetInstance = output
		wire.Parent = s
		sounds[name] = s
	end
	return function(name)
		local s = sounds[name]
		s.TimePosition = 0
		s:Play()
	end
end
