local weaponsData = {
	storeData = {}
}

function weaponsData.getWeaponData(weaponName: string)
	return weaponsData.storeData[weaponName] or nil
end

for _,module in script:GetChildren() do
	if module:IsA("ModuleScript") then
		weaponsData.storeData[module.Name] = require(module)
	end
end

return weaponsData
