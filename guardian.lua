--@hybernation

-- @libs region
local clipboard = require("gamesense/clipboard")
local pui = require("gamesense/pui")
local base64 = require("gamesense/base64")
local weapons = require("gamesense/csgo_weapons")
local inspect = require ("gamesense/inspect")
local vector = require ("vector")
local ffi = require("ffi")
local http = require("gamesense/http")
local c_entity = require("gamesense/entity")
local csgo_weapons = require("gamesense/csgo_weapons")
local easing = require("gamesense/easing")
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

local refs = {
    aa = {
        angles = {
            enable = pui.reference("AA", "Anti-Aimbot angles", "Enabled"),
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
            enable = pui.reference("AA", "Fake lag", "Enabled"),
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
            slowmo = pui.reference("AA", "Other", "Slow motion"),
            legs = pui.reference("AA", "Other", "Leg movement"),
            hs = { pui.reference("AA", "Other", "On shot anti-aim") },
            fp = pui.reference("AA", "Other", "Fake peek"),
        }
    }
}
-- !end

local function hide_refs(val)
    refs.aa.angles.enable:set_visible(false)
    refs.aa.angles.pitch[1]:set_visible(false)
    refs.aa.angles.pitch[2]:set_visible(false)
    refs.aa.angles.yaw[1]:set_visible(false)
    refs.aa.angles.yaw[2]:set_visible(false)
    refs.aa.angles.base:set_visible(false)
    refs.aa.angles.freestand:set_visible(false)
    refs.aa.angles.jitter[1]:set_visible(false)
    refs.aa.angles.jitter[2]:set_visible(false)
    refs.aa.angles.body[1]:set_visible(false)
    refs.aa.angles.body[2]:set_visible(false)
    refs.aa.angles.edge:set_visible(false)
    refs.aa.angles.fs_body:set_visible(false)
    refs.aa.angles.freestand.hotkey:set_visible(false)
    refs.aa.angles.roll:set_visible(false)
    refs.aa.fakelag.enable:set_visible(false)
    refs.aa.fakelag.enable.hotkey:set_visible(false)
    refs.aa.fakelag.limit:set_visible(false)
    refs.aa.fakelag.amount:set_visible(false)
    refs.aa.fakelag.variance:set_visible(false)
    refs.aa.other.hs[1]:set_visible(false)
    refs.aa.other.legs:set_visible(false)
    refs.aa.other.fp:set_visible(false)
    refs.aa.other.fp.hotkey:set_visible(false)
    refs.aa.other.slowmo:set_visible(false)
    refs.aa.other.slowmo.hotkey:set_visible(false)
end

local notifications = {}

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

-- @menuelemt

local okoshko = groups.fakelag:combobox("\n", {"Home", "Anti-aimbot angles", "Misc & Visuals"})
local tab_label = groups.fakelag:label("\a373737FF‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾")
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
    label = groups.fakelag:label("                \a00FF88FFInformation"),
    spacer = groups.fakelag:label("\a373737FF‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾"),
    welocome = groups.fakelag:label("\a00FF88FFWelcome, " .. infos.username),
    build = groups.fakelag:label("\a00FF88FFYour version: " .. infos.build)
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

local visuals do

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
end

local misc do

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
end
-- @misc

tabs.misc.elements.lagcomp:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 1})
tabs.misc.elements.console_filter:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 1})
tabs.misc.elements.killsay:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 1})

tabs.misc.elements.logs.enable:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 1})
tabs.misc.elements.logs.variance:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 1}, tabs.misc.elements.logs.enable)
tabs.misc.elements.logs.duration:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 1}, {tabs.misc.elements.logs.variance, "Screen"}, tabs.misc.elements.logs.enable)
tabs.misc.elements.logs.anim_speed:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 1}, {tabs.misc.elements.logs.variance, "Screen"}, tabs.misc.elements.logs.enable)

tabs.misc.elements.animations.enable:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 1})
tabs.misc.elements.animations.ground:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 1}, tabs.misc.elements.animations.enable)
tabs.misc.elements.animations.air:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 1}, tabs.misc.elements.animations.enable)
tabs.misc.elements.animations.additions:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 1}, tabs.misc.elements.animations.enable)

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
tabs.visuals.elements.viewmodel.fov:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2}, tabs.visuals.elements.viewmodel.enable)
tabs.visuals.elements.viewmodel.x:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2}, tabs.visuals.elements.viewmodel.enable)
tabs.visuals.elements.viewmodel.y:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2}, tabs.visuals.elements.viewmodel.enable)
tabs.visuals.elements.viewmodel.z:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2}, tabs.visuals.elements.viewmodel.enable)

tabs.visuals.elements.scope.enable:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2})
tabs.visuals.elements.scope.settings:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2}, tabs.visuals.elements.scope.enable)
tabs.visuals.elements.scope.position:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2}, tabs.visuals.elements.scope.enable)
tabs.visuals.elements.scope.offset:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2}, tabs.visuals.elements.scope.enable)
tabs.visuals.elements.scope.fade:depend({okoshko, "Misc & Visuals"}, {tabs.visuals.selector, 2}, tabs.visuals.elements.scope.enable)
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

ext_states = {"Shared", "Stand", "Running", "Slow-walk", "Aero", "Aero+", "Duck", "Duck+", "On use", "Freestand"}
defensive_state = {"Stand", "Running", "Slow-walk", "Aero", "Aero+", "Duck", "Duck+"}

labelcc = groups.angles:label("Anti aimbot angles")
labelcc:depend({okoshko, "Anti-aimbot angles"}, {selection, 1})
labelcc = groups.angles:label("\a373737FF‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾")
labelcc:depend({okoshko, "Anti-aimbot angles"}, {selection, 1})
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


