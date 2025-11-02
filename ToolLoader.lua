local replicatedStorage = game:GetService("ReplicatedStorage")

local assets = replicatedStorage.Assets

local tool = script.Parent
local player:Player = script.Parent.Parent.Parent

local character = player.Character or player.CharacterAdded:Wait()
local humanoid:Humanoid = character:FindFirstChild("Humanoid", math.huge)
local animator:Animator = humanoid:FindFirstChild("Animator")

local coreFolder = character:WaitForChild("Core", math.huge)
local animationsModule = require(coreFolder.Animations)

animationsModule.loadAnims(animator, assets.Animations.Fist)
tool:SetAttribute("ToolLoader", true)