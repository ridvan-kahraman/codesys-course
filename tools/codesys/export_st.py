# -*- coding: utf-8 -*-
"""
export_st.py - CODESYS ST export for Git

Writes every textual object of the open CODESYS project (POU, DUT, GVL,
method, property, action) as a readable .st file, mirroring the folder
tree of the project. Optionally also writes a PLCopenXML export.

Output location is derived from the project path:

    <module>/src/<name>.project   ->  <module>/st/...   (readable code)
                                  ->  <module>/xml/<name>.xml (PLCopenXML)

Run in CODESYS:  Tools > Scripting > Execute Script File...
The .st files are read-only mirrors. Edit code in CODESYS, never in st/.

Tested target: CODESYS V3.5 SP18 Patch 6 (IronPython 2.7 engine).
Also runs on CPython 3 script engines.
"""
from __future__ import print_function
import io
import os
import re
import shutil
import stat

# ---------------------------------------------------------------- settings
OUT_DIR_NAME = "st"          # sibling of src/
XML_DIR_NAME = "xml"         # sibling of src/
EXPORT_XML = True            # also write PLCopenXML
MARKER = ".generated_by_export_st"   # safety marker, see clean_output()
STAMP = "1970-01-01T00:00:00"        # fixed XML time stamp, see fix_xml_stamps()

# ---------------------------------------------------------------- helpers
def safe_name(name):
    """Folder/file name safe for Git and Windows: spaces -> _, no odd chars."""
    name = name.strip().replace(" ", "_")
    name = re.sub(r'[<>:"/\\|?*]', "_", name)
    return name or "_unnamed"


def flag(obj, attr):
    """Read a boolean property that may not exist in every CODESYS version."""
    try:
        return bool(getattr(obj, attr))
    except Exception:
        return False


def text_of(obj, which):
    """Return declaration or implementation text, or None."""
    try:
        if which == "decl" and flag(obj, "has_textual_declaration"):
            return obj.textual_declaration.text
        if which == "impl" and flag(obj, "has_textual_implementation"):
            return obj.textual_implementation.text
    except Exception:
        pass
    return None


def application_of(obj):
    """Nearest Application ancestor (or None for project-level objects)."""
    p = obj.parent
    while p is not None:
        if flag(p, "is_application"):
            return p
        p = getattr(p, "parent", None)
    return None


def device_of(obj):
    """Nearest device ancestor (PLC_1, PLC_2, ...) or None."""
    p = getattr(obj, "parent", None)
    while p is not None:
        if flag(p, "is_device"):
            return p
        p = getattr(p, "parent", None)
    return None


def relative_parts(obj, multi_app):
    """Folder chain from the Application down to (not including) obj.

    With more than one application in the project, the device and
    application names are added on top (st/PLC_2/Application/...), so
    two applications that are both called 'Application' never mix.
    """
    parts = []
    p = obj.parent
    while p is not None and not flag(p, "is_application"):
        if flag(p, "is_device"):          # project-level object under a device
            break
        if not hasattr(p, "get_name"):    # reached the project root
            break
        parts.insert(0, safe_name(p.get_name()))
        p = getattr(p, "parent", None)
    app = application_of(obj)
    if app is None:
        parts.insert(0, "_project")
    elif multi_app:
        parts.insert(0, safe_name(app.get_name()))
        dev = device_of(app)
        if dev is not None:
            parts.insert(0, safe_name(dev.get_name()))
    return parts


def foreign_files(out):
    """Files in 'out' that this script would never write (anything not .st)."""
    found = []
    for root, _dirs, files in os.walk(out):
        for f in files:
            if f in (MARKER, ".gitkeep") or f.lower().endswith(".st"):
                continue
            found.append(os.path.relpath(os.path.join(root, f), out))
    return found


def _force_remove(func, path, _exc):
    """rmtree helper: clear the Windows read-only flag and try again."""
    os.chmod(path, stat.S_IWRITE)
    func(path)


def clean_output(out):
    """Delete the old export, but only if it is clearly ours.

    The folder may hold only .st files, the marker and .gitkeep. Any other
    file (.project, .xml, .html, ...) stops the script, with or without the
    marker, so nothing that was put there by hand is lost.
    """
    if os.path.isdir(out):
        other = foreign_files(out)
        if other:
            raise RuntimeError(
                "Refusing to delete '%s': it contains %d file(s) this script "
                "did not write, e.g. %s. Move them out of the folder and run "
                "again." % (out, len(other), other[0]))
        if not os.path.isfile(os.path.join(out, MARKER)):
            print("Marker missing, but folder holds only .st files: "
                  "replacing it.")
        shutil.rmtree(out, onerror=_force_remove)
    os.makedirs(out)
    with io.open(os.path.join(out, MARKER), "w", encoding="utf-8") as f:
        f.write(u"Generated by export_st.py. Do not edit files in this folder.\n")