--aa_tabs.hotkeys.elements.freestand:depend({okoshko, "Anti-aimbot angles"}, {selection, 3})
aa_tabs.hotkeys.elements.edge_yaw:depend({okoshko, "Anti-aimbot angles"}, {selection, 3})
aa_tabs.hotkeys.elements.freestand:depend({okoshko, "Anti-aimbot angles"}, {selection, 3})
aa_tabs.hotkeys.elements.manuals.enable:depend({okoshko, "Anti-aimbot angles"}, {selection, 3})
aa_tabs.hotkeys.elements.manuals.type:depend({okoshko, "Anti-aimbot angles"}, {selection, 3}, aa_tabs.hotkeys.elements.manuals.enable)
aa_tabs.hotkeys.elements.manuals.left:depend({okoshko, "Anti-aimbot angles"}, {selection, 3}, aa_tabs.hotkeys.elements.manuals.enable)
aa_tabs.hotkeys.elements.manuals.right:depend({okoshko, "Anti-aimbot angles"}, {selection, 3}, aa_tabs.hotkeys.elements.manuals.enable)

aa_tabs.hotkeys.elements.slow_motion:depend({okoshko, "Anti-aimbot angles"}, {selection, 3})
aa_tabs.hotkeys.elements.legs_movement:depend({okoshko, "Anti-aimbot angles"}, {selection, 3})
aa_tabs.hotkeys.elements.osaa:depend({okoshko, "Anti-aimbot angles"}, {selection, 3})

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
        presets = groups.angles:multiselect("\a5A1F1FFF秒 \aA33636FF秒 \aFF4C4CFF秒", {"Air + knife", "Air crouch + knife", "Crouch moving + knife"})
    },
    delay = {
        enable = groups.angles:checkbox("\v • \rDelay tweaks"),
        options = groups.angles:multiselect("Disablers on", {"Crouch", "Crouch moving", "On HideShots"})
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

aa_tabs.tweaks.elements.delay.enable:depend({okoshko, "Anti-aimbot angles"}, {selection, 4})
aa_tabs.tweaks.elements.delay.options:depend({okoshko, "Anti-aimbot angles"}, {selection, 4}, aa_tabs.tweaks.elements.delay.enable)

local function clamp(number, min, max)
	if number < min then
		return min
	elseif number > max then
		return max    
	end
	return number
end

local builder = {}

for _, state in ipairs(ext_states) do
    local ctx = {}
    ctx.step_sliders = {}

    ctx.enable = groups.angles:checkbox("Override \a373737FF" .. state)
    ctx.enable:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1})

probel_two = groups.angles:label("\a373737FF                 ")
probel_two:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, ctx.enable)

probel_two = groups.angles:label("\a373737FF                 ")
probel_two:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, ctx.enable)

ctx.mode = groups.angles:combobox("\n", {"\aFFFF00331 - Way", "\a00FF00332 - Way"})
ctx.mode:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, ctx.enable)

probel_three = groups.angles:label("\a373737FF                 ")
probel_three:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, ctx.enable)

do_probela = groups.angles:label("\aFFFF0033              Warning this mode old")
do_probela:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\aFFFF00331 - Way"}, ctx.enable)

probel = groups.angles:label("\a373737FF                 ")
probel:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\aFFFF00331 - Way"}, ctx.enable)

ctx.one_way = groups.angles:slider("\n", -180, 180, 0, true)
ctx.one_way:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\aFFFF00331 - Way"}, ctx.enable)

ctx.nn = groups.angles:slider("\n", -180, 180, 0, true)
ctx.nn:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable)

ctx.mode_view = groups.angles:combobox("\n", {"Local view", "At targets"})
ctx.mode_view:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable)

probel = groups.angles:label("\a373737FF                 ")
probel:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable)

ctx.lron = groups.angles:checkbox("\v Left - Right ")
ctx.lron:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable)

probel = groups.angles:label("\a373737FF                 ")
probel:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable)

ctx.enbl_rand_l = groups.angles:checkbox("\n")
ctx.enbl_rand_l:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, ctx.lron)

ctx.left_angle = groups.angles:slider("Left", -120, 120, 0, true, "º")
ctx.left_angle:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, ctx.lron)

ctx.random_left = groups.angles:slider("\n", 0, 100, 0, true, "%")
ctx.random_left:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, ctx.enbl_rand_l, ctx.lron)

probel_four = groups.angles:label("\a373737FF                 ")
probel_four:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, ctx.lron)

ctx.enbl_rand_r = groups.angles:checkbox("\n")
ctx.enbl_rand_r:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, ctx.lron)

ctx.right_angle = groups.angles:slider("Right", -120, 120, 0, true, "º")
ctx.right_angle:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, ctx.lron)

ctx.random_right = groups.angles:slider("\n", 0, 100, 0, true, "%")
ctx.random_right:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, ctx.enbl_rand_r, ctx.lron)

labeliconka = groups.other:label("                   \v Body system")
labeliconka:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable)

ctx.pick_mode = groups.other:combobox("\n", {"Disabled", "Enabled"})
ctx.pick_mode:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable)

ctx.custom_dec = groups.other:combobox("\n", {"Static", "Intrapolate", "Jitter"})
ctx.custom_dec:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, {ctx.pick_mode, "Enabled"})

ctx.lerp_left_from = groups.other:slider("\v• \r \a373737FF[Left] \rfrom", 0, 60, 0, true, "°")
ctx.lerp_left_from:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, {ctx.pick_mode, "Enabled"}, {ctx.custom_dec, "Intrapolate"})

ctx.lerp_left_to = groups.other:slider("\v• \r \a373737FF[Left] \rto", 0, 60, 0, true, "°")
ctx.lerp_left_to:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, {ctx.pick_mode, "Enabled"}, {ctx.custom_dec, "Intrapolate"})

ctx.lerp_right_from = groups.other:slider("\v• \r \a373737FF[Right] \rfrom", 0, 60, 0, true, "°")
ctx.lerp_right_from:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, {ctx.pick_mode, "Enabled"}, {ctx.custom_dec, "Intrapolate"})

ctx.lerp_right_to = groups.other:slider("\v• \r \a373737FF[Right] \rto", 0, 60, 0, true, "°")
ctx.lerp_right_to:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, {ctx.pick_mode, "Enabled"}, {ctx.custom_dec, "Intrapolate"})

