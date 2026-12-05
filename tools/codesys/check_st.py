# -*- coding: utf-8 -*-
"""
check_st.py - Style check for the ST export of CODESYS projects

Reads the .st files that export_st.py writes (st/ folders) and reports every
place that breaks the coding standard: header box, object and variable
naming, comments and the blank-line layout. It never changes a file.

Usage (plain Python 3, no CODESYS needed):

    double-click check_st.py                         # every st/ folder, window stays open
    python tools/codesys/check_st.py                 # every st/ folder in the repo
    python tools/codesys/check_st.py examples/ex_08_struct/st
    python tools/codesys/check_st.py --copyright "IGNI Code" examples

Output: one line per finding, "file:line: [RULE] message", then a summary.
Exit code 0 = clean, 1 = findings, 2 = usage error.

Rules (see the project's naming standard):
  HEADER   star header box on line 1 with Name, Project, Brief, Version, Date,
           Author, Copyright; Name equals the object name; "/// <Brief>" after it
  OBJECT   PRG_ / FB_ / FN_ / GVL_ / ST_ / EN_ / I_ prefix + PascalCase
  VAR      <scope>_<type><Name>: scope i_ o_ io_ l_ g_ c_ (none in PRG and
           STRUCT), type prefix from the declared type, PascalCase name
  VARDOC   every variable has an inline // comment
  COMMENT  English Title Case; // for one line, (* *) blocks with (* and *)
           on their own lines and the content indented by one TAB
  LAYOUT   TAB indentation; blank line after VAR / STRUCT and before
           END_VAR / END_STRUCT; blank line inside every IF / ELSIF / ELSE /
           CASE label / FOR / WHILE / REPEAT body
  BOOLCMP  no "= TRUE" / "= FALSE" comparisons
  SECTION  implementation split into "// --- Title Case Name ---" sections:
           two blank lines after the last END_VAR (declaration + implementation
           editor), three blank lines between top-level sections, one blank
           line after each section header
  ALIGN    multi-line IF / ELSIF / WHILE conditions: TAB after the keyword,
           AND / OR / THEN in one TAB column; FB / FN calls with formal
           parameters: one per line, ":=" / "=>" in one TAB column; no spaces
           in the alignment of declarations
  LITERAL  typed integer literals in comparisons, arithmetic and loops
           (USINT#0, UINT#1); time literals with upper case units (T#500MS)
  CASE     every CASE has an ELSE branch (safe default)

Known limits: a POU whose body is graphical (LD, CFC, FBD, SFC) has only its
declaration in st/, so only the declaration is checked.
"""
from __future__ import print_function
import argparse
import io
import os
import re
import sys

# ---------------------------------------------------------------- settings
HEADER_FIELDS = ["Name", "Project", "Brief", "Version", "Date", "Author", "Copyright"]
OBJECT_PREFIX = {
    "PROGRAM": "PRG_", "FUNCTION_BLOCK": "FB_", "FUNCTION": "FN_",
    "INTERFACE": "I_", "STRUCT": "ST_", "ENUM": "EN_", "GVL": "GVL_",
    "ARRAY": "AR_",
}
GVL_PREFIXES = ("GVL_", "PVL_", "NVL_")     # global, persistent, network lists
TAB_WIDTH = 4                               # CODESYS editor default
# Lower-case words allowed inside a Title Case comment.
# "In", "From", "With", "Is", "Not", "A", "Per" are written with a capital.
SMALL_WORDS = {"and", "as", "at", "by", "for", "of", "on", "or", "the", "to",
               "vs", "via"}

TYPE_PREFIX = {
    "BOOL": "x", "BYTE": "b", "WORD": "w", "DWORD": "dw", "LWORD": "lw",
    "SINT": "si", "USINT": "usi", "INT": "i", "UINT": "ui", "DINT": "di",
    "UDINT": "udi", "LINT": "li", "ULINT": "uli", "REAL": "r", "LREAL": "lr",
    "STRING": "s", "WSTRING": "ws", "TIME": "t", "LTIME": "lt", "DATE": "d",
    "TIME_OF_DAY": "tod", "TOD": "tod", "DATE_AND_TIME": "dt", "DT": "dt",
    "TON": "ton", "TOF": "tof", "TP": "tp", "R_TRIG": "rt", "F_TRIG": "ft",
    "CTU": "ctu", "CTD": "ctd", "CTUD": "ctud",
}

