# LibElvLook-1.0

[![CI](https://github.com/Langmans/LibElvLook-1.0/actions/workflows/ci.yml/badge.svg)](https://github.com/Langmans/LibElvLook-1.0/actions/workflows/ci.yml)
![Coverage](https://img.shields.io/badge/coverage-100%25-brightgreen)
![WoW: Forever](https://img.shields.io/badge/WoW-Forever%20%2816001%29-c79c6e)
![WoW: Classic Era](https://img.shields.io/badge/WoW-Classic%20Era%20%2811509%29-c79c6e)
[![License: MIT](https://img.shields.io/badge/license-MIT-yellow)](https://github.com/Langmans/LibElvLook-1.0/blob/main/LICENSE)

Gives other addons the **role, class and spec icons and the shadows a player
already sees in ElvUI**. Those are not always ElvUI's own: Eltruism and WindTools replace
them, each with options of its own. The library reads those options, so an addon
does not have to.

> [!NOTE]
> **Inspiration:** my ElvUI skins each had a copy of this code. The art stays
> where it is: the library has none, and shows what the player has installed.

## Icons

```lua
local look = LibStub("LibElvLook-1.0")

if not look:SetRoleIcon(texture, UnitGroupRolesAssigned(unit)) then
    -- No ElvUI, or no role: your own icon, or none.
end
```

`false` means the texture is as it was. A role or class the game hides from
addons also gives `false`.

Without a source, it follows the player's settings:

| | First | Then | Else |
|---|---|---|---|
| `SetRoleIcon(texture, role, source)` | the party frames' icons, when Eltruism or WindTools has replaced those | WindTools' group finder list, while its icons are on | ElvUI's |
| `SetClassIcon(texture, class, source, style)` | Eltruism's, while its portraits have class icons | WindTools', in the style of its module that shows them | `false` |

To let the player choose instead, pass one of `look.sources`: `auto`,
`unitframes`, `elvui`, `eltruism` or `windtools`. Roles come from `unitframes`,
`elvui` or `windtools`, and from ElvUI when WindTools is not loaded. Classes come
from `eltruism` or `windtools`, the last in the `style` you give.

### Spec icons

ElvUI, Eltruism and WindTools show the game's own spec icons. Details is the one
with other sets, Eltruism's among them, so `SetSpecIcon(texture, specID)` gives
the icon from the set its first window uses, while that window shows specs. It
does not need ElvUI. `specID` is retail's number on every client: 71 for Arms.
With `false`, use the game's icon.

Ask for an icon when you show it: a player can change these options at any time.

## Shadows

```lua
look:SetShadow(frame)                -- while the player has shadows on
look:SetShadow(frame, db.shadow)     -- and your own option
```

Call it again when an option changes: it shows, hides, or makes the shadow once.
It is the one Eltruism or WindTools makes, with its size and colour. The return
value says whether there is a shadow now.

| Call | Gives |
|---|---|
| `GetShadowSource()` | `"eltruism"`, `"windtools"`, or nil while neither has shadows on |
| `HasShadowAddon()` | whether one of them is loaded, for greying out your option |

## Embedding

In `.pkgmeta`:

```yaml
externals:
  Libs/LibElvLook-1.0:
    url: https://github.com/Langmans/LibElvLook-1.0.git
    tag: 1
```

and include `Libs\LibElvLook-1.0\lib.xml` after LibStub. ElvUI does not have to
be there. The `.toc` also lets the library load on its
own, from the AddOns folder.

## Versions

The major version is in the name: a change that breaks the API becomes
`LibElvLook-2.0`. Within it, `MINOR` (in `LibElvLook-1.0.lua`) goes up by one
with every new feature, and a release's tag is the MINOR it ships; CI fails on
another.

## Development

busted and luacov on Lua 5.1, StyLua, WoW Lua LS, all through
`lua tests/check.lua` (`tests\setup-lua.ps1` builds the tools on Windows). Line
and type coverage are held at 100%.

## License

MIT, see [LICENSE](https://github.com/Langmans/LibElvLook-1.0/blob/main/LICENSE).