ctx.lerp_speed = groups.other:slider("\v• \r Lerp \a373737FF[speed]", 1, 100, 50, true, "%")
ctx.lerp_speed:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, {ctx.pick_mode, "Enabled"}, {ctx.custom_dec, "Intrapolate"})

ctx.check_lr_dec = groups.other:checkbox("\n")
ctx.check_lr_dec:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, {ctx.pick_mode, "Enabled"}, {ctx.custom_dec, "Jitter"})

ctx.one_dec_way = groups.other:slider(" Amount", 0, 58, 0, true, "°")
ctx.one_dec_way:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, {ctx.pick_mode, "Enabled"}, {ctx.custom_dec, "Jitter"}, {ctx.check_lr_dec, false})

ctx.static_lr_left = groups.other:slider("\n", 0, 58, 0, true, "°")
ctx.static_lr_left:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, {ctx.pick_mode, "Enabled"}, {ctx.custom_dec, "Jitter"}, {ctx.check_lr_dec, true})

ctx.static_lr_right = groups.other:slider("\n", 0, 58, 0, true, "°")
ctx.static_lr_right:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, {ctx.custom_dec, "Jitter"}, {ctx.check_lr_dec, true})

ctx.static_dec = groups.other:combobox("\n", {"+", "-"})
ctx.static_dec:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, {ctx.pick_mode, "Enabled"}, {ctx.custom_dec, "Static"})

label = groups.other:label("\v")
label:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable)

ctx.label1 = groups.other:label("                        \v Delay")
ctx.label1:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable)

ctx.delay_mode = groups.other:combobox("\n", {"Default", "Random", "Hold cycles"})
ctx.delay_mode:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, ctx.enable, {ctx.mode, "\a00FF00332 - Way"}) 

probel_five2333 = groups.other:label("\a373737FF                 ")
probel_five2333:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, ctx.enable, {ctx.mode, "\a00FF00332 - Way"}, {ctx.delay_mode, 3})

ctx.delay_check = groups.other:checkbox("\n")
ctx.delay_check:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, ctx.enable, {ctx.mode, "\a00FF00332 - Way"}, {ctx.delay_mode, "Default"})

ctx.delay_time = groups.other:slider("\n", 1, 24, 1, true, "t", 1, {"Off"})
ctx.delay_time:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, ctx.enable, {ctx.mode, "\a00FF00332 - Way"}, {ctx.delay_mode, "Default"})

ctx.delay_1 = groups.other:slider("\n", 1, 24, 1, true, "t", 1, {"Off"})
ctx.delay_1:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, ctx.enable, {ctx.mode, "\a00FF00332 - Way"}, {ctx.delay_mode, "Random"})

ctx.delay_2 = groups.other:slider("\n", 1, 24, 1, true, "t", 1, {"Off"})
ctx.delay_2:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, ctx.enable, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, {ctx.delay_mode, "Random"})

line_prob = groups.other:label("\a373737FF‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾")
line_prob:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, ctx.delay_check)

ctx.tickable_mod = groups.other:slider("\n", 1, 2, 1, true, "", 1, {"Tick", "Packetable"})
ctx.tickable_mod:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, ctx.delay_check, ctx.delay_check)

ctx.tickable_slider = groups.other:slider("\n", 1, 13, 1, true, "t")
ctx.tickable_slider:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, {ctx.mode, "\a00FF00332 - Way"}, ctx.enable, ctx.delay_check, ctx.delay_check, {ctx.tickable_mod, 1})

ctx.holdcycl = groups.other:slider("Delay \a373737FF [Tick]", 1, 24, 1, true, "t", 1, {"Off"})
ctx.holdcycl:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, ctx.enable, {ctx.mode, "\a00FF00332 - Way"}, {ctx.delay_mode, "Hold cycles"})

ctx.holdcycl_val = groups.other:slider("Cycles \a373737FF [Value]", 1, 4, 1, true, "t")
ctx.holdcycl_val:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, ctx.enable, {ctx.mode, "\a00FF00332 - Way"}, {ctx.delay_mode, "Hold cycles"})

probel_five2333 = groups.angles:label("\a373737FF                 ")
probel_five2333:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, ctx.enable, {ctx.mode, "\a00FF00332 - Way"}, {ctx.delay_mode, "Hold cycles"})

ctx.combo1 = groups.angles:combobox("\n", {"Off", "Center", "Offset", "Random", "Skitter"})
ctx.combo1:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, ctx.enable, {ctx.mode, "\aFFFF00331 - Way"})

ctx.yawjit = groups.angles:slider("\n", -180, 180, 0, true)
ctx.yawjit:depend({aa_tabs.builder.state_selector, state}, {okoshko, "Anti-aimbot angles"}, {selection, 1}, ctx.enable, {ctx.mode, "\aFFFF00331 - Way"}, {ctx.combo1, "Center", "Offset", "Random", "Skitter"})

ctx.enable_defensive = groups.angles:checkbox(state .. " \v{ • } \r Build defensive")
ctx.enable_defensive:depend({okoshko, "Anti-aimbot angles"}, {aa_tabs.defensive.state_selector, state}, {selection, 2})

labelnew988 = groups.angles:label("\a373737FF                 ")
labelnew988:depend({okoshko, "Anti-aimbot angles"}, {aa_tabs.defensive.state_selector, state}, {selection, 2}, ctx.enable_defensive)

labelnew344 = groups.angles:label("\a373737FF              Pitch section")
labelnew344:depend({okoshko, "Anti-aimbot angles"}, {aa_tabs.defensive.state_selector, state}, {selection, 2}, ctx.enable_defensive)

labelnew444 = groups.angles:label("\a373737FF                 ")
labelnew444:depend({okoshko, "Anti-aimbot angles"}, {aa_tabs.defensive.state_selector, state}, {selection, 2}, ctx.enable_defensive)    
    
ctx.pitch_defensive = groups.angles:combobox("\n", {"Off", "Custom", "Sway", "Switch", "All angle", "Random", "Random switch"})
ctx.pitch_defensive:depend({okoshko, "Anti-aimbot angles"}, {aa_tabs.defensive.state_selector, state}, {selection, 2}, ctx.enable_defensive)      

