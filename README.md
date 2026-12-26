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

## Build

Requires Millennium >= 3.4.0 and [Bun](https://bun.com/).

```bash
bun install
bun run build
```

Enable the plugin in Millennium's settings and restart Steam.

## License

Public domain, under the [Unlicense](LICENSE).
