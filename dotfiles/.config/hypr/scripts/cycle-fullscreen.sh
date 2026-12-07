#!/bin/sh
# Cicla o foco entre as janelas do workspace preservando o estado de
# fullscreen/monocle da janela atual (comportamento estilo bspwm: com uma
# janela em fullscreen, o "circle" leva o fullscreen junto para a proxima).
#
# Uso: cycle-fullscreen.sh [prev]
#   sem argumento -> proxima janela (cyclenext)
#   "prev"        -> janela anterior (cyclenext prev)

dir="$1"

# Estado atual de fullscreen (enum eFullscreenMode):
#   0 = nenhum, 1 = maximizado (monocle), 2 = fullscreen real
fs=$(hyprctl activewindow -j | jq -r '.fullscreen')

# Hyprland >= 0.57: `hyprctl dispatch` recebe um dispatcher Lua (hl.dsp.*).
if [ "$dir" = "prev" ]; then
    hyprctl dispatch 'hl.dsp.window.cycle_next({ next = false })'
else
    hyprctl dispatch 'hl.dsp.window.cycle_next()'
fi

# Reaplica o mesmo estado na janela recem-focada.
case "$fs" in
    1) hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "set" })' ;;
    2) hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "fullscreen", action = "set" })' ;;
esac
