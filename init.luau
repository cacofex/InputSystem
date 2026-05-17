export type input = {
    state: string
}

--- Entire system for handling player inputs, but this script should be alongisde a manager to handle the actual callBacks

local ContextActionService = game:GetService("ContextActionService")

local PlayerInputs = require(script.PlayerInputs)
local InputBuffer = require(script.PlayerInputs.InputBuffer)
local ActionManager = require(script.ActionManager)

local InputSystem = {}
InputSystem.__index = InputSystem

function InputSystem.new()
    local self = setmetatable({}, InputSystem)
    self.inputs = PlayerInputs.New()
    self.buffer = InputBuffer.New()
    self.manager = ActionManager.New(nil, self.buffer)
    self.inputs:SetOnInput(function(command)
		self.manager:handleInput(command)
	end)
    self.inputs:BindInputs()
    return self
end

function InputSystem:ChangeKeyBind(name, newKey)
    self.inputs:ChangeKey(name, newKey)
end

function InputSystem:register(name, handler)
    self.manager:registerAction(name, handler)
end

function InputSystem:destroy()
    self.manager:destroy()
end

return InputSystem
