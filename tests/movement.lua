-- Run with plain Lua from either configuration directory.
-- The test records dispatches without connecting to a compositor.
local bindings, calls, notices = {}, {}, {}
local workspace = { addressable_name = "3", tiled_layout = "dwindle" }
local monitor = {
	x = 0, y = 0, width = 1600, height = 1000, scale = 1, transform = 0,
	reserved = { left = 0, top = 0, right = 0, bottom = 0 },
}
local active = {
	stable_id = "active", workspace = workspace, monitor = monitor,
	at = { x = 400, y = 300 }, size = { x = 500, y = 400 },
}
local second = { stable_id = "second", workspace = workspace, floating = true }
local pinned = { stable_id = "pinned", workspace = workspace, pinned = true }
local other = { stable_id = "other", workspace = { addressable_name = "name:other" } }

local function dispatchers()
	return setmetatable({}, { __index = function(_, name)
		return function(options) return { name = name, options = options } end
	end })
end

hl = {
	dsp = dispatchers(),
	get_active_window = function() return active end,
	get_active_special_workspace = function() end,
	get_windows = function() return { active, second, pinned, other } end,
	window_rule = function() end,
	on = function() end,
	timer = function() end,
	notification = { create = function(options) table.insert(notices, options.text) end },
	bind = function(keys, action)
		assert(action and not bindings[keys], keys)
		bindings[keys] = action
	end,
	dispatch = function(action)
		table.insert(calls, action)
		return { ok = true }
	end,
}
hl.dsp.window = dispatchers()
hl.dsp.workspace = dispatchers()
-- Do not read or write the user's floating workspace state file.
package.loaded["modules.floating_mode"] = { toggleWindow = function() end, toggleWorkspace = function() end }
require("modules.keybindings")

for keys in pairs(bindings) do
	assert(not keys:upper():find("SHIFT + Q + ", 1, true))
end

local function press(keys, count)
	calls = {}
	local callback = assert(bindings["ALT + " .. keys], keys)
	callback()
	assert(#calls == count, keys .. " dispatch count")
	return calls[1]
end

local recordDispatch = hl.dispatch
local noNeighbor = { ok = false, code = "not_found", level = "info",
	error = "test.lua:1: No window to swap with in that direction" }

local function expectTransfer(action, target)
	assert(action.name == "move" and action.options.workspace == target)
	assert(action.options.window == active and action.options.follow == true)
end

-- Model three positions. Each press must use the current slot and workspace.
local function testSequence(layout, direction, step, target)
	workspace.tiled_layout = layout
	active.workspace = workspace
	local destination = { addressable_name = step < 0 and "2" or "4", tiled_layout = "master" }
	local top = { stable_id = "top", workspace = workspace }
	local bottom = { stable_id = "bottom", workspace = workspace }
	local slots = step < 0 and { top, bottom, active } or { active, top, bottom }
	local position = step < 0 and 3 or 1
	local scrolling = layout == "scrolling"
	active.layout = scrolling and { column = { windows = slots } } or nil
	hl.dispatch = function(action)
		recordDispatch(action)
		if action.name == "move" then
			expectTransfer(action, target)
			assert(not slots[position + step], "transfer before reaching the edge")
			active.workspace = destination
			return { ok = true }
		end
		assert(action.name == "swap")
		local neighbor = slots[position + step]
		if scrolling then
			assert(neighbor and action.options.target == neighbor, "swap must stay in the column")
		else
			assert(action.options.direction == direction)
			if not neighbor then return noNeighbor end
		end
		slots[position], slots[position + step] = neighbor, active
		position = position + step
		return { ok = true }
	end
	for _ = 1, 2 do
		local oldPosition = position
		press("SHIFT + " .. direction, 1)
		assert(position == oldPosition + step and slots[position] == active)
	end
	press("SHIFT + " .. direction, scrolling and 1 or 2)
	assert(active.workspace == destination)
	hl.dispatch = recordDispatch
	assert(press("SHIFT + " .. direction, 1).options.direction == direction)
	active.workspace = workspace
	active.layout = nil
end

for _, layout in ipairs({ "dwindle", "master", "scrolling" }) do
	workspace.tiled_layout = layout
	for _, direction in ipairs({ "left", "right" }) do
		local action = press("SHIFT + " .. direction, 1)
		if layout == "scrolling" then
			assert(action.name == "layout" and action.options == "swapcol " .. direction:sub(1, 1))
		else
			assert(action.name == "swap" and action.options.direction == direction)
		end
		hl.dispatch = function(command)
			recordDispatch(command)
			return noNeighbor
		end
		press("SHIFT + " .. direction, 1)
		hl.dispatch = recordDispatch
	end
	testSequence(layout, "up", -1, "r-1")
	testSequence(layout, "down", 1, "r+1")
	for _, direction in ipairs({ "up", "down" }) do
		local resize = press("CTRL + " .. direction, 1)
		assert(resize.name == "resize" and resize.options.relative)
	end

	local neighbor = { stable_id = "neighbor", workspace = workspace }
	active.layout = { column = { windows = { active, neighbor } } }
	for _, failure in ipairs({
		{ ok = false, code = "invalid_state", level = "warning" },
		{ ok = false, code = "not_found", level = "warning", error = "missing target" },
		{ ok = false, code = "execution_failed" },
		{},
		false,
	}) do
		hl.dispatch = function(command)
			recordDispatch(command)
			return failure or nil
		end
		assert(press("SHIFT + down", 1).name == "swap")
	end
	hl.dispatch = recordDispatch
end

-- Incomplete Scrolling metadata must not be mistaken for an empty column.
active.layout = nil
press("SHIFT + up", 0)
active.layout = { column = { windows = { other } } }
press("SHIFT + down", 0)
active.layout = { column = { windows = { active } } }
expectTransfer(press("SHIFT + up", 1), "r-1")
expectTransfer(press("SHIFT + down", 1), "r+1")
active.layout = nil

workspace.tiled_layout = "unknown"
press("SHIFT + up", 0)
press("SHIFT + left", 0)
workspace.tiled_layout = "master"
active.floating = true
for direction, point in pairs({ left = {320, 300}, right = {480, 300}, up = {400, 220}, down = {400, 380} }) do
	local action = press("SHIFT + " .. direction, 1)
	assert(action.name == "move" and not action.options.workspace)
	assert(action.options.x == point[1] and action.options.y == point[2])
end
active.floating = false
active.fullscreen = 2
press("SHIFT + up", 0)
active.fullscreen = 0
active.pinned = true
press("SHIFT + down", 0)
active.pinned = false
assert(press("S", 1).name == "swap")
assert(press("SHIFT + 0", 1).options.workspace == 10)

for _, name in ipairs({ "3", "name:work", "special:magic" }) do
	workspace.addressable_name = name
	for direction, target in pairs({ up = "r-1", down = "r+1" }) do
		press("CTRL + SHIFT + " .. direction, 3)
		for index, window in ipairs({ active, second }) do
			local action = calls[index]
			assert(action.name == "move" and action.options.window == window)
			assert(action.options.workspace == target and action.options.follow == false)
		end
		assert(calls[3].name == "focus" and calls[3].options.workspace == target)
		press("CTRL + SHIFT + Return", 0)
	end
end
assert(#notices == 0)
press("SHIFT + Q", 0)
assert(#notices == 1)
press("CTRL + SHIFT + Return", 2)
assert(calls[1].name == "close" and calls[2].name == "close")
assert(calls[1].options.window == active and calls[2].options.window == second)
print("Movement and close confirmation passed")
