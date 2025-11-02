local Animations = {}

Animations.connections = {}
Animations.loadedAnimations = {}

--Animations.loadedAnimations["Fist.Swings.L1"]:Play()

function Animations.loadAnims(animator:Animator, folder:Folder)
	for _, anim in folder:GetDescendants() do
		if anim:IsA("Animation") then
			local fullName = anim:GetFullName()
			fullName = fullName:split("ReplicatedStorage.Assets.Animations.")[2]
			Animations.loadedAnimations[fullName] = animator:LoadAnimation(anim)
		end
	end
end



return Animations
