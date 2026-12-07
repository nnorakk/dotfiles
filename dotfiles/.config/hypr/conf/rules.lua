-- =====================================================================
-- WINDOW RULES
--
-- SINTAXE (Hyprland 0.57, Lua):
--   rule({ class = REGEX } , { efeito = valor, ... })
--   -> hl.window_rule({ match = { class = REGEX }, efeito = valor, ... })
--   - match por class ou title (regex).
--   - booleanos:  float / center / pin / fullscreen / no_focus = true
--   - workspace = "N" ou "N silent";  size / move = { L, A } (numeros ou
--     expressoes como "monitor_w * 0.9");  suppress_event = "maximize";
--     idle_inhibit = "fullscreen"
--
-- O class/title do app se descobre com:  hyprctl clients | grep -E 'class|title'
-- =====================================================================

local function rule(match, effects)
    effects.match = match
    return hl.window_rule(effects)
end
local function class(re) return { class = re } end

-- vlc em fullscreen
rule(class("^(vlc)$"), { fullscreen = true })

-- xfreerdp: workspace 8, flutuante, centralizado
rule(class("^(xfreerdp)$"), { workspace = "8", float = true, center = true })

-- rdesktop: workspace 8, fullscreen
rule(class("^(rdesktop)$"), { workspace = "8", fullscreen = true })

-- gnome-calculator: flutuante, posicao fixa
rule(class("^(gnome-calculator)$"), { float = true, move = { 1550, 60 } })

-- Remmina: workspace 7, fullscreen
rule(class("^(org\\.remmina\\.Remmina)$"), { workspace = "7", fullscreen = true })

-- Bashtop / Ranger: flutuantes
rule(class("^(Bashtop)$"), { float = true })
rule(class("^(Ranger)$"),  { float = true })

-- Calendar / Fzfsearch: flutuante, tamanho/posicao fixos, sempre acima
rule(class("^(Calendar)$"),  { float = true, size = { 680, 770 }, move = { 540, 110 }, pin = true })
rule(class("^(Fzfsearch)$"), { float = true, size = { 680, 770 }, move = { 540, 110 }, pin = true })

-- Marcacao: flutuante, centralizado, sempre acima
rule(class("^(Marcacao)$"), { float = true, size = { 980, 770 }, center = true, pin = true })

-- Zathura: flutuante, tamanho/posicao fixos, sempre acima
rule(class("^(org\\.pwmt\\.zathura)$"), { float = true, size = { 980, 1020 }, move = { 540, 40 }, pin = true })

-- Zoiper5: workspace 7 (sem seguir), flutuante, sem roubar o foco
rule(class("^(Zoiper5)$"), { workspace = "7 silent", float = true, no_focus = true })

-- obs: workspace 7, sem seguir
rule(class("^(com\\.obsproject\\.Studio)$"), { workspace = "7 silent" })

-- IRPF / Sxiv: flutuantes
rule(class("^(serpro-ppgd-app-IRPFPGD)$"), { float = true })
rule(class("^(Sxiv)$"),                    { float = true })

-- Vpn: workspace 8 (sem seguir), fullscreen
rule(class("^(Vpn)$"), { workspace = "8 silent", fullscreen = true })

-- Kittyfloat: flutuante, tamanho/posicao fixos
rule(class("^(Kittyfloat)$"), { float = true, size = { 680, 770 }, move = { 540, 110 } })

-- =====================================================================
-- Gerais
-- =====================================================================

-- apps que se auto-maximizam
rule(class(".*"), { suppress_event = "maximize" })

rule(class("^(pavucontrol)$"),          { float = true })
rule(class("^(nm-connection-editor)$"), { float = true })
rule(class("^(blueman-manager)$"),      { float = true })

-- Picture-in-Picture do navegador
rule({ title = "^(Picture-in-Picture)$" }, { float = true, pin = true })

-- Nao suspender a tela vendo video em fullscreen
rule(class(".*"), { idle_inhibit = "fullscreen" })

-- PreselHint: overlay do feedback de preselect (scripts/preselect-hint.sh).
-- Flutuante, sem foco (nao rouba o preselect), sem animacao nem cantos.
rule(class("^(PreselHint)$"), { float = true, no_focus = true, pin = true, animation = "none", rounding = 0 })
