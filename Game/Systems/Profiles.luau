local Store = require(script.Parent.ProfileStore)
local Progress = require(script.Parent.Progress)
local Players = game:GetService("Players")
local studio = game:GetService("RunService"):IsStudio()
local store = Store.New("Starfall_v1", Progress.new())
local sessions = if studio then store.Mock else store
local Profiles = {}
function Profiles.open(player)
	local ok, profile = pcall(function()
		return sessions:StartSessionAsync("User_" .. player.UserId, {
			Cancel = function()
				return player.Parent ~= Players
			end,
		})
	end)
	if not ok or not profile then
		if player.Parent == Players then
			player:Kick("Unable to load your garden. Please rejoin.")
		end
		return
	end
	if player.Parent ~= Players or (profile.Data.schema or 1) > 1 then
		profile:EndSession()
		if player.Parent == Players then
			player:Kick("Please join a newer server.")
		end
		return
	end
	profile:AddUserId(player.UserId)
	profile:Reconcile()
	for i = 1, 8 do
		local d = profile.Data
		d.counts[i] = d.counts[i] or 0
		d.levels[i] = d.levels[i] or 0
		d.sizes[i] = d.sizes[i] or 1
	end
	local d = profile.Data
	if d.musicVolume == nil then
		d.musicVolume = 1
	end
	if d.sfxVolume == nil then
		d.sfxVolume = d.muted and 0 or 1
	end
	if d.perfMode == nil then
		d.perfMode = false
	end
	if d.showOthers == nil then
		d.showOthers = true
	end
	if d.showMine == nil then
		d.showMine = true
	end
	if d.normalSize == nil then
		d.normalSize = false
	end
	if d.trainingAnim == nil then
		d.trainingAnim = true
	end
	profile.OnSessionEnd:Connect(function()
		if player.Parent == Players then
			player:Kick("Garden session closed. Please rejoin.")
		end
	end)
	return profile
end
return Profiles
