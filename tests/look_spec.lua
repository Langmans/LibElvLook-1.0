-- Which icons and shadows the library gives, for what is loaded and turned on.

local lib, texture, frame

before_each(function()
    lib = NewClient()
    texture, frame = NewTexture(), NewFrame()
end)

---@param role string
---@param source string?
---@return string? file nil when the library left the texture alone
local function role(role, source)
    return lib:SetRoleIcon(texture, role, source) and texture.file or nil
end

---@param class string
---@param source string?
---@param style string?
---@return string? file nil when the library left the texture alone
local function class(class, source, style)
    return lib:SetClassIcon(texture, class, source, style) and texture.file or nil
end

describe("the library", function()
    it("loads once, and stays when an older copy comes after it", function()
        LoadLibrary()
        assert.are.equal(lib, LibStub("LibElvLook-1.0"))
    end)

    it("leaves everything alone without ElvUI", function()
        assert.is_nil(role("TANK"))
        assert.is_nil(class("MAGE"))
        assert.is_nil(lib:GetShadowSource())
        assert.is_false(lib:HasShadowAddon())
        assert.is_false(lib:SetShadow(frame))
        assert.are.same({ nil, nil, nil }, { texture.file, texture.coords, frame.shadow })
    end)
end)

describe("a role icon", function()
    it("is ElvUI's, whole, for each role", function()
        LoadElvUI()
        assert.are.equal("elv-tank", role("TANK"))
        assert.are.equal("elv-healer", role("HEALER"))
        assert.are.equal("elv-dps", role("DAMAGER"))
        assert.are.same({ 0, 1, 0, 1 }, texture.coords)
    end)

    it("leaves the texture alone for no role, and for one the game hides", function()
        LoadElvUI()
        assert.is_nil(role("NONE"))
        assert.is_nil(role(SECRET))
        assert.is_false(lib:SetRoleIcon(texture, nil))
        assert.is_nil(texture.file)
    end)

    it("works on a client without hidden values", function()
        lib = NewClient({ era = true })
        LoadElvUI()
        assert.are.equal("elv-tank", role("TANK"))
    end)

    it("is that of the party frames when Eltruism or WindTools has replaced those", function()
        local unitFrames = LoadElvUI():GetModule("UnitFrames")
        local db, private = LoadEltruism(), LoadWindTools()
        unitFrames.RoleIconTextures = { TANK = "new-tank", DAMAGER = "nothing" }
        assert.are.equal("elv-tank", role("TANK"))
        db.otherstuff.eltruismroleicons = true
        assert.are.equal("new-tank", role("TANK"))
        db.otherstuff.eltruismroleicons = false
        private.unitFrames.roleIcon.enable = true
        assert.are.equal("new-tank", role("TANK"))
    end)

    it("is ElvUI's for damage when Eltruism leaves that one out of the party frames", function()
        local unitFrames = LoadElvUI():GetModule("UnitFrames")
        local db = LoadEltruism()
        unitFrames.RoleIconTextures = { DAMAGER = "nothing" }
        db.otherstuff.eltruismroleicons = true
        assert.are.equal("nothing", role("DAMAGER"))
        db.otherstuff.eltruismroleiconsdisabledps = true
        assert.are.equal("elv-dps", role("DAMAGER"))
    end)

    it("is that of WindTools' group finder list when only that is on", function()
        LoadElvUI()
        local list = LoadWindTools().misc.lfgList
        list.enable = true
        assert.are.equal("elv-tank", role("TANK"))
        list.icon.enable = true
        assert.are.equal("sun-tank", role("TANK"))
        assert.are.same({ 0, 1, 0, 1 }, texture.coords)
        -- A role its pack does not have.
        assert.is_nil(role("HEALER"))
        for _, pack in ipairs({ "SQUARE", "SPEC" }) do
            list.icon.pack = pack
            assert.are.equal("wind-sheet", role("TANK"))
            assert.are.same({ "TANK", 1, 2, 3 }, texture.coords)
        end
    end)

    it("is of the source asked for, and ElvUI's when that is not there", function()
        local sources = lib.sources
        LoadElvUI():GetModule("UnitFrames").RoleIconTextures = { TANK = "new-tank" }
        assert.are.equal("new-tank", role("TANK", sources.unitframes))
        assert.are.equal("elv-tank", role("TANK", sources.windtools))
        LoadWindTools()
        assert.are.equal("sun-tank", role("TANK", sources.windtools))
        assert.are.equal("elv-tank", role("TANK", sources.elvui))
    end)
end)

