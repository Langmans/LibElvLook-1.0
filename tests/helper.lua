-- Loaded once by busted before the spec files (see .busted), from the repository root: a client with the
-- library, and stand-ins for ElvUI, Eltruism and WindTools with the parts it reads.

-- A value the client hides from addons.
SECRET = {}

---@return table texture it notes what it is given
function NewTexture()
    return {
        SetTexture = function(self, file)
            self.file = file
        end,
        SetTexCoord = function(self, ...)
            self.coords = { ... }
        end,
    }
end

---@return table frame with the method ElvUI gives every frame
function NewFrame()
    return {
        CreateShadow = function(self, size)
            self.shadow = NewShadow("elvui", size)
        end,
    }
end

---@param maker string
---@param size number?
---@return table
function NewShadow(maker, size)
    return {
        maker = maker,
        size = size,
        shown = true,
        Show = function(self)
            self.shown = true
        end,
        Hide = function(self)
            self.shown = false
        end,
    }
end

---ElvUI, with the unit frames' role icons it has by itself.
---@return table engine
function LoadElvUI()
    local unitFrames = { RoleIconTextures = { TANK = "elv-tank", HEALER = "elv-healer", DAMAGER = "elv-dps" } }
    local engine = {
        db = {},
        private = {},
        Media = { Textures = { Tank = "elv-tank", Healer = "elv-healer", DPS = "elv-dps" } },
        GetModule = function(_, name)
            return name == "UnitFrames" and unitFrames or nil
        end,
    }
    ElvUI = { engine }
    return engine
end

---Eltruism, with everything the library reads off.
---@return table db its settings
---@return table addon
function LoadEltruism()
    local engine = ElvUI[1]
    local db = {
        skins = { shadow = { enable = false, length = 5 } },
        otherstuff = { eltruismroleicons = false, eltruismroleiconsdisabledps = false },
        unitframes = { portraits = { general = { classicons = false, classiconstyle = "Hex" } } },
    }
    engine.db.ElvUI_EltreumUI = db
    ElvUI_EltreumUI = {
        ShadowColor = function(_, shadow)
            shadow.coloured = true
        end,
        ClassIcons = {
            mMT = { Hex = { texture = "hex", texCoords = { MAGE = { 1, 2, 3, 4 } } } },
            Custom = { Mine = { texture = "mine" } },
            data = { DRUID = { texCoords = { 5, 6, 7, 8 } } },
        },
    }
    return db, ElvUI_EltreumUI
end

---WindTools, with everything the library reads off.
---@return table private
---@return table db
function LoadWindTools()
    local engine = ElvUI[1]
    local private = {
        skins = { enable = false, shadow = false },
        unitFrames = { roleIcon = { enable = false } },
        misc = { lfgList = { enable = false, icon = { enable = false, pack = "SUNUI" } } },
    }
    local db = {
        tooltips = { groupInfo = { enable = false, classIconStyle = "round" } },
        social = { chatText = { enable = false, classIcon = false, classIconStyle = "square" } },
    }
    engine.private.WT, engine.db.WT = private, db
    WindTools = {
        {
            Media = { Textures = { ROLES = "wind-sheet" }, RoleIcons = { SUNUI = { TANK = "sun-tank" } } },
            Modules = {
                Skins = {
                    CreateShadow = function(_, frame)
                        if private.skins.shadow then frame.shadow = NewShadow("windtools") end
                    end,
                },
            },
        },
        {
            GetRoleTexCoord = function(role)
                return role, 1, 2, 3
            end,
            GetClassIconWithStyle = function(class, style)
                return class ~= "MONK" and style .. "-" .. class or nil
            end,
        },
    }
    return private, db
end

---Details, with one window.
---@param coords table<number, number[]> where a spec is on the texture
---@return table row the window's settings for its lines
function LoadDetails(coords)
    local row = { use_spec_icons = false, spec_file = "details-specs" }
    Details = {
        class_specs_coords = coords,
        GetInstance = function(_, id)
            return id == 1 and { row_info = row } or nil
        end,
    }
    return row
end

---Runs the library's file, as an addon that embeds it does.
function LoadLibrary()
    assert(loadfile("LibElvLook-1.0.lua"))("LibElvLook-1.0", {})
end

---A fresh client with the library and none of the addons. era: it has no secret values.
---@param opts { era: boolean? }?
---@return LibElvLook
function NewClient(opts)
    LibStub, issecretvalue = nil, nil
    ElvUI, ElvUI_EltreumUI, WindTools, Details = nil, nil, nil, nil
    if not (opts and opts.era) then
        function issecretvalue(value)
            return rawequal(value, SECRET)
        end
    end
    dofile("Libs/LibStub/LibStub.lua")
    LoadLibrary()
    return LibStub("LibElvLook-1.0") --[[@as LibElvLook]]
end
