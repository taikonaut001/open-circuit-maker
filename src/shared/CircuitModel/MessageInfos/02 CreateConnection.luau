local MESSAGE_ID = 0x02

return {
	id = MESSAGE_ID,
	name = "CreateConnection",
	priority = 10,
	data = {
		{"entityId", "string"},
		{"senderId", "string"},
		{"receiverId", "string"},
	},
	receiveToModel = function(model, message)
		local sender = model.entities[message.data.senderId]
		local receiver = model.entities[message.data.receiverId]
		local entity = {
			entityType = "Connection",
			entityId = message.data.entityId,
			data = {
				sender = sender,
				receiver = receiver,
			}
		}
		model.addEntity(entity)
		sender.data.connections[#sender.data.connections + 1] = entity
		receiver.data.connections[#receiver.data.connections + 1] = entity
	end,
	receiveToRenderer = function(renderer, message)
		local a = renderer.folder[message.data.senderId].Position
		local b = renderer.folder[message.data.receiverId].Position
		
		local connection = Instance.new("Part")
		connection.Size = Vector3.new(0.5, 0.5, (a-b).Magnitude)
		connection.CFrame = CFrame.lookAt((a+b)*0.5, b)
		connection.Anchored = true
		connection.CanCollide = false
		connection.Name = message.data.entityId
		connection.Parent = renderer.folder
	end,
	generateMessages = function(model)
		local messages = {}
		for _, entity in pairs(model.entities) do
			if entity.entityType == "Connection" then
				messages[#messages + 1] = {
					id = MESSAGE_ID,
					data = {
						entityId = entity.entityId,
						senderId = entity.data.sender.entityId,
						receiverId = entity.data.receiver.entityId,
					}
				}
			end
		end
		return messages
	end,
}
