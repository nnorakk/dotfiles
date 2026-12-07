-- =====================================================================
-- HOST: darkstar (trabalho) — 2 monitores
--   DP-2 = LG ULTRAWIDE 3440x1440  -> principal, esquerda
--   DP-3 = AOC 24P1W1 1920x1080    -> auxiliar, direita
-- Carregado pelo hyprland.lua quando o hostname e "darkstar".
-- desc: e estavel entre reboots (o conector DP-x pode mudar de porta).
-- =====================================================================
local v = require("conf.vars")

local LG  = "desc:LG Electronics LG ULTRAWIDE 210AZPUFE632"
local AOC = "desc:AOC 24P1W1 GNSM7XA014090"

-- --- Monitores ---------------------------------------------------------
hl.monitor({ output = LG,  mode = "preferred", position = "0x0",    scale = 1 })
hl.monitor({ output = AOC, mode = "preferred", position = "3440x0", scale = 1 })
hl.monitor({ output = "",  mode = "preferred", position = "auto",   scale = 1 })  -- fallback p/ qualquer outro

-- --- Workspaces (1..8 no LG ultrawide ; 9,10 no AOC) -------------------
for i = 1, 8 do
    hl.workspace_rule({ workspace = tostring(i), monitor = LG, default = (i == 1), persistent = true })
end
hl.workspace_rule({ workspace = "9",  monitor = AOC, default = true, persistent = true })
hl.workspace_rule({ workspace = "10", monitor = AOC, persistent = true })

hl.on("hyprland.start", function()
    -- --- Barra (waybar cheia, com consultaponto) ----------------------
    hl.exec_cmd("waybar -c ~/.config/hypr/waybar/config.jsonc -s ~/.config/hypr/waybar/style.css")
    -- atualiza o icone da VPN na hora (dispara SIGRTMIN+8 na waybar em cada
    -- mudanca da interface do tunel SonicWall)
    hl.exec_cmd(v.home .. "/.config/hypr/waybar/scripts/vpn-watch.sh")

    -- --- Widgets de fundo (eww) no monitor auxiliar (AOC/DP-3) -------------
    --     So aqui, pois dependem do 2o monitor (o saldo tambem do coletor de ponto).
    --     saldo -> topo-direita;  relogio -> canto inferior-esquerdo.
    --
    --     Um watcher (nao os launchers diretos) cuida disto: faz a abertura inicial
    --     E reabre quando as surfaces somem. Somem porque o dpms off/on do hypridle
    --     (idle) desabilita o output DP-3 e destroi as surfaces layer-shell; o eww
    --     0.5.0 nao as recria e o Hyprland nao emite evento de dpms no socket2 —
    --     dai o polling. O watcher chama scripts/eww-screen.sh (casa o monitor pelo
    --     modelo, com --screen, e confere no hyprctl layers que a surface subiu).
    hl.exec_cmd(v.scr .. "/eww-watch.sh")
end)
