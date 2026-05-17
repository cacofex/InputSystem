type ActionData = {
	displayName: string,
	defaultKey: {},
	command: string
}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")

local Packages = ReplicatedStorage.Packages
local LocalPlayer = Players.LocalPlayer

local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()

local Knit = require(Packages.Knit)
local Signal = require(Packages.goodsignal)
local InputMapper = require(script.InputMapper)
local InputBuffer = require(script.InputBuffer)
local InputCommand = require(script.InputCommand)

LocalPlayer.CharacterAdded:Connect(function(newChar)
	Character = newChar
end)

local Inputs = {}

Inputs.__index = Inputs

local function getDefaultsKeyCodes(actionData: ActionData )
	local allKeyCodes = {}
	for _,keyCodes in pairs(actionData.defaultKey) do
		table.insert(allKeyCodes,keyCodes)
	end
	return allKeyCodes
end

function Inputs:BindInputs()
	local allActions = InputMapper.GetAllActions()
	for actionName, actionData in pairs(allActions) do
		local keyCodes = getDefaultsKeyCodes(actionData)
		ContextActionService:BindAction(actionName, self:CreateHandler(actionName), false, table.unpack(keyCodes))
	end
end

function Inputs:UnBindInputs()
	local allActions = InputMapper.GetAllActions()
	for actionName, actionData in pairs(allActions) do
		ContextActionService:UnbindAction(actionName)
	end
end

function Inputs:ChangeKey(command, newKey)
	InputMapper.UpdateKeys(command, newKey)
end

function Inputs.New()
	local self = setmetatable({},Inputs)
	self.onInputCallback = nil 
	return self
end

function Inputs:SetOnInput(callback)
	self.onInputCallback = callback
end

function Inputs:CreateHandler(action: string)
	return function(actionName, inputState, inputObject)
		local mapped = InputMapper.mapContextAction(action)
		assert(mapped ~= nil, `["PlayerInput"] No Mapped action for {action}`)
		
		local state
		if inputState == Enum.UserInputState.Begin then 
			state = "Begin"
		elseif inputState == Enum.UserInputState.End then
			state = "End"
		else
			return Enum.ContextActionResult.Pass
		end

		local command = InputCommand.new(mapped, state, "Player", inputObject)

		-- Direct call instead of Signal:Fire
		if self.onInputCallback then
			--print(`Fired at {os.clock()}`)
			self.onInputCallback(command)
		end

		return Enum.ContextActionResult.Sink
	end
end

return Inputs
