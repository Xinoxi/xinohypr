local settings = require("settings")

hl.on("hyprland.start", function()
	if settings.desktop.start then
		hl.exec_cmd(settings.desktop.start)
	end
	for _, command in ipairs(settings.autostart) do
		hl.exec_cmd(command)
	end
end)