SCOPE = {  # (block keyword, POU kind) -> required scope prefix
    "VAR_INPUT": "i_", "VAR_OUTPUT": "o_", "VAR_IN_OUT": "io_",
    "VAR_GLOBAL": "g_", "CONSTANT": "c_",
}

BLOCK_OPEN = re.compile(r"(\bTHEN|\bDO|^ELSE|\bOF|^REPEAT|^[\w#.\-]+(\s*,\s*[\w#.\-]+)*\s*(\.\.\s*[\w#.\-]+)?:)$")
BLOCK_CONT = re.compile(r"^(ELSIF\b.*|ELSE|END_IF;?|END_FOR;?|END_WHILE;?|END_CASE;?|UNTIL\b.*|END_REPEAT;?)$")
CASE_LABEL = re.compile(r"^[\w#.\-]+(\s*,\s*[\w#.\-]+)*\s*(\.\.\s*[\w#.\-]+)?:$")
VAR_LINE = re.compile(r"^\t*(?P<names>\w+(\s*,\s*\w+)*)\s*(AT\s+%\S+\s*)?:\s*(?P<type>[^;]+?)\s*;\s*(?P<comment>//.*)?$")
VAR_BLOCK = re.compile(r"^(VAR(_INPUT|_OUTPUT|_IN_OUT|_GLOBAL|_TEMP|_STAT|_INST)?)(\s+(CONSTANT|PERSISTENT|RETAIN))*\s*$")


# ---------------------------------------------------------------- helpers
class Report(object):
    def __init__(self):
        self.items = []

    def add(self, path, line, rule, msg):
        self.items.append((path, line, rule, msg))


def is_blank(line):
    return line.strip() == ""


def pascal(rest):
    return bool(re.match(r"^[A-Z0-9][A-Za-z0-9]*$", rest))


def type_prefix(typ):
    """Expected type prefix for a declared type, or None if unknown."""
    t = re.sub(r"\s*:=.*$", "", typ).strip()
    up = t.upper()
    m = re.match(r"^ARRAY\s*\[.*\]\s*OF\s+(.+)$", t, re.I)
    if m:
        inner = type_prefix(m.group(1))
        return None if inner is None else "a" + inner
    if up.startswith("POINTER TO"):
        return "p"
    if up.startswith("REFERENCE TO"):
        return "ref"
    if re.match(r"^(W?STRING)\s*[\[(]", up):
        return "ws" if up.startswith("W") else "s"
    if up in TYPE_PREFIX:
        return TYPE_PREFIX[up]
    if t.startswith("ST_"):
        return "st"
    if t.startswith("EN_"):
        return "e"
    if t.startswith("I_"):
        return "i"     # interface reference
    # any other name: a function block (project or library)
    return "fb"


def title_case_problems(text):
    """Words of a comment that are not Title Case (code after ':' is skipped)."""
    text = re.sub(r"\(.*?\)", " ", text)                 # units, ranges
    head = text.split(":", 1)[0] if ":=" in text or "=>" in text else text
    bad = []
    for w in re.findall(r"[^\W\d_][\w'\-]*", head):
        if len(w) <= 1 or w.lower() in SMALL_WORDS:
            continue
        if re.search(r"[a-z][A-Z]", w) or "_" in w:      # identifiers
            continue
        if w[0].islower():
            bad.append(w)
    return bad


