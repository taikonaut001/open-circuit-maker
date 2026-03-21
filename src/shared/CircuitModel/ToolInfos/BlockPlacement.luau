local InputUtility = require(game.ReplicatedStorage.Shared.ClientUtilities.InputUtility)
local MessageInfos = require(game.ReplicatedStorage.Shared.CircuitModel.MessageInfos.MessageInfos)

local tool = {
	name = "Block Placement",
	id = "e66c8726-776c-489d-8b73-4c7747e568c7",
}

function tool.equip(model)
	local hologram = Instance.new("Part")
	hologram.Anchored = true
	hologram.CanCollide = false
	hologram.Transparency = 0.5
	hologram.Size = Vector3.new(1, 1, 1)
	hologram.Parent = workspace

	local blockRaycastParams = RaycastParams.new()
	local baseplate = model.circuitFolder.Plot.Value.Baseplate
	blockRaycastParams.FilterDescendantsInstances = {baseplate, model.renderer.folder}
	blockRaycastParams.FilterType = Enum.RaycastFilterType.Whitelist
	
	local renderId = game.HttpService:GenerateGUID(false)
	game["Run Service"]:BindToRenderStep(renderId, 100, function(dt)
		local raycast = InputUtility.raycastMouse(blockRaycastParams)
		
		if raycast ~= nil then
			hologram.Position = raycast.Position + raycast.Normal * 0.5
		end
	end)
	
	local unbindM1 = InputUtility.bindToM1(function()
		local raycast = InputUtility.raycastMouse(blockRaycastParams)
		if raycast == nil then return end
		local position = raycast.Position + raycast.Normal * 0.5
		if not model.isInBounds(position) then return end
		
		local message = {
			id = MessageInfos.CreateBlock.id,
			data = {
				entityId = game.HttpService:GenerateGUID(false),
				blockType = "NOR",
				position = position,
				state = {activated = false},
			}
		}
		model.receiveMessage(message)
	end)
	
	return function()
		game["Run Service"]:UnbindFromRenderStep(renderId)
		unbindM1()
		hologram:Destroy()
	end
end

return tool
