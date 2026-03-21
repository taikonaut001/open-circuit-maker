local MESSAGE_ID = 0x03

return {
	id = MESSAGE_ID,
	name = "ModifyBlockData",
	priority = 50,
	data = {
		{"entityId", "string"},
		{"dataModifications", "table"},
	},
	receiveToModel = function(model, message)
		local entity = model.entities[message.data.entityId]
		--assert(entity ~= nil)
		if entity == nil then
			warn("cannot modify what is already deleted")
			return
		end
		assert(entity.entityType == "Block")
		for key, value in pairs(message.data.dataModifications) do
			entity.data.state[key] = value
		end
	end,
	receiveToRenderer = function(renderer, message)
		local block = renderer.folder[message.data.entityId]
		local entity = renderer.model.entities[message.data.entityId]
		
		-- TODO render block function
		if entity.data.state.activated then
			block.Material = Enum.Material.Neon
		else
			block.Material = Enum.Material.Plastic
		end
	end,
	generateMessages = function(model)
		local messages = {}
		for _, entity in pairs(model.entities) do
			if entity.entityType == "Block" then
				-- TODO save block state function
				if true --[[blockHasState]] then continue end
				messages[#messages + 1] = {
					id = MESSAGE_ID,
					data = {
						entityId = entity.entityId,
						dataModifications = {},
					}
				}
			end
		end
		return messages
	end,
}
