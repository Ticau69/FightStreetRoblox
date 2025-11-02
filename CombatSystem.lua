local replicatedStorage = game:GetService("ReplicatedStorage")
local debri = game:GetService("Debris")

local Events = replicatedStorage.Events
local AttackEvent = Events.AttackEvent
local BlockEvent = Events.BlockEvent

local Assets = replicatedStorage.Assets

local weaponsModule = script.Parent.Weapons
local stateService = require(script.Parent.StatService)
local weaponsData = replicatedStorage.Modules.WeaponsData

local cacheModules = {}

for _, modules in weaponsModule:GetChildren() do
	if modules:IsA("ModuleScript") then
		cacheModules[modules.Name] = require(modules)
	end
end

BlockEvent.OnServerEvent:Connect(function(player: Player, boolean:boolean)  
	local character = player.Character
	if character then
		local humanoid:Humanoid = character:FindFirstChild("Humanoid")
		if humanoid then
			
			local coreFolder = character.Core
			if not coreFolder then return end
			
			local animationsModule = coreFolder:FindFirstChild("Animations")
			if not animationsModule then return end

			local loadedAnimations = require(animationsModule).loadedAnimations

			if boolean == true then
				local foundTool = character:FindFirstChildOfClass("Tool")
				if foundTool and foundTool:GetAttribute("ToolLoader") then
					if cacheModules[foundTool.Name] then
						if stateService.checkState(character, "Stunned", "Attacking", "Blocking", "NoBlock") then
							return
						end
						stateService.addState(character, "Blocking", nil, {
							["weaponName"] = foundTool.Name
						})
						loadedAnimations[foundTool.Name..".Block.Idle"]:Play()
					end
				end
			elseif boolean == false then 
				local blockingInstance = character.Status:FindFirstChild("Blocking")
				if blockingInstance then
					local weaponName = blockingInstance:GetAttribute("weaponName")
					if weaponName then
						loadedAnimations[weaponName..".Block.Idle"]:Stop(.1)
					end
					blockingInstance:Destroy()
				end
				
				stateService.addState(character, "NoBlock", .4)
			end
		end
	end
end)

AttackEvent.OnServerEvent:Connect(function(player: Player, ...: any)  
	local character = player.Character

	if character then
		local humanoid:Humanoid = character:FindFirstChildOfClass("Humanoid")

		if humanoid then

			local foundTool = character:FindFirstChildWhichIsA("Tool")
			if foundTool then

				if not foundTool:GetAttribute("ToolLoader") then return end

				local foundModule = cacheModules[foundTool.Name]
				if foundModule then
					foundModule.Attack(character, foundTool)
				end
			end
		end
	end
end)