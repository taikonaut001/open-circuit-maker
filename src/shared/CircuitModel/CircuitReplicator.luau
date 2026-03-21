local CircuitReplicator = {}

function CircuitReplicator.new(model)
	local replicator = {}
	replicator.model = model
	
	local pushMessageRemote = replicator.model.circuitFolder:WaitForChild("PushMessage")
	local getCircuitRemote = replicator.model.circuitFolder:WaitForChild("GetCircuit")
	
	local isServer = game["Run Service"]:IsServer()
	
	if isServer then
		pushMessageRemote.OnServerEvent:Connect(function(player, message)
			pushMessageRemote:FireAllClients(player.UserId, message)
			replicator.model.receiveMessage(message, true)
		end)
		
		getCircuitRemote.OnServerInvoke = function(player)
			return replicator.model.getMessages()
		end
	else
		local receivedCircuit = false
		
		pushMessageRemote.OnClientEvent:Connect(function(playerId, message)
			if playerId == game.Players.LocalPlayer.UserId then return end
			local waitCounter = 0
			while not receivedCircuit do
				if waitCounter > 1 then
					warn("TIMEOUT initial circuit not received " .. waitCounter)
				end
				waitCounter = waitCounter + task.wait()
			end
			replicator.model.receiveMessage(message, true)
		end)
		
		task.spawn(function()
			local messages = getCircuitRemote:InvokeServer()
			replicator.model.receiveBulkMessages(messages, true)
			receivedCircuit = true
		end)
	end
	
	function replicator.replicateMessage(message)
		if isServer then
			pushMessageRemote:FireAllClients(0, message)
		else
			pushMessageRemote:FireServer(message)
		end
	end
	
	return replicator
end

return CircuitReplicator
