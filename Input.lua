local RunService = game:GetService("RunService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")

local Events = replicatedStorage.Events
local AttackEvent = Events.AttackEvent
local BlockEvent = Events.BlockEvent

local FightInput = script.Parent.InputMap

local character = script.Parent.Parent
local humanoid:Humanoid = character:FindFirstChild("Humanoid")
local statusFolder = character:WaitForChild("Status", math.huge)
local BlockingKeyHeld = false
local isTyping = false

FightInput.Fight.Attacking.Pressed:Connect(function()  
	AttackEvent:FireServer()
end)

UIS.InputBegan:Connect(function(input: InputObject, gameProcessedEvent: boolean)  
	if gameProcessedEvent then
		isTyping = true
		return
	end
	isTyping = false
	if input.KeyCode == Enum.KeyCode.F then
		BlockingKeyHeld = true
	end
end)

UIS.InputEnded:Connect(function(input: InputObject, gameProcessedEvent: boolean)  
	if input.KeyCode == Enum.KeyCode.F then
		BlockingKeyHeld = false
	end
end)

RunService.RenderStepped:Connect(function(deltaTime: number)  
	
	task.spawn(function()
		local finalWalkSpeed = 16
		local finalJumpPower = 50
		
		if statusFolder:FindFirstChild("Attacking") then
			finalWalkSpeed = 12
			finalJumpPower = 0
		end
		
		if statusFolder:FindFirstChild("Blocking") then
			finalWalkSpeed = 7
			finalJumpPower = 0
		end
		
		humanoid.WalkSpeed = finalWalkSpeed
		humanoid.JumpPower = finalJumpPower
		
		if finalJumpPower == 0 then
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
		else
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
		end
	end)
	
	if not UIS:IsKeyDown(Enum.KeyCode.F) and not isTyping then
		BlockingKeyHeld = false
	end
	
	--BLOCKING
	if not character:FindFirstChildOfClass("Tool") then
		if statusFolder:FindFirstChild("Blocking") then
			BlockEvent:FireServer(false)
		end
		return
	end
	
	if BlockingKeyHeld then
		if not statusFolder:FindFirstChild("Blocking") then
			BlockEvent:FireServer(true)
		end
	else
		if statusFolder:FindFirstChild("Blocking") then
			BlockEvent:FireServer(false)
		end
	end
end)

