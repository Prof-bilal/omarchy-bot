# Nav icons

Outline icons from [Devigner Icons](https://icons.devigner.cc/), package
[`@devigner-ui/icons-svg`](https://www.npmjs.com/package/@devigner-ui/icons-svg) v3.7.1,
taken from `svg/outline/`.

Licence: MIT for the code, CC BY 4.0 for the artwork.

| File | Used for |
| --- | --- |
| `UsersGroupTwoRounded.svg` | Crew tab |
| `Modules.svg` | Plugins tab |
| `PlayCircle.svg` | Runs tab |
| `ClipboardCheck.svg` | Approvals tab |
| `Pulse.svg` | Pulse tab |
| `FileText.svg` | Brief tab |
| `AiBrain.svg` | Memory tab |
| `Cpu.svg` | Models tab |
| `Settings.svg` | Settings row in the sidebar |

The files are stored with `#ffffff` strokes and `stroke-width="1.7"`; the
`SvgIcon` item (`src/svgicon.cpp`) rewrites that colour to the palette colour
before rendering, so one file serves every theme. To add an icon, download it
from the CDN, replace `currentColor` with `#ffffff`, and add it to
`resources.qrc`:

```
curl -sfL https://cdn.jsdelivr.net/npm/@devigner-ui/icons-svg@3.7.1/svg/outline/<Name>.svg \
  | sed 's/currentColor/#ffffff/g' > <Name>.svg
```
