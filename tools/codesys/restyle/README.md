# restyle – automatic standard pass for CODESYS projects

Brings one CODESYS V3.5 project to the standard in
[docs/codesys-standard.md](../../../docs/codesys-standard.md) through the
CODESYS MCP toolkit. It was used for every project in this repo and in
st-programming-and-design-patterns and plc-projects-in-structured-text.

| File | Job |
|---|---|
| `bridge.js` | Starts the codesys-mcp-toolkit and serves its `codesys` tool on `http://127.0.0.1:8765` |
| `cs.js` | Sends one action (inline JSON or a JSON file) to the bridge, for manual checks |
| `restyle.js` | The pass itself, one project per run |
| `fmt.js` | Pure text helpers: header box, declaration and implementation layout, Title Case comments, new names |
| `parse.js` | Splits the toolkit's `read_objects` output into objects |

## Needs

- Node.js 18 or newer
- `@codesys/mcp-toolkit` (default path `C:\Tools\codesys-mcp\node_modules\@codesys\mcp-toolkit\dist\cli.js`)
- The CODESYS version the project was saved with. The default is SP21;
  never open a project with another version, it would upgrade or downgrade it.

Override the defaults with environment variables:
`CODESYS_MCP_CLI`, `CODESYS_EXE`, `CODESYS_PROFILE`, `CODESYS_WORKSPACE`,
`BRIDGE_PORT`, `RESTYLE_DATE` (header date, default today), `RESTYLE_HOLDER`
(copyright holder, default `IGNI Code`).

## Run

Close the project in your own CODESYS first, then:

```powershell
node tools/codesys/restyle/bridge.js            # leave it running in its own window
node tools/codesys/restyle/restyle.js C:\Repos\codesys-course\projects\project_01_conveyor_system\project_01.project "Conveyor System" plan
node tools/codesys/restyle/restyle.js C:\Repos\codesys-course\projects\project_01_conveyor_system\project_01.project "Conveyor System" apply
```

`plan` only prints what would change. `apply` does it and saves the project
only when the build ends with 0 errors and 0 warnings. Logs and a JSON report
go to `runs/` next to the script (ignored by git).

## What `apply` does

1. Opens the project and records the baseline build.
2. Drops empty named arguments such as `Set_Unit:= ,` (cross references do not
   see them, so renames would break the build).
3. Renames POUs (PRG_/FB_/FN_...) with `rename_symbol`, falls back to
   `rename_object` for unreferenced graphical POUs, then puts the task calls back.
4. Renames GVLs and DUTs one at a time and compiles after each, undoing on errors.
5. Renames variables to `<scope>_<type><Name>` in chunks with a check build;
   a failing chunk is retried one name at a time.
6. Rewrites every ST object: header box, layout, Title Case comments, no `= TRUE`.
7. Compiles and saves only on 0/0.

Names used by LD/CFC/FBD bodies or visualizations are kept, because the
toolkit cannot rewrite them safely. The report lists them; rename those by
hand in CODESYS.

## After the run

```powershell
# 1. In CODESYS (same version): Tools > Scripting > Execute Script File > tools/codesys/export_st.py
# 2. Then check the st/ export; the findings left are the kept LD/visu names:
python tools/codesys/check_st.py
```

Gotcha: `rename_symbol` saves the project by itself. If a run stops halfway,
restore the `.project` from git (with the project closed) before running again.
