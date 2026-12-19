local windowManagement = {}
local windowDispatchers = hl.dsp.window

function windowManagement.notify(text)
	hl.notification.create({ text = text, timeout = 3000 })
end

function windowManagement.dispatch(dispatcher)
	local result = hl.dispatch(dispatcher)
	return result ~= nil and result.ok == true
end

function windowManagement.getContext(window)
	local specialWorkspace
	if not window then
		window = hl.get_active_window()
		specialWorkspace = hl.get_active_special_workspace()
		-- An empty special workspace can cover the focused window.
		if window and (not window.workspace
			or (specialWorkspace and window.workspace.addressable_name ~= specialWorkspace.addressable_name)) then
			window = nil
		end
	end

	local monitor = (window and window.monitor) or hl.get_active_monitor()
	local workspace = (window and window.workspace) or specialWorkspace or hl.get_active_workspace()
	if not workspace or not workspace.addressable_name then
		return nil
	end
	return {
		window = window,
		workspace = workspace,
		monitor = monitor,
		layout = workspace.tiled_layout,
		floating = window and window.floating,
		fullscreen = window and (window.fullscreen or 0) ~= 0,
	}
end

-- Monitor dimensions are physical pixels. Window coordinates include the monitor origin.
local function getUsableArea(monitor)
	if not monitor or monitor.scale <= 0 then
		return
	end
	local w, h = monitor.width, monitor.height
	if monitor.transform % 2 == 1 then
		w, h = h, w
	end

	local reserved = monitor.reserved
	w = math.floor(w / monitor.scale - reserved.left - reserved.right)
	h = math.floor(h / monitor.scale - reserved.top - reserved.bottom)
	if w > 0 and h > 0 then
		return monitor.x + reserved.left, monitor.y + reserved.top, w, h
	end
end

local function clamp(value, low, high)
	return math.max(low, math.min(value, high))
end

function windowManagement.positionFloatingWindow(context, action, dx, dy)
	local x, y, w, h = getUsableArea(context.monitor)
	if not x then
		return
	end

	local window = context.window
	local width, height = window.size.x, window.size.y
	local left, top = window.at.x, window.at.y
	if action == "cascade" then
		width, height = math.min(1100, w * 0.62), math.min(760, h * 0.65)
	elseif action == "center" then
		width, height = 900, 600
	elseif action == "resize" then
		width, height = width + dx, height + dy
	elseif action == "move" then
		left, top = left + dx, top + dy
	end

	width = math.floor(clamp(width, math.min(120, w), w))
	height = math.floor(clamp(height, math.min(80, h), h))
	if action == "cascade" or action == "center" then
		left, top = x + (w - width) / 2 + dx, y + (h - height) / 2 + dy
	end

	if width ~= window.size.x or height ~= window.size.y then
		if not windowManagement.dispatch(windowDispatchers.resize({
			window = window,
			relative = false,
			x = width,
			y = height,
		})) then
			return
		end
	end

	left = math.floor(clamp(left, x, x + w - width))
	top = math.floor(clamp(top, y, y + h - height))
	if left ~= window.at.x or top ~= window.at.y then
		windowManagement.dispatch(windowDispatchers.move({
			window = window,
			relative = false,
			x = left,
			y = top,
		}))
	end
end

local function getEditableContext()
	local context = windowManagement.getContext()
	if context and context.window and not context.fullscreen then
		return context
	end
end

function windowManagement.runLayoutCommand(layout, command)
	local context = getEditableContext()
	if context and not context.floating and context.layout == layout then
		windowManagement.dispatch(hl.dsp.layout(command))
	end
end

local function swapInDirection(context, direction)
	if context.layout == "scrolling" and (direction == "left" or direction == "right") then
		return windowManagement.dispatch(hl.dsp.layout("swapcol " .. direction:sub(1, 1)))
	end
	if context.layout == "dwindle" or context.layout == "master" or context.layout == "scrolling" then
		return windowManagement.dispatch(windowDispatchers.swap({ direction = direction }))
	end
end

function windowManagement.swapAlongAxis(preferredDirection, fallbackDirection)
	local context = getEditableContext()
	if not context or context.floating then
		return
	end
	-- Only retry a rejected swap. An unsupported layout returns nil.
	if swapInDirection(context, preferredDirection) == false then
		swapInDirection(context, fallbackDirection)
	end
end

local function getColumnNeighbor(window, step)
	local layout = window.layout
	local column = layout and layout.column
	local windows = column and column.windows
	if not windows or not window.stable_id then
		return nil, false
	end

	-- A missing active window means the column snapshot is incomplete.
	for index, member in ipairs(windows) do
		if member.stable_id == window.stable_id then
			local nextIndex = index + step
			return windows[nextIndex], nextIndex < 1 or nextIndex > #windows
		end
	end
	return nil, false
end

local function moveVertically(context, direction, dy)
	local window = context.window
	if window.pinned then
		return
	end

	if context.layout == "scrolling" then
		local neighbor, atEdge = getColumnNeighbor(window, dy)
		if neighbor then
			windowManagement.dispatch(windowDispatchers.swap({ target = neighbor }))
			return
		end
		if not atEdge then
			return
		end
	elseif context.layout == "dwindle" or context.layout == "master" then
		-- Hyprland checks for a directional neighbor and swaps in one operation.
		local result = hl.dispatch(windowDispatchers.swap({ direction = direction }))
		if not result or result.ok ~= false or result.code ~= "not_found" or result.level ~= "info" then
			return
		end
	else
		return
	end

	windowManagement.dispatch(windowDispatchers.move({
		window = window,
		workspace = dy < 0 and "r-1" or "r+1",
		follow = true,
	}))
end

function windowManagement.handleArrow(action, direction, dx, dy)
	local context = getEditableContext()
	if not context then
		return
	end

	if context.floating then
		windowManagement.positionFloatingWindow(context, action, dx * 80, dy * 80)
	elseif action == "move" and dy ~= 0 then
		moveVertically(context, direction, dy)
	elseif action == "move" then
		swapInDirection(context, direction)
	elseif context.layout == "scrolling" and dx ~= 0 then
		windowManagement.dispatch(hl.dsp.layout(dx > 0 and "colresize +0.12" or "colresize -0.12"))
	elseif context.layout == "master" or context.layout == "dwindle" or context.layout == "scrolling" then
		windowManagement.dispatch(windowDispatchers.resize({ x = dx * 80, y = dy * 80, relative = true }))
	end
end

return windowManagement
