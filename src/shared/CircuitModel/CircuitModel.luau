local CircuitModel = {}

local CircuitRenderer = require(game.ReplicatedStorage.Shared.CircuitModel.CircuitRenderer)
local MessageInfos = require(game.ReplicatedStorage.Shared.CircuitModel.MessageInfos.MessageInfos)
local CircuitReplicator = require(game.ReplicatedStorage.Shared.CircuitModel.CircuitReplicator)
local CircuitSimulator = require(game.ReplicatedStorage.Shared.CircuitModel.CircuitSimulator)

function CircuitModel.new(circuitFolder)
	local model = {}
	model.entities = {}
	model.circuitFolder = circuitFolder
	
	local ownerId = model.circuitFolder:WaitForChild("Owner").Value
	if game["Run Service"]:IsServer() then
		model.isOwner = (ownerId == 0)
	else
		model.isOwner = (ownerId == game.Players.LocalPlayer.UserId)
	end
	
	model.replicator = CircuitReplicator.new(model)
	model.simulator = CircuitSimulator.new(model)
	
	model.circuitFolder.AncestryChanged:Once(function()
		model.delete()
		model.circuitFolder = nil
	end)
	
	function model.isInBounds(pos)
		local bounds = model.circuitFolder:WaitForChild("Plot").Value:WaitForChild("Bounds")
		local bs = bounds.Size
		local bp = bounds.Position
		
		assert(bounds.CFrame.LookVector.Z == -1)
		assert(bounds.Shape == Enum.PartType.Block)
		
		return pos.X > bp.X - bs.X / 2 and pos.X < bp.X + bs.X / 2 and
			pos.Y > bp.Y - bs.Y / 2 and pos.Y < bp.Y + bs.Y / 2 and
			pos.Z > bp.Z - bs.Z / 2 and pos.Z < bp.Z + bs.Z / 2
	end
	
	function model.addEntity(entity)
		model.entities[entity.entityId] = entity
	end
	
	function model.removeEntity(entityId)
		local entity = model.entities[entityId]
		if entity == nil then return end
		if entity.entityType == "Connection" then
			local function clearFromList(list)
				local index = table.find(list, entity)
				if index ~= nil then
					table.remove(list, index)
				end
			end
			clearFromList(entity.data.sender.data.connections)
			clearFromList(entity.data.receiver.data.connections)
		end
		model.entities[entityId] = nil
	end

	function model.receiveBulkMessages(messages, replicated)
		for _, message in ipairs(messages) do
			model.receiveMessage(message, replicated)
		end
	end
	
	function model.receiveMessage(message, replicated)
		if not replicated then
			model.replicator.replicateMessage(message)
		end
		local messageInfo = MessageInfos[message.id]
		messageInfo.receiveToModel(model, message)
		if model.renderer ~= nil then
			model.renderer.receiveMessage(message)
		end
	end
	
	function model.getMessages()
		local messages = {}
		for _, messageInfo in ipairs(MessageInfos.priorityList) do
			local newMessages = messageInfo.generateMessages(model)
			table.move(newMessages, 1, #newMessages, #messages + 1, messages)
		end
		return messages
	end
	
	function model.enableRenderer()
		if model.renderer ~= nil then return end
		model.renderer = CircuitRenderer.new(model)
		for _, message in ipairs(model.getMessages()) do
			model.renderer.receiveMessage(message)
		end
	end
	
	function model.disableRenderer()
		if model.renderer == nil then return end
		model.renderer.delete()
		model.renderer = nil
	end
	
	function model.delete()
		model.disableRenderer()
		table.clear(model.entities)
	end
	
	if model.isOwner then
		task.spawn(function()
			while model.circuitFolder ~= nil do
				local messages = model.simulator.simulateStep()
				model.receiveBulkMessages(messages)
				
				task.wait(0.1)
			end
		end)
	end
	
	return model
end

return CircuitModel
