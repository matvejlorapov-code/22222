--@hybernation

-- @libs region
local clipboard = require("gamesense/clipboard")
local pui = require("gamesense/pui")
local ffi = require("ffi")
local vector = require("vector")
local csgo_weapons = require("gamesense/csgo_weapons")
local c_entity = require("gamesense/entity")

local tinsert, tremove = table.insert, table.remove

-- nil-cmd debug (rate-limited)
local __nilcmd_dbg = {count = 0, last_t = 0}
local function __dbg_nilcmd(where)
    __nilcmd_dbg.count = __nilcmd_dbg.count + 1
    local now = (globals and globals.realtime and globals.realtime()) or (os and os.clock and os.clock()) or 0
    -- throttle spam
    if (__nilcmd_dbg.count > 20) then return end
    if (now - (__nilcmd_dbg.last_t or 0) < 1) then return end
    __nilcmd_dbg.last_t = now

    local msg = string.format("[!G] setup_command got cmd=nil | where=%s | count=%d | t=%.2f", tostring(where), __nilcmd_dbg.count, now)
    if client and client.log then
        client.log(msg)
    elseif client and client.color_log then
        client.color_log(255, 80, 80, msg)
    else
        print(msg)
    end

    if (__nilcmd_dbg.count <= 5) and debug and debug.traceback then
        local tb = debug.traceback("", 2)
        if client and client.log then client.log(tb) else print(tb) end
    end
end

do
    local _next    = next
    local _rawlen  = rawlen
    local _type    = type
    local _unpack  = unpack

    pui.table = pui.table or {}
    local tbl = pui.table

    tbl.each = function(t, fn)
        local n = _rawlen(t)
        if n > 0 then
            for i = 1, n do
                fn(t[i], i)
            end
        else
            for k, v in _next, t do
                fn(v, k)
            end
        end
        return t
    end

    tbl.push = function(t, v)
        tinsert(t, v)
        return t
    end

    tbl.pop = function(t)
        return tremove(t)
    end

    tbl.clear = function(t)
        local n = _rawlen(t)
        if n > 0 then
            for i = n, 1, -1 do
                t[i] = nil
            end
        end
        for k in _next, t do
            t[k] = nil
        end
        return t
    end

    tbl.copy = function(t)
        local out = {}
        for k, v in _next, t do
            out[k] = v
        end
        return out
    end

    tbl.merge = function(dst, src)
        for k, v in _next, src do
            dst[k] = v
        end
        return dst
    end

    tbl.setdefault = function(t, k, default)
        local v = t[k]
        if v == nil then
            t[k] = default
            return default
        end
        return v
    end

    pui.each = tbl.each

    pui.depend_all = function(targets, ...)
        local args = { ... }
        local disabler = args[1] == true

        local function apply_one(el)
            if _type(el) == "table" and el.__name == "pui::element" then
                if disabler then
                    el:depend(true, _unpack(args, 2))
                else
                    el:depend(_unpack(args, 1))
                end
            end
        end

        if _type(targets) == "table" and targets.__name == "pui::element" then
            apply_one(targets)
            return targets
        end

        pui.traverse(targets, function(el)
            apply_one(el)
        end)

        return targets
    end
end
-- !end

-- @addit
local infos = {
    username = panorama.open().MyPersonaAPI.GetName(),
    build = "Dev"
}

local groups = {
    angles = pui.group("AA", "Anti-aimbot angles"),
    fakelag = pui.group("AA", "Fake lag"),
    other = pui.group("AA", "Other")
}

local cheat = {
        aa = {
            enable = { pui.reference("AA", "Anti-Aimbot angles", "Enabled") },
            pitch = { pui.reference("AA", "Anti-Aimbot angles", "Pitch") },
            yaw = { pui.reference("AA", "Anti-Aimbot angles", "Yaw") },
            base = pui.reference("AA", "Anti-Aimbot angles", "Yaw base"),
            jitter = { pui.reference("AA", "Anti-Aimbot angles", "Yaw jitter") },
            body = { pui.reference("AA", "Anti-Aimbot angles", "Body yaw") },
            edge = pui.reference("AA", "Anti-Aimbot angles", "Edge yaw"),
            fs_body = pui.reference("AA", "Anti-Aimbot angles", "Freestanding body yaw"),
            freestand = pui.reference("AA", "Anti-Aimbot angles", "Freestanding"),
            roll = pui.reference("AA", "Anti-Aimbot angles", "Roll"),
        },
        fakelag = {
            enable = { pui.reference("AA", "Fake lag", "Enabled") },
            amount = pui.reference("AA", "Fake lag", "Amount"),
            variance = pui.reference("AA", "Fake lag", "Variance"),
            limit = pui.reference("AA", "Fake lag", "Limit"),
        },
        aimbot = {
            dt = { pui.reference("Rage", "Aimbot", "Double tap") },
            dt_fakelag = pui.reference("RAGE", "Aimbot", "Double tap fake lag limit"),
            rage_enable = { pui.reference("RAGE", "Aimbot", "Enabled") },
            fakeduck = pui.reference("RAGE", "Other", "Duck peek assist"),
            prefersafe = pui.reference('RAGE', 'Aimbot', 'Prefer safe point'),
            forcesafe = pui.reference('RAGE', 'Aimbot', 'Force safe point'),
            hit_chance = pui.reference("RAGE", "Aimbot", "Minimum hit chance")
        },
        other = {
            slowmo ={ pui.reference("AA", "Other", "Slow motion") },
            legs = pui.reference("AA", "Other", "Leg movement"),
            hs = { pui.reference("AA", "Other", "On shot anti-aim") },
            fp = { pui.reference("AA", "Other", "Fake peek") },
        }
}
-- !end

local function hide_refs(val)
    cheat.aa.enable[1]:set_visible(false)
    cheat.aa.pitch[1]:set_visible(false)
    cheat.aa.pitch[2]:set_visible(false)
    cheat.aa.yaw[1]:set_visible(false)
    cheat.aa.yaw[2]:set_visible(false)
    cheat.aa.base:set_visible(false)
    cheat.aa.freestand:set_visible(false)
    cheat.aa.jitter[1]:set_visible(false)
    cheat.aa.jitter[2]:set_visible(false)
    cheat.aa.body[1]:set_visible(false)
    cheat.aa.body[2]:set_visible(false)
    cheat.aa.edge:set_visible(false)
    cheat.aa.fs_body:set_visible(false)
    cheat.aa.freestand.hotkey:set_visible(false)
    cheat.aa.roll:set_visible(false)
    cheat.fakelag.enable[1]:set_visible(false)
    cheat.fakelag.limit:set_visible(false)
    cheat.fakelag.amount:set_visible(false)
    cheat.fakelag.variance:set_visible(false)
    cheat.other.hs[1]:set_visible(false)
    cheat.other.legs:set_visible(false)
    cheat.other.fp[1]:set_visible(false)
    cheat.other.slowmo[1]:set_visible(false)
end

local notifications = {}

local notifications_last_time = {}
local NOTIF_DEDUP_WINDOW = 0.25

local tabs = {
    home = {},
    visuals = {},
    misc = {},
    aimbot = {}
}

local aa_tabs = {
    builder = {},
    defensive = {},
    hotkeys = {},
    tweaks = {}
}

local counter_notif = 1

local _client_set_cb = client.set_event_callback
local _client_unset_cb = client.unset_event_callback

