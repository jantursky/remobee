# Design

The app looks like a physical remote: graphite in dark mode, aluminium in light mode, filled
keys without outlines and one amber accent taken from the icon. The values live in
`Sources/RemoBee/Theme.swift`. The docs site (`apps/docs`) keeps its own white and blue look.

## Palette

| Token | Light | Dark | Use |
| --- | --- | --- | --- |
| canvas | `#ececf0` | `#1c1c1e` | window |
| surface | `#ffffff` | `#2c2c2e` | keys, fields, lists |
| raised | `#e4e4e9` | `#48484a` | the OK key |
| line | `#d4d4da` | `#3a3a3c` | dividers |
| ink | `#1c1c1e` | `#f2f2f7` | text and symbols |
| muted | `#5f5f66` | `#98989f` | hints, labels, placeholders |
| accent | `#f0a93b` | `#f0a93b` | fill of the main button, text on it `#1c1c1e` |
| mark | `#9a6200` | `#f0a93b` | the accent as a thin mark: check, field ring, dot |
| success | `#1e8e3e` | `#30d158` | status dot |
| danger | `#c0262d` | `#ff6b70` | status dot of an error, on a red tinted card |

## Type and shape

System font (SF Pro). Window 272 pt wide with 14 pt padding and gaps. Round keys are 52 pt, the
direction pad 208 pt with a 104 pt OK key, rockers are capsules. Fields have a 10 px radius,
lists 16 px.

## Rules

- One amber button per screen: Power on, Send, Save and test.
- Keys are filled, never outlined. A pressed key is shaded with the ink color.
- The app buttons are the one place with other colors: each mark has its service's color.
- The appearance follows macOS unless Light or Dark is chosen in the settings.

## Icon

A dark remote in a sunken amber tile. The source is `design/icon.svg`, a 1024 px square with
the macOS margin. `Support/AppIcon.png` is its 1024 × 1024 render, which `build.sh` turns into
the app icon.

The interface takes its amber accent from the icon.
