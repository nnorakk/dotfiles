#!/bin/sh
# Alterna ocultar/reexibir janela, como o ~/bin/winhide do bspwm.
# Gaveta "hidden" vazia: oculta a janela focada.
# Senao: traz de volta a ultima ocultada para o workspace atual.

ws=$(hyprctl activeworkspace -j | jq -r '.id')

# menor focusHistoryID = foco mais recente = ultima janela ocultada
addr=$(hyprctl clients -j \
    | jq -r --arg w "special:hidden" '[.[] | select(.workspace.name == $w)] | min_by(.focusHistoryID) | .address // empty')

# Hyprland >= 0.57: `hyprctl dispatch` recebe um dispatcher Lua (hl.dsp.*).
if [ -z "$addr" ]; then
    hyprctl dispatch "hl.dsp.window.move({ workspace = 'special:hidden', follow = false })"
else
    hyprctl dispatch "hl.dsp.window.move({ workspace = $ws, follow = false, window = 'address:$addr' })"
    hyprctl dispatch "hl.dsp.focus({ window = 'address:$addr' })"
fi