# ---------------------------------------------------------------- checks
def check_header(path, name, lines, rep, copyright_holder):
    if not lines or not re.match(r"^\(\*{20,}$", lines[0]):
        rep.add(path, 1, "HEADER", "file must start with the star header box '(****...'")
        return 0
    end = None
    for i, l in enumerate(lines[1:40], 1):
        if re.match(r"^\*{20,}\)$", l):
            end = i
            break
    if end is None:
        rep.add(path, 1, "HEADER", "header box is not closed with '****...)'")
        return 0
    fields = {}
    order = []
    for i in range(1, end):
        m = re.match(r"^\* (\w+)\t+: (.*)$", lines[i])
        if not m:
            rep.add(path, i + 1, "HEADER", "header line must look like '* Field<TAB>: value'")
            continue
        fields[m.group(1)] = (i + 1, m.group(2).strip())
        order.append(m.group(1))
    missing = [f for f in HEADER_FIELDS if f not in fields]
    if missing:
        rep.add(path, 1, "HEADER", "missing field(s): " + ", ".join(missing))
    elif order != HEADER_FIELDS:
        rep.add(path, 2, "HEADER", "field order must be " + ", ".join(HEADER_FIELDS))
    if "Name" in fields and fields["Name"][1] != name:
        rep.add(path, fields["Name"][0], "HEADER", "Name is '%s', object is '%s'" % (fields["Name"][1], name))
    for f in HEADER_FIELDS:
        if f in fields and not fields[f][1]:
            rep.add(path, fields[f][0], "HEADER", "%s is empty" % f)
    if "Version" in fields and not re.match(r"^v\d+\.\d+\.\d+$", fields["Version"][1]):
        rep.add(path, fields["Version"][0], "HEADER", "Version must be vMAJOR.MINOR.PATCH")
    if "Date" in fields and not re.match(r"^\d{4}-\d{2}-\d{2}$", fields["Date"][1]):
        rep.add(path, fields["Date"][0], "HEADER", "Date must be YYYY-MM-DD")
    if copyright_holder and "Copyright" in fields and \
            not re.match(r"^\(c\) \d{4} " + re.escape(copyright_holder) + "$", fields["Copyright"][1]):
        rep.add(path, fields["Copyright"][0], "HEADER", "Copyright must be '(c) <year> %s'" % copyright_holder)
    # blank, "/// Brief", blank
    i = end + 1
    if i >= len(lines) or not is_blank(lines[i]):
        rep.add(path, i + 1, "LAYOUT", "one blank line after the header box")
    i += 1
    if i >= len(lines) or not lines[i].startswith("/// "):
        rep.add(path, i + 1, "HEADER", "'/// <Brief>' tooltip line expected after the header box")
    elif "Brief" in fields and lines[i][4:].strip() != fields["Brief"][1]:
        rep.add(path, i + 1, "HEADER", "'///' line should repeat the Brief")
    return end + 1


def object_kind(lines):
    for l in lines:
        s = l.strip()
        m = re.match(r"^(PROGRAM|FUNCTION_BLOCK|FUNCTION|INTERFACE)\s+(?:(?:ABSTRACT|FINAL|PUBLIC|INTERNAL)\s+)*(\w+)", s)
        if m:
            return m.group(1), m.group(2)
        m = re.match(r"^(METHOD|PROPERTY)\s+(?:(?:ABSTRACT|FINAL|PUBLIC|PRIVATE|PROTECTED|INTERNAL)\s+)*(\w+)", s)
        if m:
            return m.group(1), m.group(2)
        m = re.match(r"^TYPE\s+(\w+)\s*:", s)
        if m:
            nxt = " ".join(x.strip() for x in lines[lines.index(l):lines.index(l) + 3])
            return ("STRUCT" if "STRUCT" in nxt else "ENUM" if "(" in nxt
                    else "ARRAY" if re.search(r"\bARRAY\b", nxt) else "TYPE"), m.group(1)
        if s.startswith("VAR_GLOBAL"):
            return "GVL", None
        if VAR_BLOCK.match(s):
            return "ACCESSOR", None     # property Get / Set: VAR blocks only
    return None, None


def check_declaration(path, lines, kind, rep):
    """Variable blocks: naming, comments, blank lines."""
    block = None
    constant = False
    in_struct = False
    for i, l in enumerate(lines):
        s = l.strip()
        m = VAR_BLOCK.match(s)
        if m:
            block, constant = m.group(1), "CONSTANT" in s
            if i + 1 < len(lines) and not is_blank(lines[i + 1]):
                rep.add(path, i + 2, "LAYOUT", "blank line expected after " + block)
            continue
        if s == "STRUCT":
            in_struct = True
            if i + 1 < len(lines) and not is_blank(lines[i + 1]):
                rep.add(path, i + 2, "LAYOUT", "blank line expected after STRUCT")
            continue
        if s in ("END_VAR", "END_STRUCT"):
            if i > 0 and not is_blank(lines[i - 1]):
                rep.add(path, i + 1, "LAYOUT", "blank line expected before " + s)
            block, in_struct = None, False
            continue
        if not (block or in_struct) or is_blank(l) or s.startswith("//") or s.startswith("(*"):
            continue
        vm = VAR_LINE.match(l)
        if not vm:
            continue
        typ = vm.group("type")
        if not vm.group("comment"):
            rep.add(path, i + 1, "VARDOC", "variable without '// Comment'")
        else:
            bad = title_case_problems(vm.group("comment")[2:])
            if bad:
                rep.add(path, i + 1, "COMMENT", "not Title Case: " + ", ".join(bad))
        if re.match(r"^ *", l) and l.startswith(" "):
            rep.add(path, i + 1, "LAYOUT", "indent with TAB, not spaces")
        decl = l.split("//")[0]
        gaps = [decl[decl.find(vm.group("names")) + len(vm.group("names")):decl.index(":")]]
        if vm.group("comment"):
            gaps.append(l[len(decl.rstrip()):len(decl)])
        if any(" " in g for g in gaps):
            rep.add(path, i + 1, "ALIGN", "align ':' and '//' with TAB, not spaces")
        for name in re.split(r"\s*,\s*", vm.group("names")):
            check_var_name(path, i + 1, name, typ, block, constant, kind, in_struct, rep)


