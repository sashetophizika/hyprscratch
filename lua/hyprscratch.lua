-- Lua helper for Hyprscratch
-- This file is not intended to be modified by users

local M = {}

local SEP_FIELD = "\u{2C00}"
local SEP_SCRATCHPAD = "\u{2C01}"
local SEP_GROUP = "\u{2C02}"
local SEP_SECTION = "\u{2C03}"

local config = {
    daemon = {},
    scratchpads = {},
    groups = {},
    global_options = {},
    global_rules = {},
}

local function merge(base, override)
    if type(base) ~= "table" or type(override) ~= "table" then
        return {}
    end

    local merged = {}
    for k, v in pairs(base or {}) do
        merged[k] = v
    end
    for k, v in pairs(override or {}) do
        merged[k] = v
    end
    return merged
end

local function sort_keys(t)
    local keys = {}
    for k in pairs(t or {}) do
        keys[#keys + 1] = k
    end
    table.sort(keys)
    return keys
end

local function table_to_string(t)
    if type(t) ~= "table" then
        print("[hyprscratch] rules are not a table")
        return ""
    end

    local parts = {}
    for k, v in pairs(t) do
        local key = type(k) == "string" and string.format("%q", k) or tostring(k)
        local val
        if type(v) == "table" then
            val = table_to_string(v)
        elseif type(v) == "string" then
            val = string.format("%q", v)
        else
            val = tostring(v)
        end
        parts[#parts + 1] = string.format("[%s] = %s", key, val)
    end
    return "{" .. table.concat(parts, ", ") .. "}"
end

local function table_to_options(opts)
    if type(opts) ~= "table" then
        print("[hyprscratch] options are not a table")
        return ""
    end

    local options = ""
    local keys = {
        "pin",
        "cover",
        "persist",
        "sticky",
        "shiny",
        "lazy",
        "show",
        "hide",
        "poly",
        "tiled",
        "group",
        "special",
        "monitor",
        "ephemeral",
    }

    for _, k in ipairs(keys) do
        if opts[k] and type(opts[k]) == "boolean" then
            options = options .. k .. " "
        elseif opts[k] then
            options = options .. k .. " " .. opts[k] .. " "
        end
    end
    return options
end

local function quote(s)
    return "'" .. tostring(s):gsub("'", "'\\''") .. "'"
end

local function payload(name, args)
    return table.concat({
        name,
        tostring(args["title"] or args["class"] or ""),
        tostring(args["command"] or ""),
        table_to_string(merge(config.global_rules, args["rules"])),
        table_to_options(merge(config.global_options, args["options"])),
    }, SEP_FIELD)
end

local function daemon_opts(opts)
    local opts = opts or {}
    local args = {}

    if opts.clean then table.insert(args, "clean") end
    if opts.spotless then table.insert(args, "spotless") end
    if opts.eager then table.insert(args, "eager") end
    if opts.no_auto_reload then table.insert(args, "no-auto-reload") end
    if opts.config then table.insert(args, "--config=" .. opts.config) end

    return table.concat(args, " ")
end

local function validate_config(cfg)
    if type(cfg) ~= "table" then
        print("[hyprscratch] config is not a table")
        return true
    end
    if cfg.daemon and type(cfg.daemon) ~= "table" then
        print("[hyprscratch] daemon is not a table")
        return true
    end
    if cfg.scratchpads and type(cfg.scratchpads) ~= "table" then
        print("[hyprscratch] scratchpads are not a table")
        return true
    end
    if cfg.groups and type(cfg.groups) ~= "table" then
        print("[hyprscratch] groups are not a table")
        return true
    end
    if cfg.global_rules and type(cfg.global_rules) ~= "table" then
        print("[hyprscratch] global rules are not a table")
        return true
    end
    if cfg.global_options and type(cfg.global_options) ~= "table" then
        print("[hyprscratch] global options are not a table")
        return true
    end
    return false
end

local function init()
    local d = config.daemon
    hl.dispatch(hl.dsp.exec_cmd("hyprscratch init " .. daemon_opts(d)))
end

local function parse_scratchpads(scratchpads)
    for _, name in ipairs(sort_keys(config.scratchpads)) do
        table.insert(scratchpads, payload(name, config.scratchpads[name]))
    end
end

local function parse_groups(groups, scratchpads)
    for _, name in ipairs(sort_keys(config.groups)) do
        local group_scratchpads = {}
        for sc_name, sc in pairs(config.groups[name]) do
            if type(sc) == "string" then
                table.insert(group_scratchpads, sc)
            elseif type(sc) == "table" then
                table.insert(scratchpads, payload(tostring(sc_name), sc))
                table.insert(group_scratchpads, tostring(sc_name))
            end
        end
        table.insert(groups,
            name .. SEP_SCRATCHPAD .. table.concat(group_scratchpads, SEP_FIELD))
    end
end

local function reload()
    local scratchpads = {}
    parse_scratchpads(scratchpads)

    local groups = {}
    parse_groups(groups, scratchpads)

    local scratchpads_str = table.concat(scratchpads, SEP_SCRATCHPAD)
    local groups_str = table.concat(groups, SEP_GROUP)

    hl.dispatch(hl.dsp.exec_cmd(
        "hyprscratch populate " .. quote(scratchpads_str .. SEP_SECTION .. groups_str)))
end


local hooked = false
function M.setup(cfg)
    if validate_config(cfg) then
        return
    end

    config.daemon = cfg.daemon or {}
    config.scratchpads = cfg.scratchpads or {}
    config.groups = cfg.groups or {}
    config.global_options = cfg.global_options or {}
    config.global_rules = cfg.global_rules or {}

    if not hooked then
        hl.on("hyprland.start", init)
        hl.on("config.reloaded", reload)
        hooked = true
    end
end

M.toggle = function(name)
    return hl.dsp.exec_cmd("hyprscratch toggle " .. quote(name or ""))
end

M.show = function(name)
    return hl.dsp.exec_cmd("hyprscratch show " .. quote(name or ""))
end

M.hide = function(name)
    return hl.dsp.exec_cmd("hyprscratch hide " .. quote(name or ""))
end

M.menu = function()
    return hl.dsp.exec_cmd("hyprscratch menu rofi")
end

M.cycle = function(mode)
    return hl.dsp.exec_cmd("hyprscratch cycle " .. (mode or ""))
end

M.previous = function(action)
    return hl.dsp.exec_cmd("hyprscratch previous " .. (action or ""))
end

M.hide_all = function()
    return hl.dsp.exec_cmd("hyprscratch hide-all")
end

M.kill_all = function()
    return hl.dsp.exec_cmd("hyprscratch kill-all")
end

M.reload = function()
    reload()
end

return M