ctx.custom_slider = groups.angles:slider("\n", -89, 89, 0, true)
ctx.custom_slider:depend({okoshko, "Anti-aimbot angles"}, {aa_tabs.defensive.state_selector, state}, {selection, 2}, ctx.enable_defensive, {ctx.pitch_defensive, "Custom"})

ctx.sway_slider1 = groups.angles:slider("\n", -89, 89, 0, true, "")
ctx.sway_slider1:depend({okoshko, "Anti-aimbot angles"}, {aa_tabs.defensive.state_selector, state}, {selection, 2}, ctx.enable_defensive, {ctx.pitch_defensive, "Sway"})

ctx.sway_slider2 = groups.angles:slider("\n", -89, 89, 0, true, "")
ctx.sway_slider2:depend({okoshko, "Anti-aimbot angles"}, {aa_tabs.defensive.state_selector, state}, {selection, 2}, ctx.enable_defensive, {ctx.pitch_defensive, "Sway"})

ctx.sway_slider3 = groups.angles:slider("\n", 1, 30, 1, true, "")
ctx.sway_slider3:depend({okoshko, "Anti-aimbot angles"}, {aa_tabs.defensive.state_selector, state}, {selection, 2}, ctx.enable_defensive, {ctx.pitch_defensive, "Sway"})

ctx.switch_slider = groups.angles:slider("\n", -89, 89, 0, true, "")
ctx.switch_slider:depend({okoshko, "Anti-aimbot angles"}, {aa_tabs.defensive.state_selector, state}, {selection, 2}, ctx.enable_defensive, {ctx.pitch_defensive, "Switch"})

ctx.switch_slider2 = groups.angles:slider("\n", -89, 89, 0, true, "")
ctx.switch_slider2:depend({okoshko, "Anti-aimbot angles"}, {aa_tabs.defensive.state_selector, state}, {selection, 2}, ctx.enable_defensive, {ctx.pitch_defensive, "Switch"})

ctx.random_slider = groups.angles:slider("\n", -89, 89, 0, true, "")
ctx.random_slider:depend({okoshko, "Anti-aimbot angles"}, {aa_tabs.defensive.state_selector, state}, {selection, 2}, ctx.enable_defensive, {ctx.pitch_defensive, "Random"})

ctx.random_slider2 = groups.angles:slider("\n", -89, 89, 0, true, "")
ctx.random_slider2:depend({okoshko, "Anti-aimbot angles"}, {aa_tabs.defensive.state_selector, state}, {selection, 2}, ctx.enable_defensive, {ctx.pitch_defensive, "Random"})

ctx.def_minus = groups.angles:slider("\n", 1, 13, 1, true, "")
ctx.def_minus:depend({okoshko, "Anti-aimbot angles"}, {aa_tabs.defensive.state_selector, state}, {selection, 2}, ctx.enable_defensive)

builder [state] = ctx
end

local function get_local_state(cmd)
    local me = entity.get_local_player()
    if not me then return end

    local vel1, vel2, vel3 = entity.get_prop(me, 'm_vecVelocity')
    local velocity = math.floor(math.sqrt(vel1 * vel1 + vel2 * vel2))
    local on_ground = bit.band(entity.get_prop(me, "m_fFlags"), 1) == 1
    local not_moving = velocity < 2
    local vec_velocity = { entity.get_prop(me, 'm_vecVelocity') }
    local duck_amount = entity.get_prop(me, 'm_flDuckAmount')
    local velocity = math.floor(math.sqrt(vec_velocity[1] ^ 2 + vec_velocity[2] ^ 2) + 0.5)
    local air = bit.band(entity.get_prop(me, 'm_fFlags'), 1) == 0

    if air then
    if duck_amount > 0 then
        return "Aero+"
    else
        return "Aero"
    end

elseif duck_amount > 0 and on_ground then
        if velocity > 5 then
            return "Duck+"
        else
            return "Duck"
        end
    elseif velocity < 3 and on_ground then
        return "Stand"
    elseif velocity > 10 then
        return "Running"
    end


    return "Shared"
end

local function warmup_antiaim()
   gamerulesproxy = entity.get_all('CCSGameRulesProxy')[1]
   warmup = entity.get_prop(gamerulesproxy,'m_bWarmupPeriod')
   speed_warmup_aa = aa_tabs.tweaks.elements.warmup.speed:get()

    if warmup == 1 and aa_tabs.tweaks.elements.warmup.options:get("Warmup") and aa_tabs.tweaks.elements.warmup.enable:get() then
    refs.aa.angles.pitch[1]:override("Custom")
    refs.aa.angles.pitch[2]:override(0)
    refs.aa.angles.enable:override(true)
    refs.aa.angles.yaw[1]:override("Spin")
    refs.aa.angles.body[1]:override("Off")
    refs.aa.angles.yaw[2]:override(speed_warmup_aa)
    end
end

local function handle_delay_tweak()
    local delay = aa_tabs.tweaks.elements.delay

    if not delay.enable:get() then
        return false
    end

    local state = get_local_state()
    local opts = delay.options

    if opts:get("Crouch") and state == "Duck" then
        return true
    end

    if opts:get("Crouch moving") and state == "Duck+" then
        return true
    end

    if opts:get("On HideShots") then
        if tabs.aimbot.elements.auto_hide.enable:get() then
            return true
        end
    end

    return false
end

local sended = 0
local switch = false

local function builder_aa(cmd, base, tick)
    local state = get_local_state()
    local me = entity.get_local_player()
    if not me then return end

    local ctx = builder[builder[state].enable:get() and state or "Shared"]

    refs.aa.angles.pitch[1]:override("Down")
    refs.aa.angles.yaw[1]:override("180")
    refs.aa.angles.roll:override(0)
    refs.aa.angles.enable:override(true)

    local delay_check_ch = ctx.delay_check:get()
    local delay_mode = ctx.delay_mode:get()
    local tickable_mod = ctx.tickable_mod:get()
    local tickable_ticks = ctx.tickable_slider:get()
    local modestatic = ctx.static_dec:get()

    local current_delay = 0
    local choke = globals.chokedcommands()

    local delay_blocked = handle_delay_tweak()

