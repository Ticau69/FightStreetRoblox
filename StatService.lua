local Service = {}

function Service.checkState(character, ...)
	local statusFolder = character:FindFirstChild("Status")
	if not statusFolder then return end
	
	local statusToCheck = {...}
	
	for _, stateName in statusToCheck do
		if statusFolder:FindFirstChild(stateName) then
			return true
		end
	end
	return false
end

function Service.removeState(character, stateName:string)
	local statusFolder = character:FindFirstChild("Status")
	if not statusFolder then
		return
	end
	
	for _, state in  statusFolder:GetChildren() do
		if state.Name == stateName then
			state:Destroy()
		end
	end	
end

function Service.addState(character, stateName:string, duration: number, attribute: any)
	local statusFolder = character:FindFirstChild("Status")
	if not statusFolder then return end
	
	if character and stateName then
		local newState = Instance.new("BoolValue")
		newState.Name = stateName
		newState.Parent = statusFolder
		
		if attribute then
			for name, value in attribute do
				newState:SetAttribute(name, value)
			end
		end
		
		if duration then
			task.delay(duration, function()
				newState:Destroy()
			end)
		end
		return newState
	end
	return nil
end

return Service