local gs_event = (function()
    local _next = next
    local _type = type

    local handlers = {}

    local function ensure(event_name)
        local h = handlers[event_name]
        if h then return h end

        local list = {}
        local function wrapper(...)
            for i = 1, #list do
                list[i](...)
            end
        end

        h = { list = list, wrapper = wrapper }
        handlers[event_name] = h
        _client_set_cb(event_name, wrapper)
        return h
    end

    local function on(event_name, fn)
        if _type(event_name) ~= "string" or _type(fn) ~= "function" then
            return fn
        end
        local h = ensure(event_name)
        h.list[#h.list + 1] = fn
        return fn
    end

    local function off(event_name, fn)
        local h = handlers[event_name]
        if not h then return end
        local list = h.list
        for i = #list, 1, -1 do
            if list[i] == fn then
                list[i] = list[#list]
                list[#list] = nil
                break
            end
        end
        if #list == 0 then
            if _client_unset_cb then
                _client_unset_cb(event_name, h.wrapper)
            end
            handlers[event_name] = nil
        end
    end

    local function clear()
        if _client_unset_cb then
            for ev, h in _next, handlers do
                _client_unset_cb(ev, h.wrapper)
            end
        end
        for ev in _next, handlers do
            handlers[ev] = nil
        end
    end

    return {
        on = on,
        off = off,
        clear = clear
    }
end)()

-- @menuelemt

local okoshko = groups.fakelag:combobox("\n", {"Home", "Anti-aimbot angles", "Misc & Visuals"})
tabs.home.switch = groups.angles:combobox("\n", {"Information", "Config", "Change log"})
tabs.home.switch:depend({okoshko, "Home"})

tabs.home.config = {
    list = groups.angles:listbox("Configs", {}),
    textbox = groups.other:textbox("\n"),
    create = groups.other:button("\v • Create"),
    load = groups.angles:button("\v • Load"),
    save = groups.angles:button("\v • Save"),
    export = groups.angles:button("\v • Export"),
    import = groups.angles:button("\v • Import"),
    delete = groups.angles:button("• \aD95148FFDelete")
}

for _, elem in pairs(tabs.home.config) do
    elem:depend({okoshko, "Home"}, {tabs.home.switch, "Config"})
end

tabs.home.info = {
    label = groups.fakelag:label("\aBA55D3FF\t\t\t\t\tInformation"),
    spacer = groups.fakelag:label("\a373737FF\t‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾"),
    welocome = groups.fakelag:label("\aBA55D3FF\t\t\t\tWelcome, " .. infos.username),
    build = groups.fakelag:label("\aBA55D3FF\t\t\t\tYour version: " .. infos.build)
}

for _, elem in pairs(tabs.home.info) do
    elem:depend({okoshko, "Home"}, {tabs.home.switch, "Information"})
end

tabs.changelog = {
changelog = groups.angles:listbox("\n", {"~ Impove delay tweaks logics", "~ Backstab fixed", "~ Imporve optimizations", "+ Delay tweaks", "13.01.2026"})
}

tabs.changelog.changelog:depend({okoshko, "Home"}, {tabs.home.switch, "Change log"})

tabs.visuals.selector = groups.fakelag:slider("\n\n\n", 1, 3, 1, true, "", 1, {"Miscellaneous", "Visuals", "Aimbot"})
tabs.visuals.selector:depend({okoshko, "Misc & Visuals"})

tabs.visuals.elements = {
    thirdperson = {
        enable = groups.angles:checkbox("\v • \rThird person"),
        distance = groups.angles:slider("\n", 20, 250, 20, true, "")
    },
    
    aspect_ratio = {
        enable = groups.angles:checkbox("\v • \rAspect ratio"),
        value = groups.angles:slider("\n\n", 100, 200, 100, true, "%")
    },
    
    vgui_color = groups.angles:checkbox("\v • \rVGUI Color", {128, 128, 128}),

    watermark = {
    mode = groups.angles:combobox("Watermark", {"Disabled", "Left", "Right", "Bottom", "Draggable"}),
    style = groups.angles:combobox("Watermark style", {"Modern", "Default", "Custom"}),
    custom_text = groups.angles:textbox("\n"),
    main_color = groups.angles:checkbox("\v • \rMain color", {128, 128, 128}),
    color_gradient1 = groups.angles:checkbox("\v • \rGradient color 1", {128, 128, 128}),
    color_gradient2 = groups.angles:checkbox("\v • \rGradient color 2", {128, 128, 128}),
    color_text = groups.angles:checkbox("\v • \rText color", {128, 128, 128})
},
    slow_indicator = groups.angles:checkbox("\v • \rSlow-down Indicator", {161, 92, 191}),

    cross_ind = groups.angles:checkbox("\v • \rCrosshair Indicator"),

    viewmodel = {
        enable = groups.angles:checkbox("\v • \rCustom viewmodels (xyz)"),
        fov = groups.angles:slider("Fov", -350, 350, 0, true, 'f', 0.01),
        x = groups.angles:slider("X", -15000, 15000, 0, true, 'X', 0.01),
        y = groups.angles:slider("Y", -15000, 15000, 0, true, 'Y', 0.01),
        z = groups.angles:slider("Z", -15000, 15000, 0, true, 'Z', 0.01)
    },
    
    scope = {
        enable = groups.angles:checkbox("\v • \rCustom scope overlay"),
        settings = groups.angles:checkbox("Scope color", {128, 128, 128}),
        position = groups.angles:slider("\n scope_lines_initial_pos", 0, 500, 190),
        offset = groups.angles:slider("\n scope_lines_offset", 0, 500, 15),
        fade = groups.angles:slider("Fade animation speed", 3, 20, 12, true, 'fr', 1, { [3] = 'Off' })
    }
}


tabs.misc.elements = {
    
    lagcomp = groups.angles:checkbox("\v • \rLagcompbox"),
    
    console_filter = groups.angles:checkbox("\v • \rConsole Filter"),
    
    killsay = groups.angles:checkbox("\v • \rTrashtalk"),
    
    logs = {
        enable = groups.other:checkbox("\v • \rAimbot Logs"),
        variance = groups.other:multiselect("Log variance", "Screen", "Console"),
        duration = groups.other:slider("Log \a373737FF[Duration]", 1, 10, 1, true, "s"),
        anim_speed = groups.other:slider("Log \a373737FF[Animation speed]", 1, 10, 1, true, "s")
    },
    
    animations = {
        enable = groups.angles:checkbox("\v • \rAnimBreakers"),
        ground = groups.angles:combobox("Ground", "None", "Jitter", "Walking", "Static"),
        air = groups.angles:combobox("Aero", "None", "Walking", "Static"),
        additions = groups.angles:multiselect("\aA83030FFAdditions", {"Pitch on land", "Kangaroo", "Blinded", "Earthquake"})
    }
}
-- @misc

pui.depend_all({ tabs.misc.elements.lagcomp, tabs.misc.elements.console_filter, tabs.misc.elements.killsay }, {okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 1})

tabs.misc.elements.logs.enable:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 1})
tabs.misc.elements.logs.variance:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 1}, tabs.misc.elements.logs.enable)
tabs.misc.elements.logs.duration:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 1}, {tabs.misc.elements.logs.variance, "Screen"}, tabs.misc.elements.logs.enable)
tabs.misc.elements.logs.anim_speed:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 1}, {tabs.misc.elements.logs.variance, "Screen"}, tabs.misc.elements.logs.enable)

tabs.misc.elements.animations.enable:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 1})
pui.depend_all({ tabs.misc.elements.animations.ground, tabs.misc.elements.animations.air, tabs.misc.elements.animations.additions }, {okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 1}, tabs.misc.elements.animations.enable)

-- @visualelem

tabs.visuals.elements.thirdperson.enable:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2})
tabs.visuals.elements.thirdperson.distance:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2}, tabs.visuals.elements.thirdperson.enable)

tabs.visuals.elements.aspect_ratio.enable:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2})
tabs.visuals.elements.aspect_ratio.value:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2}, tabs.visuals.elements.aspect_ratio.enable)

tabs.visuals.elements.vgui_color:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2})
tabs.visuals.elements.slow_indicator:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2})

tabs.visuals.elements.watermark.mode:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2})
tabs.visuals.elements.watermark.style:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2}, {tabs.visuals.elements.watermark.mode, "Left", "Right", "Bottom", "Draggable"})
tabs.visuals.elements.watermark.custom_text:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2}, {tabs.visuals.elements.watermark.mode, "Left", "Right", "Bottom", "Draggable"}, {tabs.visuals.elements.watermark.style, "Custom"})
tabs.visuals.elements.watermark.main_color:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2}, {tabs.visuals.elements.watermark.mode, "Left", "Right", "Bottom", "Draggable"}, {tabs.visuals.elements.watermark.style, "Modern"})
tabs.visuals.elements.watermark.color_gradient1:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2}, {tabs.visuals.elements.watermark.mode, "Left", "Right", "Bottom", "Draggable"}, {tabs.visuals.elements.watermark.style, "Default"})
tabs.visuals.elements.watermark.color_gradient2:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2}, {tabs.visuals.elements.watermark.mode, "Left", "Right", "Bottom", "Draggable"}, {tabs.visuals.elements.watermark.style, "Default"})
tabs.visuals.elements.watermark.color_text:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2}, {tabs.visuals.elements.watermark.mode, "Left", "Right", "Bottom", "Draggable"}, {tabs.visuals.elements.watermark.style, "Custom"})

tabs.visuals.elements.viewmodel.enable:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2})
pui.depend_all({ tabs.visuals.elements.viewmodel.fov, tabs.visuals.elements.viewmodel.x, tabs.visuals.elements.viewmodel.y, tabs.visuals.elements.viewmodel.z }, {okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2}, tabs.visuals.elements.viewmodel.enable)

tabs.visuals.elements.scope.enable:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2})
pui.depend_all({ tabs.visuals.elements.scope.settings, tabs.visuals.elements.scope.position, tabs.visuals.elements.scope.offset, tabs.visuals.elements.scope.fade }, {okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2}, tabs.visuals.elements.scope.enable)
tabs.visuals.elements.cross_ind:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2})
-- @aimbot
tabs.aimbot.label = groups.angles:label("\a373737FF                 Aimbot tab")
tabs.aimbot.label:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 3})

tabs.aimbot.elements = {
    auto_hide = {
        enable = groups.other:checkbox("\v • \rAuto hideshots"),
        states = groups.other:multiselect('\nStates', {'Stand', 'Run', 'Walk', 'Crouch', 'Sneak'}),
        avoid = groups.other:multiselect('Avoid', {'Pistols', 'Desert Eagle', 'Auto Snipers', 'Desert Eagle + Crouch'})
    },

    aim_punch_miss = groups.other:checkbox("\v • \rAim punch miss fix")
}

tabs.aimbot.elements.auto_hide.enable:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 3})
tabs.aimbot.elements.auto_hide.states:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 3}, tabs.aimbot.elements.auto_hide.enable)
tabs.aimbot.elements.auto_hide.avoid:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 3}, tabs.aimbot.elements.auto_hide.enable)
tabs.aimbot.elements.aim_punch_miss:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 3})

--@mainaa
local selection = groups.fakelag:slider("\n\n", 1, 4, 1, true, "", 1, {"Builder","Defensive","Hotkeys","Tweaks"})
selection:depend({okoshko, "Anti-aimbot angles"})

ext_states = {"Shared", "Stand", "Running", "Slow-walk", "Aero", "Aero+", "Duck", "Duck+", "On use", "Fakelag", "Freestand"}
defensive_state = {"Stand", "Running", "Slow-walk", "Aero", "Aero+", "Duck", "Duck+"}

aa_tabs.builder.state_selector = groups.angles:combobox("\n", ext_states)
aa_tabs.builder.state_selector:depend({okoshko, "Anti-aimbot angles"}, {selection, 1})

aa_tabs.defensive.state_selector = groups.angles:combobox("\n", defensive_state)
aa_tabs.defensive.state_selector:depend({okoshko, "Anti-aimbot angles"}, {selection, 2})


aa_tabs.hotkeys.elements = {
    freestand = groups.angles:hotkey("Freestanding"),
    edge_yaw = groups.angles:hotkey("\v • \rEdge Yaw"),
    
    manuals = {
        enable = groups.angles:checkbox("\v • \rManuals"),
        type = groups.angles:combobox("\v • \rManual Type", "None", "Jitter", "Opposite", "Static"),
        left = groups.angles:hotkey("\v • \rManual Left"),
        right = groups.angles:hotkey("\v • \rManual Right")
    },
    
    slow_motion = groups.other:hotkey("\v • \rSlow Motion"),
    legs_movement = groups.other:combobox("Leg movement", "Off", "Always slide", "Never slide"),
    osaa = groups.other:hotkey("\v • \rOn Shot Anti-Aim")
}

pui.depend_all({ aa_tabs.hotkeys.elements.edge_yaw, aa_tabs.hotkeys.elements.freestand, aa_tabs.hotkeys.elements.manuals.enable }, {okoshko, "Anti-aimbot angles"}, {selection, 3})
pui.depend_all({ aa_tabs.hotkeys.elements.manuals.type, aa_tabs.hotkeys.elements.manuals.left, aa_tabs.hotkeys.elements.manuals.right }, {okoshko, "Anti-aimbot angles"}, {selection, 3}, aa_tabs.hotkeys.elements.manuals.enable)

pui.depend_all({ aa_tabs.hotkeys.elements.slow_motion, aa_tabs.hotkeys.elements.legs_movement, aa_tabs.hotkeys.elements.osaa }, {okoshko, "Anti-aimbot angles"}, {selection, 3})

-- @aaelem