def check_var_name(path, line, name, typ, block, constant, kind, in_struct, rep):
    if in_struct:
        scope = ""
    elif constant:
        scope = "c_"
    elif block in SCOPE:
        scope = SCOPE[block]
    elif kind in ("FUNCTION_BLOCK", "FUNCTION", "METHOD", "PROPERTY", "ACCESSOR"):
        scope = "l_"            # VAR, VAR_TEMP, VAR_STAT, VAR_INST in FB / FN / methods
    else:
        scope = ""              # PRG locals have no scope prefix
    if scope and not name.startswith(scope):
        rep.add(path, line, "VAR", "'%s' needs scope prefix '%s'" % (name, scope))
        return
    rest = name[len(scope):]
    if not scope and re.match(r"^(i|o|io|l|g|c)_", rest):
        rep.add(path, line, "VAR", "'%s' must not have a scope prefix here" % name)
        return
    tp = type_prefix(typ)
    if tp and not rest.startswith(tp):
        rep.add(path, line, "VAR", "'%s' (%s) needs type prefix '%s'" % (name, typ.split(":=")[0].strip(), tp))
        return
    if tp and not pascal(rest[len(tp):]):
        rep.add(path, line, "VAR", "'%s': name after '%s%s' must be PascalCase" % (name, scope, tp))


def check_body(path, lines, start, rep):
    """Implementation and comment layout from line index 'start' on."""
    in_block_comment = False
    for i in range(start, len(lines)):
        l = lines[i]
        s = l.strip()
        if re.match(r"^ +\S", l):
            rep.add(path, i + 1, "LAYOUT", "indent with TAB, not spaces")
        # (* *) blocks
        if in_block_comment:
            if "*)" in s:
                if s != "*)":
                    rep.add(path, i + 1, "COMMENT", "'*)' must stand on its own line")
                in_block_comment = False
            elif s and not l.startswith("\t"):
                rep.add(path, i + 1, "COMMENT", "content of a (* *) block is indented by one TAB")
            continue
        if s.startswith("(*") and "*)" not in s:
            if s != "(*" and not re.match(r"^\(\*{20,}$", s):
                rep.add(path, i + 1, "COMMENT", "'(*' must stand on its own line")
            in_block_comment = not re.match(r"^\(\*{20,}$", s)
            continue
        if s.startswith("//") and not s.startswith("///"):
            bad = title_case_problems(s[2:])
            if bad:
                rep.add(path, i + 1, "COMMENT", "not Title Case: " + ", ".join(bad))
        code = s.split("//")[0]
        if re.search(r"(?<![:<>])=\s*(TRUE|FALSE)\b", code) or re.search(r"\b(TRUE|FALSE)\s*=(?!>)", code):
            rep.add(path, i + 1, "BOOLCMP", "compare without '= TRUE' / '= FALSE'")
        # blank lines around block bodies
        if BLOCK_CONT.match(code.strip()) or (CASE_LABEL.match(code.strip()) and not BLOCK_OPEN_PREV(lines, i)):
            prev = lines[i - 1] if i > 0 else ""
            if not is_blank(prev) and not BLOCK_OPEN.search(prev.split("//")[0].strip()):
                rep.add(path, i + 1, "LAYOUT", "blank line expected before '%s'" % code.strip().split()[0])
        if BLOCK_OPEN.search(code.strip()) and not code.strip().startswith(("TYPE", "VAR")):
            nxt = lines[i + 1] if i + 1 < len(lines) else ""
            if not is_blank(nxt):
                rep.add(path, i + 2, "LAYOUT", "blank line expected after '%s'" % code.strip())


