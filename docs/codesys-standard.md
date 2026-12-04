# CODESYS coding standard

The standard every POU, GVL and DUT in this repo follows. `tools/codesys/check_st.py`
checks the ST export against it, and `tools/codesys/restyle/` applies it automatically.

## Header box

Every object starts on line 1 with this box, fields TAB-aligned, followed by
`/// <Brief>` and one empty line:

```
(*******************************************************************************
* Name		: FB_Motor
* Project	: Codesys Course Example 14
* Brief		: Motor Control Block
* Version	: v1.0.0
* Date		: 2026-12-03
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 IGNI Code
*******************************************************************************)

/// Motor Control Block
```

`Name` equals the object name.

## Object names

| Kind | Prefix | Example |
|---|---|---|
| Program | `PRG_` | `PRG_Main` (called by `MainTask`) |
| Function block | `FB_` | `FB_Debounce` |
| Function | `FN_` | `FN_ADC` |
| Global variable list | `GVL_` | `GVL_Sensors` |
| Struct | `ST_` | `ST_Motor` |
| Enum | `EN_` | `EN_DeviceState` |
| Interface | `I_` | `I_Device` |

The rest of the name is PascalCase.

## Variable names

`<scope>_<type><Name>`, for example `i_xStart`, `l_tonDelay`, `g_rSpeed`.

- **Scope:** `i_` input, `o_` output, `io_` in/out, `l_` local in FB, FN, method
  and property, `g_` global, `c_` constant. Locals of a PROGRAM and STRUCT
  members have no scope.
- **Type:** `x` BOOL, `i` INT, `ui` UINT, `di` DINT, `r` REAL, `lr` LREAL,
  `w` WORD, `b` BYTE, `s` STRING, `t` TIME, `st` struct, `e` enum, arrays `a`
  plus the element prefix (`ax`, `ar`, `ast`).
- **Instances:** `ton` / `tof` / `tp`, `rt` / `ft`, `ctu` / `ctd` / `ctud` for
  standard blocks, `fb` for project function blocks.
- Every variable has an inline `// Comment`.

## Layout

- TAB indentation.
- Declaration: an empty line after `VAR` / `STRUCT` and before `END_VAR` /
  `END_STRUCT`, exactly one empty line at the end.
- Implementation: one empty line at the top and at the bottom; an empty,
  indented line before and after the body of every `IF` / `ELSIF` / `ELSE` /
  `CASE` label / `FOR` / `WHILE` / `REPEAT`.
- No `= TRUE` / `= FALSE`: write `IF xStart THEN`, `IF NOT xStop THEN`.

## Comments

- English, Title Case for every comment.
- `//` for one line. `(* *)` for blocks, with `(*` and `*)` on their own lines
  and the content indented by one TAB. Commented-out code keeps the same
  layout as live code.

## Exceptions

Names used by LD, CFC, FBD bodies or visualizations keep their old names until
they are renamed by hand in CODESYS; `check_st.py` still reports them.

## Export

After every change, run `tools/codesys/export_st.py` in CODESYS (the version
the project was saved with) and commit the `st/` and `xml/` folders next to
the `.project`.
