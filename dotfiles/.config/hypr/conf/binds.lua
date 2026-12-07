-- =====================================================================
-- BINDS
--
-- Equivalencias com o hyprlang antigo:
--   bind   -> hl.bind(teclas, dispatcher)
--   binde  -> hl.bind(..., { repeating = true })
--   bindle -> hl.bind(..., { locked = true, repeating = true })
--   bindm  -> hl.bind(..., { mouse = true })
--   exec X -> hl.dsp.exec_cmd(X)          (roda via /bin/sh -c)
-- ATENCAO: action de float/pin/dpms aceita "toggle" | "enable"/"on" |
-- "disable"/"off" — qualquer outro valor ("set", "unset") vira toggle.
-- =====================================================================
local v   = require("conf.vars")
local d   = hl.dsp
local MOD = v.mod
local scr = v.scr

local function k(mods, key)          -- k("SUPER SHIFT", "E") -> "SUPER + SHIFT + E"
    if mods == "" then return key end
    return mods:gsub("%s+", " + ") .. " + " .. key
end
local function exec(cmd) return d.exec_cmd(cmd) end

-- ---------------------------------------------------------------------
-- atalhos independentes do WM
-- ---------------------------------------------------------------------
hl.bind(k(MOD, "Return"), exec(v.term))                                           -- terminal
hl.bind(k(MOD, "space"),  exec("rofi -modi drun,run -show drun -show-icons"))    -- launcher
hl.bind(k(MOD, "Escape"), exec("hyprctl reload"))                                 -- recarrega a config

-- encerrar / recarregar
hl.bind(k(MOD .. " SHIFT", "E"), d.exit())                                        -- encerra a sessao
hl.bind(k(MOD .. " ALT", "R"),   exec("hyprctl reload"))

-- fechar / matar janela
hl.bind(k(MOD, "W"),             d.window.close())
hl.bind(k(MOD .. " SHIFT", "W"), d.window.kill())
hl.bind(k("ALT", "W"),           d.window.close())
hl.bind(k("ALT SHIFT", "W"),     d.window.kill())
-- alternativa em Q (ao lado do W)
hl.bind(k(MOD, "Q"),             d.window.close())                                -- fechar janela
hl.bind(k(MOD .. " SHIFT", "Q"), d.window.kill())                                 -- matar a forca

-- maximizar (monocle)
hl.bind(k(MOD, "M"), d.window.fullscreen({ mode = "maximized" }))

-- manda a janela marcada para a raiz da arvore
hl.bind(k(MOD, "Y"), d.layout("movetoroot"))

-- ---------------------------------------------------------------------
-- estado da janela: tiled / pseudo / floating / fullscreen
-- ---------------------------------------------------------------------
hl.bind(k(MOD, "T"),             d.window.float({ action = "disable" }))          -- settiled
hl.bind(k(MOD .. " SHIFT", "T"), d.window.pseudo())
hl.bind(k(MOD, "S"),             d.window.float({ action = "enable" }))           -- setfloating
hl.bind(k(MOD, "F"),             d.window.fullscreen({ mode = "fullscreen" }))

-- fixar (sticky) em todos os workspaces
hl.bind(k(MOD .. " CTRL", "Y"), d.window.pin())

-- ---------------------------------------------------------------------
-- foco / troca
-- ---------------------------------------------------------------------
local dirs = { H = "left", J = "down", K = "up", L = "right" }
for key, dir in pairs(dirs) do
    hl.bind(k(MOD, key),             d.focus({ direction = dir }))
    hl.bind(k(MOD .. " SHIFT", key), d.window.swap({ direction = dir }))
end

-- ciclar janelas no workspace (preservando fullscreen/monocle, estilo bspwm)
hl.bind(k(MOD, "C"),             exec(scr .. "/cycle-fullscreen.sh"))
hl.bind(k(MOD .. " SHIFT", "C"), exec(scr .. "/cycle-fullscreen.sh prev"))
hl.bind(k("ALT", "C"),           exec(scr .. "/cycle-fullscreen.sh"))
hl.bind(k("ALT SHIFT", "C"),     exec(scr .. "/cycle-fullscreen.sh prev"))

-- workspace anterior / proximo
hl.bind(k(MOD, "bracketleft"),  d.focus({ workspace = "e-1" }))
hl.bind(k(MOD, "bracketright"), d.focus({ workspace = "e+1" }))

-- ultima janela focada
hl.bind(k(MOD, "Tab"), d.focus({ last = true }))

-- ciclar no historico de foco
hl.bind(k(MOD, "O"), d.window.cycle_next({ next = false }))
hl.bind(k(MOD, "I"), d.window.cycle_next())

