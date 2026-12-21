#!/usr/bin/env bash

output_DIR="$HOME/Screenshots"
mkdir -p "$output_DIR"
opciones="🖥️ Pantalla-completa\n🪟 Ventana-activa\n✂️ Zona-seleccionada"

seleccion=$(echo -e "$opciones" | rofi -dmenu \
    -p "  Captura" \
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

HYPRSHOT_BIN="hyprshot"
if [ -x "$HOME/.config/hypr/scripts/hyprshot" ]; then
    HYPRSHOT_BIN="$HOME/.config/hypr/scripts/hyprshot"
fi

case "$seleccion" in
     *"Pantalla-completa"*)
        "$HYPRSHOT_BIN" -m output -o "$output_DIR"
        ;;
    *"Ventana-activa"*)
        "$HYPRSHOT_BIN" -m window -o "$output_DIR"
        ;;
    *"Zona-seleccionada"*)
        "$HYPRSHOT_BIN" -m region -o "$output_DIR"
        ;;
esac

