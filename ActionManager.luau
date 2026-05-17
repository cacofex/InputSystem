local ActionsManager = {}
ActionsManager.__index = ActionsManager

function ActionsManager.New(inputSignal, inputBuffer)
	local self = setmetatable({}, ActionsManager)

	self.buffer = inputBuffer
	self.isEnabled = true
	self.actionHandlers = {}
	self.manager = self
	self.buffer.onCommand = function(command)
		self.manager:process(command) -- call the registered handler immediately
	end
	return self
end

function ActionsManager:handleInput(command)
	if not self.isEnabled then return end
	--print(`Recived input at {os.clock()}`)
	self.buffer:insert(command)
end

function ActionsManager:setEnabled(state)
	self.isEnabled = state
end

function ActionsManager:registerAction(actionName, callback)
	assert(typeof(actionName) == "string", "actionName must be a string")
	assert(typeof(callback) == "function", "callback must be a function")
	self.actionHandlers[actionName] = callback
end

function ActionsManager:unregisterAction(actionName)
	self.actionHandlers[actionName] = nil
end

function ActionsManager:process(command)
	local handler = self.actionHandlers[command.action]
	if handler then
		handler(command)
	else
		warn(("[ActionManager] No handler for action: %s"):format(command.action))
	end
end

function ActionsManager:destroy()
	if self._conn then
		self._conn:Disconnect()
		self._conn = nil
	end
end

return ActionsManager
