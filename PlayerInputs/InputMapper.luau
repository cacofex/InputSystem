local Mapper = {}

Mapper.CONTENXT_ACTIONS = {
    One = {
        displayName = "1",
        defaultKey = {Enum.KeyCode.One},
        command = "One",
    },
}

function Mapper.GetAction(actionKey: Enum)
	local match
	for actionName, actionData in pairs(Mapper.CONTENXT_ACTIONS) do
		if table.find(actionData.defaultKey,actionKey) then
			match = actionName
			break
		end
	end
	assert(match ~= nil,`No match found for this key {actionKey}`)
	return match
end

function Mapper.GetAllActions()
	return Mapper.CONTENXT_ACTIONS
end

function Mapper.mapContextAction(actionName: string)
	return Mapper.CONTENXT_ACTIONS[actionName]
end

function Mapper.UpdateKeys(actionName: string, newKey: Enum)
	Mapper.CONTENXT_ACTIONS[actionName].defaultKey = newKey
end

return Mapper