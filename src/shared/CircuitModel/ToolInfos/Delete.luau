local InputUtility = require(game.ReplicatedStorage.Shared.ClientUtilities.InputUtility)
local MessageInfos = require(game.ReplicatedStorage.Shared.CircuitModel.MessageInfos.MessageInfos)

local tool = {
	name = "Delete",
	id = "5c5a6567-cb0a-46e3-8d15-56cdb2353f5d",
}

function tool.equip(model)
	local function deleteEntity(entity)
		if entity.entityType == "Block" then
			local newMessages = {}
			for _, connection in ipairs(entity.data.connections) do
				newMessages[#newMessages + 1] = {
					id = 0x01,
					data = {
						entityId = connection.entityId
					}
				}
			end
			model.receiveBulkMessages(newMessages)
		end

		local message = {
			id = MessageInfos.DeleteEntity.id,
			data = {
				entityId = entity.entityId,
			}
		}
		model.receiveMessage(message)
	end
	
	local blockRaycastParams = RaycastParams.new()
	blockRaycastParams.FilterDescendantsInstances = {model.renderer.folder}
	blockRaycastParams.FilterType = Enum.RaycastFilterType.Whitelist
	
	local unbindM1 = InputUtility.bindToM1(function()
		local raycast = InputUtility.raycastMouse(blockRaycastParams)
		if raycast == nil then return end
		
		local entity = model.entities[raycast.Instance.Name]
		assert(entity ~= nil)
		deleteEntity(entity)
	end)
	
	return function()
		unbindM1()
	end
end

return tool
