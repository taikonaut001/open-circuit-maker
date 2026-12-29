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

		local SenderAttachment = ""
		local ReceiverAttachment = ""

		if not renderer.folder[message.data.senderId]:FindFirstChild("Attachment") then
			SenderAttachment = Instance.new("Attachment")
			SenderAttachment.Parent = renderer.folder[message.data.senderId] 
		else
			SenderAttachment = renderer.folder[message.data.senderId]:FindFirstChild("Attachment")
		end

		if not renderer.folder[message.data.receiverId]:FindFirstChild("Attachment") then
			ReceiverAttachment = Instance.new("Attachment")
			ReceiverAttachment.Parent = renderer.folder[message.data.receiverId]
		else
			ReceiverAttachment = renderer.folder[message.data.receiverId]:FindFirstChild("Attachment")
		end

		local beam = Instance.new("Beam")
		beam.Parent = renderer.folder[message.data.senderId]
		beam.Attachment0 = SenderAttachment
		beam.Attachment1 = ReceiverAttachment

		--beam.TextureContent = "some roblox asset id"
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