if choke == 0 then
    sended = sended + 1

    local delay_forbidden = handle_delay_tweak() -- true = нельзя использовать delay
    local delay_mode = ctx.delay_mode:get()

    if delay_forbidden or delay_mode == 0 then
        -- delay запрещён (crouch/crouch move/hideshots) ИЛИ режим delay выключен
        switch = not switch
    else
        -- delay разрешён → работаем по режимам
        if delay_mode == "Default" then
            -- Default
            local d = ctx.delay_time:get()
            if d > 0 and sended % d == 0 then
                switch = not switch
            end

        elseif delay_mode == "Random" then
            -- Randomize
            local d1 = ctx.delay_1:get()
            local d2 = ctx.delay_2:get()
            if d1 > 0 and d2 >= d1 then
                local rnd = math.random(d1, d2)
                if rnd > 0 and sended % rnd == 0 then
                    switch = not switch
                end
            end

        elseif delay_mode == "Hold cycles" then
            -- Hold cycles
            local hold = ctx.holdcycl:get()
            if hold > 0 and sended % hold == 0 then
                switch = not switch
            end
        end
    end
end

if ctx.pick_mode:get() == "Enabled" and ctx.custom_dec:get() == "Intrapolate" then
    local from_l = clamp(ctx.lerp_left_from:get(), 0, 60)
    local to_l   = clamp(ctx.lerp_left_to:get(),   0, 60)
    local from_r = clamp(ctx.lerp_right_from:get(), 0, 60)
    local to_r   = clamp(ctx.lerp_right_to:get(),  0, 60)
    local speed = ctx.lerp_speed:get()
    
    apply_lerp_desync(cmd, from_l, to_l, from_r, to_r, speed)
    
    refs.aa.angles.body[1]:override("Off")
end

if ctx.pick_mode:get() == "Enabled" and ctx.custom_dec:get() == "Jitter" then
    apply_static_lr_desync(cmd, ctx)
end

    if ctx.pick_mode:get() == "Disabled" then
        refs.aa.angles.body[1]:override("Off")
    elseif modestatic == "+" then
        refs.aa.angles.body[1]:override("Static")
        refs.aa.angles.body[2]:override(-1)
    elseif modestatic == "-" then
        refs.aa.angles.body[1]:override("Static")
        refs.aa.angles.body[2]:override(1)
    end

    if ctx.mode_view:get() == "Local view" then
        refs.aa.angles.base:override("Local view")
    elseif ctx.mode_view:get() == "At targets" then
        refs.aa.angles.base:override("At targets")
    end

    local left_value = ctx.left_angle:get()
    local right_value = ctx.right_angle:get()
    local random_left_pct = ctx.random_left:get()
    local random_right_pct = ctx.random_right:get()
    
    local left_variation = left_value * (random_left_pct / 100)
    local right_variation = right_value * (random_right_pct / 100)
    
    local randomized_left = left_value + math.random(-left_variation, left_variation)
    local randomized_right = right_value + math.random(-right_variation, right_variation)
    
    if ctx.enbl_rand_l:get() and ctx.enbl_rand_r:get() then
        main_offset = switch and randomized_right or randomized_left
    else
        main_offset = switch and right_value + ctx.nn:get() or left_value + ctx.nn:get()
    end
    refs.aa.angles.yaw[2]:override(main_offset)

    -- if modemain_m == "Guard" then
    --     refs.aa.angles.body[1]:override("Static")
    --     refs.aa.angles.body[2]:override(switch and 120 or -120)
end

local function default_jitter()
    state = get_local_state()
  
    local ctx = builder[builder[state].enable:get() and state or "Shared"]

    if not ctx.enable:get() then return end

    local mode = ctx.combo1:get()
    local value = ctx.yawjit:get()

    if mode == "Off" then
        refs.aa.angles.jitter[1]:override("Off")
    elseif mode == "Center" then
        refs.aa.angles.jitter[1]:override("Center")
        refs.aa.angles.jitter[2]:override(value)
        refs.aa.angles.body[1]:override("Off")
        refs.aa.angles.yaw[2]:override(0)
    elseif mode == "Offset" then
        refs.aa.angles.jitter[1]:override("Offset")
        refs.aa.angles.jitter[2]:override(value)
        refs.aa.angles.body[1]:override("Off")
        refs.aa.angles.yaw[2]:override(0)
    elseif mode == "Random" then
        refs.aa.angles.jitter[1]:override("Random")
        refs.aa.angles.jitter[2]:override(value)
        refs.aa.angles.body[1]:override("Off")
        refs.aa.angles.yaw[2]:override(0)
    elseif mode == "Skitter" then
        refs.aa.angles.jitter[1]:override("Skitter")
        refs.aa.angles.jitter[2]:override(value)
        refs.aa.angles.body[1]:override("Off")
        refs.aa.angles.yaw[2]:override(0)
    end

    if ctx.mode:get() == "\a00FF00332 - Way" then
    refs.aa.angles.jitter[1]:override("Off")
    end
end

local function handle_bind_aa()
    local fs = aa_tabs.hotkeys.elements.freestand
    if fs:get() then
        refs.aa.angles.freestand:override(true)
        refs.aa.angles.freestand.hotkey:override("Always on")
    else
        refs.aa.angles.freestand:override(false)
        refs.aa.angles.freestand.hotkey:override("On hotkey")
    end

    local osaa = aa_tabs.hotkeys.elements.osaa
    if osaa:get() then
        refs.aa.other.hs[1]:override(true)
    else
        refs.aa.other.hs[1]:override(false)
    end

    local sm = aa_tabs.hotkeys.elements.slow_motion
    if sm:get() then
        refs.aa.other.slowmo:override(true)
        refs.aa.other.slowmo.hotkey:override("Always on")
    else
        refs.aa.other.slowmo:override(false)
        refs.aa.other.slowmo.hotkey:override("On hotkey")
    end
