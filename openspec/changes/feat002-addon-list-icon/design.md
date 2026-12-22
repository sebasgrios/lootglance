## Client evidence

The [Forever AddOns list in the 1.60.1 (71139) source mirror](https://github.com/Gethe/wow-ui-source/blob/d9c22e32cb240afb82bb2ecefbb78ef935333f59/Interface/AddOns/Blizzard_AddOnList/AddonList.lua#L388-L402) reads `IconTexture`, gives it precedence over `IconAtlas`, and inserts it at 20 × 20 interface units. The markup helper supplies dimensions and offsets and uses the full texture. [Forever 71542 texture markup](https://github.com/Gethe/wow-ui-source/blob/d3c9f5a2632e742b0314bd01ac547abf30d4b8f5/Interface/AddOns/Blizzard_SharedXMLBase/TextureUtil.lua#L279-L287)

## Decisions

- Export the selected die artwork as an uncompressed 64 × 64 TGA. Use a stronger, slightly inset gold frame in the packaged texture so it survives downsampling. Preserve the die silhouette and the contrast of its pips.
- Replace the TOC's Greed atlas with `IconTexture` using an addon-local path under `Interface\AddOns\LootGlance\`. The client reads the texture through that metadata. Keep it out of the TOC's Lua file list.
- Package the texture declared in the TOC at the same relative path inside `LootGlance/`. Reuse the packager's path guards, fail if the declared local texture is missing, and include only declared files. Native client texture references require no ZIP entry.

## Verification

Run the shared checks, validate the ZIP, and extract it under a temporary `Interface/AddOns/` directory. Resolve the extracted TOC's texture path to the exact archive member, including case. Review the four sides of the gold frame in 16 × 16 and 20 × 20 downsampled previews on a dark background. Record the Forever build, interface ID, locale and UI scale when confirming the installed icon in the game.
