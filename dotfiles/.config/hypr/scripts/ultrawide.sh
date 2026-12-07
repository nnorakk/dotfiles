#!/bin/sh
# Reduz a area util em telas ultrawide, inflando gaps_out lateralmente
# (760px de cada lado), o que produz uma coluna central estreita.
# Segunda invocacao restaura os gaps normais.

STATE="${XDG_RUNTIME_DIR:-/tmp}/hypr-ultrawide"
PAD=760

# Hyprland >= 0.57: `hyprctl keyword` nao existe mais; opcoes via hl.config.
if [ -f "$STATE" ]; then
    rm -f "$STATE"
    hyprctl eval 'hl.config({ general = { gaps_out = 4 } })'
else
    touch "$STATE"
    # gaps_out aceita uma tabela por lado
    hyprctl eval "hl.config({ general = { gaps_out = { top = 4, right = $PAD, bottom = 4, left = $PAD } } })"
fi
