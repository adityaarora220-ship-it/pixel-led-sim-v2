# Pixel LED Module Simulator by Aditya Arora

Three workspaces that share one loaded DXF of closed letter outlines:

| Tab | What it does | Export |
|---|---|---|
| **1. Pixel LED Layout** | Round pixel LEDs: outer border + inner fill, ports, wiring lines, manual editing, per-letter counts | LedEdit-ready DXF (+ CSV) |
| **2. Module Placement & Count** | Rectangular lens modules inside the letters, exact module / lens counts per letter and in total | Module-layout DXF (+ CSV counts) |
| **3. Laser Sheet Nesting** | Letters onto laser sheets (mm / in / ft), margin, gap, optional 90° rotation | One cut DXF per sheet |

![preview](docs/preview_AB.png)

## Run / build

```
run_dev.bat                 REM run from source
build_exe.bat               REM self-test -> PyInstaller -> smoke-test of the built exe
python tests\selftest.py    REM engine checks, no display needed
python app.py --smoke-test  REM opens the GUI, drives all three workspaces, exits 0 on success
```

## Workspace 1 - Pixel LED Layout
* Open a DXF (File > Open, Ctrl+O, or drop it on the exe). **F5** reloads after re-exporting from Corel.
* Settings tabs: Module, Outer border, Inner fill, Wiring / ports, Export.
* **Pitch or count:** every zone has a pitch *and* a "target count" (0 = use the pitch). A target solves the pitch for you; the stats line shows the pitch that was used.
* **Manual editing** (toolbar row *Manual edit*):
  * **Add** - click to place a pixel in *Border* or *Fill* (chosen next to the mode buttons); it is inserted where it adds the least wiring.
  * **Move** - drag a pixel; it keeps its place in the wiring order.
  * **Delete** - click a pixel. In every mode **right-click deletes** the pixel under the cursor.
  * **Undo / Redo** - Ctrl+Z / Ctrl+Y. **Reset Manual** clears all edits (and can itself be undone).
  * Edits are stored as location-based operations on top of the generated layout, so they survive parameter changes. Reloading the DXF clears them.
* Stats: Border / Fill / Total, per-port counts, and a **per-letter table** (size, border, fill, total).
* Export writes combined / per-zone / per-port DXF files and a CSV of pixel positions. Manual edits are included.

### What the LedEdit DXF contains (LedEdit-K manual, "Importing .dxf files")
| Entity | Layer | Meaning |
|---|---|---|
| CIRCLE | `LED_OUTER` / `LED_INNER` | one lamp, centre = pixel position |
| TEXT `P1`, `P2` ... | `PORT_LABELS` | controller port (insertion point = base point) |
| LINE | `WIRE_OUTER` / `WIRE_INNER` / `WIRE_LINKED` | port text -> first lamp -> next lamp ... |
| LWPOLYLINE | `LETTER_OUTLINE` | optional reference outline (off by default) |

Import in LedEdit with mode **"Fully accurate"** and compare LedEdit's lamp count with the total shown here. Circles from CorelDRAW must be > 10 mm (set *DXF circle dia* for 9-10 mm modules). Behaviour differs between LedEdit versions - test one letter first. (Help > LedEdit import checklist.)

## Workspace 2 - Module Placement & Count
* Separate **Module Size & Layout** column: preset (`13x60 mm (3 Lenses)`, `50x50 mm (4 Lenses)`, `10x30 mm (3 Lenses Mini Module)` or Custom), length, width, lenses, orientation (`auto` / `horizontal` / `vertical`), wall margin, module gap (along the module), row gap (between rows).
* `auto` picks the better orientation per letter and fills what is left with the other one.
* **Filled / hollow** display toggle (toolbar or *Display* tab), lens circles on/off, dashed wall-margin line.
* **Add / Move / Delete / Rotate** modules (right-click also deletes), Undo / Redo, Reset manual. A module outside a letter or overlapping another is drawn red and counted as *flagged*.
* Counts: modules and lenses per letter and in total (`lenses = modules x lenses per module`).
* Export: modules as closed polylines on `MODULES`, lens circles on `LENSES`, optional outline, plus `_counts.csv` and `_modules.csv`.

## Workspace 3 - Laser Sheet Nesting
* Letter checklist with **Select All / Clear All**.
* Sheet: presets (4x8 ft, 4x4 ft, 2x4 ft, 24x48 in, 1220x2440 mm, 600x400 mm) or custom width / height in **mm, inches or ft** (changing the unit converts the numbers and keeps the physical size). Edge margin and letter gap are in mm.
* Optional **90° rotation**. Letters are packed by bounding box (MaxRects, several heuristics, best result kept); letters that do not fit go onto extra sheets, letters larger than the sheet are reported.
* Preview per sheet (Prev / Next), area-used table per sheet. Export: one DXF per sheet, outer contours on `CUT_OUTER`, counters on `CUT_INNER`, optional sheet outline on `SHEET`.

## Project layout (imports only point downwards - no cycles)
```
app.py              entry point, settings file, CLI (--out / --set / --smoke-test)
ui_main.py          main window: header, tabs, menu, shared DXF, Ctrl+Z / Ctrl+Y routing
  ui_layout.py      Workspace 1          ui_modules.py   Workspace 2          ui_nesting.py   Workspace 3
    ui_shared.py    field builder, pan/zoom canvas helper, log + table widgets
pixelgen/           engine, no Tk:  params  geometry_io  layout  modules  nesting  dxf_export
tests/selftest.py   engine checks for all three workspaces
samples/            sample_letters.dxf (+ generator)
```
Settings are stored in `%APPDATA%\PixelLedTool\settings.json` (all three workspaces); *File > Save/Load settings* writes the same format.

## Limits
* Strokes must be wide enough for the margins you choose (hints are shown live; the log names letters that get nothing).
* Module packing is row based (fast, exact counts for the layout shown) - it is a placement/count simulator, not a structural design tool.
* Nesting is bounding-box based; it does not nest a small letter inside another letter's counter.
* Text objects in the DXF are ignored (convert to curves). Open paths are joined within *Join gap tolerance*.
