local MESSAGE_ID = 0x00

return {
	id = MESSAGE_ID,
	name = "CreateBlock",
	priority = 200,
	data = {
		{"entityId", "string"},
		{"blockType", "string"},
		{"position", "Vector3"},
		{"state", "table"},
	},
	receiveToModel = function(model, message)
		model.addEntity({
			entityType = "Block",
			entityId = message.data.entityId,
			data = {
				blockType = message.data.blockType,
				position = message.data.position,
				state = message.data.state,
				connections = {},
			}
		})
	end,
	receiveToRenderer = function(renderer, message)
		local block = Instance.new("Part")
		block.Size = Vector3.new(1, 1, 1)
		block.Position = message.data.position
		block.Anchored = true
		block.Name = message.data.entityId
		block.Parent = renderer.folder
	end,
	generateMessages = function(model)
		local messages = {}
		for _, entity in pairs(model.entities) do
			if entity.entityType == "Block" then
				messages[#messages + 1] = {
					id = MESSAGE_ID,
					data = {
						entityId = entity.entityId,
						blockType = entity.data.blockType,
						position = entity.data.position,
						state = entity.data.state,
					}
				}
			end
		end
		return messages
	end,
}
