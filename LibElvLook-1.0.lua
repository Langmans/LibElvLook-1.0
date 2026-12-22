-- LibElvLook-1.0: the role, class and spec icons and the shadows a player sees in ElvUI, for other addons.
-- Eltruism's and WindTools' count while the player has those turned on; the spec icons are those of Details.
--
--   local look = LibStub("LibElvLook-1.0")
--   if not look:SetRoleIcon(texture, "TANK") then texture:SetAtlas("...") end
--   look:SetShadow(frame)

-- MINOR goes up by one with every new feature, and a release's tag is the MINOR it ships (README).
local MAJOR, MINOR = "LibElvLook-1.0", 1

---@type LibElvLook?
local lib = LibStub:NewLibrary(MAJOR, MINOR)
if not lib then return end

-- Where icons come from. unitframes: what ElvUI's party frames show now, whoever put it there.
local sources = {
    auto = "auto",
    unitframes = "unitframes",
    elvui = "elvui",
    eltruism = "eltruism",
    windtools = "windtools",
}
lib.sources = sources

-- ElvUI's own textures (E.Media.Textures) by what UnitGroupRolesAssigned says.
---@type table<string, string>
local ELVUI_ROLES = { TANK = "Tank", HEALER = "Healer", DAMAGER = "DPS" }
-- WindTools' packs that are one sheet with all roles. SPEC shows a spec, or this sheet without one.
---@type table<string, boolean>
local SHEET_PACKS = { SQUARE = true, SPEC = true }
local DEFAULT_CLASS_STYLE = "flat"
local DETAILS_WINDOW = 1

---@return LibElvLookEngine?
local function Engine()
    if not ElvUI then return nil end
    return ElvUI[1] --[[@as LibElvLookEngine]]
end

---A setting some levels deep; nil when a level is not there, as before ElvUI has read its settings.
---@param from LibElvLookValue
---@param ... string
---@return LibElvLookValue
local function Read(from, ...)
    for index = 1, select("#", ...) do
        if type(from) ~= "table" then return nil end
        from = from[(select(index, ...))] --[[@as LibElvLookValue]]
    end
    return from
end

---@param value LibElvLookValue
---@return string? text nil for anything that is not
local function Text(value)
    return type(value) == "string" and value or nil
end

---Whether the game hides a value from addons; such a one cannot be looked up in a table.
---@param value string|integer|nil
---@return boolean
local function IsSecret(value)
    return issecretvalue ~= nil and issecretvalue(value) == true
end

---@param engine LibElvLookEngine
---@param ... string
---@return LibElvLookValue
local function Eltruism(engine, ...)
    return ElvUI_EltreumUI and Read(engine.db, "ElvUI_EltreumUI", ...)
end

---@param settings LibElvLookSettings WindTools has some in the profile and some in the private settings
---@param ... string
---@return LibElvLookValue
local function Wind(settings, ...)
    return WindTools and Read(settings, "WT", ...)
end

---Where role icons come from when the addon leaves it to the player's settings.
---@param engine LibElvLookEngine
---@return string
local function AutoRoleSource(engine)
    if
        Eltruism(engine, "otherstuff", "eltruismroleicons")
        or Wind(engine.private, "unitFrames", "roleIcon", "enable")
    then
        return sources.unitframes
    end
    local list = Wind(engine.private, "misc", "lfgList")
    return Read(list, "enable") and Read(list, "icon", "enable") and sources.windtools or sources.elvui
end

---@param engine LibElvLookEngine
---@param role string
---@return string? file
local function UnitFrameRole(engine, role)
    -- Eltruism puts an empty picture there for who wants no icon for damage on the party frames.
    if
        role == "DAMAGER"
        and Eltruism(engine, "otherstuff", "eltruismroleicons")
        and Eltruism(engine, "otherstuff", "eltruismroleiconsdisabledps")
    then
        return engine.Media.Textures.DPS
    end
    return engine:GetModule("UnitFrames").RoleIconTextures[role]
end

---Puts the icon of a role on a texture. Without a source it is the one the player sees elsewhere: that of
---the party frames when Eltruism or WindTools has replaced those, else that of WindTools' group finder list
---while that is on, else ElvUI's. A source that is not loaded gives ElvUI's.
---@param texture Texture
---@param role string? as UnitGroupRolesAssigned gives it
---@param source string? one of lib.sources
---@return boolean done false: the texture is as it was; no ElvUI, or no such role
function lib:SetRoleIcon(texture, role, source)
    local engine = Engine()
    if not engine or IsSecret(role) or not role or not ELVUI_ROLES[role] then return false end
    if not source or source == sources.auto then source = AutoRoleSource(engine) end
    ---@type string?
    local file
    if source == sources.unitframes then
        file = UnitFrameRole(engine, role)
    elseif source == sources.windtools and WindTools then
        local pack = Text(Wind(engine.private, "misc", "lfgList", "icon", "pack"))
        if not pack then return false end
        if SHEET_PACKS[pack] then
            texture:SetTexture(WindTools[1].Media.Textures.ROLES)
            texture:SetTexCoord(WindTools[2].GetRoleTexCoord(role))
            return true
        end
        file = Text(Read(WindTools[1].Media.RoleIcons, pack, role))
    else
        file = engine.Media.Textures[ELVUI_ROLES[role]]
    end
    if not file then return false end
    texture:SetTexture(file)
    texture:SetTexCoord(0, 1, 0, 1)
    return true
