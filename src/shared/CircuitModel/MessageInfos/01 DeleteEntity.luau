local MESSAGE_ID = 0x01

return {
	id = MESSAGE_ID,
	name = "DeleteEntity",
	priority = 20,
	data = {
		{"entityId", "string"},
	},
	receiveToModel = function(model, message)
		model.removeEntity(message.data.entityId)
	end,
	receiveToRenderer = function(renderer, message)
		renderer.folder[message.data.entityId]:Destroy()
	end,
	generateMessages = function(model)
		return {}
	end,
}