aa_tabs.tweaks.elements = {
    warmup = {
        enable = groups.angles:checkbox("\v • \rWarmup"),
        mode = groups.angles:slider("\n\n", 1, 3, 1, true, "", 1, {"Off", "Variables", "Disablers"}),
        options = groups.angles:multiselect("\n\n", "Warmup", "Round end"),
        speed = groups.angles:slider("\n", 5, 80, 5, true, "", 1),
        disablers = groups.angles:multiselect("\n\n", "Warmup", "Round end")
    },
    
    anti_backstab = {
        enable = groups.angles:checkbox("\v • \rAnti-Backstab"),
        distance = groups.angles:slider("\n", 100, 400, 100, true, "", 1)
    },
    
    safe_head = {
        enable = groups.angles:checkbox("\v • \rSafe Head"),
        weapon_types = groups.angles:multiselect("\a8A6B73FFWeapon type", {'Knife', 'Taser'}),
        presets = groups.angles:multiselect("\a5A1F1FFF秒 \aA33636FF秒 \aFF4C4CFF秒", {"Air crouch + knife", "Crouch moving + knife"})
    },
    fast_ladder = groups.angles:checkbox("\v • \rFast ladder")
}

aa_tabs.tweaks.elements.warmup.enable:depend({okoshko, "Anti-aimbot angles"}, {selection, 4})
aa_tabs.tweaks.elements.warmup.mode:depend({okoshko, "Anti-aimbot angles"}, {selection, 4}, aa_tabs.tweaks.elements.warmup.enable)
aa_tabs.tweaks.elements.warmup.options:depend({okoshko, "Anti-aimbot angles"}, {selection, 4}, aa_tabs.tweaks.elements.warmup.enable, {aa_tabs.tweaks.elements.warmup.mode, 2})
aa_tabs.tweaks.elements.warmup.speed:depend({okoshko, "Anti-aimbot angles"}, {selection, 4}, aa_tabs.tweaks.elements.warmup.enable, {aa_tabs.tweaks.elements.warmup.mode, 2}, {aa_tabs.tweaks.elements.warmup.options, "Warmup", "Round end"})
aa_tabs.tweaks.elements.warmup.disablers:depend({okoshko, "Anti-aimbot angles"}, {selection, 4}, aa_tabs.tweaks.elements.warmup.enable, {aa_tabs.tweaks.elements.warmup.mode, 3})

aa_tabs.tweaks.elements.anti_backstab.enable:depend({okoshko, "Anti-aimbot angles"}, {selection, 4})
aa_tabs.tweaks.elements.anti_backstab.distance:depend({okoshko, "Anti-aimbot angles"}, {selection, 4}, aa_tabs.tweaks.elements.anti_backstab.enable)

aa_tabs.tweaks.elements.safe_head.enable:depend({okoshko, "Anti-aimbot angles"}, {selection, 4})
aa_tabs.tweaks.elements.safe_head.weapon_types:depend({okoshko, "Anti-aimbot angles"}, {selection, 4}, aa_tabs.tweaks.elements.safe_head.enable)
aa_tabs.tweaks.elements.safe_head.presets:depend({okoshko, "Anti-aimbot angles"}, {selection, 4}, aa_tabs.tweaks.elements.safe_head.enable, {aa_tabs.tweaks.elements.safe_head.weapon_types, "Knife"})
aa_tabs.tweaks.elements.fast_ladder:depend({okoshko, "Anti-aimbot angles"}, {selection, 4})

local builder = {}

for _, state in ipairs(ext_states) do
    local ctx = {}
    ctx.steps_sliders = {}

local sk = groups.angles:label("\t")
sk:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1})

side_at = groups.angles:combobox("\n", {"T", "CT"})
side_at:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1})

ctx.mode = groups.angles:combobox("\n", {"1 - Way", "2 - Way"})
ctx.mode:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1})

probel_three = groups.angles:label("\t")
probel_three:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1})

ctx.one_way = groups.angles:slider("\n", -180, 180, 0, true)
ctx.one_way:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "1 - Way"})

ctx.yaw_label = groups.angles:label(" Yaw offset")
ctx.yaw_label:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"})

ctx.line = groups.angles:label("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
ctx.line:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"})

ctx.pitch = groups.angles:combobox("\n", {"Off", "Minimal", "Down", "Custom"})
ctx.pitch:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"})

ctx.mode_view = groups.angles:combobox("\n", {"Local view", "At targets"})
ctx.mode_view:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"})

probel = groups.angles:label("\t")
probel:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"})

ctx.enbl_rand_l = groups.angles:checkbox("\n")
ctx.enbl_rand_l:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"})

ctx.left_angle = groups.angles:slider("\n", -120, 120, 0, true, "º")
ctx.left_angle:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"})

ctx.random_left = groups.angles:slider("\n", 0, 100, 0, true, "%")
ctx.random_left:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, ctx.enbl_rand_l)

ctx.enbl_rand_r = groups.angles:checkbox("\n")
ctx.enbl_rand_r:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"})

ctx.right_angle = groups.angles:slider("\n", -120, 120, 0, true, "º")
ctx.right_angle:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"})

ctx.random_right = groups.angles:slider("\n", 0, 100, 0, true, "%")
ctx.random_right:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, ctx.enbl_rand_r)

probel = groups.angles:label("\t")
probel:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"})

ctx.yawjitter_label = groups.angles:label(" Additional")
ctx.yawjitter_label:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"})

ctx.line_yawjitter = groups.angles:label("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
ctx.line_yawjitter:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"})

ctx.mode_jitter = groups.angles:combobox("\n", {"-", "Ways", "Center", "Offset", "Skitter", "Spin"})
ctx.mode_jitter:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"})

ctx.jitter_slider = groups.angles:slider("\n", -180, 180, 0, true, "")
ctx.jitter_slider:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.mode_jitter, "Center", "Offset", "Skitter"})

ctx.ways_num = groups.angles:slider("\n", 1, 3, 1, true, "", 1, {"3", "4", "5"})
ctx.ways_num:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.mode_jitter, "Ways"})

ctx.ways3_slider1 = groups.angles:slider("\n", -180, 180, 0, true)
ctx.ways3_slider2 = groups.angles:slider("\n", -180, 180, 0, true)
ctx.ways3_slider3 = groups.angles:slider("\n", -180, 180, 0, true)

ctx.ways3_slider1:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.mode_jitter, "Ways"}, {ctx.ways_num, 1})
ctx.ways3_slider2:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.mode_jitter, "Ways"}, {ctx.ways_num, 1})
ctx.ways3_slider3:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.mode_jitter, "Ways"}, {ctx.ways_num, 1})

ctx.pick_mode = groups.other:combobox("\t\t\t\tFake yaw mode", {"Disabled", "Enabled"})
ctx.pick_mode:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"})

ctx.custom_dec = groups.other:combobox("\n", {"Static", "Jitter"})
ctx.custom_dec:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.pick_mode, "Enabled"})

ctx.static_dec = groups.other:combobox("\n", {"Right", "Left"})
ctx.static_dec:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.pick_mode, "Enabled"}, {ctx.custom_dec, "Static"})

ctx.desync_left = groups.other:slider("\n", 0, 58, 0)
ctx.desync_left:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.custom_dec, "Jitter"})

ctx.desync_right = groups.other:slider("\n", 0, 58, 0)
ctx.desync_right:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.custom_dec, "Jitter"})

ctx.safe_variable = groups.angles:multiselect("\n", {"Height adventure", "Distance"})
ctx.safe_variable:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"})

ctx.distance = groups.angles:slider("\n", 150, 500, 150, true, "u")
ctx.distance:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.safe_variable, "Distance"})

probel = groups.angles:label("\t")
probel:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.custom_dec, "Jitter"})

ctx.fakelag = groups.fakelag:label("\t\t\t\t\t Fake lag")
ctx.fakelag:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"})

ctx.fakelag_mode = groups.fakelag:combobox("\n", {"Maximum", "Dynamic", "Jitter", "Random", "Switch"})
ctx.fakelag_mode:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"})

ctx.fakelag_maximum = groups.fakelag:slider("\n", 1, 14, 14, true, "t")
ctx.fakelag_maximum:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.fakelag_mode, "Maximum", "Dynamic"})

ctx.delay_label = groups.angles:label(" Delayed")
ctx.delay_label:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.custom_dec, "Jitter"})

ctx.line = groups.angles:label("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
ctx.line:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.custom_dec, "Jitter"})

ctx.delay_mode = groups.angles:combobox("\n", {"Default", "Random", "Steps"})
ctx.delay_mode:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.custom_dec, "Jitter"})

probel = groups.angles:label("\t")
probel:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.custom_dec, "Jitter"})

ctx.delay_modes = groups.angles:combobox("\n", {"Time", "Choke"})
ctx.delay_modes:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.custom_dec, "Jitter"})

ctx.time_mode = groups.angles:combobox("\n", {"Local", "Server"})
ctx.time_mode:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.custom_dec, "Jitter"}, {ctx.delay_modes, "Time"})

ctx.delay_time = groups.angles:slider("\n", 1, 24, 1, true, "t", 1, {"Off"})
ctx.delay_time:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.delay_mode, "Default"}, {ctx.custom_dec, "Jitter"})

ctx.delay_1 = groups.angles:slider("\n", 1, 24, 1, true, "t", 1, {"Off"})
ctx.delay_1:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.delay_mode, "Random"}, {ctx.custom_dec, "Jitter"})

ctx.delay_2 = groups.angles:slider("\n", 1, 24, 1, true, "t", 1, {"Off"})
ctx.delay_2:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.delay_mode, "Random"}, {ctx.custom_dec, "Jitter"})

ctx.step = groups.angles:slider("\n", 1, 10, 1)
ctx.step:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "2 - Way"}, {ctx.delay_mode, "Steps"}, {ctx.custom_dec, "Jitter"})

ctx.defensive_enable = groups.angles:checkbox("Enabled")
ctx.defensive_enable:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 2})

ctx.defensive_pitch = groups.angles:combobox("\n", {"Up", "Down", "Random"})
ctx.defensive_pitch:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 2}, defensive_enable)

ctx.defensive_yaw = groups.angles:combobox("\n", {"Spin", "180"})
ctx.defensive_yaw:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 2}, defensive_enable)

for i = 1, 10 do
    ctx.steps_sliders[i] = groups.angles:slider("\n", 1, 24, 1, true, "t", 1, {"Off"})
    
    ctx.steps_sliders[i]:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, {ctx.delay_mode, "Steps"})
    ctx.steps_sliders[i]:set_visible(false)
end

ctx.step:set_callback(function(self)
    local count = self:get()
    for i = 1, 10 do
        ctx.steps_sliders[i]:set_visible(i <= count)
    end
end)

