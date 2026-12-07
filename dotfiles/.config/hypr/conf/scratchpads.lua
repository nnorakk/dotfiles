-- =====================================================================
-- SCRATCHPADS
--
-- A maioria e nativa via "special workspaces": sem processo externo.
-- on_created_empty sobe o app na primeira vez.
--
-- O terminal dropdown (term) usa o pyprland, que anima a descida e esconde
-- ao perder o foco (config em ~/.config/pypr/config.toml). Os demais
-- scratchpads seguem nativos.
-- =====================================================================
local v   = require("conf.vars")
local d   = hl.dsp
local MOD = v.mod

-- --- terminal dropdown  <- super + ctrl + Return
--     Via pyprland: desce do topo + some ao clicar fora. Config em ~/.config/pypr/config.toml.
hl.bind(MOD .. " + CTRL + Return", d.exec_cmd("pypr toggle term"))

-- --- tmux-scratch  <- super + shift + Return
hl.bind(MOD .. " + SHIFT + Return", d.workspace.toggle_special("scratch"))
-- sobe o tmux-scratch na 1a vez que o special:scratch e criado vazio
-- (no 0.57 a regra on_created_empty esta obsoleta; o jeito novo e o evento)
hl.on("workspace.created", function(ws)
    if ws and ws.name == "special:scratch" and ws.is_empty then
        hl.exec_cmd("$HOME/bin/tmux-scratch; kitty --class Scratchtmux")
    end
end)
hl.window_rule({
    match  = { class = "^(Scratchtmux)$" },
    size   = { "monitor_w * 0.9", "monitor_h * 0.6" },
    center = true,
})

-- --- fechar o tmux-scratch  <- super + shift + Escape
hl.bind(MOD .. " + SHIFT + Escape", d.exec_cmd("$HOME/bin/stop-tmux-scratch"))

-- --- gaveta de janelas ocultas
--     alt+I alterna ocultar/reexibir (scripts/winhide.sh); super+D oculta todas
hl.workspace_rule({ workspace = "special:hidden" })

-- --- VPN em scratchpad (opcional; hoje via workspace 8)
-- hl.bind(MOD .. " + CTRL + P", d.workspace.toggle_special("vpn"))
-- hl.workspace_rule({ workspace = "special:vpn", on_created_empty = "kitty --class Vpn -e tmux-vpn-sonicwall.sh" })
