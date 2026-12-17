local windowManagement = require("modules.window_management")
local workspaces = {}
local rulesByWorkspace = {}

function workspaces.switchLayout(useMaster)
	local context = windowManagement.getContext()
	if not context then
		return
	end

	local workspaceName = context.workspace.addressable_name
	local targetLayout = useMaster and "master" or "dwindle"
	if not useMaster and context.layout == "dwindle" then
		targetLayout = "scrolling"
	end
	if context.layout == targetLayout then
		return
	end

	rulesByWorkspace[workspaceName] = rulesByWorkspace[workspaceName] or {}
	local layoutRules = rulesByWorkspace[workspaceName]
	if layoutRules.active then
		layoutRules.active:set_enabled(false)
	end
	if layoutRules[targetLayout] then
		layoutRules[targetLayout]:set_enabled(true)
	else
		layoutRules[targetLayout] = hl.workspace_rule({ workspace = workspaceName, layout = targetLayout })
	end
	layoutRules.active = layoutRules[targetLayout]
end

local function getEligibleWindows(requiredWorkspace, allWorkspaces)
	local windows = {}
	for _, window in ipairs(hl.get_windows({ mapped = true })) do
		local workspaceName = window.workspace and window.workspace.addressable_name
		if workspaceName and window.stable_id and not window.pinned
			and (allWorkspaces or workspaceName == requiredWorkspace) then
			table.insert(windows, window)
		end
	end
	return windows
end

function workspaces.moveWindows(targetWorkspaceId, moveGroup)
	local context = windowManagement.getContext()
	if not context or context.workspace.addressable_name == tostring(targetWorkspaceId) then
		return
	end
	if not moveGroup then
		if context.window and not context.window.pinned then
			windowManagement.dispatch(hl.dsp.window.move({
				workspace = targetWorkspaceId,
				window = context.window,
				follow = true,
			}))
		end
		return
	end

	local movedAny = false
	for _, window in ipairs(getEligibleWindows(context.workspace.addressable_name)) do
		if windowManagement.dispatch(hl.dsp.window.move({
			workspace = targetWorkspaceId,
			window = window,
			follow = false,
		})) then
			movedAny = true
		end
	end
	if movedAny then
		windowManagement.dispatch(hl.dsp.focus({ workspace = targetWorkspaceId }))
	end
end

local pendingCloseRequest

function workspaces.requestClose(allWorkspaces)
	pendingCloseRequest = nil
	local context = windowManagement.getContext()
	if not allWorkspaces and not context then
		return
	end
	local workspaceName
	if not allWorkspaces then
		workspaceName = context.workspace.addressable_name
	end
	local windows = getEligibleWindows(workspaceName, allWorkspaces)
	if #windows == 0 then
		return
	end

	local closeRequest = {
		windowIds = {},
		allWorkspaces = allWorkspaces,
		workspaceName = workspaceName,
		expiresAt = os.time() + 3,
	}
	for _, window in ipairs(windows) do
		closeRequest.windowIds[window.stable_id] = true
	end

	local scopeLabel = allWorkspaces and "all workspaces, including special" or workspaceName
	windowManagement.notify(("Close %d window(s) on %s? Press Alt+Ctrl+Shift+Enter within 3 seconds."):format(#windows, scopeLabel))
	pendingCloseRequest = closeRequest
	hl.timer(function()
		if pendingCloseRequest == closeRequest then
			pendingCloseRequest = nil
		end
	end, { timeout = 3000, type = "oneshot" })
end

function workspaces.confirmClose()
	local closeRequest = pendingCloseRequest
	pendingCloseRequest = nil
	if not closeRequest or os.time() > closeRequest.expiresAt then
		return
	end
	if not closeRequest.allWorkspaces then
		local context = windowManagement.getContext()
		if not context or context.workspace.addressable_name ~= closeRequest.workspaceName then
			return
		end
	end

	for _, window in ipairs(getEligibleWindows(closeRequest.workspaceName, closeRequest.allWorkspaces)) do
		if closeRequest.windowIds[window.stable_id] then
			windowManagement.dispatch(hl.dsp.window.close({ window = window }))
		end
	end
end

hl.on("workspace.active", function() pendingCloseRequest = nil end)
hl.on("workspace.special_active", function() pendingCloseRequest = nil end)
return workspaces