def BLOCK_OPEN_PREV(lines, i):
    """True if the previous non-blank line opens a CASE (first label)."""
    j = i - 1
    while j >= 0 and is_blank(lines[j]):
        j -= 1
    return j >= 0 and re.search(r"\bOF$", lines[j].split("//")[0].strip()) is not None


def check_file(path, rep, copyright_holder):
    with io.open(path, "r", encoding="utf-8") as f:
        lines = f.read().replace("\r\n", "\n").split("\n")
    name = os.path.splitext(os.path.basename(path))[0]
    after_header = check_header(path, name, lines, rep, copyright_holder)
    kind, decl_name = object_kind(lines)
    if kind in OBJECT_PREFIX:
        obj = decl_name or name
        pre = OBJECT_PREFIX[kind]
        if kind == "GVL":
            pre = next((p for p in GVL_PREFIXES if obj.startswith(p)), pre)
        if not obj.startswith(pre) or not pascal(obj[len(pre):]):
            rep.add(path, 1, "OBJECT", "%s '%s' must be named %s<PascalCase>" % (kind.lower(), obj, pre))
    check_declaration(path, lines, kind, rep)
    # implementation starts after the last END_VAR / END_TYPE of the declaration
    impl = after_header
    for i, l in enumerate(lines):
        if l.strip() in ("END_VAR", "END_TYPE"):
            impl = i + 1
        elif impl == after_header and re.match(r"^(PROGRAM|FUNCTION_BLOCK|FUNCTION|METHOD)\b", l.strip()):
            impl = i + 1        # no VAR block: the body starts after the POU line
    check_body(path, lines, impl, rep)
    if kind in ("PROGRAM", "FUNCTION_BLOCK", "FUNCTION", "METHOD"):
        check_sections(path, lines, impl, rep)
    check_alignment(path, lines, impl, rep)
    check_literals(path, lines, impl, rep)
    check_case_else(path, lines, impl, rep)


# ---------------------------------------------------------------- platform rules
SECTION_RE = re.compile(r"^(\t*)// --- (.+) ---$")


def code_of(line):
    """Code part of a line: comment and string literals removed."""
    c = re.sub(r"'[^']*'|\"[^\"]*\"", "''", line)
    return c.split("//")[0].rstrip()


