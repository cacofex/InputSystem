export type state = {
	state: string
}

local InputCommand = {}
InputCommand.__index = InputCommand

function InputCommand.new(context, state: state, source, inputObject)
	assert(typeof(context) == "table", "ContextAction is required")
	assert(type(state) == "string", "state must be 'Begin' or 'End'")
	assert(type(source) == "string", "source must be 'Player', 'AI' or 'Other'")

	local self = setmetatable({}, InputCommand)

	self.action = context.command
	self.displayName = context.displayName
	self.defaultKeys = context.defaultKey 
	self.state = state
	self.timestamp = tick()
	self.source = source
	self.inputObject = inputObject

	return self
end

return InputCommand
