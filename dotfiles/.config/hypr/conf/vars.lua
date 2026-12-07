-- Variaveis compartilhadas entre os modulos (antes: $mod, $term, $scr).
local home = os.getenv("HOME")

local function hostname()
    local f = io.open("/etc/hostname")
    if not f then return "unknown" end
    local h = f:read("*l") or "unknown"
    f:close()
    return (h:gsub("%s+", ""))
end

return {
    mod  = "SUPER",
    term = "kitty",
    home = home,
    scr  = home .. "/.config/hypr/scripts",
    host = hostname(),
}
