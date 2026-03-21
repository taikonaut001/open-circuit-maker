local remotesFolder = Instance.new("Folder")
remotesFolder.Name = "Remotes"
remotesFolder.Parent = game.ReplicatedStorage

local circuitsFolder = Instance.new("Folder")
circuitsFolder.Name = "Circuits"
circuitsFolder.Parent = game.ReplicatedStorage

local plotsFolder = Instance.new("Folder")
plotsFolder.Name = "Plots"
plotsFolder.Parent = workspace

local CircuitPlotServer = require(game.ServerScriptService.Server.CircuitServer.CircuitPlotServer)

CircuitPlotServer.createPlotModel(Vector3.new(-40, 0.5, -50), Vector3.new(25, 18, 25))
CircuitPlotServer.createPlotModel(Vector3.new(40, 0.5, -50), Vector3.new(25, 18, 25))

for _, plotFolder in ipairs(workspace.Plots:GetChildren()) do
	local plotServer = CircuitPlotServer.new(plotFolder)
end

local publicPlotModel = CircuitPlotServer.createPlotModel(Vector3.new(0, 0.5, -50), Vector3.new(35, 18, 35))
local publicPlotServer = CircuitPlotServer.new(publicPlotModel)
publicPlotServer.setOwner(0)