-- ---------------------------------------------------------------------
-- preselect — direcao onde a proxima janela abre.
-- O wrapper preselect-hint.sh dispara o preselect E mostra um bloco
-- translucido onde a janela vai cair (feedback estilo bspwm).
-- ---------------------------------------------------------------------
local presel = { H = "l", J = "d", K = "u", L = "r", space = "none" }      -- space cancela
for key, dir in pairs(presel) do
    hl.bind(k(MOD .. " CTRL", key), exec(scr .. "/preselect-hint.sh " .. dir))
end

-- proporcao do split do no atual (super+ctrl+{1-9})
for i = 1, 9 do
    hl.bind(k(MOD .. " CTRL", tostring(i)), d.layout("splitratio exact 0." .. i))
end

-- ---------------------------------------------------------------------
-- mover / redimensionar
-- ---------------------------------------------------------------------
local rep = { repeating = true }
local deltas = { H = { -20, 0 }, J = { 0, 20 }, K = { 0, -20 }, L = { 20, 0 } }
for key, xy in pairs(deltas) do
    -- redimensionar (super+alt+hjkl) e o inverso com shift
    hl.bind(k(MOD .. " ALT", key),       d.window.resize({ x = xy[1],  y = xy[2],  relative = true }), rep)
    hl.bind(k(MOD .. " ALT SHIFT", key), d.window.resize({ x = -xy[1], y = -xy[2], relative = true }), rep)
end

-- mover janela flutuante (super + setas)
local arrows = { left = { -40, 0 }, down = { 0, 40 }, up = { 0, -40 }, right = { 40, 0 } }
for key, xy in pairs(arrows) do
    hl.bind(k(MOD, key), d.window.move({ x = xy[1], y = xy[2], relative = true }), rep)
end

-- mouse: alt + botao esq move, alt + botao dir redimensiona
hl.bind(k("ALT", "mouse:272"), d.window.drag(),   { mouse = true })
hl.bind(k("ALT", "mouse:273"), d.window.resize(), { mouse = true })

-- ---------------------------------------------------------------------
-- SUBMAP "apps"  <- super + x; {b,r,c,v,o,p,m,k}
-- O 2o argumento "reset" volta ao mapa normal depois de qualquer bind do
-- submap (antes: um "submap, reset" repetido em cada tecla). Esc sai.
-- ---------------------------------------------------------------------
hl.bind(k(MOD, "X"), d.submap("apps"))
hl.define_submap("apps", "reset", function()
    local light = "kitty -c ~/.config/kitty/gruvbox_light.conf"
    hl.bind("B", exec("kitty --class Bashtop  -e bashtop"))
    hl.bind("R", exec("kitty --class Ranger   -e ranger"))
    hl.bind("C", exec(light .. " --class Calendar -e testecal"))
    hl.bind("V", exec("kitty --class Vim      -e vim"))
    hl.bind("O", exec(light .. " --class Fzfsearch -e fzfsearch"))
    hl.bind("P", exec("kitty --class Vpn      -e tmux-vpn-sonicwall.sh"))
    hl.bind("M", exec("kitty --class Marcacao -o font_size=15 -e consulta_marcacao.sh"))
    hl.bind("K", exec("kitty --class Kittyfloat"))
    hl.bind("escape", d.submap("reset"))
end)

-- ---------------------------------------------------------------------
-- SUBMAP "layout"  <- super + e; {1..9}
-- ---------------------------------------------------------------------
local function set_layout(name)
    return function() hl.config({ general = { layout = name } }) end
end
hl.bind(k(MOD, "E"), d.submap("layout"))
hl.define_submap("layout", "reset", function()
    hl.bind("1", set_layout("dwindle"))                          -- tiled
    hl.bind("2", d.window.fullscreen({ mode = "maximized" }))    -- monocle
    hl.bind("3", set_layout("master"))                           -- even
    hl.bind("6", d.layout("orientationright"))                   -- rtall
    hl.bind("7", d.layout("orientationbottom"))                  -- rwide
    hl.bind("8", d.layout("orientationleft"))                    -- tall
    hl.bind("9", d.layout("orientationtop"))                     -- wide
    hl.bind("escape", d.submap("reset"))
end)

-- ciclar orientacao do layout
hl.bind(k(MOD, "Next"),  d.layout("orientationnext"))
hl.bind(k(MOD, "Prior"), d.layout("orientationprev"))

