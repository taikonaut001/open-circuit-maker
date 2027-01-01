local CircuitModel = require(game.ReplicatedStorage.Shared.CircuitModel.CircuitModel)

local CircuitPlotServer = {}

local function createFolder(ownerId, plot)
	local circuitFolder = Instance.new("Folder")
	circuitFolder.Name = "Circuit of <" .. ownerId .. ">"

	local ownerValue = Instance.new("IntValue")
	ownerValue.Name = "Owner"
	ownerValue.Value = ownerId
	ownerValue.Parent = circuitFolder

	local whitelistFolder = Instance.new("Folder")
	whitelistFolder.Name = "Whitelist"
	whitelistFolder.Parent = circuitFolder

	local plotValue = Instance.new("ObjectValue")
	plotValue.Name = "Plot"
	plotValue.Value = plot
	plotValue.Parent = circuitFolder

	local pushMessageRemote = Instance.new("RemoteEvent")
	pushMessageRemote.Name = "PushMessage"
	pushMessageRemote.Parent = circuitFolder

	local getCircuitRemote = Instance.new("RemoteFunction")
	getCircuitRemote.Name = "GetCircuit"
	getCircuitRemote.Parent = circuitFolder

	circuitFolder.Parent = game.ReplicatedStorage.Circuits

	return circuitFolder
end

function CircuitPlotServer.new(plotFolder)
	local plot = {}
	plot.plotFolder = plotFolder
	
	-- TODO temp
	plot.plotFolder.ClaimButton.ClickDetector.MouseClick:Connect(function(player)
		plot.setOwner(player.UserId)
	end)
	
	plot.plotFolder.UnclaimButton.ClickDetector.MouseClick:Connect(function(player)
		local children = game.ReplicatedStorage.Circuits:GetChildren()
		for i = 1, #children do
			if player.UserId == children[i].Owner.Value then 
				plot.resetOwner()
			end
		end
	end)

	function plot.setOwnerLabel(name)
		plot.plotFolder.OwnerLabel.SurfaceGui.TextLabel.Text = "Owned by: " .. name
	end
	
	function plot.resetOwner()
		if plot.circuitFolder == nil then return end
		plot.circuitFolder:Destroy()
		plot.circuitFolder = nil
		plot.circuitModel = nil
		
		plot.setOwnerLabel("no one!")
	end
	
	function plot.setOwner(playerId)
		if plot.circuitFolder  ~= nil then return end
		if playerId == 0 then return end
		plot.circuitFolder = createFolder(playerId, plot.plotFolder)
		plot.circuitModel = CircuitModel.new(plot.circuitFolder)
		
		plot.setOwnerLabel(playerId)
	end
	
	plot.setOwnerLabel("no one!")
	
	return plot
end

-- TODO separate module
function CircuitPlotServer.createPlotModel(position, size)
	local folder = Instance.new("Folder")
	folder.Name = "Plot"
	folder.Parent = workspace.Plots

	local plate = Instance.new("Part")
	plate.Name = "Baseplate"
	plate.Size = Vector3.new(size.X, 1, size.Z)
	plate.Position = position
	plate.Anchored = true
	plate.Parent = folder

	local bounds = Instance.new("Part")
	bounds.Name = "Bounds"
	bounds.Size = size
	bounds.Position = position + Vector3.new(0, 0.5 * size.Y + 0.5 - 0.05, 0)
	bounds.Anchored = true
	bounds.CanCollide = false
	bounds.Material = Enum.Material.ForceField
	bounds.CastShadow = false
	bounds.Parent = folder

	local claimButton = Instance.new("Part")
	claimButton.Name = "ClaimButton"
	claimButton.Anchored = true
	claimButton.Size = Vector3.new(1, 1, 1)
	claimButton.Color = Color3.fromRGB(0, 255, 0)
	claimButton.Position = position + Vector3.new(-size.X / 2, 0, size.Z / 2 + 5)
	Instance.new("ClickDetector", claimButton)
	claimButton.Parent = folder
	
	local unclaimButton = Instance.new("Part")
	unclaimButton.Name = "UnclaimButton"
	unclaimButton.Anchored = true
	unclaimButton.Size = Vector3.new(1, 1, 1)
	unclaimButton.Color = Color3.fromRGB(255, 0, 0)
	unclaimButton.Position = position + Vector3.new(-size.X / 2 + 3, 0, size.Z / 2 + 5)
	Instance.new("ClickDetector", unclaimButton)
	unclaimButton.Parent = folder

	local ownerLabel = Instance.new("Part")
	ownerLabel.Name = "OwnerLabel"
	ownerLabel.Anchored = true
	ownerLabel.Position = position + Vector3.new(-size.X / 2 + 12, 0, size.Z / 2 + 5)
	ownerLabel.TopSurface = Enum.SurfaceType.Smooth
	ownerLabel.Orientation = Vector3.new(0, -90, 0)
	ownerLabel.Size = Vector3.new(3, 1, 9)
	ownerLabel.Parent = folder

	local labelGui = Instance.new("SurfaceGui")
	labelGui.PixelsPerStud = 100
	labelGui.Face = Enum.NormalId.Top
	labelGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	labelGui.Parent = ownerLabel

	local labelText = Instance.new("TextLabel")
	labelText.Size = UDim2.new(1, 0, 1, 0)
	labelText.BackgroundTransparency = 1
	labelText.TextSize = 50
	labelText.Parent = labelGui

	return folder
end

return CircuitPlotServer