ctx.combo1 = groups.angles:combobox("\n", {"Off", "Center", "Offset", "Random", "Skitter"})
ctx.combo1:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "1 - Way"})

ctx.yawjit = groups.angles:slider("\n", -180, 180, 0, true)
ctx.yawjit:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "1 - Way"}, {ctx.combo1, "Center", "Offset", "Random", "Skitter"})

builder [state] = ctx
end

local function get_local_state(cmd, caller)
    local me = entity.get_local_player()
    if me == nil then return "Shared" end

    local vx, vy = entity.get_prop(me, "m_vecVelocity")
    local velocity = math.floor(math.sqrt(vx * vx + vy * vy) + 0.5)
    local flags = entity.get_prop(me, "m_fFlags")
    local on_ground = bit.band(flags, bit.lshift(1, 0)) ~= 0
    local is_ducked = bit.band(flags, bit.lshift(1, 1)) ~= 0

    if cmd == nil then
        _G.__G_cmd_nil_count = (_G.__G_cmd_nil_count or 0) + 1
        local c = _G.__G_cmd_nil_count
        if c <= 10 or (c % 50 == 0) then
            client.color_log(255, 80, 80, string.format("[!G] cmd=nil in get_local_state from=%s (count=%d)", tostring(caller), c))
        end
        return "Shared"
    end
    local in_air = cmd.in_jump == 1

    local stand   = not in_air and not is_ducked and on_ground and velocity < 2
    local running = not in_air and not is_ducked and on_ground and not stand and velocity > 10

    local aerop = is_ducked and (not on_ground or in_air)
    
    local in_duck = is_ducked and on_ground and not in_air and not running

    local duckp   = is_ducked and on_ground and not in_air and velocity >= 2

    local fakelag = on_ground and (globals.chokedcommands() > 1)
    
    local freestand = false
    do
        local fs = cheat and cheat.aa and cheat.aa.freestand
        if fs and fs.hotkey and fs.get then
            local enabled = fs:get()
            if enabled then
                local hk = fs.hotkey:get()
                if type(hk) == "table" then
                    freestand = hk[1] == true
                else
                    freestand = hk == true
                end
            end
        end
    end

    if freestand then return "Freestand" end
    if aerop   then return "Aero+"   end
    if in_air    then return "Aero"    end
    if duckp   then return "Duck+"   end
    if in_duck then return "Duck"    end
    if running then return "Running" end
    if stand   then return "Stand"   end
    if fakelag then return "Fakelag" end
    return "Shared"
end

local function warmup_antiaim()
   gamerulesproxy = entity.get_all('CCSGameRulesProxy')[1]
   warmup = entity.get_prop(gamerulesproxy,'m_bWarmupPeriod')

    if warmup == 1 and aa_tabs.tweaks.elements.warmup.options:get("Warmup") and aa_tabs.tweaks.elements.warmup.enable:get() then
    cheat.aa.pitch[1]:override("Custom")
    cheat.aa.pitch[2]:override(0)
    cheat.aa.enable:override(true)
    cheat.aa.yaw[1]:override("Spin")
    cheat.aa.body[1]:override("Off")
    cheat.aa.yaw[2]:override(aa_tabs.tweaks.elements.warmup.speed:get())
    end
end

local function normalize_yaw(yaw)
    while yaw < -180 do
        yaw = yaw + 360
    end
    while yaw > 180 do
        yaw = yaw - 360
    end
    return yaw
end

local function clamp(value, min, max)
    if value < min then
        return min
    elseif value > max then
        return max
    end
    return value
end

local sended = 0
local switch = false

local function maxdelta()
    local lpplayer = c_entity.get_local_player()
    local anm = lpplayer:get_anim_state()
    local duckamount = anm.duck_amount
    local speedfraction = math.max(0, math.min(anm.feet_speed_forwards_or_sideways, 1))
    local speedfactor = math.max(0, math.min(1, anm.feet_speed_unknown_forwards_or_sideways))
    local st1 = ((anm.stop_to_full_running_fraction * -0.30000001) - 0.19999999) * speedfraction + 1.0
    if duckamount > 0 then
        st1 = st1 + ((duckamount * speedfactor)*(0.5 - st1))
    end
    local des = anm.max_yaw * st1
    return clamp(des, 0, 58)
end

local function desync(cmd, side)
    local lplayer = entity.get_local_player()
    if lplayer == nil then return end
    lpplayer = c_entity.get_local_player()
    local anim_state = lpplayer:get_anim_state()
    local my_weapon = entity.get_player_weapon(lplayer)
    local curtime = globals.curtime()
    local can_shoot = false
    local nading = false
    local state = get_local_state(cmd)
    local ctx = builder[state] or builder["Shared"]

    if my_weapon ~= nil then
        local weapon = csgo_weapons(my_weapon)
        if weapon.is_revolver then
            can_shoot = curtime > entity.get_prop(my_weapon, "m_flNextPrimaryAttack")
        elseif weapon.is_melee_weapon then
            can_shoot = curtime > math.max(entity.get_prop(lplayer, "m_flNextAttack"), entity.get_prop(my_weapon, "m_flNextPrimaryAttack"), entity.get_prop(my_weapon, "m_flNextSecondaryAttack")) - globals.tickinterval()
        elseif weapon.is_grenade then
            can_shoot = false
        else
            can_shoot = curtime > math.max(entity.get_prop(lplayer, "m_flNextAttack"), entity.get_prop(my_weapon, "m_flNextPrimaryAttack"), entity.get_prop(my_weapon, "m_flNextSecondaryAttack"))
        end
        if weapon.is_grenade and entity.get_prop(my_weapon, "m_fThrowTime") > 0 then nading = true end
    end

    if cmd.in_attack == 1 and can_shoot or nading then 
        return 
    end

    local curside = switch and 1 or -1
    local desync_left = ctx.desync_left:get()
    local desync_right = ctx.desync_right:get()
    local desync_value = switch and desync_right or desync_left

    if cmd.chokedcommands == 0 then
        local angle = (maxdelta(lplayer) * curside)
        cmd.yaw = normalize_yaw(anim_state.eye_angles_y + (angle * side) + (desync_value * curside))
        cmd.allow_send_packet = false
    end
end

local function builder_aa(cmd)
    local me = entity.get_local_player()
    local state = get_local_state(cmd, "builder_aa")
    if me == nil then return end

    local ctx = builder[builder[state] and state or "Shared"]
    
    cheat.aa.pitch[1]:override("Down")
    cheat.aa.yaw[1]:override("180")
    cheat.aa.roll:override(0)
    cheat.aa.enable[1]:override(true)

    local choke = cmd.chokedcommands

if choke == 0 then
    sended = sended + 1

    local delay_mode = ctx.delay_mode:get()

    if delay_mode == 0 then
        switch = not switch
    else
        if delay_mode == "Default" then
            local d = ctx.delay_time:get()
            if d > 0 and sended % d == 0 then
                switch = not switch
            end

        elseif delay_mode == "Random" then
            local d1 = ctx.delay_1:get()
            local d2 = ctx.delay_2:get()
            if d1 > 0 and d2 >= d1 then
                local rnd = math.random(d1, d2)
                if rnd > 0 and sended % rnd == 0 then
                    switch = not switch
                end
            end

        elseif delay_mode == "Steps" then
        local step_count = ctx.step:get()
        if step_count > 0 and step_count <= 10 then
        local random_step = math.random(1, step_count)
        local step_value = ctx.steps_sliders[random_step] and ctx.steps_sliders[random_step]:get()
        
        if step_value > 0 and sended % step_value == 0 then
            switch = not switch
               end
            end
         end
      end
   end


    if ctx.pick_mode:get() == "Disabled" then
        cheat.aa.body[1]:override("Off")
    elseif ctx.custom_dec:get() == "Jitter" then
        cheat.aa.body[1]:override("Off")
        desync(cmd, 1)
    elseif ctx.static_dec:get() == "Right" then
        cheat.aa.body[1]:override("Static")
        cheat.aa.body[2]:override(-1)
    elseif ctx.static_dec:get() == "Left" then
        cheat.aa.body[1]:override("Static")
        cheat.aa.body[2]:override(1)
    end

    if ctx.fakelag_mode:get() == "Maximum" then
        cheat.fakelag.enable[1]:override(true)
        cheat.fakelag.amount:override("Maximum")
        cheat.fakelag.variance:override(0)
        cheat.fakelag.limit:override(ctx.fakelag_maximum:get())
    end

    if ctx.mode_view:get() == "Local view" then
        cheat.aa.base:override("Local view")
    elseif ctx.mode_view:get() == "At targets" then
        cheat.aa.base:override("At targets")
    end
    
    if ctx.pitch:get() == "Minimal" then
        cheat.aa.pitch[1]:override("Minimal")
    elseif ctx.pitch:get() == "Off" then
        cheat.aa.pitch[1]:override("Off")
    elseif ctx.pitch:get() == "Down" then
        cheat.aa.pitch[1]:override("Down")
    end

    if ctx.mode_jitter:get() == "Center" then
        cheat.aa.jitter[1]:override("Center")
        cheat.aa.jitter[2]:override(ctx.jitter_slider:get())
    elseif ctx.mode_jitter:get() == "Skitter" then
        cheat.aa.jitter[1]:override("Skitter")
        cheat.aa.jitter[2]:override(ctx.jitter_slider:get())
    end

    local left = ctx.left_angle:get()
    local right = ctx.right_angle:get()
    local random_left = ctx.random_left:get()
    local random_right = ctx.random_right:get()
    
    local left_var = left * (random_left / 100)
    local right_var = right * (random_right / 100)
    
    local random_left = left + math.random(-left_var, left_var)
    local random_right = right + math.random(-right_var, right_var)
    
    if ctx.enbl_rand_l:get() or ctx.enbl_rand_r:get() then
        main_offset = switch and random_right or random_left
    else
        main_offset = switch and right or left
    end
    cheat.aa.yaw[2]:override(main_offset)

    -- if ctx.pick_mode:get() == "Enabled" and ctx.custom_dec:get() == "Jitter" then
    -- cheat.aa.body[1]:override("Static")
    -- cheat.aa.body[2]:override(switch and -120 or 120)
    -- end
end

local function handle_bind_aa()
    local fs = aa_tabs.hotkeys.elements.freestand
    local hk = cheat.aa.freestand.hotkey

    if fs:get() then
        cheat.aa.freestand:override(true)

        local v = hk:get()
        if type(v) == "table" then
            v[2] = 0 -- "Always on"
            hk:override(v)
        end
    else
        cheat.aa.freestand:override(false)
    end

    local osaa = aa_tabs.hotkeys.elements.osaa
    if osaa:get() then
        cheat.other.hs[1]:override(true)
    else
        cheat.other.hs[1]:override(false)
    end
