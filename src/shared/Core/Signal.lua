--!strict
--[[
	Signal

	Lightweight event object, similar to a Roblox BindableEvent but pure Lua.

	Usage:
		local Signal = require(path.to.Signal)
		local signal = Signal.new()

		local connection = signal:Connect(function(value)
			print("received", value)
		end)

		signal:Fire(42)      -- fires all listeners
		connection:Disconnect()  -- stop listening
		signal:DisconnectAll()   -- drop every listener
]]

local Signal = {}
Signal.__index = Signal

local Connection = {}
Connection.__index = Connection

export type Connection = typeof(setmetatable({} :: {
	Connected: boolean,
	_signal: any,
	_fn: (...any) -> (),
}, Connection))

export type Signal = typeof(setmetatable({} :: {
	_connections: { Connection },
}, Signal))

-- Creates a new Signal.
function Signal.new(): Signal
	return setmetatable({ _connections = {} }, Signal)
end

-- Registers a listener; returns a Connection you can Disconnect().
function Signal.Connect(self: Signal, fn: (...any) -> ()): Connection
	local connection = setmetatable({
		Connected = true,
		_signal = self,
		_fn = fn,
	}, Connection)
	table.insert(self._connections, connection)
	return connection
end

-- Invokes every connected listener with the given arguments.
function Signal.Fire(self: Signal, ...: any)
	for _, connection in ipairs(self._connections) do
		if connection.Connected then
			connection._fn(...)
		end
	end
end

-- Removes all listeners.
function Signal.DisconnectAll(self: Signal)
	for _, connection in ipairs(self._connections) do
		connection.Connected = false
	end
	table.clear(self._connections)
end

-- Removes this single listener from its signal.
function Connection.Disconnect(self: Connection)
	if not self.Connected then
		return
	end
	self.Connected = false
	local connections = self._signal._connections
	local index = table.find(connections, self)
	if index then
		table.remove(connections, index)
	end
end

return Signal
