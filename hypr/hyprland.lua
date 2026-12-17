local settings = require("settings")

for _, monitor in ipairs(settings.monitors) do
	hl.monitor(monitor)
end

require("modules.environment")
require("modules.appearance")
require("modules.animations")
require("modules.input")
require("modules.layouts")
require("modules.windowrules")
require("modules.autostart")
require("modules.keybindings")