end
    local function safe_knife(cmd)
        local state = get_local_state(cmd)
        local me = entity.get_local_player()
        local weapon = entity.get_player_weapon(me)

        if me == nil then return end
        if not weapon then return end
    
        local class = entity.get_classname(weapon)
    
        if not aa_tabs.tweaks.elements.safe_head.enable:get() then return end
    
        local lp_x, lp_y, lp_z = entity.get_origin(me)
        if not lp_x then return end
    
        local enemies = entity.get_players(true)
        local closest_enemy = nil
        local closest_dist = math.huge
    
        for i = 1, #enemies do
            local enemy = enemies[i]
            local ex, ey, ez = entity.get_origin(enemy)
            if ex then
                local dx = ex - lp_x
                local dy = ey - lp_y
                local dz = ez - lp_z
                local dist2 = dx*dx + dy*dy + dz*dz
                if dist2 < closest_dist then
                    closest_dist = dist2
                    closest_enemy = enemy
                end
            end
        end

        local is_safe_head = true
    
        if closest_enemy then
            local _, _, enemy_z = entity.get_origin(closest_enemy)
            if enemy_z and lp_z then
                if enemy_z > lp_z then
                    is_safe_head = false
                else
                    is_safe_head = true
                end
            end
        end

        if class == "CKnife" and aa_tabs.tweaks.elements.safe_head.enable:get() and aa_tabs.tweaks.elements.safe_head.weapon_types:get("Knife") and state == "Aero+" and is_safe_head and aa_tabs.tweaks.elements.safe_head.presets:get("Air crouch + knife") then
            cheat.aa.yaw[1]:override("180")
            cheat.aa.yaw[2]:override("0")
            cheat.aa.jitter[1]:override("Off")
            cheat.aa.pitch[1]:override("Custom")
            cheat.aa.pitch[2]:override(89)
            cheat.aa.body[1]:override("Off")

        elseif class == "CKnife" and aa_tabs.tweaks.elements.safe_head.enable:get() and aa_tabs.tweaks.elements.safe_head.weapon_types:get("Knife") and state == "Duck+" and is_safe_head and aa_tabs.tweaks.elements.safe_head.presets:get("Crouch moving + knife") then
            cheat.aa.yaw[1]:override("180")
            cheat.aa.yaw[2]:override("0")
            cheat.aa.jitter[1]:override("Off")
            cheat.aa.pitch[1]:override("Custom")
            cheat.aa.pitch[2]:override(89)
            cheat.aa.body[1]:override("Off")
        end
    end

local function anti_stab()
    local me = entity.get_local_player()
    if not aa_tabs.tweaks.elements.anti_backstab.enable:get() then return end
    if me == nil then return end
    local dist_backstab = aa_tabs.tweaks.elements.anti_backstab.distance:get()
    local lp_origin = vector(entity.get_origin(me))
    local enemies = entity.get_players(true)
    for i = 1, #enemies do
        local enemy = enemies[i]
        local enemy_weapon = entity.get_player_weapon(enemy)
        if enemy_weapon and entity.get_classname(enemy_weapon) == "CKnife" then
            if vector(entity.get_origin(enemy)):dist2d(lp_origin) < dist_backstab then
                cheat.aa.yaw[1]:override("180")
                cheat.aa.yaw[2]:override("180")
                cheat.aa.body[1]:override("Off")
                return
            end
        end
    end
end

local ticks = {}

ticks.runc = function(cmd)
    ticks.current_cmd = cmd.command_number
end
ticks.tickcalc = function(cmd)
    if cmd.command_number == ticks.current_cmd then
        ticks.current_cmd = nil;
        local tbase = entity.get_prop(entity.get_local_player(), "m_nTickBase")
        if ticks.tickbase_max ~= nil then
            ticks.tickbase_diff = tbase - ticks.tickbase_max
        end
        ticks.tickbase_max = math.max(tbase, ticks.tickbase_max or 0)
    end
end

local function defensive(cmd)
    local state = get_local_state(cmd)
    local ctx = builder[builder[state] and state or "Shared"]
    local defensive = ticks.tickbase_diff ~= nil and ticks.tickbase_diff

    if defensive and ctx.defensive_enable:get() then

    if ctx.defensive_pitch:get() == "Up" then
        cheat.aa.pitch[1]:override("Up")
    if ctx.defensive_yaw:get() == "Spin" then
        cheat.aa.yaw[1]:override("Spin")
        cheat.aa.yaw[2]:override(10)
    end
end
end
end
local function thirdperson()
    local original_dist = tonumber(client.get_cvar("cam_idealdist"))
    if tabs.visuals.elements.thirdperson.enable:get() then
        cvar.c_mindistance:set_int(tabs.visuals.elements.thirdperson.distance:get())
        cvar.c_maxdistance:set_int(tabs.visuals.elements.thirdperson.distance:get())
    else
        cvar.c_mindistance:set_int(original_dist)
        cvar.c_maxdistance:set_int(original_dist)
    end
end

gs_event.on("setup_command", function(cmd)
    if cmd == nil then __dbg_nilcmd("setup_command#1") return end
    local me = entity.get_local_player()
    if not aa_tabs.tweaks.elements.fast_ladder:get() then return end
    if aa_tabs.tweaks.elements.fast_ladder:get() then
        if me == nil then
            return
        end

        if entity.get_prop(me, 'm_MoveType') ~= 9 then
            return
        end

        local weapon = entity.get_player_weapon(me)
        if weapon == nil then
            return
        end
        local throw_time = entity.get_prop(weapon, 'm_fThrowTime')
        if throw_time ~= nil and throw_time ~= 0 then
            return
        end

        if cmd.forwardmove > 0 then
            if cmd.pitch < 45 then
                cmd.pitch = 89
                cmd.in_moveright = 1
                cmd.in_moveleft = 0
                cmd.in_forward = 0
                cmd.in_back = 1

                if cmd.sidemove == 0 then
                    cmd.yaw = cmd.yaw + 90
                end
                if cmd.sidemove < 0 then
                    cmd.yaw = cmd.yaw + 150
                end
                if cmd.sidemove > 0 then
                    cmd.yaw = cmd.yaw + 30
                end
            end
        elseif cmd.forwardmove < 0 then
            cmd.pitch = 89
            cmd.in_moveleft = 1
            cmd.in_moveright = 0
            cmd.in_forward = 1
            cmd.in_back = 0

            if cmd.sidemove == 0 then
                cmd.yaw = cmd.yaw + 90
            end
            if cmd.sidemove > 0 then
                cmd.yaw = cmd.yaw + 150
            end

            if cmd.sidemove < 0 then
                cmd.yaw = cmd.yaw + 30
            end
        end  
    else
        return
    end
end)

local function push_notification(format_string, ...)
    local formatted_text
    if select('#', ...) > 0 then
        formatted_text = string.format(format_string, ...)
    else
        formatted_text = format_string
    end

    local now = globals.realtime()
    local last = notifications_last_time[formatted_text]
    if last ~= nil and (now - last) < NOTIF_DEDUP_WINDOW then
        return
    end
    notifications_last_time[formatted_text] = now

    tinsert(notifications, {
        text = formatted_text,
        start_time = now,
        lifetime = tabs.misc.elements.logs.duration:get()
    })
end

client.set_event_callback("level_init", function()
    ticks.tickbase_max = nil
    ticks.tickbase_diff = nil
end)

client.set_event_callback("predict_command", ticks.tickcalc)

client.set_event_callback("level_init", function()
    ticks.tickbase_max = nil
    ticks.tickbase_diff = nil
end)

client.set_event_callback("predict_command", ticks.tickcalc)

client.set_event_callback("run_command", function(cmd)
    ticks.runc(cmd)
end)

local function setup_commands(cmd)
    safe_knife(cmd)
    warmup_antiaim()
    builder_aa(cmd)
    anti_stab()
    handle_bind_aa()
    thirdperson()
    defensive(cmd)
end

gs_event.on("paint", function()
    if not tabs.misc.elements.logs.enable:get() then return end
    if #notifications == 0 then return end

    local screen_w, screen_h = client.screen_size()
    local base_y = math.floor(screen_h * 0.6)

    local time = globals.realtime()
    local y_offset = 0

    for i = #notifications, 1, -1 do
        local n = notifications[i]

        local elapsed = time - n.start_time
        if elapsed >= n.lifetime then
            table.remove(notifications, i)
        else
            local life_frac = 1 - (elapsed / n.lifetime)
            if life_frac < 0 then
                life_frac = 0
            elseif life_frac > 1 then
                life_frac = 1
            end

            local alpha = math.floor(255 * life_frac)

            local text_w, text_h = renderer.measure_text("b", n.text)
            local x = math.floor(screen_w * 0.5 - text_w / 2)
            local y = base_y + y_offset

            renderer.text(x, y, 255, 255, 255, alpha, "b", 0, n.text)

            y_offset = y_offset + text_h + 4
        end
    end
end)

local function log_visibility()
    if not tabs.misc.elements.logs.enable:get() then
        return false, false
    end

    local variance = tabs.misc.elements.logs.variance
    return variance:get("Screen"), variance:get("Console")
end

local log_rl = {
    last_msg = nil,
    last_msg_time = 0,
    dup_count = 0,

    window_start = 0,
    window_count = 0,
    dropped = 0
}

local function log_rl_time()
    if globals and globals.realtime then
        return globals.realtime()
    elseif globals and globals.curtime then
        return globals.curtime()
    end
    return 0
end

local function log_event(data)
    local to_screen, to_console = log_visibility()
    if not to_screen and not to_console then
        return
    end

    if to_screen and data.screen then
        push_notification(data.screen)
    end

    if not (to_console and data.console) then
        return
    end

    local now = log_rl_time()
    local msg = data.console

    if now - log_rl.window_start > 1.0 then
        if log_rl.dropped > 0 then
            log_rl.dropped = 0
        end
        log_rl.window_start = now
        log_rl.window_count = 0
    end

    if log_rl.window_count >= 6 then
        log_rl.dropped = log_rl.dropped + 1
        return
    end

    if log_rl.last_msg == msg and (now - log_rl.last_msg_time) < 0.75 then
        log_rl.dup_count = log_rl.dup_count + 1
        return
    end

    if log_rl.dup_count > 0 then
        log_rl.dup_count = 0
    end

    if data.color then
        client.color_log(data.color[1], data.color[2], data.color[3], msg)
    else
        print(msg)
    end

    log_rl.window_count = log_rl.window_count + 1
    log_rl.last_msg = msg
    log_rl.last_msg_time = now
