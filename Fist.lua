local replicatedStorage = game:GetService("ReplicatedStorage")
local debri = game:GetService("Debris")

local Assets = replicatedStorage.Assets
local modules = replicatedStorage.Modules

local statService = require(script.Parent.Parent.StatService)
local weaponData = require(modules.WeaponsData).getWeaponData(script.Name)

local weaponType = {}

function weaponType.Attack(character:Model, tool:Tool)
	if statService.checkState(character, "Attacking", "Blocking") then
		return
	end
	
	if tool.Name ~= script.Name then
		return
	end
	
	local configurationFolder = tool:FindFirstChild("Configuration")
	if not configurationFolder then return end
	
	local coreFolder = character.Core
	local animationsModule = require(coreFolder.Animations)
	
	local lastSwing:IntValue = configurationFolder.LastSwing
	local lastCombo:IntValue = configurationFolder.LastCombo
	local SwingNumber:IntValue = configurationFolder.SwingNumber
	
	if (os.clock() - lastCombo.Value) < weaponData.ComboCoolDown then
		return
	end
	
	if (os.clock() - lastSwing.Value) >= weaponData.ComboResetTime then
		SwingNumber.Value = 0
	end
	
	for connectionName, connection in animationsModule.connections do
		if string.find(connectionName, "Fist.Swing") then
			animationsModule.connections[connectionName]:Disconnect()
			animationsModule.connections[connectionName] = nil
		end
	end
	
	local trueSwingNumber = nil
	
	SwingNumber.Value += 1
	trueSwingNumber = SwingNumber.Value
	
	if SwingNumber.Value > 5 then
		SwingNumber.Value = 0
		trueSwingNumber = 5
		lastCombo.Value = os.clock()
	end
	
	lastSwing.Value = os.clock()
	
	local swingName = `Fist.Swings.L{trueSwingNumber}`
	print(swingName)
	local animationToPlay:AnimationTrack = animationsModule.loadedAnimations[swingName]
	
	statService.addState(character, "Attacking", animationToPlay.Length) 
	statService.addState(character, "NoBlock", animationToPlay.Length + .3)
	statService.addState(character, "NoJump", animationToPlay.Length + .5)
	
	animationToPlay:Play()
	
	animationsModule.connections[swingName] = animationToPlay:GetMarkerReachedSignal("Hit"):Once(function(...: any)  
		local hitBox = Assets.HitBox:Clone()
		hitBox.Name = "HitBox"


		local weld = Instance.new("Weld")
		weld.Part0 = character.PrimaryPart
		weld.Part1 = hitBox
		weld.C0 = CFrame.new(0,0, -3)
		weld.Parent = hitBox
		hitBox.Parent = workspace.HitBoxes 

		task.spawn(function()

			local params = OverlapParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = {character, workspace.HitBoxes}

			local alreadyHit = {}

			while hitBox.Parent do

				local partsCollected = workspace:GetPartsInPart(hitBox, params)

				for _, parts:MeshPart in partsCollected do
					if parts.Parent and parts.Parent:FindFirstChild("Humanoid") then
						local targetHit:Model = parts.Parent
						local targetHumanoid:Humanoid = targetHit:FindFirstChild("Humanoid")

						if alreadyHit[targetHit] then
							return
						end
						alreadyHit[targetHit] = true
						targetHumanoid:TakeDamage(weaponData.damage)
					end
				end

				task.wait()
			end

		end)

		debri:AddItem(hitBox, .35)	
	end)
end

return weaponType
