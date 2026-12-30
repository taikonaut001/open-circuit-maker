local InputUtility = {}

function InputUtility.raycastMouse(filterParams)
	local mousePos = game.UserInputService:GetMouseLocation() - game.GuiService:GetGuiInset()
	local ray = workspace.CurrentCamera:ScreenPointToRay(mousePos.X, mousePos.Y)
	local raycast = workspace:Raycast(ray.Origin, ray.Direction * 1000, filterParams)
	return raycast
end

function InputUtility.bindToM1(callback)
	local connection = game.UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			callback()
		end
	end)
	return function()
		connection:Disconnect()
	end
end

function InputUtility.bindToKeyPressed(key, callback)
	local connection = game.UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == key then
			callback()
		end
	end)
	return function()
		connection:Disconnect()
	end
end

function InputUtility.bindToInputbegan(key, callback)
	local conneciton = game.UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		if input.UserInputType == key then
			callback(input)
		end
	end)
	return function()
		connection:Disconnect()
	end
end

return InputUtility
