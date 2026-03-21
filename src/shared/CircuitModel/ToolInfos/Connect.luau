local InputUtility = require(game.ReplicatedStorage.Shared.ClientUtilities.InputUtility)
local MessageInfos = require(game.ReplicatedStorage.Shared.CircuitModel.MessageInfos.MessageInfos)

local tool = {
	name = "Connect",
	id = "c0295d32-ecbe-44be-9d76-0f7da99ff81d",
}

function tool.equip(model)
	local blockRaycastParams = RaycastParams.new()
	blockRaycastParams.FilterDescendantsInstances = {model.renderer.folder}
	blockRaycastParams.FilterType = Enum.RaycastFilterType.Whitelist
	
	local sender
	
	local unbindM1 = InputUtility.bindToM1(function()
		local raycast = InputUtility.raycastMouse(blockRaycastParams)
		if raycast == nil then return end
		
		local entity = model.entities[raycast.Instance.Name]
		if entity.entityType ~= "Block" then return end
		
		if sender == nil then
			sender = entity
		else
			local receiver = entity
			local message = {
				id = MessageInfos.CreateConnection.id,
				data = {
					entityId = game.HttpService:GenerateGUID(false),
					senderId = sender.entityId,
					receiverId = receiver.entityId,
				}
			}
			model.receiveMessage(message)
			
			sender = nil
		end
	end)
	
	return function()
		unbindM1()
	end
end

return tool
