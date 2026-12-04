// parse read_objects output into objects
function parseObjects(txt) {
  const objs = [];
  const re = /^=== (.+?) \(([\w:]+)\) ===$/gm;
  const heads = []; let m;
  while ((m = re.exec(txt))) heads.push({ path: m[1], kind: m[2].split(':')[0], sub: m[2].split(':')[1], start: m.index, bodyStart: m.index + m[0].length + 1 });
  heads.forEach((h, i) => {
    const body = txt.slice(h.bodyStart, i + 1 < heads.length ? heads[i + 1].start : txt.length);
    const di = body.indexOf('--- declaration ---\n'), ii = body.indexOf('--- implementation ---\n');
    let decl = null, impl = null;
    if (di >= 0) decl = body.slice(di + 20, ii >= 0 ? ii : body.length);
    if (ii >= 0) impl = body.slice(ii + 23);
    const strip = s => s == null ? s : s.replace(/\n+$/, '');
    decl = strip(decl); impl = strip(impl);
    const graphical = impl != null && impl.startsWith('(graphical body');
    objs.push({ path: h.path, kind: h.kind, sub: h.sub, decl, impl: graphical ? null : impl, graphical, rawImpl: impl });
  });
  return objs;
}
module.exports = { parseObjects };
