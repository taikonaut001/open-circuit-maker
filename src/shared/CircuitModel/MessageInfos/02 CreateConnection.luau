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
		local sender = renderer.folder[message.data.senderId]
		local receiver = renderer.folder[message.data.receiverId]

		local hitbox = Instance.new("Part")
		hitbox.Transparency = 1
		hitbox.Anchored = true
		hitbox.CanCollide = false
		hitbox.CanTouch = false
		hitbox.Size = Vector3.new(0.75, 0.75, (sender.Position - receiver.Position).Magnitude)
		hitbox.CFrame = CFrame.lookAt((sender.Position + receiver.Position)/2, receiver.Position)
		hitbox.Name = message.data.entityId
		hitbox.Parent = renderer.folder

		local senderAttachment = sender:FindFirstChild("Attachment")
		if senderAttachment == nil then
			senderAttachment = Instance.new("Attachment")
			senderAttachment.Parent = hitbox
			senderAttachment.WorldPosition = sender.Position
		end
		beam.Attachment0 = senderAttachment

		local receiverAttachment = receiver:FindFirstChild("Attachment")
		if receiverAttachment == nil then
			receiverAttachment = Instance.new("Attachment")
			receiverAttachment.Parent = hitbox
			receiverAttachment.WorldPosition = receiver.Position
		end

		local beam = Instance.new("Beam")
		beam.Attachment0 = senderAttachment
		beam.Attachment1 = receiverAttachment
		beam.FaceCamera = true
		beam.TextureMode = "Static"
		beam.TextureSpeed = "0"
		beam.TextureContent = Content.fromUri("rbxassetid://77887261865234")
		beam.Parent = hitbox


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
