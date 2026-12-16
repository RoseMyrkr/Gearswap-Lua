---@diagnostic disable: lowercase-global, undefined-global
include("Modes.lua")

----------------------------------------------------------------
-- NOTES
----------------------------------------------------------------

-- Considerations
    -- Potentially a wyvern DT overlay toggle
    -- Switch to Ephramad's Ring (sigh....)
    -- Consider ody specific engaged sets (this means no Hasso or Last Resort) and allow for lower gear haste in regular sets

-- Potentially have separate engaged sets

----------------------------------------------------------------
-- VARIABLES & COMMANDS
----------------------------------------------------------------

-- Modes and toggles
weapon_mode = M{} -- This is automatically populated
engaged_mode = M{} -- This is automatically populated
idle_mode = M{"Normal", "DT"}

toggle_speed = "Off"
weapon_lock = "Off"
low_buff = "Off"

-- Midcast helpers
breath_map = {
    ["Flame Breath"] = "Elemental Breath",
    ["Frost Breath"] = "Elemental Breath",
    ["Sand Breath"] = "Elemental Breath",
    ["Gust Breath"] = "Elemental Breath",
    ["Hydro Breath"] = "Elemental Breath",
    ["Lightning Breath"] = "Elemental Breath",
    ["Healing Breath"] = "Healing Breath",
    ["Healing Breath II"] = "Healing Breath",
    ["Healing Breath III"] = "Healing Breath",
    ["Healing Breath IV"] = "Healing Breath",
}

-- Bindings
send_command("bind f5 gs c weaponmode")
send_command("bind f6 gs c engagedmode")
send_command("bind f7 gs c idlemode")
send_command("bind f8 gs c lockweapon")

send_command("bind f9 gs c togglespeed")
send_command("bind f10 gs c lowbuff")
send_command("bind f12 gs c toggletextbox")

-- Help Text
add_to_chat(123, "F5: Cycle weapon mode, F6: Cycle engaged mode")
add_to_chat(123, "F7: Cycle idle mode, F8: Lock weapon")
add_to_chat(123, "F9: Toggle speed gear, F10: Toggle low buff")
add_to_chat(123, "F12: Hide information text box")

----------------------------------------------------------------
-- INFORMATION BOX & OTHER FUNCTIONS
----------------------------------------------------------------

default_settings = {
  bg = { alpha = 0 },
  pos = { x = -35, y = -2 },
  flags = { draggable = false, right = true },
  text = { font = "Arial", size = 11, stroke = { width = 1}},
}

text_box = texts.new(default_settings)
text_box:visible(true)

function build_info_box()
    local function format_toggle(toggle)
        return toggle == "On" and "\\cs(0,255,0)On\\cr" or "\\cs(255,0,0)Off\\cr"
    end

    local output = string.format(
        "[F5] Weapon: %s [F6] Engaged: %s [F7] Idle: %s [F8] Weapon Lock: %s [F9] Speed: %s [F10] Low Buff: %s",
        weapon_mode.current,
        engaged_mode.current,
        idle_mode.current,
        format_toggle(weapon_lock),
        format_toggle(toggle_speed),
        format_toggle(low_buff)
    )

    text_box:text(output)
end

-- We wait until inside get_sets() to build the info box initially, as that is where some weapon set logic is being handled.