end

local function set_aspect_ratio(aspect_ratio_multiplier)
	local screen_width, screen_height = client.screen_size()
	local aspectratio_value = (screen_width*aspect_ratio_multiplier)/screen_height

	if aspect_ratio_multiplier == 1 then
		aspectratio_value = 0
	end
	client.set_cvar("r_aspectratio", tonumber(aspectratio_value))
end

local function gcd(m, n)
	while m ~= 0 do
		m, n = math.fmod(n, m), m
	end

	return n
end

local screen_width, screen_height, aspect_ratio_reference

local function on_aspect_ratio_changed()
	local aspect_ratio = tabs.visuals.elements.aspect_ratio.value:get()*0.01
	aspect_ratio = 2 - aspect_ratio
	set_aspect_ratio(aspect_ratio)
end

local multiplier = 0.01
local steps = 200

local function setup(screen_width_temp, screen_height_temp)
	screen_width, screen_height = screen_width_temp, screen_height_temp
	local aspect_ratio_table = {}

	for i=1, steps do
		local i2=(steps-i)*multiplier
		local divisor = gcd(screen_width*i2, screen_height)
		if screen_width*i2/divisor < 100 or i2 == 1 then
			aspect_ratio_table[i] = screen_width*i2/divisor .. ":" .. screen_height/divisor
		end
	end

	tabs.visuals.elements.aspect_ratio.value:set_callback(on_aspect_ratio_changed)
end
setup(client.screen_size())

local function on_paint(ctx)
	local screen_width_temp, screen_height_temp = client.screen_size()
	if screen_width_temp ~= screen_width or screen_height_temp ~= screen_height then
		setup(screen_width_temp, screen_height_temp)
	end
end
gs_event.on("paint", on_paint)

ffi.cdef [[
	typedef int(__thiscall* get_clipboard_text_count)(void*);
	typedef void(__thiscall* set_clipboard_text)(void*, const char*, int);
	typedef void(__thiscall* get_clipboard_text)(void*, int, const char*, int);
    typedef bool(__thiscall* console_is_visible)(void*);
]]

local function vguicolor()
    local me = entity.get_local_player()
local engine_client = ffi.cast(ffi.typeof("void***"), client.create_interface("engine.dll", "VEngineClient014"))
local console_is_visible = ffi.cast("console_is_visible", engine_client[0][11])
local materials = { "vgui_white", "vgui/hud/800corner1", "vgui/hud/800corner2", "vgui/hud/800corner3", "vgui/hud/800corner4" }

    if me == nil then return end
    if (console_is_visible(engine_client)) then
        local r, g, b, a = 255, 255, 255, 255
        if tabs.visuals.elements.vgui_color:get() then
            r, g, b, a = tabs.visuals.elements.vgui_color:get_color()
        end
        for i=1, #materials do
            local mat = materials[i]
            local m = materialsystem and materialsystem.find_material and materialsystem.find_material(mat)
            if m ~= nil and m ~= ffi.NULL then
                m:alpha_modulate(a)
                m:color_modulate(r, g, b)
            end
        end
    else
        for i=1, #materials do
            local mat = materials[i]
            local m = materialsystem and materialsystem.find_material and materialsystem.find_material(mat)
            if m ~= nil and m ~= ffi.NULL then
                m:alpha_modulate(255)
                m:color_modulate(255, 255, 255)
            end
        end
    end
end

gs_event.on("paint_ui", function()
    vguicolor()
end)

local num_format = function(b) local c=b%10;if c==1 and b~=11 then return b..'st'elseif c==2 and b~=12 then return b..'nd'elseif c==3 and b~=13 then return b..'rd'else return b..'th'end end
local hitgroup_names = { 'generic', 'head', 'chest', 'stomach', 'left arm', 'right arm', 'left leg', 'right leg', 'neck', '?', 'gear' }
local weapon_to_verb = { knife = 'Knifed', hegrenade = 'Naded', inferno = 'Burned' }

local classes = {
    net_channel = function()
        local this = { }

        local class_ptr = ffi.typeof('void***')
        local engine_client = ffi.cast(class_ptr, client.create_interface("engine.dll", "VEngineClient014"))
        local get_channel = ffi.cast("void*(__thiscall*)(void*)", engine_client[0][78])

        local netc_bool = ffi.typeof("bool(__thiscall*)(void*)")
        local netc_bool2 = ffi.typeof("bool(__thiscall*)(void*, int, int)")
        local netc_float = ffi.typeof("float(__thiscall*)(void*, int)")
        local netc_int = ffi.typeof("int(__thiscall*)(void*, int)")
        local net_fr_to = ffi.typeof("void(__thiscall*)(void*, float*, float*, float*)")

        gs_event.on('net_update_start', function()
            local ncu_info = ffi.cast(class_ptr, get_channel(engine_client)) or error("net_channel:update:info is nil")
            local seqNr_out = ffi.cast(netc_int, ncu_info[0][17])(ncu_info, 1)
        
            for name, value in pairs({
                seqNr_out = seqNr_out,
        
                is_loopback = ffi.cast(netc_bool, ncu_info[0][6])(ncu_info),
                is_timing_out = ffi.cast(netc_bool, ncu_info[0][7])(ncu_info),
        
                latency = {
                    crn = function(flow) return ffi.cast(netc_float, ncu_info[0][9])(ncu_info, flow) end,
                    average = function(flow) return ffi.cast(netc_float, ncu_info[0][10])(ncu_info, flow) end,
                },
        
                loss = ffi.cast(netc_float, ncu_info[0][11])(ncu_info, 1),
                choke = ffi.cast(netc_float, ncu_info[0][12])(ncu_info, 1),
                got_bytes = ffi.cast(netc_float, ncu_info[0][13])(ncu_info, 1),
                sent_bytes = ffi.cast(netc_float, ncu_info[0][13])(ncu_info, 0),
        
                is_valid_packet = ffi.cast(netc_bool2, ncu_info[0][18])(ncu_info, 1, seqNr_out-1),
            }) do
                this[name] = value
            end
        end)

        function this:get()
            return (this.seqNr_out ~= nil and this or nil)
        end

        return this
    end,

    aimbot = function(net_channel)
        local this = { }
        local aim_data = { }
        local bullet_impacts = { }

        local generate_flags = function(pre_data)
            return {
                pre_data.self_choke > 1 and 1 or 0,
                pre_data.velocity_modifier < 1.00 and 1 or 0,
                pre_data.flags.boosted and 1 or 0
            }
        end

        local get_safety = function(aim_data, target)
            has_been_boosted = aim_data.boosted
            plist_safety = plist.get(target, 'Override safe point')
            ui_safety = {cheat.aimbot.prefersafe:get(), cheat.aimbot.forcesafe:get() or plist_safety == 'On' }
    
            if not has_been_boosted then
                return -1
            end
    
            if plist_safety == 'Off' or not (ui_safety[1] or ui_safety[2]) then
                return 0
            end
    
            return ui_safety[2] and 2 or (ui_safety[1] and 1 or 0)
        end

        local get_inaccuracy_tick = function(pre_data, tick)
            local spread_angle = -1
            for k, impact in pairs(bullet_impacts) do
                if impactick == tick then
                    local aim, shot = 
                        (pre_data.eye-pre_data.shot_pos):angles(),
                        (pre_data.eye-impacshot):angles()
        
                        spread_angle = vector(aim-shot):length2d()
                    break
                end
            end

            return spread_angle
        end

local function ticks_to_time_ms(ticks)
    return math.floor(ticks * globals.tickinterval() * 1000 + 0.5)
end
        
        this.fired = function(e)
            local this = { }
            local p_ent = e.target
        
            aim_data[e.id] = {
                original = e,
                dropped_packets = { },
        
                handle_time = globals.realtime(),
                self_choke = globals.chokedcommands(),
        
                flags = {
                    boosted = e.boosted
                },

                safety = get_safety(e, p_ent),
                correction = plist.get(p_ent, 'Correction active'),
        
                shot_pos = vector(e.x, e.y, e.z),
                eye = vector(client.eye_position()),
                view = vector(client.camera_angles()),
        
                velocity_modifier = entity.get_prop(entity.get_local_player(), 'm_flVelocityModifier'),
                total_hits = entity.get_prop(entity.get_local_player(), 'm_totalHitsOnServer'),
                history = globals.tickcount() - e.tick
            }
        end

        this.missed = function(e)
            if aim_data[e.id] == nil then
                return
            end
        
            local pre_data = aim_data[e.id]
            local shot_id = num_format((e.id % 15) + 1)
            
            local net_data = net_channel:get()
        
            local ping, avg_ping = 
                net_data.latency.crn(0)*1000, 
                net_data.latency.average(0)*1000
        
            local net_state = string.format(
                'delay: %d:%.2f | dropped: %d', 
                avg_ping, math.abs(avg_ping-ping), #pre_data.dropped_packets
            )
        
            local uflags = {
                math.abs(avg_ping-ping) < 1 and 0 or 1,
                cvar.cl_clock_correction:get_int() == 1 and 0 or 1,
                cvar.cl_clock_correction_force_server_tick:get_int() == 999 and 0 or 1
            }
        
            local spread_angle = get_inaccuracy_tick( pre_data, globals.tickcount() )

            -- smol stuff
            local hgroup = hitgroup_names[e.hitgroup + 1] or '?'
            local target_name = string.lower(entity.get_player_name(e.target))
            local hit_chance = math.floor(pre_data.original.hit_chance + 0.5)
            local pflags = generate_flags(pre_data)
            time_ms = ticks_to_time_ms(pre_data.history)

            local reasons = {
                ['event_timeout'] = function()
                    print(string.format(
                        '[-] Missed %s shot due to event timeout [%s] [%s]', 
                        shot_id, target_name, net_state
                    ))
                end,

                ['death'] = function()
                    client.color_log(161, 117, 117, (string.format(
                        '[-] Missed shot %s due to death group: %s ~ (hc: %s%%) (damage: %d hp) bt: %d(%dms)', 
                        target_name, hgroup, hit_chance, pre_data.original.damage, pre_data.history, time_ms
                    )))
                end,
        
                ['prediction_error'] = function(type)
                    local type = type == 'unregistered shot' and (' [' .. type .. ']') or ''
                    client.color_log(161, 117, 117, (string.format(
                        '[-] Missed shot %s due to prediction error%s group: %s ~ (hc: %s%%) (damage: %d hp) bt: %d(%dms)', 
                        target_name, type, hgroup, hit_chance, pre_data.original.damage, pre_data.history, time_ms
                    )))
            log_event({
            screen = string.format(
            "Miss %s group: %s damage: %d",
            target_name, hgroup, pre_data.original.damage),

            console = string.format(
            "[-] Missed %s group: %s (damage: %d hp)",
            target_name, hgroup, pre_data.original.damage),

            color = {161, 117, 117}
})
                end,
        
                ['spread'] = function()
                    client.color_log(161, 117, 117, (string.format(
                        '[-] Missed %s group: %s ~ reason: spread (damage: %d hp) (hc: %s%%) bt: %d [%d ms] ',
                        target_name, hgroup, 
                        pre_data.original.damage, hit_chance, pre_data.history, time_ms
                    )))
                if tabs.misc.elements.logs.variance:get("Screen") then
                     push_notification("Miss %s group: %s damage: %d", target_name, hgroup, pre_data.original.damage)
                    counter_notif = counter_notif + 1
            else 
                return
            end
        end,
        
                ['unknown'] = function(type)
                    local _type = {
                        ['damage_rejected'] = 'damage rejection',
                        ['unknown'] = string.format('unknown')
                    }

                    client.color_log(161, 117, 117, (string.format(
                        'Missed %s due to %s for damage: %d hp group: %s(%s%%) bt=%dms (%d)',
                        target_name, _type[type or 'unknown'], pre_data.original.damage, hgroup,
                        hit_chance, time_ms, pre_data.history
                    )))
                    push_notification("Missed %s group: %s ~ reason: %s (damage: %d hp) bt: %d [%d ms]", target_name, hgroup, _type[type or 'unknown'], pre_data.original.damage, pre_data.history, time_ms)
                end
            }
        
            local post_data = {
                event_timeout = (globals.realtime() - pre_data.handle_time) >= 0.5,
                damage_rejected = e.reason == '?' and pre_data.total_hits ~= entity.get_prop(entity.get_local_player(), 'm_totalHitsOnServer'),
                prediction_error = e.reason == 'prediction error' or e.reason == 'unregistered shot'
            }
        
            if post_data.event_timeout then 
                reasons.event_timeout()
            elseif post_data.prediction_error then 
                reasons.prediction_error(e.reason)
            elseif e.reason == 'spread' then
                reasons.spread()
            elseif e.reason == '?' then
                reasons.unknown(post_data.damage_rejected and 'damage_rejected' or 'unknown')
            elseif e.reason == 'death' then
                reasons.death()
            end
        
            aim_data[e.id] = nil
        end
        
        this.hit = function(e)
            if aim_data[e.id] == nil then
                return
            end
        
            local p_ent = e.target

            local pre_data = aim_data[e.id]
            local shot_id = num_format((e.id % 15) + 1)

            local hgroup = hitgroup_names[e.hitgroup + 1] or '?'
            local aimed_hgroup = hitgroup_names[pre_data.original.hitgroup + 1] or '?'

            local target_name = string.lower(entity.get_player_name(e.target))
            local hit_chance = math.floor(pre_data.original.hit_chance + 0.5)
            local pflags = generate_flags(pre_data)

            local spread_angle = get_inaccuracy_tick( pre_data, globals.tickcount() )
            time_ms = ticks_to_time_ms(pre_data.history)
            local mismatch = hitgroup_names[pre_data.original.hitgroup] ~= hitgroup_names[e.hitgroup] or pre_data.original.damage ~= e.damage
            local net_data = net_channel:get()
            local function get_missed_damage(expected, actual)
            return math.max(0, expected - actual)
          end
            local ping, avg_ping = 
                net_data.latency.crn(0)*1000, 
                net_data.latency.average(0)*1000
           local missed_damage = get_missed_damage(
           pre_data.original.damage,
           e.damage
           )
            local ping_seconds = math.floor(net_data.latency.crn(0))

            local _verification = function()
            local text = ""

            local dmg_diff = pre_data.original.damage - e.damage
            local hg_diff = hitgroup_names[pre_data.original.hitgroup + 1] ~= hgroup

            if dmg_diff ~= 0 then
            text = string.format(" (+%dhp)", dmg_diff)
        end

            if hg_diff then
            text = text .. string.format(" aimed: %s", aimed_hgroup)
         end

    return text
end
            log_event({
                screen = string.format(
                "Hit %s group: %s damage: %d",
                target_name, hgroup, e.damage),

                console = string.format(
                "[guardian] Hit %s for damage: %d hp(+%d) group: %s(%d%%) bt=%dms (%d)",
                target_name, e.damage, missed_damage, hgroup,
                hit_chance, time_ms, pre_data.history),
                color = {117, 255, 117}
})
        end
        
        this.bullet_impact = function(e)
            local tick = globals.tickcount()
            local me = entity.get_local_player()
            local user = client.userid_to_entindex(e.userid)
            
            if user ~= me then
                return
            end
        
            if #bullet_impacts > 150 then
                bullet_impacts = { }
            end
        
            bullet_impacts[#bullet_impacts+1] = {
                tick = tick,
                eye = vector(client.eye_position()),
                shot = vector(e.x, e.y, e.z)
            }
        end
        
        this.net_listener = function()
            local net_data = net_channel:get()
        
            if net_data == nil then
                return
            end

            if not net_channel.is_valid_packet then
                for id in pairs(aim_data) do
                    tinsert(aim_data[id].dropped_packets, net_channel.seqNr_out)
                end
            end
        end

        return this
    end
}

