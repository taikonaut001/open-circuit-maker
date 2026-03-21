local CircuitRenderer = {}

local MessageInfos = require(game.ReplicatedStorage.Shared.CircuitModel.MessageInfos.MessageInfos)

function CircuitRenderer.new(model)
	local renderer = {}
	renderer.model = model
	
	renderer.folder = Instance.new("Folder")
	renderer.folder.Parent = workspace

	function renderer.receiveMessage(message)
		local messageInfo = MessageInfos[message.id]
		messageInfo.receiveToRenderer(renderer, message)
	end
	
	function renderer.delete()
		renderer.folder:Destroy()
		renderer.folder = nil
	end

	return renderer
end

return CircuitRenderer
