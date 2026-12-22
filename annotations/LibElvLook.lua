---@meta
-- Editor-only types. Not listed in the .toc, not in releases.

---The library, from LibStub("LibElvLook-1.0").
---@class LibElvLook
---@field sources table<string, string> auto, unitframes, elvui, eltruism, windtools
---@field SetRoleIcon fun(self: LibElvLook, texture: Texture, role: string?, source: string?): boolean
---@field SetClassIcon fun(self: LibElvLook, texture: Texture, class: string?, source: string?, style: string?): boolean
---@field SetSpecIcon fun(self: LibElvLook, texture: Texture, specID: integer?): boolean
---@field HasShadowAddon fun(self: LibElvLook): boolean
---@field GetShadowSource fun(self: LibElvLook): string?
---@field SetShadow fun(self: LibElvLook, frame: Frame, wanted: boolean?): boolean

---A frame with what ElvUI's Toolkit adds to every frame.
---@class LibElvLookFrame: Frame
---@field shadow? Frame
---@field CreateShadow fun(self: LibElvLookFrame, size: number?) puts one in .shadow

---What a setting can be.
---@alias LibElvLookValue string|number|boolean|table|nil

---ElvUI's profile, with those of its plugins in it.
---@class LibElvLookSettings
---@field ElvUI_EltreumUI? table
---@field WT? table

---ElvUI's engine.
---@class LibElvLookEngine
---@field db LibElvLookSettings
---@field public private LibElvLookSettings
---@field Media {Textures: table<string, string>}
---@field GetModule fun(self: LibElvLookEngine, name: string): LibElvLookUnitFrames

---@class LibElvLookUnitFrames
---@field RoleIconTextures table<string, string> role -> file; Eltruism and WindTools put another table here

---ElvUI's global: its engine in [1].
---@type LibElvLookEngine[]?
ElvUI = nil

---A set of class icons: one texture, and where each class is on it.
---@class LibElvLookClassIcons
---@field texture string
---@field texCoords? table<string, number[]>

---@class LibElvLookEltruism
---@field ShadowColor fun(self: LibElvLookEltruism, shadow: Frame)
---@field ClassIcons LibElvLookEltruismIcons

---@class LibElvLookEltruismIcons
---@field mMT table<string, LibElvLookClassIcons>
---@field Custom table<string, LibElvLookClassIcons>
---@field data table<string, {texCoords: number[]}> where a class is on the sets that do not say

---@type LibElvLookEltruism?
ElvUI_EltreumUI = nil

---@class LibElvLookWindCore
---@field Media {Textures: table<string, string>, RoleIcons: table<string, table<string, string>>}
---@field Modules {Skins: LibElvLookWindSkins}

---@class LibElvLookWindSkins
---@field CreateShadow fun(self: LibElvLookWindSkins, frame: Frame)

---@class LibElvLookWindFunctions
---@field GetRoleTexCoord fun(role: string): number, number, number, number
---@field GetClassIconWithStyle fun(class: string, style: string): string?

---WindTools' global.
---@class LibElvLookWindTools
---@field [1] LibElvLookWindCore
---@field [2] LibElvLookWindFunctions

---@type LibElvLookWindTools?
WindTools = nil

---The settings of the lines in a window of Details.
---@class LibElvLookDetailsRow
---@field use_spec_icons boolean
---@field spec_file string

---@class LibElvLookDetailsWindow
---@field row_info LibElvLookDetailsRow

---Details' global.
---@class LibElvLookDetails
---@field class_specs_coords table<integer, number[]> where a spec is on a set of spec icons
---@field GetInstance fun(self: LibElvLookDetails, id: integer): LibElvLookDetailsWindow?

---@type LibElvLookDetails?
Details = nil
