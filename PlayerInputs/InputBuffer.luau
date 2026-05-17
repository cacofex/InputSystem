local INPUT_TIMEOUT = 2 -- seconds

local Timer = {}
Timer.__index = Timer

function Timer.new(timeout)
	return setmetatable({
		timeout = timeout,
		startTime = 0,
		running = false
	}, Timer)
end

function Timer:begin()
	self.startTime = tick()
	self.running = true
end

function Timer:getElapsed()
	if not self.running then return math.huge end
	return tick() - self.startTime
end

local InputBuffer = {}
InputBuffer.__index = InputBuffer

function InputBuffer.New()
	local self = setmetatable({
		isPressedMap = {},
		pressStartTime = {},
		queue = {},
		timer = Timer.new(INPUT_TIMEOUT),

		onCommand = nil,
	}, InputBuffer)
	return self
end

-- InputCommand = { action: string, state: "Begin" | "End" }
function InputBuffer:insert(command)
	local action = command.action
	local state = command.state

	if state == "Begin" then
		self.pressStartTime[action] = os.clock()
		self.isPressedMap[action] = true
		self.timer:begin()

	elseif state == "End" then
		command.startTime = self.pressStartTime[action]
		self.isPressedMap[action] = false
		self.pressStartTime[action] = nil
	end

	-- push into queue
	table.insert(self.queue, command)

	-- process immediately if callback exists
	if self.onCommand then
		
		self.onCommand(command)
	end
end

function InputBuffer:isPressed(action)
	return self.isPressedMap[action] or false
end

function InputBuffer:getHeldTime(action)
	if self.isPressedMap[action] then
		return tick() - (self.pressStartTime[action] or tick())
	end
	return 0
end

-- Poll oldest command
function InputBuffer:poll()
	return table.remove(self.queue, 1)
end

return InputBuffer