describe("a class icon", function()
    it("is left alone while neither Eltruism nor WindTools shows class icons", function()
        LoadElvUI()
        LoadEltruism()
        LoadWindTools()
        assert.is_nil(class("MAGE"))
    end)

    it("is Eltruism's while its portraits have them", function()
        LoadElvUI()
        local general = LoadEltruism().unitframes.portraits.general
        general.classicons = true
        assert.are.equal("hex", class("MAGE"))
        assert.are.same({ 1, 2, 3, 4 }, texture.coords)
        assert.are.equal("hex", class("DRUID"))
        assert.are.same({ 5, 6, 7, 8 }, texture.coords)
        assert.is_nil(class("MONK"))
        general.classiconstyle = "Mine"
        assert.are.equal("mine", class("DRUID"))
        general.classiconstyle = "Gone"
        assert.is_nil(class("DRUID"))
    end)

    it("is WindTools' in the style of its module that shows them", function()
        LoadElvUI()
        local _, db = LoadWindTools()
        db.social.chatText.enable = true
        assert.is_nil(class("MAGE"))
        db.social.chatText.classIcon = true
        assert.are.equal("square-MAGE", class("MAGE"))
        db.tooltips.groupInfo.enable = true
        assert.are.equal("round-MAGE", class("MAGE"))
        assert.are.same({ 0, 1, 0, 1 }, texture.coords)
        assert.is_nil(class("MONK"))
    end)

    it("is of the source and in the style asked for, when that is there", function()
        local sources = lib.sources
        LoadElvUI()
        assert.is_nil(class("MAGE", sources.eltruism))
        assert.is_nil(class("MAGE", sources.windtools))
        LoadEltruism()
        LoadWindTools()
        assert.are.equal("hex", class("MAGE", sources.eltruism))
        assert.are.equal("flat-MAGE", class("MAGE", sources.windtools))
        assert.are.equal("round-MAGE", class("MAGE", sources.windtools, "round"))
        assert.is_nil(class(SECRET, sources.windtools))
        assert.is_nil(class("MAGE", sources.elvui))
    end)
end)

describe("a spec icon", function()
    local ARMS, FURY = 71, 72

    it("is left alone without Details", function()
        assert.is_false(lib:SetSpecIcon(texture, ARMS))
        assert.is_nil(texture.file)
    end)

    it("is that of the first window of Details while it shows specs, also without ElvUI", function()
        local row = LoadDetails({ [ARMS] = { 1, 2, 3, 4 } })
        assert.is_false(lib:SetSpecIcon(texture, ARMS))
        row.use_spec_icons = true
        assert.is_true(lib:SetSpecIcon(texture, ARMS))
        assert.are.equal("details-specs", texture.file)
        assert.are.same({ 1, 2, 3, 4 }, texture.coords)
        assert.is_false(lib:SetSpecIcon(texture, FURY))
        assert.is_false(lib:SetSpecIcon(texture, SECRET))
        assert.is_false(lib:SetSpecIcon(texture, nil))
    end)

    it("is left alone while Details has no window yet", function()
        LoadDetails({ [ARMS] = { 1, 2, 3, 4 } })
        Details.GetInstance = function() end
        assert.is_false(lib:SetSpecIcon(texture, ARMS))
    end)
end)

describe("a shadow", function()
    it("is there only while the addon that makes it has its shadows on", function()
        LoadElvUI()
        assert.is_false(lib:HasShadowAddon())
        local shadow, skins = LoadEltruism().skins.shadow, LoadWindTools().skins
        assert.is_true(lib:HasShadowAddon())
        assert.is_nil(lib:GetShadowSource())
        assert.is_false(lib:SetShadow(frame))
        assert.is_nil(frame.shadow)
        skins.shadow = true
        assert.is_nil(lib:GetShadowSource())
        skins.enable = true
        assert.are.equal("windtools", lib:GetShadowSource())
        shadow.enable = true
        assert.are.equal("eltruism", lib:GetShadowSource())
    end)

    it("is made as Eltruism makes one, once", function()
        LoadElvUI()
        LoadEltruism().skins.shadow.enable = true
        assert.is_true(lib:SetShadow(frame))
        local shadow = frame.shadow
        assert.are.same({ "elvui", 5, true }, { shadow.maker, shadow.size, shadow.coloured })
        lib:SetShadow(frame)
        assert.are.equal(shadow, frame.shadow)
    end)

    it("is made as WindTools makes one", function()
        LoadElvUI()
        local skins = LoadWindTools().skins
        skins.enable, skins.shadow = true, true
        assert.is_true(lib:SetShadow(frame))
        assert.are.equal("windtools", frame.shadow.maker)
    end)

    it("goes when it is not wanted or turned off, and comes back", function()
        LoadElvUI()
        local settings = LoadEltruism().skins.shadow
        settings.enable = true
        assert.is_false(lib:SetShadow(frame, false))
        assert.is_nil(frame.shadow)
        lib:SetShadow(frame, true)
        assert.is_false(lib:SetShadow(frame, false))
        assert.is_false(frame.shadow.shown)
        lib:SetShadow(frame, true)
        assert.is_true(frame.shadow.shown)
        settings.enable = false
        assert.is_false(lib:SetShadow(frame, true))
        assert.is_false(frame.shadow.shown)
    end)

    it("may be refused by WindTools for a frame it cannot touch", function()
        LoadElvUI()
        local skins = LoadWindTools().skins
        skins.enable, skins.shadow = true, true
        WindTools[1].Modules.Skins.CreateShadow = function() end
        assert.is_false(lib:SetShadow(frame))
    end)
end)