end

    local function safe_knife()
        local me = entity.get_local_player()
        local state = get_local_state()
        local weapon = entity.get_player_weapon(me)

        if not me then return end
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

        if class == "CKnife" and aa_tabs.tweaks.elements.safe_head.enable:get() and aa_tabs.tweaks.elements.safe_head.weapon_types:get("Knife") and state == "Aero" and is_safe_head and aa_tabs.tweaks.elements.safe_head.presets:get("Air + knife") then
            refs.aa.angles.yaw[1]:override("180")
            refs.aa.angles.yaw[2]:override("0")
            refs.aa.angles.pitch[1]:override("Custom")
            refs.aa.angles.pitch[2]:override(89)
            refs.aa.angles.body[1]:override("Off")

        elseif class == "CKnife" and aa_tabs.tweaks.elements.safe_head.enable:get() and aa_tabs.tweaks.elements.safe_head.weapon_types:get("Knife") and state == "Aero+" and is_safe_head and aa_tabs.tweaks.elements.safe_head.presets:get("Air crouch + knife") then
            refs.aa.angles.yaw[1]:override("180")
            refs.aa.angles.yaw[2]:override("0")
            refs.aa.angles.pitch[1]:override("Custom")
            refs.aa.angles.pitch[2]:override(89)
            refs.aa.angles.body[1]:override("Off")

        elseif class == "CKnife" and aa_tabs.tweaks.elements.safe_head.enable:get() and aa_tabs.tweaks.elements.safe_head.weapon_types:get("Knife") and state == "Duck+" and is_safe_head and aa_tabs.tweaks.elements.safe_head.presets:get("Crouch move + knife") then
            refs.aa.angles.yaw[1]:override("180")
            refs.aa.angles.yaw[2]:override("0")
            refs.aa.angles.pitch[1]:override("Custom")
            refs.aa.angles.pitch[2]:override(89)
            refs.aa.angles.body[1]:override("Off")
        end
    end

local aim_punch_fix = {
    last_health = 100,
    override_active = false
}

local function aim_punch_fix_Func()
    if not tabs.aimbot.elements.aim_punch_miss.value then 
        if aim_punch_fix.override_active then
            refs.aa.rage.aimbot.hit_chance:override()
            aim_punch_fix.override_active = false
        end
        return 
    end

    local me = entity.get_local_player
    if not me then
        aim_punch_fix.last_health = 100
        if aim_punch_fix.override_active then
            refs.aa.rage.aimbot.hit_chance:override()
            aim_punch_fix.override_active = false
        end
        return
    end

    local current_health = entity.get_prop(me, 'm_iHealth') or 100

    if current_health < aim_punch_fix.last_health then
        refs.aa.rage.aimbot.hit_chance:override(100)
        aim_punch_fix.override_active = true
    elseif aim_punch_fix.override_active then
        refs.aa.rage.aimbot.hit_chance:override()
        aim_punch_fix.override_active = false
    end

    aim_punch_fix.last_health = current_health
end

local function anti_stab()
    if not aa_tabs.tweaks.elements.anti_backstab.enable:get() then return end
    local lp = entity.get_local_player()
    if not lp then return end
    local dist_backstab = aa_tabs.tweaks.elements.anti_backstab.distance:get()
    local lp_origin = vector(entity.get_origin(lp))
    local enemies = entity.get_players(true)
    for i = 1, #enemies do
        local enemy = enemies[i]
        local enemy_weapon = entity.get_player_weapon(enemy)
        if enemy_weapon and entity.get_classname(enemy_weapon) == "CKnife" then
            if vector(entity.get_origin(enemy)):dist2d(lp_origin) < dist_backstab then
                refs.aa.angles.yaw[1]:override("180")
                refs.aa.angles.yaw[2]:override("180")
                refs.aa.angles.body[1]:override("Off")
                return
            end
        end
    end
end

client.set_event_callback("setup_command", function()
    local original_dist = tonumber(client.get_cvar("cam_idealdist"))
    if tabs.visuals.elements.thirdperson.enable:get() then
        cvar.c_mindistance:set_int(tabs.visuals.elements.thirdperson.distance:get())
        cvar.c_maxdistance:set_int(tabs.visuals.elements.thirdperson.distance:get())
    else
        cvar.c_mindistance:set_int(original_dist)
        cvar.c_maxdistance:set_int(original_dist)
    end
end)

local function push_notification(format_string, ...)
    local formatted_text

    if select('#', ...) > 0 then
        formatted_text = string.format(format_string, ...)
    else
        formatted_text = format_string
    end

    table.insert(notifications, {
        text = formatted_text,
        start_time = globals.realtime(),
        lifetime = tabs.misc.elements.logs.duration:get()
    })
end