local net_channel = classes.net_channel()
local aimbot = classes.aimbot(net_channel)

local g_player_hurt = function(e)
    local attacker_id = client.userid_to_entindex(e.attacker)
	
    if attacker_id == nil or attacker_id ~= entity.get_local_player() then
        return
    end

    local group = hitgroup_names[e.hitgroup + 1] or "?"
	
    if group == "generic" and weapon_to_verb[e.weapon] ~= nil then
        local target_id = client.userid_to_entindex(e.userid)
		local target_name = entity.get_player_name(target_id)

		print(string.format("%s %s damage: %i hp", weapon_to_verb[e.weapon], string.lower(target_name), e.dmg_health))
	end
end

gs_event.on('aim_fire', aimbot.fired)
gs_event.on('aim_miss', aimbot.missed)
gs_event.on('aim_hit', aimbot.hit)
gs_event.on('bullet_impact', aimbot.bullet_impact)
gs_event.on('net_update_start', aimbot.net_listener)
gs_event.on('player_hurt', g_player_hurt)


config_name_textbox = textbox_configs

local CFG_DB_NS      = "guardian_cfg_v2"
local CFG_DB_NAMES   = CFG_DB_NS .. "_names" 
local CFG_DB_STORE   = CFG_DB_NS .. "_store"   

local function cfg_db_init()
    if database.read(CFG_DB_NAMES) == nil then
        database.write(CFG_DB_NAMES, {})
    end
    if database.read(CFG_DB_STORE) == nil then
        database.write(CFG_DB_STORE, {})
    end
end

local function cfg_get_all()
    cfg_db_init()
    local names = database.read(CFG_DB_NAMES) or {}
    local store = database.read(CFG_DB_STORE) or {}
    return names, store
end

local function cfg_flush(names, store)
    database.write(CFG_DB_NAMES, names)
    database.write(CFG_DB_STORE, store)
    database.flush()
end

local function cfg_refresh_listbox()
    local names = select(1, cfg_get_all())
    if #names == 0 then
        tabs.home.config.list:update({ "Please create a config" })
    else
        tabs.home.config.list:update(names)
    end
end

local cfg_root = {
    home = {
        aspect_ratio = tabs.visuals.elements.aspect_ratio,
        logs = tabs.misc.elements.logs,
    },
    aa = {
        state = aa_tabs.builder.state_selector,  
        builder = builder,                       
        tweaks = aa_tabs.tweaks.elements,        
        hotkeys = aa_tabs.hotkeys.elements,      
    }
}

local cfg_pkg = pui.setup(cfg_root)

local function cfg_capture()
    if type(cfg_pkg) == "table" and cfg_pkg.save then
        return cfg_pkg:save()
    end
    if pui.save then
        return pui.save()
    end
    return nil
end

local function cfg_apply(data)
    if type(data) ~= "table" then return false end

    if type(cfg_pkg) == "table" and cfg_pkg.load then
        cfg_pkg:load(data)
        return true
    end

    if pui.load then
        pui.load(data)
        return true
    end

    return false
end

local function cfg_encode(data)
    local payload = json.stringify({
        v = 2,
        t = "guardian_cfg",
        data = data
    })
    return "GCFG2:" .. base64.encode(payload)
end

