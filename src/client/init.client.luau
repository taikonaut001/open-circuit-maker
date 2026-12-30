local ToolInfos = require(game.ReplicatedStorage.Shared.CircuitModel.ToolInfos.ToolInfos)
local CircuitModel = require(game.ReplicatedStorage.Shared.CircuitModel.CircuitModel)

local InputUtility = require(game.ReplicatedStorage.Shared.ClientUtilities.InputUtility)

local circuitModels = {}

local screenGui = Instance.new("ScreenGui")
screenGui.Parent = game.Players.LocalPlayer.PlayerGui

local circuitFolderAddedCallback
do

	local hideCircuits = Instance.new("Frame")
	hideCircuits.Size = UDim2.new(0, 100, 0, 250)
	hideCircuits.BackgroundTransparency = 1
	hideCircuits.Position = UDim2.new(1, -8, 1, -8)
	hideCircuits.AnchorPoint = Vector2.new(1, 1)
	hideCircuits.Parent = screenGui
	
	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 8)
	listLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	listLayout.Parent = hideCircuits
	
	function circuitFolderAddedCallback(model)
		local ownerId = model.circuitFolder:WaitForChild("Owner").Value
		local ownerPlayer = game.Players:GetPlayerByUserId(ownerId)
		local ownerName
		if ownerId == 0 then
			ownerName = "Public"
		elseif ownerPlayer ~= nil then
			ownerName = ownerPlayer.Name
		else
			ownerName = "nil"
		end
		
		local button = Instance.new("TextButton")
		button.Size = UDim2.new(0, 100, 0, 24)
		button.Text = ownerName
		button.TextSize = 14
		button.Parent = hideCircuits
		
		local toggle = true
		
		local function updateButtonColor()
			if toggle then
				button.BackgroundColor3 = Color3.fromRGB(255, 255, 80)
			else
				button.BackgroundColor3 = Color3.fromRGB(180, 180, 180)
			end
		end
		
		local function updateHidden()
			if toggle then
				model.enableRenderer()
			else
				model.disableRenderer()
			end
		end

		updateButtonColor()
		
		button.MouseButton1Click:Connect(function()
			toggle = not toggle
			updateButtonColor()
			updateHidden()
		end)
		
		model.circuitFolder.AncestryChanged:Once(function()
			button:Destroy()
		end)
	end
end

do -- TODO move toolbar to separate module
	local unequipCurrentTool
	local activeCircuitModel

	local toolBar = Instance.new("Frame")
	toolBar.Size = UDim2.new(0, 100, 0, 250)
	toolBar.BackgroundTransparency = 1
	toolBar.Position = UDim2.new(0, 8, 1, -8)
	toolBar.AnchorPoint = Vector2.new(0, 1)
	toolBar.Parent = screenGui

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 8)
	listLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	listLayout.Parent = toolBar

	local function selectTool(tool)
		if unequipCurrentTool ~= nil then
			unequipCurrentTool()
		end
		if activeCircuitModel == nil then return end
		unequipCurrentTool = tool.equip(activeCircuitModel)
	end

	for i, toolName in ipairs({"Block Placement", "Connect", "Delete"}) do
		local tool = ToolInfos[toolName]

		local button = Instance.new("TextButton")
		button.Text = toolName
		button.Size = UDim2.new(0, 150, 0, 24)
		button.TextSize = 14
		button.Parent = toolBar
		
		button.MouseButton1Click:Connect(function()
			selectTool(tool)
		end)
	end

	InputUtility.bindToKeyPressed(Enum.KeyCode.F, function()
		if activeCircuitModel then
			print(activeCircuitModel.entities)
		else
			print("no active circuit model")
		end
	end)
	InputUtility.bindToInputbegan(Enum.UserInputType.MouseButton3, function()
		
		local player = game.Players.LocalPlayer
		local mouse = player:GetMouse()
		local character = player.Character
		if not character then return end
		local raycast = workspace:Raycast(
			workspace.CurrentCamera.CFrame.Position,
			(mouse.Hit.Position - workspace.CurrentCamera.CFrame.Position).Unit * 1000
		)
		if raycast then
			character:PivotTo(CFrame.new(raycast.Position + Vector3.new(0, 3, 0)))
		end
		
	end)

	local function characterAdded(character)
		local root = character:WaitForChild("HumanoidRootPart")
		
		task.spawn(function()
			while character.Parent == workspace do
				local newActiveCircuitModel
				for _, model in ipairs(circuitModels) do
					if model.isInBounds(root.Position) then
						newActiveCircuitModel = model
						break
					end
				end

				if newActiveCircuitModel ~= activeCircuitModel then
					activeCircuitModel = newActiveCircuitModel
					if activeCircuitModel == nil then
						selectTool(nil)
					end
				end

				task.wait(0.2)
			end
		end)
	end

	game.Players.LocalPlayer.CharacterAdded:Connect(characterAdded)
	if game.Players.LocalPlayer.Character ~= nil then
		characterAdded(game.Players.LocalPlayer.Character)
	end
end

local function circuitFolderAdded(circuitFolder)
	local model = CircuitModel.new(circuitFolder)
	model.enableRenderer()

	circuitModels[#circuitModels + 1] = model

	circuitFolder.AncestryChanged:Once(function()
		local index = table.find(circuitModels, model)
		table.remove(circuitModels, index)
	end)
	
	circuitFolderAddedCallback(model)
end

game.ReplicatedStorage.Circuits.ChildAdded:Connect(circuitFolderAdded)
for _, v in ipairs(game.ReplicatedStorage.Circuits:GetChildren()) do
	circuitFolderAdded(v)
end
	