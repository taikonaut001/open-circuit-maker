local ToolInfos = {}

for _, moduleScript in ipairs(script.Parent:GetChildren()) do
	if moduleScript == script then continue end
	local module = require(moduleScript)
	ToolInfos[module.name] = module
end

return ToolInfos