end

---The style of the first module of WindTools that shows class icons.
---@param engine LibElvLookEngine
---@return string?
local function WindClassStyle(engine)
    local groupInfo = Wind(engine.db, "tooltips", "groupInfo")
    if Read(groupInfo, "enable") then return Text(Read(groupInfo, "classIconStyle")) end
    local chat = Wind(engine.db, "social", "chatText")
    if Read(chat, "enable") and Read(chat, "classIcon") then return Text(Read(chat, "classIconStyle")) end
    return nil
end

---@param engine LibElvLookEngine
---@param texture Texture
---@param class string
---@return boolean
local function SetEltruismClass(engine, texture, class)
    local all = ElvUI_EltreumUI and ElvUI_EltreumUI.ClassIcons
    local style = Text(Eltruism(engine, "unitframes", "portraits", "general", "classiconstyle"))
    local icons = all and style and (all.mMT[style] or all.Custom[style])
    if not all or not icons then return false end
    local shared = all.data[class]
    local coords = icons.texCoords and icons.texCoords[class] or shared and shared.texCoords
    if not coords then return false end
    texture:SetTexture(icons.texture)
    texture:SetTexCoord(unpack(coords))
    return true
end

---Puts the icon of a class on a texture. Without a source it is Eltruism's while its portraits have class
---icons, else WindTools' in the style of its module that shows them.
---@param texture Texture
---@param class string? WARRIOR
---@param source string? lib.sources.eltruism or .windtools, or auto
---@param style string? of WindTools' icons, with that source
---@return boolean done false: the texture is as it was; neither shows class icons, or it is not loaded
function lib:SetClassIcon(texture, class, source, style)
    local engine = Engine()
    if not engine or IsSecret(class) or not class then return false end
    if not source or source == sources.auto then
        if Eltruism(engine, "unitframes", "portraits", "general", "classicons") then
            source = sources.eltruism
        else
            style = WindClassStyle(engine)
            source = style and sources.windtools
        end
    end
    if source == sources.eltruism then return SetEltruismClass(engine, texture, class) end
    if source ~= sources.windtools or not WindTools then return false end
    local file = WindTools[2].GetClassIconWithStyle(class, style or DEFAULT_CLASS_STYLE)
    if not file then return false end
    texture:SetTexture(file)
    texture:SetTexCoord(0, 1, 0, 1)
    return true
end

---Puts the icon of a spec on a texture: from the set that the first window of Details uses, such as
---Eltruism's, while it shows specs.
---@param texture Texture
---@param specID integer? as retail numbers them, on every client: 71 is Arms
---@return boolean done false: the texture is as it was; the game has an icon for every spec itself
function lib:SetSpecIcon(texture, specID)
    if not Details or IsSecret(specID) or not specID then return false end
    local window = Details:GetInstance(DETAILS_WINDOW)
    local row, coords = window and window.row_info, Details.class_specs_coords[specID]
    if not row or not row.use_spec_icons or not coords then return false end
    texture:SetTexture(row.spec_file)
    texture:SetTexCoord(unpack(coords))
    return true
end

---Whether an addon that has shadows is loaded, turned on or not: for greying out an option.
---@return boolean
function lib:HasShadowAddon()
    return Engine() ~= nil and (ElvUI_EltreumUI ~= nil or WindTools ~= nil)
end

---Whose shadows the player has on now; Eltruism's go first.
---@return string? source lib.sources.eltruism or .windtools
function lib:GetShadowSource()
    local engine = Engine()
    if not engine then return nil end
    if Eltruism(engine, "skins", "shadow", "enable") then return sources.eltruism end
    local skins = Wind(engine.private, "skins")
    return Read(skins, "enable") and Read(skins, "shadow") and sources.windtools or nil
end

---Shows the shadow round a frame while the player has shadows on, and hides it otherwise. It is made once, as
---Eltruism or WindTools makes one, and keeps that look.
---@param frame Frame
---@param wanted boolean? false: none, whatever the player has on
---@return boolean shown
function lib:SetShadow(frame, wanted)
    local elvFrame = frame --[[@as LibElvLookFrame]]
    local engine, source = Engine(), self:GetShadowSource()
    if wanted == false or not engine or not source then
        if elvFrame.shadow then elvFrame.shadow:Hide() end
        return false
    end
    if not elvFrame.shadow then
        if source == sources.eltruism and ElvUI_EltreumUI then
            local length = Eltruism(engine, "skins", "shadow", "length") --[[@as number?]]
            elvFrame:CreateShadow(length)
            ElvUI_EltreumUI:ShadowColor(elvFrame.shadow --[[@as Frame]])
        elseif WindTools then
            WindTools[1].Modules.Skins:CreateShadow(elvFrame)
        end
    end
    if not elvFrame.shadow then return false end
    elvFrame.shadow:Show()
    return true
end
