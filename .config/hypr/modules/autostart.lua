--- ~/.config/hypr/modules/autostart.lua

hl.on("hyprland.start", function()
    --- System
	hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("/usr/lib/hyprpolkitagent/hyprpolkitagent")
	hl.exec_cmd("hyprpm reload")

	--- Wallpaper effect at startup + rofi background
    hl.exec_cmd("awww-daemon --no-cache")
    hl.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/awww-boot.sh")
    hl.exec_cmd("bash -c 'WALLPAPER=$(sed -n \"s/^wallpaper = //p\" ~/.config/waypaper/config.ini | sed \"s|~|$HOME|\"); ~/.config/rofi/cache.sh \"$WALLPAPER\"'") -- background rofi

    --- Apps 
	hl.exec_cmd("kitty" .. " --class pocket-terminal")
    hl.exec_cmd("sleep 4.0 && wayle panel start")
    hl.exec_cmd("sleep 5.0 && megasync")
    hl.exec_cmd("hypridle")

    --- Sound feedback (primero fija volumen + login; luego watcher)
    hl.exec_cmd("bash -c '\"$HOME/.config/hypr/scripts/startup-sound.sh\"; exec \"$HOME/.config/hypr/scripts/volume-sound.sh\"'")

end)

