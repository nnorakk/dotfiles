#!/bin/sh
# Oculta TODAS as janelas do workspace atual (manda para a gaveta "hidden").
# Segunda invocacao traz tudo de volta.

ws=$(hyprctl activeworkspace -j | jq -r '.id')

# Se a gaveta "hidden" ja tem janelas, restaura em vez de ocultar
n_hidden=$(hyprctl clients -j | jq --arg w "special:hidden" '[.[] | select(.workspace.name == $w)] | length')

if [ "$n_hidden" -gt 0 ]; then
    hyprctl clients -j \
        | jq -r --arg w "special:hidden" '.[] | select(.workspace.name == $w) | .address' \
        | while read -r addr; do
              hyprctl dispatch "hl.dsp.window.move({ workspace = $ws, follow = false, window = 'address:$addr' })"
          done
else
    hyprctl clients -j \
        | jq -r --argjson w "$ws" '.[] | select(.workspace.id == $w) | .address' \
        | while read -r addr; do
              hyprctl dispatch "hl.dsp.window.move({ workspace = 'special:hidden', follow = false, window = 'address:$addr' })"
          done
fi
