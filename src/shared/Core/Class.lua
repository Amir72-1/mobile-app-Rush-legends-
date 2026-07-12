--!strict
--[[
	Class

	Minimal helper for building metatable-based classes with a `.new()`
	constructor. Optionally supports single inheritance.

	Usage:
		local Class = require(path.to.Class)

		local Animal = Class()
		function Animal:init(name)      -- optional constructor hook
			self.name = name
		end
		function Animal:Speak()
			return self.name .. " makes a sound"
		end

		local Dog = Class(Animal)       -- inherit from Animal
		function Dog:Speak()
			return self.name .. " barks"
		end

		local dog = Dog.new("Rex")
		print(dog:Speak())              -- "Rex barks"
]]

-- Creates a new class table. Pass a parent class to inherit from it.
local function Class(parent: any?): any
	local class = {}
	class.__index = class

	if parent then
		setmetatable(class, { __index = parent })
	end

	-- Constructs an instance and runs the optional `init` hook.
	function class.new(...: any): any
		local self = setmetatable({}, class)
		if type(self.init) == "function" then
			self:init(...)
		end
		return self
	end

	return class
end

return Class