def write_text(path, text):
    folder = os.path.dirname(path)
    if not os.path.isdir(folder):
        os.makedirs(folder)
    text = text.replace(u"\r\n", u"\n")
    if not text.endswith(u"\n"):
        text += u"\n"
    with io.open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)


def fix_xml_stamps(path):
    """Replace the export time stamps with a fixed value.

    CODESYS writes creationDateTime and modificationDateTime into every
    PLCopenXML export, so the file changes on each run even when the code
    did not. A fixed stamp keeps the XML diff-free; Git has the real dates.
    """
    with io.open(path, "r", encoding="utf-8", newline="") as f:
        text = f.read()
    new = re.sub(u'((?:creation|modification)DateTime=")[^"]*(")',
                 u"\\g<1>" + STAMP + u"\\g<2>", text)
    if new != text:
        with io.open(path, "w", encoding="utf-8", newline="") as f:
            f.write(new)


def walk(obj):
    for child in obj.get_children(False):
        yield child
        for sub in walk(child):
            yield sub

# ---------------------------------------------------------------- main
def main():
    proj = projects.primary
    if proj is None:
        print("No project open.")
        return
    if flag(proj, "dirty"):
        print("Project has unsaved changes. Save it (Ctrl+S) and run the "
              "script again, so st/ and xml/ match the committed .project.")
        return

    src_dir = os.path.dirname(proj.path)
    mod_dir = os.path.dirname(src_dir)
    out = os.path.join(mod_dir, OUT_DIR_NAME)
    if os.path.basename(src_dir).lower() != "src":
        print("WARNING: project is not in a 'src' folder; writing next to it.")
        out = os.path.join(src_dir, OUT_DIR_NAME)
        mod_dir = src_dir

    all_objs = list(walk(proj))
    apps = [o for o in all_objs if flag(o, "is_application")]
    multi_app = len(apps) > 1

    clean_output(out)

    written, graphical, failed, used, collisions = 0, [], [], set(), []
    for obj in all_objs:
        decl = text_of(obj, "decl")
        impl = text_of(obj, "impl")
        if not decl and not impl:
            continue            # folders, devices, tasks, visu, empty objects

        try:
            name = safe_name(obj.get_name())
            parts = relative_parts(obj, multi_app)
            path = os.path.join(out, *(parts + [name + ".st"]))
            if path.lower() in used:                  # same name twice
                collisions.append(os.path.relpath(path, out))
                path = path[:-3] + "__dup" + str(len(collisions)) + ".st"
            used.add(path.lower())

            body = []
            if decl:
                body.append(decl.rstrip())
            if impl:
                body.append(impl.rstrip())
            elif decl and flag(obj, "has_implementation"):
                graphical.append(name)
            write_text(path, u"\n\n".join(body))
            written += 1
        except Exception as e:
            failed.append("%s: %s" % (obj.get_name(), e))

    print("ST export: %d files -> %s" % (written, out))
    if graphical:
        print("Declaration only (graphical body?): " + ", ".join(graphical))
    for f in failed:
        print("FAILED " + f)
    for c in collisions:
        print("NAME CLASH (written as __dupN): " + c)

    if EXPORT_XML:
        xml_dir = os.path.join(mod_dir, XML_DIR_NAME)
        if not os.path.isdir(xml_dir):
            os.makedirs(xml_dir)
        xml_path = os.path.join(xml_dir, os.path.splitext(os.path.basename(proj.path))[0] + ".xml")
        objs = proj.get_children(False)
        try:
            # keep the folder tree inside the XML (CODESYS V3.5 SP18)
            proj.export_xml(objs, xml_path, recursive=True,
                            export_folder_structure=True)
            print("PLCopenXML -> " + xml_path)
        except Exception:
            try:
                proj.export_xml(objs, xml_path, recursive=True)
                print("PLCopenXML (without folder structure) -> " + xml_path)
            except Exception as e:
                print("PLCopenXML export failed (%s). "
                      "Set EXPORT_XML = False and send me this message." % e)
                return
        try:
            fix_xml_stamps(xml_path)
        except Exception as e:
            print("WARNING: XML time stamps not fixed (%s)." % e)


main()
