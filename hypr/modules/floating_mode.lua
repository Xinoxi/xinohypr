local windowManagement = require("modules.window_management")
local floatingMode = {}
local floatedTag = "mode-floated"
local floatingWorkspaces = {}
local cascadeByWorkspace = {}
local runtimeDir = os.getenv("XDG_RUNTIME_DIR")
local sessionId = os.getenv("HYPRLAND_INSTANCE_SIGNATURE")
local statePath = runtimeDir and sessionId and (runtimeDir .. "/hypr/" .. sessionId .. "/floating-workspaces")

local function hasFloatingTag(window)
	for _, tagName in ipairs(window.tags or {}) do
		if tagName == floatedTag then
			return true
		end
	end
	return false
end

local function saveWorkspaces(nextWorkspaces)
	local tempPath = statePath .. ".tmp"
	local file, errorMessage = io.open(tempPath, "w")
	if not file then
		return nil, errorMessage
	end

	for workspaceName in pairs(nextWorkspaces) do
		local written
		written, errorMessage = file:write(workspaceName, "\n")
		if not written then
			break
		end
	end

	local closed, closeError = file:close()
	if not errorMessage and closed then
		local renamed
		renamed, errorMessage = os.rename(tempPath, statePath)
		if renamed then
			return true
		end
	end

	local removed, cleanupError = os.remove(tempPath)
	if not removed then
		windowManagement.notify(cleanupError)
	end
	return nil, errorMessage or closeError
end

local function restoreWorkspaces()
	if not statePath then
		return nil, "Session directory unavailable"
	end
	local file, errorMessage, errorCode = io.open(statePath)
	if file then
		local contents, readError = file:read("a")
		local closed, closeError = file:close()
		if not contents or not closed then
			return nil, readError or closeError
		end
		for workspaceName in contents:gmatch("[^\n]+") do
			floatingWorkspaces[workspaceName] = true
		end
	elseif errorCode == 2 then
		-- Recover tagged workspaces when the session file is missing.
		for _, window in ipairs(hl.get_windows({ mapped = true })) do
			local workspaceName = window.workspace and window.workspace.addressable_name
			if workspaceName and hasFloatingTag(window) then
				floatingWorkspaces[workspaceName] = true
			end
		end
	else
		return nil, errorMessage
	end
	return true
end

local stateReady, restoreError = restoreWorkspaces()
if not stateReady then
	windowManagement.notify("Floating: " .. restoreError)
end

local function updateFloatingTag(window, sign)
	return windowManagement.dispatch(hl.dsp.window.tag({ tag = sign .. floatedTag, window = window }))
end

local function toggleFloating(window)
	return windowManagement.dispatch(hl.dsp.window.float({ window = window, action = "toggle" }))
end

local function syncWindow(window)
	if not window.mapped or not window.workspace or window.pinned or window.hidden then
		return
	end
	local context = windowManagement.getContext(window)
	if not context or context.fullscreen then
		return
	end

	local workspaceName = context.workspace.addressable_name
	local isManaged = hasFloatingTag(window)
	if not floatingWorkspaces[workspaceName] then
		if isManaged then
			if context.floating and not toggleFloating(window) then
				return
			end
			if not window.floating then
				updateFloatingTag(window, "-")
			end
		end
	elseif not context.floating then
		if not isManaged and not updateFloatingTag(window, "+") then
			return
		end
		if not toggleFloating(window) or not window.floating then
			updateFloatingTag(window, "-")
			return
		end
		local cascadeIndex = cascadeByWorkspace[workspaceName] or 0
		cascadeByWorkspace[workspaceName] = (cascadeIndex + 1) % 6
		local offset = (cascadeIndex - 2) * 28
		windowManagement.positionFloatingWindow(context, "cascade", offset, offset)
	elseif isManaged then
		windowManagement.positionFloatingWindow(context, "fit")
	end
end

function floatingMode.toggleWorkspace()
	if not stateReady then
		return
	end
	local context = windowManagement.getContext()
	if not context then
		return
	end

	local workspaceName = context.workspace.addressable_name
	if not workspaceName or workspaceName:find("[\r\n]") then
		return windowManagement.notify("Invalid workspace name")
	end

	-- Commit the new mode only after saving the workspace list.
	local nextWorkspaces = {}
	for activeName in pairs(floatingWorkspaces) do
		nextWorkspaces[activeName] = true
	end
	nextWorkspaces[workspaceName] = not floatingWorkspaces[workspaceName] or nil
	local saved, errorMessage = saveWorkspaces(nextWorkspaces)
	if not saved then
		return windowManagement.notify("Floating: changes cancelled. " .. errorMessage)
	end

	floatingWorkspaces = nextWorkspaces
	cascadeByWorkspace[workspaceName] = nil
	for _, window in ipairs(hl.get_workspace_windows(context.workspace)) do
		syncWindow(window)
	end
end

function floatingMode.toggleWindow()
	local context = windowManagement.getContext()
	if not context or not context.window or context.fullscreen or context.window.pinned then
		return
	end
	if floatingWorkspaces[context.workspace.addressable_name] then
		return
	end
	if toggleFloating(context.window) and context.window.floating then
		windowManagement.positionFloatingWindow(context, "center", 0, 0)
	end
end

-- Re-query after rules, transfers and monitor changes settle. Never retain closed windows.
local pendingSyncTimer

local function scheduleSync()
	if not stateReady or pendingSyncTimer then
		return
	end
	pendingSyncTimer = hl.timer(function()
		for _, window in ipairs(hl.get_windows({ mapped = true })) do
			syncWindow(window)
		end
		pendingSyncTimer = nil
	end, { timeout = 80, type = "oneshot" })
end

-- update_state has no hidden flag. Recheck visibility after activation or minimization.
hl.on("window.active", function(window)
	local workspaceName = window and window.workspace and window.workspace.addressable_name
	if workspaceName and (floatingWorkspaces[workspaceName] or hasFloatingTag(window)) then
		scheduleSync()
	end
end)
hl.on("window.update_state", function(window, changes)
	if not window or not changes then
		return
	end
	if changes.pin ~= nil or changes.float ~= nil then
		scheduleSync()
	end
end)
hl.on("config.reloaded", function()
	if #hl.get_monitors() > 0 then
		scheduleSync()
	end
end)
for _, eventName in ipairs({
	"window.open", "window.minimize", "window.close",
	"window.move_to_workspace", "window.fullscreen",
	"window.pin", "monitor.layout_changed", "workspace.move_to_monitor",
}) do
	hl.on(eventName, scheduleSync)
end

return floatingMode
