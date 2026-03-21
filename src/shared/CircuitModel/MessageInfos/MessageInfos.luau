local MessageInfos = {}
MessageInfos.priorityList = {}

for i, moduleScript in ipairs(script.Parent:GetChildren()) do
	if moduleScript == script then continue end
	local module = require(moduleScript)
	MessageInfos[module.id] = module
	MessageInfos[module.name] = module
	MessageInfos.priorityList[#MessageInfos.priorityList + 1] = module
end

table.sort(MessageInfos.priorityList, function(a, b)
	return a.priority > b.priority
end)

return MessageInfos