-- ---------------------------------------------------------------------
-- WORKSPACES
-- ---------------------------------------------------------------------
for i = 1, 10 do
    local key = tostring(i % 10)                                              -- 10 -> tecla 0
    hl.bind(k(MOD, key),                 d.focus({ workspace = i }))
    hl.bind(k(MOD .. " SHIFT", key),     d.window.move({ workspace = i, follow = false }))  -- movetoworkspacesilent
    -- alt + {1-9,0}  -> focar workspace (conjunto alternativo)
    hl.bind(k("ALT", key),               d.focus({ workspace = i }))
    -- super + shift + alt + {1-9,0}  -> enviar a janela e seguir
    hl.bind(k(MOD .. " SHIFT ALT", key), d.window.move({ workspace = i, follow = true }))
end

-- enviar a janela para o outro monitor
hl.bind(k(MOD .. " SHIFT", "equal"), d.window.move({ monitor = "+1" }))

-- ---------------------------------------------------------------------
-- Customizacoes
-- ---------------------------------------------------------------------
-- lockscreen — pidof evita abrir dois lockscreens (mesmo guard nos dois atalhos)
hl.bind(k("ALT SHIFT", "X"), exec("pidof hyprlock || hyprlock"))
hl.bind(k("CTRL ALT", "L"),  exec("pidof hyprlock || hyprlock"))

-- desligar a tela (o sleep evita que o soltar das teclas religue o monitor)
hl.bind(k("ALT SHIFT", "C"), exec([[sleep 0.5 && hyprctl dispatch 'hl.dsp.dpms({ action = "off" })']]))

-- screenshot — captura + anota (satty) + copiar/salvar
hl.bind("Print",            exec(scr .. "/screenshot.sh area"))      -- area, com editor
hl.bind(k("SHIFT", "Print"), exec(scr .. "/screenshot.sh screen"))   -- tela toda, com editor
hl.bind(k("CTRL", "Print"),  exec("GRIMBLAST_HIDE_CURSOR=1 grimblast --notify copysave area"))  -- rapido, sem editor (ver screenshot.sh)

-- inverte o split do no atual
hl.bind(k(MOD .. " SHIFT", "R"), d.layout("togglesplit"))

-- rolar janelas na arvore
hl.bind(k(MOD .. " SHIFT", "D"), d.layout("rollnext"))
hl.bind(k(MOD .. " SHIFT", "A"), d.layout("rollprev"))

-- gaps dinamicos em runtime (super+alt+brackets)
hl.bind(k(MOD .. " ALT", "bracketleft"),  exec(scr .. "/gaps.sh -5"))
hl.bind(k(MOD .. " ALT", "bracketright"), exec(scr .. "/gaps.sh +5"))

-- alternar entre janelas abertas
hl.bind(k(MOD .. " ALT", "space"), exec("rofi -show window"))

-- menu de desktops remotos
hl.bind(k(MOD .. " SHIFT", "space"), exec("~/bin/rofi-remote-desktops.sh"))

-- ocultar / reexibir janela (alterna, como o winhide do bspwm)
hl.bind(k("ALT", "I"), exec(scr .. "/winhide.sh"))
-- oculta TODAS as janelas do workspace
hl.bind(k(MOD, "D"), exec(scr .. "/hide-all.sh"))

-- padding tipo monocle para ultrawide
hl.bind(k(MOD, "N"), exec(scr .. "/ultrawide.sh"))

-- central de notificacoes (swaync)
-- super+N ja e o ultrawide; a central fica no shift e o nao-perturbe no ctrl.
hl.bind(k(MOD .. " SHIFT", "N"), exec("swaync-client -t -sw"))      -- abre/fecha a central (historico)
hl.bind(k(MOD .. " CTRL", "N"),  exec("swaync-client -d -sw"))      -- liga/desliga nao-perturbe

-- ---------------------------------------------------------------------
-- Audio / brilho
-- ---------------------------------------------------------------------
local lrep = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume",  exec("pamixer -i 5"), lrep)
hl.bind("XF86AudioLowerVolume",  exec("pamixer -d 5"), lrep)
hl.bind("XF86AudioMute",         exec("pamixer -t"))
hl.bind("XF86AudioMicMute",      exec("pamixer --default-source -t"))
hl.bind("XF86MonBrightnessUp",   exec("brightnessctl -q s +10%"), lrep)
hl.bind("XF86MonBrightnessDown", exec("brightnessctl -q s 10%-"), lrep)
hl.bind("XF86AudioPlay",         exec("playerctl play-pause"))
hl.bind("XF86AudioNext",         exec("playerctl next"))
hl.bind("XF86AudioPrev",         exec("playerctl previous"))

-- botoes laterais do mouse -> volume
hl.bind("mouse:276", exec("pamixer -i 5"))
hl.bind("mouse:275", exec("pamixer -d 5"))