def visual_col(text):
    """Column after 'text' in the CODESYS editor (TAB width TAB_WIDTH)."""
    col = 0
    for ch in text:
        col = (col // TAB_WIDTH + 1) * TAB_WIDTH if ch == "\t" else col + 1
    return col


def comment_spans(lines, start):
    """Indexes of lines inside (* *) blocks, from 'start' on."""
    inside, skip = False, set()
    for i in range(start, len(lines)):
        s = lines[i].strip()
        if inside:
            skip.add(i)
            if "*)" in s:
                inside = False
        elif s.startswith("(*") and "*)" not in s:
            skip.add(i)
            inside = True
    return skip


def blanks_before(lines, i):
    n, j = 0, i - 1
    while j >= 0 and is_blank(lines[j]):
        n, j = n + 1, j - 1
    return n, j


def check_sections(path, lines, start, rep):
    """// --- Section --- headers and the blank lines around them."""
    skip = comment_spans(lines, start)
    code = [i for i in range(start, len(lines))
            if not is_blank(lines[i]) and i not in skip]
    if not code:
        return
    first = code[0]
    n, _ = blanks_before(lines, first)
    if n != 2:
        rep.add(path, first + 1, "SECTION",
                "one blank line after the last END_VAR and one at the top of the "
                "implementation (two in the export), found %d" % n)
    headers = 0
    for i in code:
        s = lines[i].strip()
        if not s.startswith("// ---") and not re.match(r"^//\s*-{2,}", s):
            continue
        m = SECTION_RE.match(lines[i])
        if not m:
            rep.add(path, i + 1, "SECTION", "section header must be '// --- Title Case Name ---'")
            continue
        headers += 1
        bad = title_case_problems(m.group(2))
        if bad:
            rep.add(path, i + 1, "SECTION", "section name not Title Case: " + ", ".join(bad))
        n, _ = blanks_before(lines, i)
        nested = m.group(1) != ""
        if i != first and not nested and n != 3:
            rep.add(path, i + 1, "SECTION", "three blank lines before a section header, found %d" % n)
        if nested and n != 1 and not BLOCK_OPEN.search(code_of(lines[i - 2]).strip() if i >= 2 else ""):
            rep.add(path, i + 1, "SECTION", "one blank line before a nested section header, found %d" % n)
        if i + 2 < len(lines) and (not is_blank(lines[i + 1]) or is_blank(lines[i + 2])):
            rep.add(path, i + 1, "SECTION", "exactly one blank line after a section header")
    if not headers:
        rep.add(path, first + 1, "SECTION", "implementation is not split into '// --- Name ---' sections")


COND_OPEN = re.compile(r"^(IF|ELSIF|WHILE)\b")
COND_END = re.compile(r"\b(THEN|DO)$")
LINE_OP = re.compile(r"(\s*)\b(AND_THEN|OR_ELSE|AND|OR|XOR|THEN|DO)$")
CALL_OPEN = re.compile(r"^\t*(?:[\w.\[\]^]+\s*:=\s*)?[A-Za-z_][\w.\[\]]*\($")
PARAM = re.compile(r"^(\t+)(\w+)(\s*)(:=|=>)")


def check_alignment(path, lines, start, rep):
    skip = comment_spans(lines, start)
    i = start
    while i < len(lines):
        if i in skip:
            i += 1
            continue
        code = code_of(lines[i])
        s = code.strip()
        # multi-line condition
        if COND_OPEN.match(s) and not COND_END.search(s):
            block = [i]
            j = i + 1
            while j < len(lines) and j - i < 40:
                block.append(j)
                if COND_END.search(code_of(lines[j]).strip()):
                    break
                j += 1
            kw = COND_OPEN.match(s).group(1)
            if not re.match(r"^\t*" + kw + r"\t", lines[i]):
                rep.add(path, i + 1, "ALIGN", "multi-line %s: TAB after '%s'" % (kw, kw))
            cols = []
            for k in block:                 # this condition only, IF .. THEN
                c = code_of(lines[k])
                m = LINE_OP.search(c)
                if not m:
                    continue
                if m.group(1) == "" or " " in m.group(1):
                    rep.add(path, k + 1, "ALIGN", "'%s' at the line end after a TAB, not spaces" % m.group(2))
                cols.append((k, visual_col(c[:m.start(2)])))
            if len(set(c for _, c in cols)) > 1:
                rep.add(path, i + 1, "ALIGN",
                        "AND / OR / THEN of a multi-line condition must stand in one TAB column")
            i = j + 1
            continue
        # call with formal parameters
        if CALL_OPEN.match(code):
            # only this call's own parameters (one TAB deeper than the call line);
            # a nested call inside a parameter is checked on its own
            own = len(code) - len(code.lstrip("	")) + 1
            cols = []
            depth = code.count("(") - code.count(")")
            j = i + 1
            while j < len(lines) and j - i < 60 and depth > 0:
                c = code_of(lines[j])
                m = PARAM.match(c)
                if m and len(m.group(1)) == own:
                    if m.group(3) == "" or " " in m.group(3):
                        rep.add(path, j + 1, "ALIGN", "TAB between parameter '%s' and '%s'" % (m.group(2), m.group(4)))
                    cols.append(visual_col(c[:m.start(4)]))
                depth += c.count("(") - c.count(")")
                j += 1
            if len(set(cols)) > 1:
                rep.add(path, i + 1, "ALIGN", "':=' / '=>' of the call parameters must stand in one TAB column")
            i += 1
            continue
        i += 1


BARE_INT = re.compile(r"(?<![\w#.])(\d+)(?![\w#.])")
OPERATOR_BEFORE = re.compile(r"(<=|>=|<>|<|>|(?<![:<>])=|\+|-|\*|/|\bMOD|\bTO|\bBY|^\s*FOR\s+\w+\s*:=)\s*$")
OPERATOR_AFTER = re.compile(r"^\s*(<=|>=|<>|<|>|=(?!>)|\+|-|\*|/|\bMOD\b)")


def check_literals(path, lines, start, rep):
    skip = comment_spans(lines, start)
    for i in range(start, len(lines)):
        if i in skip:
            continue
        code = code_of(lines[i])
        for m in re.finditer(r"\b(?:L?TIME|T|LT)#([0-9A-Za-z_.]+)", code):
            if re.search(r"[a-z]", m.group(1)):
                rep.add(path, i + 1, "LITERAL", "time literal '%s': upper case units (T#500MS)" % m.group(0))
        flat = re.sub(r"\[[^\]]*\]", "[]", code)                 # array indexes
        flat = re.sub(r"\b\w*#-?[\w.]+", "LIT", flat)             # typed / based literals (INT#-1 too)
        for m in BARE_INT.finditer(flat):
            before, after = flat[:m.start()], flat[m.end():]
            if OPERATOR_BEFORE.search(before) or OPERATOR_AFTER.match(after):
                rep.add(path, i + 1, "LITERAL",
                        "untyped literal '%s' in an expression: write it typed (e.g. UINT#%s, REAL#%s.0)" % ((m.group(1),) * 3))
                break


def check_case_else(path, lines, start, rep):
    skip = comment_spans(lines, start)
    stack = []     # [kind, line, has_else]
    for i in range(start, len(lines)):
        if i in skip:
            continue
        s = code_of(lines[i]).strip()
        if re.match(r"^CASE\b.*\bOF$", s):
            stack.append(["CASE", i, False])
        elif re.match(r"^IF\b", s):
            stack.append(["IF", i, False])
        elif re.match(r"^(FOR|WHILE)\b", s):
            stack.append(["LOOP", i, False])
        elif s == "REPEAT":
            stack.append(["LOOP", i, False])
        elif s == "ELSE" and stack:
            stack[-1][2] = True
        elif re.match(r"^END_(IF|CASE|FOR|WHILE|REPEAT)\b", s) and stack:
            kind, line, has_else = stack.pop()
            if kind == "CASE" and not has_else:
                rep.add(path, line + 1, "CASE", "CASE without ELSE: add an ELSE that restores a safe default")


def find_st_files(targets):
    files = []
    for t in targets:
        if os.path.isfile(t) and t.lower().endswith(".st"):
            files.append(t)
            continue
        for root, dirs, fs in os.walk(t):
            dirs[:] = [d for d in dirs if d not in (".git", "node_modules")]
            if os.path.basename(root) != "st" and os.sep + "st" + os.sep not in root + os.sep:
                continue
            files += [os.path.join(root, f) for f in fs if f.lower().endswith(".st")]
    return sorted(files)


def license_holder(repo):
    """Copyright holder from the repo's LICENSE ('Copyright (c) 2026 IGNI Code'), or ''."""
    try:
        with io.open(os.path.join(repo, "LICENSE"), "r", encoding="utf-8") as f:
            for line in f:
                m = re.match(r"^\s*Copyright\s+(\(c\)|©)\s*\d{4}\s+(.+?)\.?\s*(All rights reserved\.?)?\s*$", line, re.I)
                if m:
                    return m.group(2).rstrip(". ")
    except IOError:
        pass
    return ""


def main(argv=None):
    ap = argparse.ArgumentParser(description="Style check for exported CODESYS .st files.")
    ap.add_argument("paths", nargs="*", help="st/ folders, .st files or folders to search (default: repo root)")
    ap.add_argument("--copyright", default="", help="expected copyright holder (default: read from LICENSE)")
    args = ap.parse_args(argv)
    repo = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
    targets = args.paths or [repo]
    if not args.copyright:
        args.copyright = license_holder(repo)
    files = find_st_files(targets)
    if not files:
        print("No .st files found under: " + ", ".join(targets))
        return 2
    rep = Report()
    for f in files:
        check_file(f, rep, args.copyright)
    cwd = os.getcwd()
    for path, line, rule, msg in rep.items:
        print("%s:%d: [%s] %s" % (os.path.relpath(path, cwd).replace("\\", "/"), line, rule, msg))
    print("\n%d file(s) checked, %d finding(s)." % (len(files), len(rep.items)))
    return 1 if rep.items else 0


if __name__ == "__main__":
    code = main()
    if len(sys.argv) == 1:
        # started by double-click: keep the window open to read the result
        try:
            input("\nPress Enter to close...")
        except (EOFError, KeyboardInterrupt):
            pass
    sys.exit(code)