local function cfg_decode(str)
    if type(str) ~= "string" then return nil, "empty" end

    local token = str:match("(GCFG2:[A-Za-z0-9+/=]+)")
    if not token then
        return nil, "bad_prefix"
    end

    local b64 = token:sub(7)

    local ok1, raw = pcall(base64.decode, b64)
    if not ok1 or type(raw) ~= "string" then
        return nil, "bad_base64"
    end

    raw = raw:gsub("%z", ""):gsub("^%s+", ""):gsub("%s+$", "")

    local ok2, obj = pcall(json.parse, raw)
    if not ok2 or type(obj) ~= "table" then
        print(string.format("[cfg] json.parse failed, len=%d, head=%q, tail=%q",
            #raw,
            raw:sub(1, 80),
            raw:sub(math.max(1, #raw - 80), #raw)
        ))
        return nil, "bad_json"
    end

    if obj.v ~= 2 or obj.t ~= "guardian_cfg" then
        return nil, "bad_header"
    end
    if type(obj.data) ~= "table" then
        return nil, "bad_data"
    end

    return obj.data, nil
end

local function cfg_selected_name()
    local names = select(1, cfg_get_all())
    if #names == 0 then return nil end

    local idx = (tabs.home.config.list:get() or 0) + 1
    if idx < 1 or idx > #names then return nil end
    return names[idx]
end

local function on_create()
    local name = tabs.home.config.textbox:get()
    if not name or name == "" then
        print("Please enter a config name")
        return
    end
    if #name > 32 then
        print("Config name too long (max 32)")
        return
    end

    local names, store = cfg_get_all()
    for i=1, #names do
        if names[i] == name then
            print("Config '" .. name .. "' already exists")
            return
        end
    end

    local data = cfg_capture()
    if not data then
        print("Config capture failed")
        return
    end

    tinsert(names, name)
    store[name] = data
    cfg_flush(names, store)
    cfg_refresh_listbox()
    print("Config '" .. name .. "' created")
end

local function on_save()
    local name = cfg_selected_name()
    if not name then
        print("Select a config first")
        return
    end

    local names, store = cfg_get_all()
    local data = cfg_capture()
    if not data then
        print("Config capture failed")
        return
    end

    store[name] = data
    cfg_flush(names, store)
    print("Config '" .. name .. "' saved")
end

local function on_load()
    local name = cfg_selected_name()
    if not name then
        print("Select a config first")
        return
    end

    local _, store = cfg_get_all()
    local data = store[name]
    if type(data) ~= "table" then
        print("Config '" .. name .. "' not found")
        return
    end

    if cfg_apply(data) then
        print("Config '" .. name .. "' loaded")
    else
        print("Config apply failed")
    end
end

local function on_delete()
    local name = cfg_selected_name()
    if not name then
        print("Select a config first")
        return
    end

    local names, store = cfg_get_all()

    local found = false
    for i=1, #names do
        if names[i] == name then
            tremove(names, i)
            found = true
            break
        end
    end
    if not found then
        print("Config name not found")
        return
    end

    store[name] = nil
    cfg_flush(names, store)
    cfg_refresh_listbox()
    print("Config '" .. name .. "' deleted")
end

local function on_export()
    local name = cfg_selected_name()
    if not name then
        print("Select a config first")
        return
    end

    local _, store = cfg_get_all()
    local data = store[name]
    if type(data) ~= "table" then
        print("Config '" .. name .. "' not found")
        return
    end

    local encoded = cfg_encode({
        name = name,
        payload = data
    })

    clipboard.set(encoded)
    print("Exported '" .. name .. "' to clipboard")
end

local function on_import()
    local raw = clipboard.get()
    local imported, err = cfg_decode(raw)
    if not imported then
        print("Import failed: " .. tostring(err))
        return
    end

    if type(imported) ~= "table" or type(imported.payload) ~= "table" then
        print("Import failed: invalid structure")
        return
    end

    local name = imported.name
    if type(name) ~= "string" or name == "" then
        name = "Imported"
    end
    if #name > 32 then
        name = name:sub(1, 32)
    end

    local names, store = cfg_get_all()

    local base = name
    local n = 1
    while store[name] ~= nil do
        n = n + 1
        name = string.format("%s (%d)", base, n)
        if #name > 32 then
            name = base:sub(1, math.max(1, 32 - 5)) .. string.format("(%d)", n)
        end
    end

    tinsert(names, name)
    store[name] = imported.payload
    cfg_flush(names, store)
    cfg_refresh_listbox()

    print("Imported config as '" .. name .. "' (from clipboard)")
end

tabs.home.config.create:set_callback(on_create)
tabs.home.config.save:set_callback(on_save)
tabs.home.config.load:set_callback(on_load)
tabs.home.config.delete:set_callback(on_delete)
tabs.home.config.export:set_callback(on_export)
tabs.home.config.import:set_callback(on_import)

client.delay_call(0.1, cfg_refresh_listbox)

gs_event.on("setup_command", function(cmd)
    if cmd == nil then __dbg_nilcmd("setup_command#2") return end
    local me = entity.get_local_player()
    if me == nil then return end
    
    local state = get_local_state(cmd, "setup_command#2")
    local ctx = builder[state] or builder["Shared"]

    
    setup_commands(cmd)
end)

local wm_key = "guardian_watermark_pos"

local wm_pos = database.read(wm_key) or { x = 12, y = 12 }
local dragging = false
local drag_dx, drag_dy = 0, 0

local fps_cache = {
    last = globals.realtime(),
    fps = 0
}

local function get_fps()
    local now = globals.realtime()
    local ft = globals.frametime()

    if ft > 0 then
        local current = 1 / ft
        fps_cache.fps = fps_cache.fps * 0.9 + current * 0.1
    end

    return math.floor(fps_cache.fps + 0.5)
end

local function get_watermark_position(mode, w, h)
    local sw, sh = client.screen_size()

    if mode == "Left" then
        return 12, 12
    elseif mode == "Right" then
        return sw - w - 12, 12
    elseif mode == "Bottom" then
        return sw / 2 - w / 2, sh - h - 12
    end

    return wm_pos.x, wm_pos.y
end

local function draw_watermark_default(x, y, r1, g1, b1, a1, r2, g2, b2, a2)
    local text = "G U A R D I A N [Dev]"
    local flags = "b"

    local len = #text
    if len <= 1 then
        renderer.text(x, y, r1, g1, b1, a1 or 255, flags, 0, text)
        return
    end

    local offset_x = 0
    for i = 1, len do
        local ch = text:sub(i, i)
        local t = (i - 1) / (len - 1)

        local r = math.floor(r1 + (r2 - r1) * t)
        local g = math.floor(g1 + (g2 - g1) * t)
        local b = math.floor(b1 + (b2 - b1) * t)
        local a = math.floor((a1 or 255) + ((a2 or 255) - (a1 or 255)) * t)

        local cw = renderer.measure_text(flags, ch)
        renderer.text(x + offset_x, y, r, g, b, a, flags, 0, ch)
        offset_x = offset_x + cw
    end
end

local function draw_watermark_custom(x, y, text, r, g, b, a)
    if not text or text == "" then return end

    renderer.text(
        x, y,
        r or 255, g or 255, b or 255, a or 255,
        "b", 0,
        text
    )
end

local function draw_watermark_modern(x, y, r, g, b, a)
    local me = entity.get_local_player()
    if not me then return end

    local icon = ""
    local username = infos.username or "unknown"
    local version = infos.build or "Alpha"
    local fps = get_fps()

    local text = string.format(" %s |  v%s |  %d fps", username, version, fps)

    local icon_w, icon_h = renderer.measure_text(nil, icon)
    local text_w, text_h = renderer.measure_text("b", text)

    local height = 22
    local padding = 6
    local spacing = 8

    local icon_box_w = icon_w + padding * 2
    local text_box_w = text_w + padding * 2
    local total_w = icon_box_w + spacing + text_box_w

    wm_pos.x = x
    wm_pos.y = y

    local mx, my = ui.mouse_position()
    local lmb = client.key_state(0x01)

    if lmb and mx >= wm_pos.x and mx <= wm_pos.x + total_w and my >= wm_pos.y and my <= wm_pos.y + height then
        if not dragging then
            dragging = true
            drag_dx = mx - wm_pos.x
            drag_dy = my - wm_pos.y
        end
    else
        if dragging then
            database.write(wm_key, wm_pos)
            database.flush()
        end
        dragging = false
    end

    if dragging then
        wm_pos.x = mx - drag_dx
        wm_pos.y = my - drag_dy
    end

    local sw, sh = client.screen_size()
    wm_pos.x = math.max(0, math.min(sw - total_w, wm_pos.x))
    wm_pos.y = math.max(0, math.min(sh - height, wm_pos.y))

    local base_alpha = 220
    local accent_a = a or 255

    renderer.rectangle(wm_pos.x, wm_pos.y, icon_box_w, height, 25, 25, 25, base_alpha)

    renderer.text(
        wm_pos.x + padding,
        wm_pos.y + height / 2 - icon_h / 2,
        r or 255, g or 255, b or 255,
        accent_a,
        nil, 0,
        icon
    )

    renderer.blur(wm_pos.x + icon_box_w + spacing, wm_pos.y, text_box_w, height, 8)

    for i = 1, 3 do
        renderer.rectangle(
            wm_pos.x + icon_box_w + spacing - i,
            wm_pos.y - i,
            text_box_w + i * 2,
            height + i * 2,
            r or 255, g or 255, b or 255,
            10
        )
    end

    renderer.rectangle(wm_pos.x + icon_box_w + spacing, wm_pos.y, text_box_w, height, 18, 18, 18, base_alpha)
    renderer.rectangle(wm_pos.x + icon_box_w + spacing, wm_pos.y, text_box_w, 2, r or 255, g or 255, b or 255, accent_a)

    renderer.text(
        wm_pos.x + icon_box_w + spacing + padding,
        wm_pos.y + height / 2 - text_h / 2,
        255, 255, 255,
        base_alpha,
        "b", 0,
        text
    )

    renderer.text(
        wm_pos.x + icon_box_w + spacing + padding,
        wm_pos.y + height / 2 - text_h / 2,
        255, 255, 255,
        math.floor(base_alpha * 0.4),
        "b", 0,
        text
    )
end

local function draw_watermark()
    local wm = tabs.visuals.elements.watermark
    local mode = wm.mode:get()
    local style = wm.style:get()

    if mode == "Disabled" then
        return
    end

    if style == "Modern" then
        local r, g, b, a = wm.main_color:get_color()

        local text = string.format(" %s |  v%s |  %d fps", infos.username, infos.build, get_fps())
        local icon = ""
        local icon_w = renderer.measure_text(nil, icon)
        local text_w = renderer.measure_text("b", text)

        local height = 22
        local padding = 6
        local spacing = 8
        local total_w = icon_w + padding * 2 + spacing + text_w + padding * 2

        local x, y = get_watermark_position(mode, total_w, height)

        if mode ~= "Draggable" then
            dragging = false
        end

        draw_watermark_modern(x, y, r, g, b, a)
        return
    end

    if style == "Default" then
        local r1, g1, b1, a1 = wm.color_gradient1:get_color()
        local r2, g2, b2, a2 = wm.color_gradient2:get_color()

        local text = "G U A R D I A N [Dev]"
        local w, h = renderer.measure_text("b", text)
        local x, y = get_watermark_position(mode, w, h)

        draw_watermark_default(x, y, r1, g1, b1, a1, r2, g2, b2, a2)
        return
    end

    if style == "Custom" then
        local text = wm.custom_text:get()
        if not text or text == "" then
            return
        end

        local r, g, b, a = wm.color_text:get_color()

        local w, h = renderer.measure_text("b", text)
        local x, y = get_watermark_position(mode, w, h)

        draw_watermark_custom(x, y, text, r, g, b, a)
        return
    end
end

gs_event.on('paint', function()
    draw_watermark()
end)

gs_event.on('finish_command', function()
cheat.aa.pitch[1]:override("Custom")
cheat.aa.pitch[2]:override(89)
cheat.aa.yaw[1]:override("180")
cheat.aa.yaw[2]:override(0)
cheat.aa.jitter[1]:override("Off")
cheat.aa.roll:override(0)
cheat.aa.base:override("At targets")
cheat.aa.enable[1]:override(true)
cheat.aa.fs_body:override(false)
end)

gs_event.on('paint_ui', function()
    hide_refs(true)
end) 

gs_event.on("shutdown", function()
    hide_refs(false)
end)