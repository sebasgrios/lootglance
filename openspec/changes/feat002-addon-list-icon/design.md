## Client evidence

The [Forever AddOns list in the 1.60.1 (71139) source mirror](https://github.com/Gethe/wow-ui-source/blob/d9c22e32cb240afb82bb2ecefbb78ef935333f59/Interface/AddOns/Blizzard_AddOnList/AddonList.lua#L388-L402) reads `IconTexture`, gives it precedence over `IconAtlas`, and inserts it at 20 × 20 interface units. Confirm the result in an actual Forever session after installing the ZIP.

## Decisions

- Export the selected die artwork as an uncompressed 64 × 64 TGA. Preserve the die silhouette and the contrast of its pips in a 20 × 20 pixel downsample.
- Replace the TOC's Greed atlas with `IconTexture` using an addon-local path under `Interface\AddOns\LootGlance\`. The client reads the texture through that metadata. Keep it out of the TOC's Lua file list.
- Package the texture declared in the TOC at the same relative path inside `LootGlance/`. Reuse the packager's path guards, fail if the declared local texture is missing, and include only declared files. Native client texture references require no ZIP entry.

## Verification

Run the shared checks, validate the ZIP, and extract it under a temporary `Interface/AddOns/` directory. Resolve the extracted TOC's texture path to the exact archive member, including case. Review a 20 × 20 downsample on a dark background. Record the Forever build, interface ID, locale and UI scale when confirming the installed icon in the game.