function build_weapon_modes(weapon_sets)
    local weapons = {}

    for weapon, _ in pairs (weapon_sets) do
        weapons[#weapons + 1] = weapon
    end

    -- Why don't you just unpack in the same order that you were added, buddy?
    table.sort(weapons, function (a, b)
        return weapon_sets[a].index < weapon_sets[b].index
    end)

    add_to_chat(200, string.format("There are %s weapon modes.", #weapons))
    weapon_mode = M{table.unpack(weapons)}
end

function update_engaged_modes(weapon_sets)
    -- Get the sets (i.e. Idle, TP, etc.) from the currently active weapon mode
    local weapon = weapon_sets[weapon_mode.current]
    local weapon_engaged_sets = {}
    
    -- If the weapon has engaged sets associated with it, then use those.
    -- Otherwise, insert our own and assume that we want a non-engaged and a default TP toggle.
    if #weapon.engaged_sets > 0 then
        weapon_engaged_sets = weapon.engaged_sets
    else
        weapon_engaged_sets = {"Idle", "TP"}
    end

    add_to_chat(123, string.format("The current weapon has %s engaged sets associated with it.", #weapon.engaged_sets))
    engaged_mode = M{table.unpack(weapon_engaged_sets)}
end

----------------------------------------------------------------
-- LOCKSTYLE & MACROS
----------------------------------------------------------------

function update_lockstyle()
    send_command("wait 5;input /lockstyleset 16") -- Relic
end

function update_macro_book()
    -- DRG macro book
    if player.sub_job == "SAM" then
        send_command("input /macro book 15;input /macro set 1")
    elseif player.sub_job == "DNC" then
        send_command("input /macro book 16;input /macro set 1")
    elseif player.sub_job == "WAR" then
        send_command("input /macro book 17;input /macro set 1")
    end
end

update_lockstyle()
update_macro_book()

-- Individual spells should be added in the following way: sets.precast["Impact"]. This goes for precast and midcast.
function get_sets()
    ----------------------------------------------------------------
    -- WEAPON SETS
    ----------------------------------------------------------------
    -- Note that engaged_sets is automatically populated with Idle and TP if left empty.
    -- "Idle" is treated as a keyword and refers to whichever set the current idle mode is using.

    weapon_sets = {
         ["Trishula"] = {
            index = 1,
            gear = {
                main="Trishula",
                sub="Utu Grip",
            },
            engaged_sets = {"TP", "Safety"},
            overrides = {},
        },
        ["Shining One"] = {
            index = 2,
            gear = {
                main="Shining One",
                sub="Utu Grip",
            },
            engaged_sets = {"TP", "Safety"},
            overrides = {},
        },
        ["Naegling"] = {
            index = 3,
            gear = {
                main="Naegling",
                sub=empty,
            },
            engaged_sets = {"Fencer", "Safety", "Kraken"},
            overrides = {
                ["Kraken"] = {
                    main="Naegling",
                    sub="Kraken Club",
                }
            },
        },
        ["Mafic Cudgel"] = {
            index = 4,
            gear = {
                main="Mafic Cudgel",
                sub=empty,
            },
            engaged_sets = {"Fencer", "Safety", "Kraken"},
            overrides = {
                ["Kraken"] = {
                    main="Naegling",
                    sub="Kraken Club",
                }
            },
        },
        ["Malignance Pole"] = {
            index = 5,
            gear = {
                main="Malignance Pole",
                sub="Utu Grip",
            },
            engaged_sets = {"TP", "Safety"},
            overrides = {},
        },
        ["Malevolence"] = {
            index = 6,
            gear = {
                main="Malevolence",
                sub=empty,
            },
            engaged_sets = {"Fencer", "Safety"},
            overrides = {},
        },
    }

    build_weapon_modes(weapon_sets)
    update_engaged_modes(weapon_sets)
    build_info_box()
    
    ----------------------------------------------------------------
    -- GEAR PLACEHOLDERS
    ----------------------------------------------------------------
    
    jse = {}                       -- Leave this empty
    jse.AF = {}                    -- Leave this empty
    jse.relic = {}                 -- Leave this empty
    jse.empyrean = {}              -- Leave this empty
    jse.capes = {}                 -- Leave this empty

    jse.AF = {
        head="Vishap Armet +3",
        body="Vishap Mail +3",
        hands="Vishap Finger Gauntlets +3",
        legs="Vishap Brais +3",
        feet="Vishap Greaves +3",
    }

    jse.relic = {
        head="Pteroslaver Armet +4",
        body="Pteroslaver Mail +2",
        hands="Pteroslaver Finger Gauntlets +4",
        legs="Pteroslaver Brais +3",
        feet="Pteroslaver Greaves +2",
    }

    jse.empyrean = {
        head="Peltast's Mezail +3",
        body="Peltast's Plackart +3",
        hands="Peltast's Vambraces +3",
        legs="Peltast's Cuissots +3",
        feet="Peltast's Schynbalds +3",
    }

    jse.capes = {
        dex_da={ name="Brigantia's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Dbl.Atk."+10','Phys. dmg. taken-10%',}},
        str_wsd={ name="Brigantia's Mantle", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Weapon skill damage +10%','Phys. dmg. taken-10%',}}, --Diarmuid, Impulse Drive, Camlann's Torment, Savage Blade
        str_crit={ name="Brigantia's Mantle", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Crit.hit rate+10','Phys. dmg. taken-10%',}}, -- Stardiver Shining One, Drakesbane
        str_da={ name="Brigantia's Mantle", augments={'STR+20','Accuracy+20 Attack+20','STR+10','"Dbl.Atk."+10','Phys. dmg. taken-10%',}}, -- Stardiver No Shining One
        dex_stp={ name="Brigantia's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Store TP"+10','Phys. dmg. taken-10%',}}, -- Kraken Club TP
    }

    -- DEX WSD: DEX+20, Accuracy+20 Attack+20, DEX+10, Weapon skill damage+10%, Phys. dmg. taken-10% (Geirskogul)
    -- INT WSD: INT +30, Magic Acc / Magic Dmg +20, Weapon skill damage +10%, Phys. dmg. taken-10% (Magic WS like Cataclysm or Aeolian Edge)

    ----------------------------------------------------------------
    -- GEAR SETS
    ----------------------------------------------------------------
    
    sets = {}
    sets.precast = {}               -- Leave this empty
    sets.midcast = {}               -- Leave this empty
    sets.idle = {}                  -- Leave this empty
    sets.ja = {}                    -- Leave this empty
    sets.ws = {}                    -- Leave this empty
    sets.engaged = {}               -- Leave this empty
    sets.buff = {}                  -- Leave this empty
    sets.pet = {}                   -- Leave this empty

    ----------------------------------------------------------------
    -- IDLE MODES
    ----------------------------------------------------------------

    -- There is a case for having a separate no-wyvern set (Hearty Earring, Warder's Charm, etc.)
    sets.idle["Normal"] = {                 -- 29 PDT, 22 DT (51 PDT, Cap MDT with Shell V)
        ammo="Staunch Tathlum",             -- 2 DT
        head="Null Masque",                 -- 10 DT, 2 Regain
        body="Gleti's Cuirass",             -- 9 PDT, 3 Regain
        hands="Gleti's Gauntlets",          -- 7 PDT, 2 Regain
        legs="Gleti's Breeches",            -- 8 PDT, 3 Regain
        feet="Gleti's Boots",               -- 5 PDT, 2 Regain
        neck={ name="Dgn. Collar +1", augments={'Path: A',}}, -- Wyvern level, ??? Wyvern DT
        waist="Carrier's Sash",
        left_ear="Arete del Luna +1",
        right_ear={ name="Pel. Earring +1", augments={'System: 1 ID: 1676 Val: 0','Accuracy+11','Mag. Acc.+11','Crit.hit rate+3',}}, -- Wyvern level
        left_ring="Murky Ring",             -- 10 DT
        right_ring="Shneddick Ring",        -- Resists
        back="Null Shawl",                  -- MEVA
    }

    sets.idle["DT"] = set_combine(sets.idle["Normal"], { -- +27 DT (Would cap DT on the main set with Staunch Tathlum +1)
        body="Adamantite Armor",            -- 20 DT
        feet="Nyame Sollerets",             -- 7 DT
    })

    ----------------------------------------------------------------
    -- MELEE "IDLE"
    ----------------------------------------------------------------

    -- Assuming Haste I + BRD songs - I can put together low-haste sets later if I feel like it

    sets.engaged["TP"] = { -- /SAM /DRK
        ranged=empty,
        ammo="Coiste Bodhar",
        head="Hjarrandi Helm",
        body="Hjarrandi Breast.",
        hands=jse.empyrean.hands,
        legs="Nyame Flanchard",
        feet="Flam. Gambieras +2",
        neck="Vim Torque +1",
        waist="Kentarch Belt +1",
        left_ear="Sherida Earring",
        right_ear="Sroda Earring",
        left_ring="Niqmaddu Ring",
        right_ring="Lehko's Ring",
        back=jse.capes.dex_da,
    }

    -- Uncomment when Sroda Earring is being used
    sets.engaged["TP"].no_wyvern = set_combine(sets.engaged["TP"], {
        right_ear="Telos Earring",
    })

    sets.engaged["Fencer"] = { -- Sword
        ranged=empty,
        ammo="Coiste Bodhar",
        head="Hjarrandi Helm",
        body=jse.empyrean.body,
        hands=jse.empyrean.hands,
        legs="Nyame Flanchard",
        feet=jse.empyrean.feet,
        neck="Vim Torque +1",
        waist="Kentarch Belt +1",
        left_ear="Sherida Earring",
        right_ear="Sroda Earring",
        left_ring="Niqmaddu Ring",
        right_ring="Lehko's Ring",
        back=jse.capes.dex_da,
    }

    -- Uncomment when Sroda Earring is being used
    sets.engaged["Fencer"].no_wyvern = set_combine(sets.engaged["Fencer"], {
        right_ear="Telos Earring",
    })

    sets.engaged["Safety"] = { -- Maximal DT and MEVA if I'm suffering
        ranged=empty,
        ammo="Coiste Bodhar",
        head="Nyame Helm",
        body="Nyame Mail",
        hands="Nyame Gauntlets",
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Kentarch Belt +1",
        left_ear="Sherida Earring",
        right_ear="Sroda Earring",
        left_ring="Niqmaddu Ring",
        right_ring="Moonbeam Ring",
        back=jse.capes.dex_da,
    }

    sets.engaged["Safety"].no_wyvern = set_combine(sets.engaged["Safety"], {
        right_ear="Telos Earring",
    })

    -- I'm just assuming RDM, BRD and COR are buffing me + I'm using Sublime Sushi
    sets.engaged["Kraken"] = { -- /DNC
        ranged=empty,
        ammo="Amar Cluster",
        head="Ischkur Turban",
        body=jse.empyrean.body,
        hands=jse.empyrean.hands,
        legs=jse.empyrean.legs,
        feet=jse.empyrean.feet,
        neck="Null Loop",
        waist="Null Belt",
        left_ear="Crep. Earring",
        right_ear="Telos Earring",
        left_ring="Niqmaddu Ring",
        right_ring="Lehko's Ring",
        back=jse.capes.dex_stp,
    }

    ----------------------------------------------------------------
    -- PRECAST
    ----------------------------------------------------------------

    sets.precast.fast_cast = set_combine(sets.idle["Normal"], { --  45 FC
        ammo="Sapience Orb",            -- 2 FC
        --head=,
        body="Sacro Breastplate",       -- 10 FC
        hands={ name="Leyline Gloves", augments={'Accuracy+12','Mag. Acc.+14','"Mag.Atk.Bns."+15','"Fast Cast"+2',}}, -- 7 FC
        legs="Enif Cosciales",          -- 8 FC
        feet={ name="Carmine Greaves +1", augments={'HP+80','MP+80','Phys. dmg. taken -4',}}, -- 8 FC
        neck="Voltsurge Torque",        -- 4 FC
        --waist=,
        left_ear="Etiolation Earring",  -- 1 FC
        right_ear="Loquac. Earring",    -- 2 FC
        left_ring="Prolix Ring",        -- 2 FC
        right_ring="Naji's Loop",       -- 1 FC
        --back=
    })

    ----------------------------------------------------------------
    -- MAGIC
    ----------------------------------------------------------------

    ----------------------------------------------------------------
    -- JOB ABILITIES 
    ----------------------------------------------------------------
    
    sets.ja["Call Wyvern"] = {
        body=jse.relic.body,
    }

    sets.ja["Spirit Surge"] = sets.ja["Call Wyvern"]

    sets.ja["Jump"] = {
        ammo="Coiste Bodhar",           -- Replace with Aurgelmir orb (/+1)
        head="Flam. Zucchetto +2",
        body=jse.AF.body,
        hands=jse.AF.hands,
        legs=jse.relic.legs,
        feet="Ostro Greaves",
        neck="Vim Torque +1",
        waist="Sailfi Belt +1",
        left_ear="Sherida Earring",
        right_ear="Telos Earring",
        left_ring="Petrov Ring",        -- Replace with Niqmaddu Ring
        right_ring="Lehko's Ring",      -- Replace with Chirich Ring (maybe)
        back=jse.capes.dex_da,
    }

    sets.ja["High Jump"] = sets.ja["Jump"]

    sets.ja["Soul Jump"] = sets.ja["Jump"]

    sets.ja["Spirit Jump"] = set_combine(sets.ja["Jump"], { 
        feet=jse.empyrean.feet,
    })

    sets.ja["Angon"] = { -- Consider TH for easy tagging
        ammo="Angon",
        hands=jse.relic.hands,
    }

    sets.ja["Spirit Link"] = {
        hands=jse.empyrean.hands,
        feet=jse.relic.feet,
        -- Add Pratik Earring
    }

    sets.ja["Ancient Circle"] = {
        legs=jse.AF.legs,
    }

    -- Nothing for Steady Wing, as HP swaps don't work for that

    ----------------------------------------------------------------
    -- PET
    ----------------------------------------------------------------

    -- NOTE THAT YOU CAN BE HIT WHENEVER YOUR WYVERN IS DOING A THING.
    -- Expand these if I feel like it later.

    sets.pet["Elemental Breath"] = { -- I don't know if this applies when I ask the Wyvern to do it or when the Wyvern does it regardless
        head=jse.relic.head,
    }

    sets.pet["Healing Breath"] = { -- I don't know if this applies when I ask the Wyvern to do it or when the Wyvern does it regardless
        head=jse.relic.head,
    }

    ----------------------------------------------------------------
    -- NORMAL WEAPONSKILLS
    ----------------------------------------------------------------

    sets.ws.default = { -- Generic physical, based on Stardiver because shrug
        ranged=empty,
        ammo="Coiste Bodhar",
        head=jse.relic.head,
        body="Gleti's Cuirass",
        hands=jse.empyrean.hands,
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck="Fotia Gorget",
        waist="Sailfi Belt +1",
        left_ear="Sherida Earring",
        right_ear="Moonshade Earring",
        left_ring="Niqmaddu Ring",
        right_ring="Sroda Ring",
        back=jse.capes.str_da,
    }

    sets.ws.default.low_buff = { -- Generic physical, based on Stardiver because shrug
        ranged=empty,
        ammo="Coiste Bodhar",
        head=jse.relic.head,
        body=jse.empyrean.body,
        hands=jse.empyrean.hands,
        legs=jse.empyrean.legs,
        feet=jse.empyrean.feet,
        neck="Fotia Gorget",
        waist="Sailfi Belt +1",
        left_ear="Sherida Earring",
        right_ear="Moonshade Earring",
        left_ring="Niqmaddu Ring",
        right_ring="Sroda Ring",
        back=jse.capes.str_da,
    }

    sets.ws["Impulse Drive"] = {
        ranged=empty,
        ammo="Knobkierrie",
        head=jse.empyrean.head,
        body="Nyame Mail",
        hands=jse.relic.hands,
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Moonshade Earring",
        right_ear="Thrud Earring",
        left_ring="Niqmaddu Ring",
        right_ring="Sroda Ring",
        back=jse.capes.str_wsd,
    }

    sets.ws["Impulse Drive"].low_buff = {
        ranged=empty,
        ammo="Knobkierrie",
        head=jse.empyrean.head,
        body=jse.empyrean.body,
        hands=jse.relic.hands,
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Moonshade Earring",
        right_ear="Thrud Earring",
        left_ring="Niqmaddu Ring",
        right_ring="Epaminondas's Ring",
        back=jse.capes.str_wsd,
    }

    sets.ws["Penta Thrust"] = {
        ranged=empty,
        ammo="Coiste Bodhar",
        head=jse.empyrean.head,
        body="Gleti's Cuirass",
        hands=jse.empyrean.hands,
        legs="Nyame Flanchard",
        feet=jse.empyrean.feet,
        neck="Rep. Plat. Medal",
        waist="Sailfi Belt +1",
        left_ear="Sherida Earring",
        right_ear="Thrud Earring",
        left_ring="Niqmaddu Ring",
        right_ring="Petrov Ring",
        back=jse.capes.str_da,
    }

    sets.ws["Penta Thrust"].low_buff = {
        ranged=empty,
        ammo="Coiste Bodhar",
        head=jse.empyrean.head,
        body=jse.empyrean.body,
        hands=jse.empyrean.hands,
        legs=jse.empyrean.legs,
        feet=jse.empyrean.feet,
        neck="Rep. Plat. Medal",
        waist="Sailfi Belt +1",
        left_ear="Sherida Earring",
        right_ear="Thrud Earring",
        left_ring="Niqmaddu Ring",
        right_ring="Sroda Ring",
        back=jse.capes.str_da,
    }

    sets.ws["Stardiver"] = {
        ranged=empty,
        ammo="Coiste Bodhar",
        head=jse.relic.head,
        body="Gleti's Cuirass",
        hands=jse.empyrean.hands,
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck="Fotia Gorget",
        waist="Sailfi Belt +1",
        left_ear="Sherida Earring",
        right_ear="Moonshade Earring",
        left_ring="Niqmaddu Ring",
        right_ring="Sroda Ring",
        back=jse.capes.str_da,
    }

    sets.ws["Stardiver"].low_buff = {
        ranged=empty,
        ammo="Coiste Bodhar",
        head=jse.relic.head,
        body=jse.empyrean.body,
        hands=jse.empyrean.hands,
        legs=jse.empyrean.legs,
        feet=jse.empyrean.feet,
        neck="Fotia Gorget",
        waist="Sailfi Belt +1",
        left_ear="Sherida Earring",
        right_ear="Moonshade Earring",
        left_ring="Niqmaddu Ring",
        right_ring="Sroda Ring",
        back=jse.capes.str_da,
    }

    sets.ws["Sonic Thrust"] = {
        ranged=empty,
        ammo="Knobkierrie",
        head=jse.empyrean.head,
        body="Nyame Mail",
        hands=jse.relic.hands,
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Moonshade Earring",
        right_ear="Thrud Earring",
        left_ring="Niqmaddu Ring",
        right_ring="Epaminondas's Ring",
        back=jse.capes.str_wsd,
    }

    sets.ws["Sonic Thrust"].low_buff = {
        ranged=empty,
        ammo="Knobkierrie",
        head=jse.empyrean.head,
        body="Nyame Mail",
        hands=jse.relic.hands,
        legs=jse.AF.legs,
        feet="Nyame Sollerets",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Moonshade Earring",
        right_ear="Thrud Earring",
        left_ring="Niqmaddu Ring",
        right_ring="Epaminondas's Ring",
        back=jse.capes.str_wsd,
    }

    sets.ws["Camlann's Torment"] = {
        ranged=empty,
        ammo="Knobkierrie",
        head=jse.empyrean.head,
        body=jse.empyrean.body,
        hands=jse.relic.hands,
        legs="Gleti's Breeches",
        feet="Nyame Sollerets",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Thrud Earring",
        right_ear={ name="Pel. Earring +1", augments={'System: 1 ID: 1676 Val: 0','Accuracy+11','Mag. Acc.+11','Crit.hit rate+3',}},
        left_ring="Niqmaddu Ring",
        right_ring="Sroda Ring",
        back=jse.capes.str_wsd,
    }

    sets.ws["Camlann's Torment"].low_buff = {
        ranged=empty,
        ammo="Knobkierrie",
        head=jse.empyrean.head,
        body="Nyame Mail",
        hands=jse.relic.hands,
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Thrud Earring",
        right_ear="Epaminondas's Ring",
        left_ring="Niqmaddu Ring",
        right_ring="Sroda Ring",
        back=jse.capes.str_wsd,
    }

    sets.ws["Drakesbane"] = {
        ranged=empty,
        ammo="Coiste Bodhar",
        head="Blistering Sallet +1",
        body="Hjarrandi Breast.",
        hands="Flam. Manopolas +2",
        legs=jse.empyrean.legs,
        feet="Flam. Gambieras +2",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Sherida Earring",
        right_ear={ name="Pel. Earring +1", augments={'System: 1 ID: 1676 Val: 0','Accuracy+11','Mag. Acc.+11','Crit.hit rate+3',}},
        left_ring="Niqmaddu Ring",
        right_ring="Lehko's Ring",
        back=jse.capes.str_crit,
    }

    sets.ws["Drakesbane"].low_buff = {
        ranged=empty,
        ammo="Coiste Bodhar",
        head="Blistering Sallet +1",
        body="Hjarrandi Breast.",
        hands="Flam. Manopolas +2",
        legs=jse.empyrean.legs,
        feet="Flam. Gambieras +2",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Moonshade Earring",
        right_ear={ name="Pel. Earring +1", augments={'System: 1 ID: 1676 Val: 0','Accuracy+11','Mag. Acc.+11','Crit.hit rate+3',}},
        left_ring="Niqmaddu Ring",
        right_ring="Lehko's Ring",
        back=jse.capes.str_crit,
    }

    ----------------------------------------------------------------
    -- SHINING ONE WEAPONSKILLS
    ----------------------------------------------------------------

    sets.ws.default.shining_one = { -- Generic physical, based on Stardiver because shrug
        ranged=empty,
        ammo="Coiste Bodhar",
        head="Blistering Sallet +1",
        body="Gleti's Cuirass",
        hands="Flam. Manopolas +2",
        legs=jse.empyrean.legs,
        feet="Flam. Gambieras +2",
        neck="Fotia Gorget",
        waist="Fotia Belt",
        left_ear="Moonshade Earring",
        right_ear={ name="Pel. Earring +1", augments={'System: 1 ID: 1676 Val: 0','Accuracy+11','Mag. Acc.+11','Crit.hit rate+3',}},
        left_ring="Niqmaddu Ring",
        right_ring="Lehko's Ring",
        back=jse.capes.str_crit,
    }

    sets.ws.default.shining_one.low_buff = { -- Generic physical, based on Stardiver because shrug
        ranged=empty,
        ammo="Coiste Bodhar",
        head="Blistering Sallet +1",
        body="Hjarrandi Breast.",
        hands="Flam. Manopolas +2",
        legs=jse.empyrean.legs,
        feet="Gleti's Boots",
        neck="Fotia Gorget",
        waist="Fotia Belt",
        left_ear="Moonshade Earring",
        right_ear={ name="Pel. Earring +1", augments={'System: 1 ID: 1676 Val: 0','Accuracy+11','Mag. Acc.+11','Crit.hit rate+3',}},
        left_ring="Niqmaddu Ring",
        right_ring="Lehko's Ring",
        back=jse.capes.str_crit,
    }

    sets.ws["Impulse Drive"].shining_one = {
        ranged=empty,
        ammo="Knobkierrie",
        head=jse.empyrean.head,
        body="Gleti's Cuirass",
        hands=jse.relic.hands,
        legs=jse.empyrean.legs,
        feet="Nyame Sollerets",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Moonshade Earring",
        right_ear={ name="Pel. Earring +1", augments={'System: 1 ID: 1676 Val: 0','Accuracy+11','Mag. Acc.+11','Crit.hit rate+3',}},
        left_ring="Niqmaddu Ring",
        right_ring="Lehko's Ring",
        back=jse.capes.str_crit,
    }

    sets.ws["Impulse Drive"].shining_one.low_buff = {
        ranged=empty,
        ammo="Knobkierrie",
        head="Blistering Sallet +1",
        body="Hjarrandi Breast.",
        hands=jse.relic.hands,
        legs=jse.empyrean.legs,
        feet="Nyame Sollerets",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Moonshade Earring",
        right_ear={ name="Pel. Earring +1", augments={'System: 1 ID: 1676 Val: 0','Accuracy+11','Mag. Acc.+11','Crit.hit rate+3',}},
        left_ring="Niqmaddu Ring",
        right_ring="Lehko's Ring",
        back=jse.capes.str_crit,
    }

    sets.ws["Penta Thrust"].shining_one = {
        ranged=empty,
        ammo="Coiste Bodhar",
        head="Blistering Sallet +1",
        body="Hjarrandi Breast.",
        hands="Flam. Manopolas +2",
        legs=jse.empyrean.legs,
        feet="Flam. Gambieras +2",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Sherida Earring",
        right_ear={ name="Pel. Earring +1", augments={'System: 1 ID: 1676 Val: 0','Accuracy+11','Mag. Acc.+11','Crit.hit rate+3',}},
        left_ring="Niqmaddu Ring",
        right_ring="Lehko's Ring",
        back=jse.capes.str_crit,
    }

    sets.ws["Penta Thrust"].shining_one.low_buff = {
        ranged=empty,
        ammo="Coiste Bodhar",
        head="Blistering Sallet +1",
        body="Hjarrandi Breast.",
        hands="Flam. Manopolas +2",
        legs=jse.empyrean.legs,
        feet="Gleti's Boots",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Sherida Earring",
        right_ear={ name="Pel. Earring +1", augments={'System: 1 ID: 1676 Val: 0','Accuracy+11','Mag. Acc.+11','Crit.hit rate+3',}},
        left_ring="Niqmaddu Ring",
        right_ring="Lehko's Ring",
        back=jse.capes.str_crit,
    }

    sets.ws["Stardiver"].shining_one = {
        ranged=empty,
        ammo="Coiste Bodhar",
        head="Blistering Sallet +1",
        body="Gleti's Cuirass",
        hands="Flam. Manopolas +2",
        legs=jse.empyrean.legs,
        feet="Flam. Gambieras +2",
        neck="Fotia Gorget",
        waist="Fotia Belt",
        left_ear="Moonshade Earring",
        right_ear={ name="Pel. Earring +1", augments={'System: 1 ID: 1676 Val: 0','Accuracy+11','Mag. Acc.+11','Crit.hit rate+3',}},
        left_ring="Niqmaddu Ring",
        right_ring="Lehko's Ring",
        back=jse.capes.str_crit,
    }

    sets.ws["Stardiver"].shining_one.low_buff = {
        ranged=empty,
        ammo="Coiste Bodhar",
        head="Blistering Sallet +1",
        body="Hjarrandi Breast.",
        hands="Flam. Manopolas +2",
        legs=jse.empyrean.legs,
        feet="Gleti's Boots",
        neck="Fotia Gorget",
        waist="Fotia Belt",
        left_ear="Moonshade Earring",
        right_ear={ name="Pel. Earring +1", augments={'System: 1 ID: 1676 Val: 0','Accuracy+11','Mag. Acc.+11','Crit.hit rate+3',}},
        left_ring="Niqmaddu Ring",
        right_ring="Lehko's Ring",
        back=jse.capes.str_crit,
    }

    sets.ws["Sonic Thrust"].shining_one = {
        ranged=empty,
        ammo="Knobkierrie",
        head=jse.empyrean.head,
        body="Gleti's Cuirass",
        hands=jse.relic.hands,
        legs=jse.AF.legs,
        feet="Nyame Sollerets",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Moonshade Earring",
        right_ear="Thrud Earring",
        left_ring="Niqmaddu Ring",
        right_ring="Lehko's Ring",
        back=jse.capes.str_wsd,
    }

    sets.ws["Sonic Thrust"].shining_one.low_buff = {
        ranged=empty,
        ammo="Knobkierrie",
        head="Blistering Sallet +1",
        body="Hjarrandi Breast.",
        hands=jse.relic.hands,
        legs=jse.empyrean.legs,
        feet="Nyame Sollerets",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Moonshade Earring",
        right_ear={ name="Pel. Earring +1", augments={'System: 1 ID: 1676 Val: 0','Accuracy+11','Mag. Acc.+11','Crit.hit rate+3',}},
        left_ring="Niqmaddu Ring",
        right_ring="Lehko's Ring",
        back=jse.capes.str_crit,
    }

    sets.ws["Camlann's Torment"].shining_one = {
        ranged=empty,
        ammo="Knobkierrie",
        head=jse.empyrean.head,
        body="Gleti's Cuirass",
        hands=jse.relic.hands,
        legs="Gleti's Breeches",
        feet="Nyame Sollerets",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Thrud Earring",
        right_ear={ name="Pel. Earring +1", augments={'System: 1 ID: 1676 Val: 0','Accuracy+11','Mag. Acc.+11','Crit.hit rate+3',}},
        left_ring="Niqmaddu Ring",
        right_ring="Sroda Ring",
        back=jse.capes.str_wsd,
    }

    sets.ws["Camlann's Torment"].shining_one.low_buff = {
        ranged=empty,
        ammo="Knobkierrie",
        head=jse.empyrean.head,
        body="Hjarrandi Breast.",
        hands=jse.relic.hands,
        legs=jse.empyrean.legs,
        feet="Nyame Sollerets",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Moonshade Earring",
        right_ear="Thrud Earring",
        left_ring="Niqmaddu Ring",
        right_ring="Lehko's Ring",
        back=jse.capes.str_crit,
    }

    sets.ws["Drakesbane"].shining_one = {
        ranged=empty,
        ammo="Coiste Bodhar",
        head="Blistering Sallet +1",
        body="Gleti's Cuirass",
        hands="Flam. Manopolas +2",
        legs=jse.empyrean.legs,
        feet="Flam. Gambieras +2",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Sherida Earring",
        right_ear="Moonshade Earring",
        left_ring="Niqmaddu Ring",
        right_ring="Lehko's Ring",
        back=jse.capes.str_crit,
    }

    sets.ws["Drakesbane"].shining_one.low_buff = {
        ranged=empty,
        ammo="Coiste Bodhar",
        head="Blistering Sallet +1",
        body="Hjarrandi Breast.",
        hands="Flam. Manopolas +2",
        legs=jse.empyrean.legs,
        feet="Flam. Gambieras +2",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Sherida Earring",
        right_ear="Moonshade Earring",
        left_ring="Niqmaddu Ring",
        right_ring="Lehko's Ring",
        back=jse.capes.str_crit,
    }

    ----------------------------------------------------------------
    -- OTHER WEAPONSKILLS
    ----------------------------------------------------------------

    sets.ws["Raiden Thrust"] = {
        ranged=empty,
        ammo="Knobkierrie",
        head="Nyame Helm",
        body="Sacro Breastplate",
        hands="Nyame Gauntlets",
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck="Sibyl Scarf",
        waist="Orpheus's Sash",
        left_ear="Moonshade Earring",
        right_ear="Friomisi Earring",
        left_ring="Epaminondas's Ring",
        right_ring="Metamor. Ring +1",
        back=jse.capes.str_wsd, -- Replace with INT WSD
    }

    sets.ws["Retribution"] = {
        ranged=empty,
        ammo="Knobkierrie",
        head=jse.empyrean.head,
        body=jse.empyrean.body,
        hands=jse.relic.hands,
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Fotia Belt",
        left_ear="Moonshade Earring",
        right_ear={ name="Pel. Earring +1", augments={'System: 1 ID: 1676 Val: 0','Accuracy+11','Mag. Acc.+11','Crit.hit rate+3',}},
        left_ring="Niqmaddu Ring",
        right_ring="Sroda Ring",
        back=jse.capes.str_wsd,
    }

    sets.ws["Retribution"].low_buff = {
        ranged=empty,
        ammo="Knobkierrie",
        head=jse.empyrean.head,
        body="Nyame Mail",
        hands=jse.relic.hands,
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Thrud Earring",
        right_ear="Moonshade Earring",
        left_ring="Epaminondas's Ring",
        right_ring="Niqmaddu Ring",
        back=jse.capes.str_wsd,
    }

    sets.ws["Aeolian Edge"] = {
        ranged=empty,
        ammo="Knobkierrie",
        head="Nyame Helm",
        body="Sacro Breastplate",
        hands="Nyame Gauntlets",
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck="Sibyl Scarf",
        waist="Orpheus's Sash",
        left_ear="Moonshade Earring",
        right_ear="Friomisi Earring",
        left_ring="Epaminondas's Ring",
        right_ring="Metamor. Ring +1",
        back="Alabaster Mantle", -- Replace with INT WSD
    }

    sets.ws["Savage Blade"] = {
        ranged=empty,
        ammo="Knobkierrie",
        head=jse.empyrean.head,
        body=jse.empyrean.body,
        hands=jse.relic.hands,
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Thrud Earring",
        right_ear="Moonshade Earring",
        left_ring="Epaminondas's Ring",
        right_ring="Niqmaddu Ring",
        back=jse.capes.str_wsd,
    }

    sets.ws["Savage Blade"].low_buff = {
        ranged=empty,
        ammo="Knobkierrie",
        head=jse.empyrean.head,
        body="Nyame Mail",
        hands=jse.relic.hands,
        legs=jse.empyrean.legs,
        feet=jse.empyrean.feet,
        neck={ name="Dgn. Collar +1", augments={'Path: A',}},
        waist="Sailfi Belt +1",
        left_ear="Thrud Earring",
        right_ear="Moonshade Earring",
        left_ring="Epaminondas's Ring",
        right_ring="Niqmaddu Ring",
        back=jse.capes.str_wsd,
    }

    sets.ws["Judgment"] = {
        ranged=empty,
        ammo="Knobkierrie",
        head=jse.empyrean.head,
        body="Nyame Mail",
        hands=jse.relic.hands,
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck="Null Loop",
        waist="Kentarch Belt +1",
        left_ear="Thrud Earring",
        right_ear="Moonshade Earring",
        left_ring="Epaminondas's Ring",
        right_ring="Sroda Ring",
        back=jse.capes.str_wsd,
    }

    sets.ws["Judgment"].low_buff = {
        ranged=empty,
        ammo="Knobkierrie",
        head=jse.empyrean.head,
        body=jse.empyrean.body,
        hands=jse.relic.hands,
        legs=jse.empyrean.legs,
        feet=jse.empyrean.feet,
        neck="Null Loop",
        waist="Kentarch Belt +1",
        left_ear="Thrud Earring",
        right_ear="Moonshade Earring",
        left_ring="Niqmaddu Ring",
        right_ring="Rufescent Ring",
        back=jse.capes.str_wsd,
    }

    ----------------------------------------------------------------
    -- BUFF
    ----------------------------------------------------------------

    -- Consider separating into Holy Water on self vs Cursna received sets because if I cast Cursna on myself I may want to use Menelaus's Ring
    sets.buff.doom = {
        neck="Nicander's Necklace", -- 20% Cursna, 30% Holy Water
        waist="Gishdubar Sash", -- 10% Cursna
        left_ring="Purity Ring", -- 7% Cursna, 7% Holy Water
        right_ring="Blenmot's Ring +1", -- 10% Holy Water
    }

end

----------------------------------------------------------------
-- HELPER FUNCTIONS 
----------------------------------------------------------------

function equip_current_weapon()
    local current_weapon = weapon_sets[weapon_mode.current]
    local engaged_override = current_weapon.overrides[engaged_mode.current]

    -- First check if the weapon has any engaged_mode specific permutation
    -- Otherwise, we'll just use the default gear
    if engaged_override then
        equip(engaged_override)
    else
        equip(current_weapon.gear)
    end
end

function equip_set_and_weapon(set)
    equip(set)

    -- This will only add the current weapon set to sets that have neither a main weapon or a sub (like a shield)
    if not set.main and not set.sub then
        equip_current_weapon()
    end
end

function idle()
    local function wyvern_engaged_check()
        if pet.isvalid == false and sets.engaged[engaged_mode.current].no_wyvern then
            equip_set_and_weapon(sets.engaged[engaged_mode.current].no_wyvern)
        else
            equip_set_and_weapon(sets.engaged[engaged_mode.current])
        end
    end

    -- Choose between engaged set and regular idle
    if player.status == "Engaged" then
        if engaged_mode.current == "Idle" then
            equip_set_and_weapon(sets.idle[idle_mode.current])
        else
            --equip_set_and_weapon(sets.engaged[engaged_mode.current])
            wyvern_engaged_check()
        end
    else
        equip_set_and_weapon(sets.idle[idle_mode.current])

        -- Speed overlay
        if toggle_speed == "On" then
            equip({right_ring="Shneddick Ring",})
        end
    end

    if buffactive["doom"] then
        equip(sets.buff.doom)
    end
end

function handle_toggle(toggle, label)
    local result = (toggle == "On") and "Off" or "On"
    add_to_chat(123, string.format("%s toggle: %s", label, result))
    return result
end

----------------------------------------------------------------
-- GEARSWAP FUNCTIONS
----------------------------------------------------------------
function precast(spell)
    if toggle_speed == "On" then
        add_to_chat(123, "Consider disabling the speed toggle!")
    end

    if spell.type == "WeaponSkill" then
        -- Default set
        local ws_set = sets.ws.default

        -- If the set exists, ws_set becomes this set
        if sets.ws[spell.name] then
            ws_set = sets.ws[spell.name]
        end

        -- If using Shining One, use the appropriate variant if it exists
        if weapon_mode.current == "Shining One" and ws_set.shining_one then
            ws_set = ws_set.shining_one
        end

        -- If we have low buffs, use the low buff variant if it exists
        if low_buff == "On" and ws_set.low_buff then
            ws_set = ws_set.low_buff
        end

        equip_set_and_weapon(ws_set)

    elseif spell.action_type == "Ability" then
        if sets.ja[spell.name] then
            equip_set_and_weapon(sets.ja[spell.name])
        end

    elseif spell.action_type == "Magic" then
        if sets.precast[spell.name] then
            equip_set_and_weapon(sets.precast[spell.name])
        else
            equip_set_and_weapon(sets.precast.fast_cast) -- General purpose
        end
    end

    if buffactive["doom"] then
        equip(sets.buff.doom)
    end
end

function midcast(spell)

    -- Missing anything spell-related

    if buffactive["doom"] then
        equip(sets.buff.doom)
    end
end

function aftercast(spell)
    -- I imagine Gearswap will not immediately register the pet's summoning, so any pet-related swaps will wait until pet_change for the idle swap
    if spell.name == "Call Wyvern" then
        return
    end

    idle()
end

function buff_change(name, gain, buff_details)
    -- I don't care if we're midaction. Doom needs immediate action.
    if name == "doom" then
        if gain == true then
            add_to_chat(123, "Doom.")
            --send_command("input /p Doom.")
        elseif gain == false and player.status ~= "Dead" and player.status ~= "Engaged Dead" then
            add_to_chat(123, "Doom is removed.")
            --send_command("input /p Doom is removed.")
        end

        idle()
    end
end

function status_change(new, old)
    idle()
end

function pet_change(pet,gain) -- Until I know any better
    if not midaction() then
        idle()
    end
end

function pet_midcast(spell)
    if not midaction() then
        -- Breath check
        local match_breath = breath_map[spell.name]
            
        if match_breath then
            equip_set_and_weapon(sets.pet[match_breath])
        end
    end

    -- Wear my doom gear even if my pet is doing a thing
    if buffactive["doom"] then
        equip(sets.buff.doom)
    end
end

function pet_aftercast(spell)
    if not midaction() then
        idle()
    end
end

function pet_status_change(new,old) -- Delete if unnecessary
    if not midaction() then
        idle()
    end
end

function sub_job_change(new,old)
    update_lockstyle()
    update_macro_book()
end

function self_command(command)
    -- Lowercase and split
    local commandArgs = T(command:lower():split(" "))
    local main_command = commandArgs[1]
    local sub_command = commandArgs[2]

    if main_command == "weaponmode" then
        weapon_mode:cycle()
        add_to_chat(123, string.format("Weapon mode set to %s", weapon_mode.current))
        update_engaged_modes(weapon_sets)
        idle()
    
    elseif main_command == "engagedmode" then
        engaged_mode:cycle()
        add_to_chat(123, string.format("Engaged mode set to %s", engaged_mode.current))
        idle()

    elseif main_command == "idlemode" then
        idle_mode:cycle()
        add_to_chat(123, string.format("Idle mode set to %s", idle_mode.current))
        idle()

    elseif main_command == "lockweapon" then
        weapon_lock = handle_toggle(weapon_lock, "Weapon Lock")

        if weapon_lock == "On" then
            equip_current_weapon()
            send_command("gs disable main;gs disable sub;gs disable range")
        else
            send_command("gs enable main;gs enable sub;gs enable range")
            equip_current_weapon()
        end

    elseif main_command == "togglespeed" then
        toggle_speed = handle_toggle(toggle_speed, "Speed")
        idle()

    elseif main_command == "lowbuff" then
        low_buff = handle_toggle(low_buff, "Low Buff")

    elseif main_command == "toggletextbox" then
        text_box:visible(not text_box:visible())

    else
        add_to_chat(123, "Command not recognised.")
    end

    build_info_box()
end

function file_unload(file_name)
    send_command("unbind f5")
    send_command("unbind f6")
    send_command("unbind f7")
    send_command("unbind f8")

    send_command("unbind f9")
    send_command("unbind f10")
    send_command("unbind f12")
end