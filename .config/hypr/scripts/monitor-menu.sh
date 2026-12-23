#!/usr/bin/env bash

monitorConfigFile="$HOME/.config/hypr/modules/monitors.lua"
opciones="🚀 Modo-extendido\n💻 Solo-laptop\n🪞 Modo-espejo"

seleccion=$(echo -e "$opciones" | rofi -dmenu \
    -p "  Monitores" \
    -kb-row-down "Down,j" \
    -kb-row-up "Up,k" \
    -kb-accept-entry "Return,l" \
    -kb-cancel "Escape,h" \
    -theme-str '
        @import "~/.config/rofi/colors.rasi"

        window {
            width: 324px;
            height: 216px;
            border-radius: 10px;
            background-color: @surface;
            border: 3px solid;
            border-color: @elevated;
        }

        mainbox {
            orientation: horizontal;
            children: [ listbox ];
        }

        listbox {
            orientation: vertical;
            children: [ listview ];
            background-color: @surface;
            padding: 10px;
        }

        listview {
            margin: 0px 0px 0px 0px;
            columns: 1;
            lines: 3;
            spacing: 10px;
            require-input: false;
            scrollbar: false;
            border: 0px;
        }

        element {
            background-color: @elevated;
            padding: 15px;
            border-radius: 10px;
            children: [ element-text ];
        }

        element-text {
            horizontal-align: 0.5;
            vertical-align: 0.5;
        }

        element normal.normal {
            background-color: @elevated;
            text-color: @primary;
        }
        
            element alternate.normal {
            background-color: @elevated;
            text-color: @primary;
        }

        element selected.normal {
            background-color: @elevated;
            text-color: @primary;
            border: 1px solid;
            border-color: @primary;
        }
    ')

case "$seleccion" in
    *"Modo-extendido"*) newMode="Modo-extendido" ;;
    *"Solo-laptop"*) newMode="Solo-laptop" ;;
    *"Modo-espejo"*) newMode="Modo-espejo" ;;
esac

# Update -- local currentMode -- in $monitorConfigFile | if an option was selected
if [ -n "$newMode" ]; then
    sed -i "s/^local currentMode = .*/local currentMode = \"$newMode\"/" "$monitorConfigFile"
    hyprctl reload >/dev/null

    # Reload background and wayle-shell
    if [ "$newMode" = "Modo-extendido" ]; then
        is_mode_extended() {
            grep -q '^local currentMode = "Modo-extendido"$' "$monitorConfigFile"
        }

        hdmi_ready() {
            hyprctl monitors all | awk '
                /^Monitor HDMI-A-1/{inm=1; next}
                /^Monitor /{inm=0}
                inm && /disabled: false/{ok_d=1}
                inm && /mirrorOf: none/{ok_m=1}
                inm && /dpmsStatus: 1/{ok_p=1}
                END{exit !(ok_d && ok_m && ok_p)}
            '
        }

        hdmi_has_wallpaper() {
            awww query 2>/dev/null | grep -E '(^|: )HDMI-A-1:' | grep -q 'image:'
        }

        hdmi_has_wayle() {
            hyprctl layers | awk '
                /^Monitor HDMI-A-1:/{inm=1; next}
                /^Monitor /{inm=0}
                inm && /namespace: wayle-bar-HDMI-A-1/{found=1}
                END{exit !found}
            '
        }

        (
            # Wait up to ~8s for HDMI-A-1 to be active, powered on, and not mirroring
            ready=0
            for _ in $(seq 1 40); do
                is_mode_extended || exit 0
                if hdmi_ready; then
                    ready=1
                    break
                fi
                sleep 0.2
            done

            # No active HDMI-A-1 (e.g. cable unplugged) -> nothing extra to restart
            [ "$ready" -eq 1 ] || exit 0

            # Wait up to ~5s for awww-daemon to register the HDMI-A-1 output
            for _ in $(seq 1 25); do
                is_mode_extended || exit 0
                if awww query 2>/dev/null | grep -qE '(^|: )HDMI-A-1:'; then
                    break
                fi
                sleep 0.2
            done

            is_mode_extended || exit 0
            ~/.config/hypr/scripts/awww-boot.sh --no-delay

            sleep 0.5
            is_mode_extended || exit 0
            wayle panel restart

            # Verify HDMI-A-1 actually got both wallpaper and bar; retry once if missed
            sleep 2.0
            if is_mode_extended && hdmi_ready; then
                if ! hdmi_has_wallpaper; then
                    ~/.config/hypr/scripts/awww-boot.sh --no-delay
                fi
                if ! hdmi_has_wayle; then
                    wayle panel restart
                fi
            fi
        ) &
    fi
fi