client.set_event_callback("paint", function()
    if not tabs.misc.elements.logs.enable:get() then return end
    if #notifications == 0 then return end

    local screen_w, screen_h = client.screen_size()
    local base_y = math.floor(screen_h * 0.6)

    local time = globals.realtime()
    local y_offset = 0

    for i = #notifications, 1, -1 do
        local n = notifications[i]

        local elapsed = time - n.start_time
        local life_frac = clamp(1 - (elapsed / n.lifetime), 0, 1)

        if life_frac <= 0 then
            table.remove(notifications, i)
        else
            local alpha = math.floor(255 * life_frac)
            local slide = (1 - life_frac) * 6

local icon = ""
local icon_w, icon_h = renderer.measure_text(nil, icon)

local text_w, text_h = renderer.measure_text("b", n.text)

local height = 22
local padding = 6
local spacing = 8

local icon_box_w = icon_w + padding * 2
local log_box_w = text_w + padding * 2
local total_w = icon_box_w + spacing + log_box_w

local x = math.floor(screen_w * 0.5 - total_w / 2)
local y = base_y + y_offset - slide

renderer.rectangle(
    x,
    y,
    icon_box_w,
    height,
    25, 25, 25,
    math.floor(alpha * 0.9)
)

renderer.text(
    x + padding,
    y + height / 2 - icon_h / 2,
    190, 140, 255,
    alpha,
    nil, 0,
    icon
)

renderer.blur(
    x + icon_box_w + spacing,
    y,
    log_box_w,
    height,
    math.floor(8 * life_frac)
)

for g = 1, 3 do
    renderer.rectangle(
        x + icon_box_w + spacing - g,
        y - g,
        log_box_w + g * 2,
        height + g * 2,
        170, 80, 255,
        math.floor(10 * life_frac)
    )
end

renderer.rectangle(
    x + icon_box_w + spacing,
    y,
    log_box_w,
    height,
    18, 18, 18,
    math.floor(alpha * 0.9)
)

renderer.rectangle(
    x + icon_box_w + spacing,
    y,
    log_box_w * life_frac,
    2,
    170, 80, 255,
    alpha
)

renderer.text(
    x + icon_box_w + spacing + padding,
    y + height / 2 - text_h / 2,
    255, 255, 255,
    alpha,
    "b", 0,
    n.text
)

renderer.text(
    x + icon_box_w + spacing + padding,
    y + height / 2 - text_h / 2,
    255, 255, 255,
    math.floor(alpha * 0.4),
    "b", 0,
    n.text
)

y_offset = y_offset + height + 6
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

local function log_event(data)
    -- data = {
    --   screen  = string,
    --   console = string,
    --   color   = {r,g,b} (optional)
    -- }

    local to_screen, to_console = log_visibility()
    if not to_screen and not to_console then
        return
    end

    if to_console and data.console then
        if data.color then
            client.color_log(
                data.color[1],
                data.color[2],
                data.color[3],
                data.console
            )
        else
            print(data.console)
        end
    end

    if to_screen and data.screen then
        push_notification(data.screen)
    end
end

local aspect_ratio_handler do
local function set_aspect_ratio(aspect_ratio_multiplier)
	local screen_width, screen_height = client.screen_size()
	local aspectratio_value = (screen_width*aspect_ratio_multiplier)/screen_height

	if aspect_ratio_multiplier == 1 then
		aspectratio_value = 0
	end
	client.set_cvar("r_aspectratio", tonumber(aspectratio_value))
end

local function noop()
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
client.set_event_callback("paint", on_paint)
end

local function fast_lad(cmd)
        if not aa_tabs.tweaks.elements.fast_ladder:get() then return end
    if aa_tabs.tweaks.elements.fast_ladder:get() then
        local lp = entity.get_local_player()
        if lp == nil then
            return
        end

        if entity.get_prop(lp, 'm_MoveType') ~= 9 then
            return
        end

        local weapon = entity.get_player_weapon(lp)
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
end

ffi.cdef [[
	typedef int(__thiscall* get_clipboard_text_count)(void*);
	typedef void(__thiscall* set_clipboard_text)(void*, const char*, int);
	typedef void(__thiscall* get_clipboard_text)(void*, int, const char*, int);
    typedef bool(__thiscall* console_is_visible)(void*);
]]

local VGUI_System010 =  client.create_interface("vgui2.dll", "VGUI_System010") or print( "Error finding VGUI_System010")
local VGUI_System = ffi.cast(ffi.typeof('void***'), VGUI_System010 )
local VGUI_System010 =  client.create_interface("vgui2.dll", "VGUI_System010") or print( "Error finding VGUI_System010")
local VGUI_System = ffi.cast(ffi.typeof('void***'), VGUI_System010 )
local get_clipboard_text_count = ffi.cast("get_clipboard_text_count", VGUI_System[ 0 ][ 7 ] ) or print( "get_clipboard_text_count Invalid")
local set_clipboard_text = ffi.cast( "set_clipboard_text", VGUI_System[ 0 ][ 9 ] ) or print( "set_clipboard_text Invalid")
local get_clipboard_text = ffi.cast( "get_clipboard_text", VGUI_System[ 0 ][ 11 ] ) or print( "get_clipboard_text Invalid")

local engine_client = ffi.cast(ffi.typeof("void***"), client.create_interface("engine.dll", "VEngineClient014"))
local console_is_visible = ffi.cast("console_is_visible", engine_client[0][11])
local materials = { "vgui_white", "vgui/hud/800corner1", "vgui/hud/800corner2", "vgui/hud/800corner3", "vgui/hud/800corner4" }

local vgui_color = function()
    if not entity.get_local_player() then return end
    if (console_is_visible(engine_client)) then
        local r, g, b, a = 255, 255, 255, 255
        if tabs.visuals.elements.vgui_color:get() then
            r, g, b, a = vgui_color:get_color()
        end
        for i=1, #materials do 
            local mat = materials[i]
            materialsystem.find_material(mat):alpha_modulate(a)
            materialsystem.find_material(mat):color_modulate(r, g, b)
        end
    else
        for i=1, #materials do 
            local mat = materials[i]
            materialsystem.find_material(mat):alpha_modulate(255)
            materialsystem.find_material(mat):color_modulate(255, 255, 255)
        end
    end
end

client.set_event_callback("paint_ui", function()
    vgui_color()
end)

-- local viewmodel_main do
-- local get_cvar, vo_hand, vfov, vo_x, vo_y, vo_z = client.get_cvar, cvar.cl_righthand, cvar.viewmodel_fov, cvar.viewmodel_offset_x, cvar.viewmodel_offset_y, cvar.viewmodel_offset_z

-- local ffi, bit = require 'ffi', require 'bit'
-- local ffi_to = {
--     classptr = ffi.typeof('void***'), 
--     client_entity = ffi.typeof('void*(__thiscall*)(void*, int)'),
    
--     set_angles = (function()
--         ffi.cdef('typedef struct { float x; float y; float z; } vmodel_vec3_t;')

--         return ffi.typeof('void(__thiscall*)(void*, const vmodel_vec3_t&)')
--     end)()
-- }

-- local rawelist = client.create_interface('client_panorama.dll', 'VClientEntityList003') or error('VClientEntityList003 is nil', 2)
-- local ientitylist = ffi.cast(ffi_to.classptr, rawelist) or error('ientitylist is nil', 2)
-- local get_client_entity = ffi.cast(ffi_to.client_entity, ientitylist[0][3]) or error('get_client_entity is nil', 2)

-- local set_angles = client.find_signature('client_panorama.dll', '\x55\x8B\xEC\x83\xE4\xF8\x83\xEC\x64\x53\x56\x57\x8B\xF1') or error('Couldn\'t find set_angles signature!')
-- local set_angles_fn = ffi.cast(ffi_to.set_angles, set_angles) or error('Couldn\'t cast set_angles_fn')

-- local function viewmodel_func()
-- if not tabs.visuals.elements.viewmodel.enable:get() then return end
-- if tabs.visuals.elements.viewmodel.enable:get() then

-- local get_original = function()
--     return {
--         view_x2 = get_cvar('viewmodel_offset_x'),
--         view_y2 = get_cvar('viewmodel_offset_y'),
--         view_z2 = get_cvar('viewmodel_offset_z')
--     }
-- end

-- local g_handler = function(...)
--     local shutdown = #({...}) > 0

--     local multiplier = shutdown and 0 or 0.0025
--     local original, data = get_original(), 
--     {
--         x = tabs.visuals.elements.viewmodel.x:get() * multiplier,
--         y = tabs.visuals.elements.viewmodel.y:get() * multiplier,
--         z = tabs.visuals.elements.viewmodel.z:get() * multiplier
--     }
--     vo_x:set_raw_float(original.view_x2 + data.x)
--     vo_y:set_raw_float(original.view_y2 + data.y)
--     vo_z:set_raw_float(original.view_z2 + data.z)
-- end

-- local g_override_view = function()
--     local me = entity.get_local_player()
--     local viewmodel = entity.get_prop(me, 'm_hViewModel[0]')

--     if me == nil or viewmodel == nil then
--         return
--     end

--     local viewmodel_ent = get_client_entity(ientitylist, viewmodel)

--     if viewmodel_ent == nil then
--         return
--     end

--     local camera_angles = { client.camera_angles() }
--     local angles = ffi.cast('vmodel_vec3_t*', ffi.new('char[?]', ffi.sizeof('vmodel_vec3_t')))

--     angles.x, angles.y, angles.z = 
--         camera_angles[1], camera_angles[2], camera_angles[3]
--             end
--         end
--     end
-- end

-- client.set_event_callback('pre_render', g_handler)
-- client.set_event_callback('override_view', g_override_view)
-- client.set_event_callback('shutdown', function() g_handler(true) end)


prefersafe = pui.reference('RAGE', 'Aimbot', 'Prefer safe point')
forcesafe = pui.reference('RAGE', 'Aimbot', 'Force safe point')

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

        client.set_event_callback('net_update_start', function()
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
            ui_safety = {prefersafe:get(), forcesafe:get() or plist_safety == 'On' }
    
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
            local me = entity.get_local_player()
        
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
        
                velocity_modifier = entity.get_prop(me, 'm_flVelocityModifier'),
                total_hits = entity.get_prop(me, 'm_totalHitsOnServer'),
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
            local me = entity.get_local_player()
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
                        ['unknown'] = string.format('correction')
                    }

                    client.color_log(161, 117, 117, (string.format(
                        '[-] Missed %s ~ group: %s ~ reason: %s (damage: %d hp) (hc: %s%%) bt: %d [%d ms]',
                        target_name, hgroup, _type[type or 'unknown'],
                        pre_data.original.damage, hit_chance, pre_data.history, time_ms
                    )))
                    push_notification("Missed %s group: %s ~ reason: %s (damage: %d hp) bt: %d [%d ms]", target_name, hgroup, _type[type or 'unknown'], pre_data.original.damage, pre_data.history, time_ms)
                end
            }
        
            local post_data = {
                event_timeout = (globals.realtime() - pre_data.handle_time) >= 0.5,
                damage_rejected = e.reason == '?' and pre_data.total_hits ~= entity.get_prop(me, 'm_totalHitsOnServer'),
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

            local me = entity.get_local_player()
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
                "[+] Registered shot %s group: %s ~ (damage: %d hp)(+%d) (hc: %d%%) bt: %d(%dms)",
                target_name, hgroup, e.damage, missed_damage,
                hit_chance, pre_data.history, time_ms),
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
                    table.insert(aim_data[id].dropped_packets, net_channel.seqNr_out)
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
    client.set_event_callback("setup_command", function()
        if tabs.misc.elements.logs.variance:get("Console") then
    client.set_event_callback('aim_fire', aimbot.fired)
    client.set_event_callback('aim_miss', aimbot.missed)
    client.set_event_callback('aim_hit', aimbot.hit)
    client.set_event_callback('bullet_impact', aimbot.bullet_impact)
    client.set_event_callback('net_update_start', aimbot.net_listener)
    client.set_event_callback('player_hurt', g_player_hurt)
        else return end
    end)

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

    table.insert(names, name)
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
            table.remove(names, i)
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

    table.insert(names, name)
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

client.set_event_callback("setup_command", function(cmd)
handle_bind_aa()
builder_aa(cmd)
default_jitter()
safe_knife()
anti_stab()
fast_lad(cmd)
warmup_antiaim()
aim_punch_fix_Func()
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

client.set_event_callback('paint', function()
    draw_watermark()
end)

client.set_event_callback('finish_command', function()
refs.aa.angles.pitch[1]:override("Custom")
refs.aa.angles.pitch[2]:override(89)
refs.aa.angles.yaw[1]:override("180")
refs.aa.angles.yaw[2]:override(0)
refs.aa.angles.jitter[1]:override("Off")
refs.aa.angles.roll:override(0)
refs.aa.angles.base:override("At targets")
refs.aa.angles.enable:override(true)
refs.aa.angles.fs_body:override(false)
end)

client.set_event_callback('paint_ui', function()
    hide_refs(true)
end) 

client.set_event_callback("shutdown", function()
    hide_refs(false)
end)