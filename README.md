# Asuka Langley · 明日香 (`@zzstar101/asuka-langley`) — Kiseki Terminal v2 Theme

> **弐号機 明日香 · 绯红流光、碧蓝星瞳与 EVA 明朝体**
> Crimson prism embers, golden-amber highlights, sapphire gaze & EVA Mincho typography — a **terminal** theme pack for Kiseki Terminal v2.

![Asuka Langley Preview](./theme/previews/preview.png)

## Highlights

- **Asuka Crimson · Amber · Sapphire Palette (WCAG 2.1 Verified)**: Deep crimson-indigo obsidian canvas (`#0D0A10` / `#17121D`), Unit-02 scarlet accent (`#F24455`), golden-amber hair highlight (`#FFA03B`), sapphire eye cerulean (`#4CC9FF`), and plugsuit chest emerald (`#4CE69A`) with `17.29:1` AAA primary text contrast.
- **Bottom-Right Anchored 4K Wallpaper with Code-Safe Zone**: Native 4K composition tucked cleanly into the bottom-right corner with a velvety `0%–56%` left `codeSafeZone` so prompts, Fastfetch, and code stay razor sharp.
- **3-Tier Dual-Backend Live Prism-Ember Shaders (`GLSL` + `HLSL`)**: Parameterized diagonal crimson-amber-sapphire prism shards, gentle highlight pulse, and sapphire eye-glint halo validated by `naga` across `eco`, `balanced`, and `ultra` profiles.
- **EVA Title-Card Prompt & Auto-Installed Mincho Typography**: `shrine-ribbon` prompt preset (`「 弐号機·02 」` badge, `式波·明日香 ✦` ready indicator, `「同期異常」` error ribbon), custom TrueColor A10+`02` Fastfetch crest with Japanese EVA labels (`適格者 / 系統 / 外殻 / 挿入栓 / A10神経 / 同期率 / 活動限界`), and cross-platform catalog fonts (`jetbrains-mono-nf` + [`eva-mincho-90`](https://github.com/zzstar101/eva-mincho-90) + `maple-mono-nf-cn`) auto-installed on Windows, macOS, and Linux.

## Install

### Via Kiseki Gallery (recommended)

```bash
kiseki theme install @zzstar101/asuka-langley
kiseki use asuka-langley
```

*(Whenever unambiguous, the short slug `kiseki theme install asuka-langley` works too.)*

### Direct from GitHub

```bash
kiseki theme install github:zzstar101/kiseki-theme-asuka-langley#theme
kiseki use asuka-langley
```

### 5-Layer Mix Examples (`compose`)

```bash
# Use Asuka's prism-ember shader & 4K wallpaper with another palette
kiseki compose --atmosphere asuka-langley

# Pair Asuka's crimson-amber-sapphire palette with NERV Unit-02 atmosphere
kiseki compose --palette asuka-langley --atmosphere nerv-eva
```

## Palette

| Role | Token | Hex |
| :--- | :--- | :--- |
| Base Surface | `surfaces.base` | `#0D0A10` |
| Elevated Surface | `surfaces.surface0` | `#17121D` |
| Primary Text | `text.primary` | `#F7EEF2` |
| Primary Accent | `accents.primary` | `#F24455` |
| Secondary Accent | `accents.secondary` | `#FFA03B` |
| Tertiary Accent | `accents.tertiary` | `#4CC9FF` |
| Keyword | `syntax.keyword` | `#FF5768` |
| Function | `syntax.function` | `#4CC9FF` |
| String | `syntax.string` | `#4CE69A` |
| Number / Operator | `syntax.number` | `#FFA03B` |

## Credits & License

Theme definitions, shaders, and pixel logo are licensed under the [MIT License](./LICENSE). See [theme/CREDITS.md](./theme/CREDITS.md) for asset attribution and font license references.
