// Variable type lookup for finish.js: built from the declarations of every object of a project.
'use strict';

const VAR_LINE = /^\s*([A-Za-z_]\w*(?:\s*,\s*[A-Za-z_]\w*)*)\s*(?:AT\s+%\S+\s*)?:\s*([^;:=]+?)\s*(?::=.*)?;/;

function stripComments(t) {
  return t.replace(/\(\*[\s\S]*?\*\)/g, '').split('\n').map(l => l.replace(/\/\/.*$/, '')).join('\n');
}

function varsOf(decl) {
  const vars = {};
  for (const l of stripComments(decl || '').split('\n')) {
    const m = l.match(VAR_LINE);
    if (!m || /^\s*(PROGRAM|FUNCTION|METHOD|PROPERTY|TYPE)\b/.test(l)) continue;
    for (const n of m[1].split(/\s*,\s*/)) vars[n.toLowerCase()] = m[2].trim();
  }
  return vars;
}

// objs: [{ name, kind, sub, decl, parent }]
function buildTypes(objs) {
  const members = {};   // type name (lower) -> { member -> type }
  const globals = {};   // var -> type (all GVLs)
  const gvls = {};      // gvl name -> { var -> type }
  const returns = {};   // function / method / property -> return type
  const aliases = {};   // alias type -> base
  const any = {};       // member name -> Set of types
  for (const o of objs) {
    const d = stripComments(o.decl || '');
    const head = d.match(/^\s*(FUNCTION_BLOCK|FUNCTION|METHOD|PROPERTY|PROGRAM)\s+(?:(?:ABSTRACT|FINAL|PUBLIC|PRIVATE|PROTECTED|INTERNAL)\s+)*(\w+)(?:\s+EXTENDS\s+\w+)?(?:\s+IMPLEMENTS\s+[\w, ]+)?\s*(?::\s*(\w+))?/m);
    const v = varsOf(o.decl);
    if (head && head[3]) returns[head[2].toLowerCase()] = head[3];
    const al = d.match(/^\s*TYPE\s+(\w+)\s*:\s*(\w+)\s*;/m);
    if (al) aliases[al[1].toLowerCase()] = al[2];
    const typeName = (head && head[2]) || (d.match(/^\s*TYPE\s+(\w+)/m) || [])[1] || o.name;
    if (o.kind === 'gvl' || /VAR_GLOBAL/.test(d)) { Object.assign(globals, v); gvls[o.name.toLowerCase()] = v; }
    else if (head && /METHOD|PROPERTY/.test(head[1])) { /* members of the parent: return type only */ }
    else members[typeName.toLowerCase()] = Object.assign(members[typeName.toLowerCase()] || {}, v);
    for (const [k, t] of Object.entries(v)) (any[k] = any[k] || new Set()).add(t);
  }
  const base = t => { let x = t; for (let n = 0; n < 5 && aliases[x.toLowerCase()]; n++) x = aliases[x.toLowerCase()]; return x; };
  const unique = k => { const s = any[k]; return s && s.size === 1 ? [...s][0] : null; };

  function ctxFor(o, parent) {
    const locals = Object.assign({}, parent ? varsOf(parent.decl) : {}, varsOf(o.decl));
    const ownRet = o.decl && (stripComments(o.decl).match(/^\s*(?:FUNCTION|METHOD)\s+\w+\s*:\s*(\w+)/m) || [])[1];
    const ownName = o.name.toLowerCase();
    function pathType(p) {
      const segs = p.replace(/\^/g, '').split('.');
      let typ = null;
      for (let i = 0; i < segs.length; i++) {
        const idx = /\[/.test(segs[i]); const s = segs[i].replace(/\[.*\]/, '').toLowerCase();
        if (i === 0) {
          if (s === ownName && ownRet) typ = ownRet;
          else if (locals[s]) typ = locals[s];
          else if (gvls[s] && segs.length > 1) { const t = gvls[s][segs[1].replace(/\[.*\]/, '').toLowerCase()]; if (!t) return null; typ = t; i++; const id2 = /\[/.test(segs[1]); if (id2) typ = elem(typ); continue; }
          else if (globals[s]) typ = globals[s];
          else return null;
        } else {
          const mem = members[base(typ).toLowerCase()];
          typ = (mem && mem[s]) || (returns[s] && !mem ? returns[s] : null) || unique(s);
          if (!typ) return null;
        }
        if (idx) typ = elem(typ);
      }
      return typ ? base(typ).toUpperCase().replace(/\s+/g, '') : null;
    }
    const elem = t => { const m = (t || '').match(/ARRAY\s*\[.*\]\s*OF\s+(\w+)/i); return m ? m[1] : t; };
    function callType(name) {
      const n = name.split('.').pop().toLowerCase();
      const builtin = { abs: null, limit: null, min: null, max: null, sel: null };
      if (n in builtin) return null;
      const lib = { getdatetime: 'ULINT' };      // library functions used in this repo
      const r = returns[n] || lib[n]; return r ? base(r).toUpperCase() : null;
    }
    return { pathType, callType, kind: o.kind };
  }
  return { ctxFor };
}

module.exports = { buildTypes, varsOf };
