# Design

A quiet, white, macOS look: monochrome controls, one blue accent, pill shapes.
The same values live in `Sources/RemoBee/Theme.swift` and `apps/docs`.

## Palette

| Token | Light | Dark | Use |
| --- | --- | --- | --- |
| canvas | `#ffffff` | `#0f1012` | window and page |
| subtle | `#f9fafb` | `#191b1f` | grouped areas, fields |
| border | `#e5e7eb` | `#2c2f36` | 1 px outlines |
| ink | `#000000` | `#ffffff` | text and the primary fill |
| muted | `#6b7280` | `#9ca3af` | hints |
| accent | `#0e95ee` | `#27c9f5` | name and field labels |
| danger | `#c0262d` | `#ff6b70` | errors |

## Type and shape

System font (SF Pro) in the app, Inter in the docs. Buttons are pills, fields have a 12 px
radius, grouped areas 24 px.

## Rules

- One solid button per group, the rest outlined.
- No coloured buttons and no heavy shadows.
- Blue is for labels, never for a button fill.

## Icon

`Support/AppIcon.png` is a temporary mark (a D-pad with two stripes). Replace it with a
1024 × 1024 PNG and run `sh build.sh`.
