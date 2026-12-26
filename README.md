# HDR Badges (Millennium plugin)

Shows on a game's library page whether it has an HDR mode, next to the collection names over the hero art.

| Badge | Meaning |
| --- | --- |
| **HDR** | Has an HDR mode |
| **HDR (limited)** | Has one, with restrictions |
| **HDR (mod)** | Only with a mod or workaround |
| **No HDR** | Has none |
| **HDR unknown** | Not recorded anywhere |

Hover for notes, click for the source.

Data comes from [PCGamingWiki](https://www.pcgamingwiki.com), then Steam's "HDR available" flag. Non-Steam games are
looked up by name. Answers are cached for two weeks in `<Steam>/config/hdrbadges/cache.json`; delete it to refresh.

Desktop mode only, not Big Picture.

## Install

Requires [Millennium](https://steambrew.app) >= 3.4.0.

1. Download `com.pyro.hdrbadges.star` from the [latest release](https://github.com/Pyrolyzed/hdr-badges/releases/latest).
2. Put it in `<Steam>/millennium/plugins`.
3. Restart Steam, enable HDR Badges in Millennium's plugin settings, and restart again if asked.

## Build

Requires [Bun](https://bun.com/). The build installs the plugin into Steam.

```bash
bun install
bun run build
```

## License

Public domain, under the [Unlicense](LICENSE).
