-- =====================================================================
-- Config principal do Hyprland (Lua — Hyprland >= 0.57).
-- O 0.57 removeu o hyprlang: hyprland.conf e conf/*.conf nao sao mais lidos.
-- Tudo vive sob ~/.config/hypr/. Dependencias externas: ~/bin,
-- ~/.config/polybar/*.sh (scripts compartilhados), /etc/environment e
-- ~/.XCompose.
--
-- Os modulos ficam em conf/*.lua e sao carregados com require("conf.x")
-- (a pasta da config ja esta no package.path).
-- API: /usr/share/hypr/stubs/hl.meta.lua | validar: Hyprland --verify-config
-- =====================================================================

local v = require("conf.vars")

-- ---------------------------------------------------------------------
-- POR MAQUINA — monitores, workspaces e a barra do waybar vivem em
-- conf/host-<hostname>.lua, escolhido pelo hostname em tempo de carga:
--     quasar   -> conf/host-quasar.lua     (1 monitor)
--     darkstar -> conf/host-darkstar.lua   (2 monitores)
-- Maquina nova: copie um dos dois para conf/host-<hostname>.lua.
-- ---------------------------------------------------------------------
local ok, err = pcall(require, "conf.host-" .. v.host)
if not ok then
    -- sem config da maquina: monitor generico, e avisa na tela
    hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
    hl.on("hyprland.start", function()
        hl.notification.create({
            text    = "Sem conf/host-" .. v.host .. ".lua (" .. tostring(err) .. ")",
            timeout = 15000,
        })
    end)
end

hl.config({
    -- -----------------------------------------------------------------
    -- ENTRADA
    -- -----------------------------------------------------------------
    input = {
        kb_layout  = "us",
        kb_variant = "intl",            -- US-intl: ' vira dead key -> 'e=é ; 'c=ç via ~/.XCompose
        repeat_delay = 500,
        repeat_rate  = 30,
        numlock_by_default = true,

        follow_mouse  = 1,
        mouse_refocus = false,          -- nao refoca so por passar o mouse sobre a janela

        touchpad = {
            natural_scroll = false,
        },
        sensitivity = 0,
    },

    -- -----------------------------------------------------------------
    -- GERAL
    -- -----------------------------------------------------------------
    general = {
        gaps_in     = 2,                -- meia-distancia entre janelas
        gaps_out    = 4,
        border_size = 5,

        col = {
            active_border   = "rgba(406ea5ee)",   -- borda da janela em foco
            inactive_border = "rgba(4c566aaa)",   -- borda fora de foco
        },

        layout = "dwindle",
        allow_tearing = false,
    },

    dwindle = {
        -- NAO usar "pseudotile" — removido no Hyprland 0.55.4.
        preserve_split = true,          -- mantem a direcao do split quando janelas fecham

        -- ESPIRAL deterministico: 2a a direita, 3a embaixo, 4a a direita, ...
        --   0 = depende do cursor/tamanho | 1 = sempre esq/cima | 2 = sempre dir/baixo
        force_split = 2,
        smart_split = false,            -- off: nao usar quadrante do cursor (quebraria o espiral)

        -- opcional: janela nova entra com 50% da celula (1.0 = meio-a-meio)
        -- default_split_ratio = 1.0,
    },

    decoration = {
        rounding = 0,                   -- sem cantos arredondados
        blur     = { enabled = false }, -- ligue se quiser; custa GPU
        shadow   = { enabled = false },
    },

    animations = {
        enabled = true,
    },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,
        focus_on_activate        = false,   -- complementa o no_focus do Zoiper
        enable_swallow           = true,
        swallow_regex            = "^(kitty)$",
        swallow_exception_regex  = "^(wev|.*[Cc]laude.*)$",
    },

    binds = {
        workspace_back_and_forth = true,
        allow_workspace_cycles   = true,
    },

    cursor = {
        inactive_timeout = 3,           -- esconde o cursor parado apos 3s
        -- cursor por software: no 0.57 o cursor por hardware sumiu (mouse
        -- mexia, seta invisivel). Para testar o hardware de novo: 2 (auto).
        no_hardware_cursors = 1,
    },
})

-- ---------------------------------------------------------------------
-- ANIMACOES
-- ---------------------------------------------------------------------
hl.curve("suave", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.0 } } })
hl.animation({ leaf = "windows",    enabled = true, speed = 4, bezier = "suave" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 4, bezier = "default" })
hl.animation({ leaf = "fade",       enabled = true, speed = 4, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "suave" })

-- WORKSPACES: definidos por maquina em conf/host-<hostname>.lua (ver acima).

-- ---------------------------------------------------------------------
-- AUTOSTART — "hyprland.start" dispara uma vez so (equivale ao exec-once;
-- nao roda de novo no reload). exec_cmd roda via /bin/sh -c.
-- ---------------------------------------------------------------------
hl.on("hyprland.start", function()
    local autostart = {
        "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP",
        "/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1",
        -- waybar: lancada por conf/host-<hostname>.lua (a config difere por maquina)
        "swaync",                                       -- daemon de notificacoes
        "hypridle",                                     -- idle/lock automatico
        "pypr",                                         -- daemon do pyprland (scratchpad term)
        "wl-paste --watch cliphist store",
        v.scr .. "/wallpaper.sh --loop 86400",          -- papel de parede aleatorio, trocado a cada dia
        v.scr .. "/randomize-border.sh --loop 3600",    -- troca a cor da borda de hora em hora
        "nm-applet --indicator",
        "udiskie",
        "pgrep -x dropbox >/dev/null || dropbox",
        v.term,
    }
    for _, cmd in ipairs(autostart) do
        hl.exec_cmd(cmd)
    end
end)

-- ---------------------------------------------------------------------
-- MODULOS — os .lua vivem em conf/
-- ---------------------------------------------------------------------
require("conf.binds")
require("conf.rules")
require("conf.scratchpads")
