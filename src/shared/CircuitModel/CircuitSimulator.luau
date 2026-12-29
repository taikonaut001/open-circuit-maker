local CircuitSimulator = {}

local function PLACEHOLDER_LOGIC(block, blockInputs)
	-- NOR gate
	local output = true
	for _, inputBlock in ipairs(blockInputs) do
		if inputBlock.data.state.activated then
			output = false
			break
		end
	end
	return {
		id = 0x03,
		data = {
			entityId = block.entityId,
			dataModifications = {
				activated = output,
			}
		}
	}
end

local function collectBlockInputs(model, block)
	local blockInputs = {}
	for _, connection in ipairs(block.data.connections) do
		if connection.data.receiver ~= connection.data.sender then 
			if connection.data.receiver == block then
				blockInputs[#blockInputs + 1] = connection.data.sender
			end
		end
	end
	return blockInputs
end

function CircuitSimulator.new(model)
	local simulator = {}
	simulator.model = model
	
	function simulator.simulateStep()
		local messages = {}
		
		for _, entity in pairs(model.entities) do
			if entity.entityType == "Block" then
				local blockInputs = collectBlockInputs(simulator.model, entity)
				messages[#messages + 1] = PLACEHOLDER_LOGIC(entity, blockInputs) -- TODO
			end
		end
		
		return messages
	end
	
	return simulator
end

return CircuitSimulator
