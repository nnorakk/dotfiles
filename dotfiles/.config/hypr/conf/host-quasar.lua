-- =====================================================================
-- HOST: quasar (casa) — 1 monitor (Acer CB242Y, DP-1, 1920x1080)
-- Carregado pelo hyprland.lua quando o hostname e "quasar".
-- =====================================================================
local v = require("conf.vars")

-- --- Monitor -----------------------------------------------------------
-- Monitor unico: nao fixo por desc:/nome. "preferred, auto" pega o que
-- houver na melhor resolucao. Se um dia plugar um segundo, ele so aparece.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- --- Workspaces (1..8 num monitor so) ---------------------------------
-- SEM monitor — com um monitor unico todos caem nele automaticamente.
-- (Na darkstar eles sao pregados por desc: a cada tela; aqui nao precisa.)
for i = 1, 8 do
    hl.workspace_rule({ workspace = tostring(i), default = (i == 1), persistent = true })
end

-- --- Barra (waybar sem o modulo de consultaponto) ---------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("waybar -c ~/.config/hypr/waybar/config-quasar.jsonc -s ~/.config/hypr/waybar/style.css")
    -- atualiza o icone da VPN na hora (dispara SIGRTMIN+8 na waybar em cada
    -- mudanca da interface do tunel SonicWall)
    hl.exec_cmd(v.home .. "/.config/hypr/waybar/scripts/vpn-watch.sh")
end)
