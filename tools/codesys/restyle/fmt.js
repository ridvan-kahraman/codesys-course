// Pure formatting / naming helpers for the CODESYS restyle (no CODESYS calls here).
'use strict';

// lower-case words in Title Case; In, From, With, Is, Not, A, Per are capitalized (as in check_st.py)
const SMALL = new Set(['and', 'as', 'at', 'by', 'for', 'of', 'on', 'or', 'the', 'to', 'vs', 'via']);
const TYPE_PREFIX = {
  BOOL: 'x', BYTE: 'b', WORD: 'w', DWORD: 'dw', LWORD: 'lw', SINT: 'si', USINT: 'usi', INT: 'i', UINT: 'ui',
  DINT: 'di', UDINT: 'udi', LINT: 'li', ULINT: 'uli', REAL: 'r', LREAL: 'lr', STRING: 's', WSTRING: 'ws',
  TIME: 't', LTIME: 'lt', DATE: 'd', TIME_OF_DAY: 'tod', TOD: 'tod', DATE_AND_TIME: 'dt', DT: 'dt',
  TON: 'ton', TOF: 'tof', TP: 'tp', R_TRIG: 'rt', F_TRIG: 'ft', CTU: 'ctu', CTD: 'ctd', CTUD: 'ctud',
};
const ALIASES = new Set(['x', 'b', 'by', 'w', 'dw', 'lw', 'si', 'usi', 'i', 'ui', 'di', 'udi', 'li', 'uli', 'r', 'lr',
  's', 'ws', 't', 'tim', 'time', 'lt', 'd', 'tod', 'dt', 'ton', 'tof', 'tp', 'rt', 'ft', 'ctu', 'ctd', 'ctud', 'fb',
  'st', 'str', 'e', 'en', 'a', 'ax', 'ai', 'ar', 'alr', 'ast', 'p', 'ref', 'int', 'bool', 'real', 'arr', 'enum']);

const isAlias = p => ALIASES.has(p) || (/^[ap]/.test(p) && ALIASES.has(p.slice(1)));
const STAR = '*'.repeat(79);

// ------------------------------------------------------------------ words
const cap = s => s ? s[0].toUpperCase() + s.slice(1) : s;
const TR = /[çğıöşüÇĞİÖŞÜ]/;
function capWord(w) {
  return TR.test(w) ? w[0].toLocaleUpperCase('tr') + w.slice(1) : w[0].toUpperCase() + w.slice(1);
}
// Words of a PascalCase / camelCase / snake name: "ProductOnPiston2" -> "Product On Piston2"
function words(name) {
  return name.replace(/_/g, ' ')
    .replace(/([a-z0-9])([A-Z])/g, '$1 $2')
    .replace(/([A-Z]+)([A-Z][a-z])/g, '$1 $2')
    .replace(/\s+/g, ' ').trim().split(' ').map(w => cap(w)).join(' ');
}

// Title Case a comment text, keeping identifiers, code, (...) and small words.
function titleCase(text) {
  let depth = 0, out = '', i = 0, first = true;
  const re = /[A-Za-zÀ-ÿçğıöşüÇĞİÖŞÜ][A-Za-z0-9À-ÿçğıöşüÇĞİÖŞÜ'\-_]*/y;
  while (i < text.length) {
    const ch = text[i];
    if (ch === '(') { depth++; out += ch; i++; continue; }
    if (ch === ')') { depth = Math.max(0, depth - 1); out += ch; i++; continue; }
    re.lastIndex = i;
    const m = re.exec(text);
    if (m) {
      let w = m[0];
      const ident = /[a-z][A-Z]/.test(w) || w.includes('_') || /\d/.test(w);
      if (depth === 0 && !ident && /^[a-zçğıöşü]/.test(w) && (first || !SMALL.has(w.toLowerCase())) && w.length > 1)
        w = capWord(w);
      if (depth === 0 && !ident && w.length === 1 && first && /[a-z]/.test(w)) w = w.toUpperCase();
      first = false; out += w; i += m[0].length; continue;
    }
    if (/[.!?:-]/.test(ch) && depth === 0) first = /[-:]/.test(ch) ? first : false;
    out += ch; i++;
  }
  return out;
}

const looksLikeCode = t => /:=|;\s*$|^\s*(IF|ELSIF|ELSE|END_IF|FOR|END_FOR|CASE|END_CASE|WHILE|END_WHILE|RETURN)\b|^\s*\w+(\.\w+)*\s*\(.*\)\s*;?\s*$|\bR=|\bS=/.test(t);

// Clean a one-line comment text: drop decoration like //****** X *****// or ///*** X ***///
function commentText(raw) {
  let t = raw.replace(/^\/\/+/, '').replace(/\/\/+\s*$/, '');
  t = t.replace(/\s+/g, ' ').replace(/^[\s*=\-#~]+/, '').replace(/[\s*=\-#~]+$/, '');
  return t.trim();
}
function fixComment(t) {
  if (looksLikeCode(t)) return t;
  if (/^\s*\d+\s*=>\s*\S+(\s*,\s*\d+\s*=>\s*\S+)+\s*$/.test(t)) return 'Selection (' + t.trim() + ')';
  return titleCase(t);
}

// ------------------------------------------------------------------ naming
function typePrefix(typ, kinds) {
  const t = typ.replace(/\s*:=[\s\S]*$/, '').trim();
  const up = t.toUpperCase();
  let m = t.match(/^ARRAY\s*\[[\s\S]*?\]\s*OF\s+([\s\S]+)$/i);
  if (m) { const inner = typePrefix(m[1], kinds); return inner == null ? null : 'a' + inner; }
  if (up.startsWith('POINTER TO')) return 'p';
  if (up.startsWith('REFERENCE TO')) return 'ref';
  if (/^(W?STRING)\s*[\[(]/.test(up)) return up.startsWith('W') ? 'ws' : 's';
  if (TYPE_PREFIX[up]) return TYPE_PREFIX[up];
  const k = kinds[t] || kinds[t.split('.').pop()];
  if (k === 'enum' || t.startsWith('EN_')) return 'e';
  if (k === 'struct' || t.startsWith('ST_')) return 'st';
  if (k === 'interface' || t.startsWith('I_')) return 'i';
  if (k === 'alias' || k === 'union') return null;
  return 'fb';
}
function pascalPart(p, multi) {
  if (!p) return '';
  if (multi && /^[A-Z0-9]+$/.test(p) && p.length > 1) return p[0] + p.slice(1).toLowerCase();
  return cap(p);
}
function baseName(name) {
  let n = name.replace(/^(io|i|o|l|g|c)_(?=.)/, '');
  if (n.includes('_')) {
    let parts = n.split('_').filter(Boolean);
    if (parts.length > 1 && isAlias(parts[0])) parts = parts.slice(1);
    if (parts.length === 1) return baseName(parts[0]);
    return parts.map(p => pascalPart(p, true)).join('');
  }
  const m = n.match(/^([a-z]+)([A-Z0-9].*)$/);
  if (m && isAlias(m[1]) && /^[A-Z]/.test(m[2])) {
    const again = m[2].match(new RegExp('^' + cap(m[1]) + '([A-Z].*)$'));
    return again ? again[1] : m[2];
  }
  return cap(n);
}
function scopeOf(block, constant, ownerKind) {
  if (ownerKind === 'struct') return '';
  if (constant) return 'c_';
  if (block === 'VAR_INPUT') return 'i_';
  if (block === 'VAR_OUTPUT') return 'o_';
  if (block === 'VAR_IN_OUT') return 'io_';
  if (block === 'VAR_GLOBAL') return 'g_';
  if (['function_block', 'function', 'method', 'property'].includes(ownerKind)) return 'l_';
  return '';
}
function newVarName(name, typ, block, constant, ownerKind, kinds) {
  const tp = typePrefix(typ, kinds);
  const base = baseName(name);
  return scopeOf(block, constant, ownerKind) + (tp == null ? '' : tp) + base;
}
// Object names
function stripObj(name, prefixes) {
  let n = name;
  for (const p of prefixes) {
    const re = new RegExp('^' + p + '(?=[A-Z0-9_])');
    if (re.test(n)) { n = n.replace(re, ''); break; }
  }
  n = n.replace(/^_+/, '');
  return n.includes('_') ? n.split('_').filter(Boolean).map(p => pascalPart(p, true)).join('') : cap(n);
}
function newObjName(name, kind) {
  const ok = (pre) => new RegExp('^' + pre + '[A-Z0-9][A-Za-z0-9]*$').test(name);
  switch (kind) {
    case 'program': return ok('PRG_') ? name : 'PRG_' + stripObj(name, ['PRG_', 'PRG', 'Prg', 'PLC_PRG_', 'P_']);
    case 'function_block': return ok('FB_') ? name : 'FB_' + stripObj(name, ['FB_', 'FB', 'Fb', 'fb']);
    case 'function': return ok('FN_') ? name : 'FN_' + stripObj(name, ['FN_', 'FC_', 'FUN_', 'F_', 'Fn', 'FC']);
    case 'gvl': return ok('GVL_') ? name : (/^(GVL|GlobalVariables|Globals|GlobalVars)$/i.test(name) ? 'GVL_Main' : 'GVL_' + stripObj(name, ['GVL_', 'GVL', 'Gvl', 'GV_']));
    case 'struct': return ok('ST_') ? name : 'ST_' + stripObj(name, ['ST_', 'St', 'ST', 'T_', 'Str', 'str', 'Struct', 'S_']);
    case 'enum': return ok('EN_') ? name : 'EN_' + stripObj(name, ['EN_', 'Enum', 'ENUM_', 'En', 'E_', 'E']);
    case 'interface': return ok('I_') ? name : 'I_' + stripObj(name, ['I_', 'Itf', 'ITF_', 'I']);
    default: return name;
  }
}

// ------------------------------------------------------------------ masking (strings + comments)
// Returns {code, cmt} where code has string/comment chars replaced by \u0001 (same length),
// and comment spans as [start,end) list. Works on a whole text (multi-line (* *) aware).
function mask(text) {
  const out = text.split('');
  const spans = [];
  let i = 0;
  while (i < text.length) {
    const c = text[i], n = text[i + 1];
    if (c === "'" || c === '"') {
      let j = i + 1;
      while (j < text.length && text[j] !== c && text[j] !== '\n') { if (text[j] === '$') j++; j++; }
      for (let k = i + 1; k < j && k < text.length; k++) out[k] = '\u0001';
      i = j + 1; continue;
    }
    if (c === '/' && n === '/') {
      let j = text.indexOf('\n', i); if (j < 0) j = text.length;
      spans.push([i, j, 'line']); for (let k = i; k < j; k++) out[k] = '\u0001';
      i = j; continue;
    }
    if (c === '(' && n === '*') {
      let d = 1, j = i + 2;
      while (j < text.length && d > 0) {
        if (text[j] === '(' && text[j + 1] === '*') { d++; j += 2; continue; }
        if (text[j] === '*' && text[j + 1] === ')') { d--; j += 2; continue; }
        j++;
      }
      spans.push([i, j, 'block']); for (let k = i; k < j; k++) if (text[k] !== '\n') out[k] = '\u0001';
      i = j; continue;
    }
    i++;
  }
  return { code: out.join(''), spans };
}

// ------------------------------------------------------------------ header
function header(name, project, brief, date, holder) {
  return `(${STAR}\n* Name\t\t: ${name}\n* Project\t: ${project}\n* Brief\t\t: ${brief}\n` +
    `* Version\t: v1.0.0\n* Date\t\t: ${date}\n* Author\t: Ridvan Kahraman\n* Copyright\t: (c) ${date.slice(0, 4)} ${holder}\n${STAR})\n\n/// ${brief}\n\n`;
}
// remove an existing star header box and /// lines at the top
function stripHeader(t) {
  let s = t.replace(/^\s*\n/, '');
  const m = s.match(/^\s*\(\*{10,}[\s\S]*?\*{10,}\)\s*\n/);
  if (m) s = s.slice(m[0].length);
  s = s.replace(/^(\s*\/\/\/[^\n]*\n)+/, '');
  return s.replace(/^\s*\n/g, '');
}

// ------------------------------------------------------------------ declaration
const VAR_BLOCK = /^(VAR(_INPUT|_OUTPUT|_IN_OUT|_GLOBAL|_TEMP|_STAT|_INST|_CONFIG)?)((\s+(CONSTANT|PERSISTENT|RETAIN))*)\s*$/;
const tabsTo = (len, col) => '\t'.repeat(Math.max(1, Math.ceil((col - len) / 4)));

function splitTopLevel(s, sep) { // split by sep outside [] () and strings
  const parts = []; let d = 0, cur = '', q = null;
  for (const ch of s) {
    if (q) { cur += ch; if (ch === q) q = null; continue; }
    if (ch === "'" || ch === '"') { q = ch; cur += ch; continue; }
    if ('([{'.includes(ch)) d++; else if (')]}'.includes(ch)) d--;
    if (ch === sep && d === 0) { parts.push(cur); cur = ''; continue; }
    cur += ch;
  }
  parts.push(cur); return parts;
}

// parse one declaration statement "a, b AT %IX0.0 : TYPE := init;" (comment separate)
function parseVar(stmt) {
  const s = stmt.trim().replace(/;\s*$/, '');
  const ci = (() => { // first top-level ':' that is not ':='
    let d = 0, q = null;
    for (let i = 0; i < s.length; i++) {
      const ch = s[i];
      if (q) { if (ch === q) q = null; continue; }
      if (ch === "'" || ch === '"') { q = ch; continue; }
      if ('([{'.includes(ch)) d++; else if (')]}'.includes(ch)) d--;
      if (ch === ':' && s[i + 1] !== '=' && d === 0) return i;
    }
    return -1;
  })();
  if (ci < 0) return null;
  let left = s.slice(0, ci).trim(), right = s.slice(ci + 1).trim();
  let at = '';
  const am = left.match(/^(.*?)\s+(AT\s+%\S+)$/i);
  if (am) { left = am[1]; at = am[2]; }
  const names = left.split(/\s*,\s*/);
  if (!names.every(n => /^\w+$/.test(n))) return null;
  // type / init split at top-level ':='
  let typ = right, init = '';
  { let d = 0, q = null;
    for (let i = 0; i < right.length - 1; i++) {
      const ch = right[i];
      if (q) { if (ch === q) q = null; continue; }
      if (ch === "'" || ch === '"') { q = ch; continue; }
      if ('([{'.includes(ch)) d++; else if (')]}'.includes(ch)) d--;
      if (ch === ':' && right[i + 1] === '=' && d === 0) { typ = right.slice(0, i).trim(); init = right.slice(i + 2).trim(); break; }
    } }
  return { names, at, typ: typ.replace(/\s+/g, ' ').replace(/\[\s*/g, '[').replace(/\s*\]/g, ']'), init: init.replace(/\s*\n\s*/g, ' ') };
}

// Split a declaration text into logical items: {kind:'blank'|'comment'|'pragma'|'line'|'stmt', text, comment}
function declItems(lines) {
  const items = []; let buf = null;
  for (let raw of lines) {
    const l = raw.replace(/\s+$/, '');
    const t = l.trim();
    if (buf) {
      buf.text += '\n' + t;
      const mk = mask(buf.text).code;
      if (/;/.test(mk)) {
        const m = mask(buf.text);
        const semi = m.code.lastIndexOf(';');
        const after = buf.text.slice(semi + 1).trim();
        items.push({ kind: 'stmt', text: buf.text.slice(0, semi + 1), comment: after });
        buf = null;
      }
      continue;
    }
    if (t === '') { items.push({ kind: 'blank' }); continue; }
    if (/^\{.*\}$/.test(t)) { items.push({ kind: 'pragma', text: t }); continue; }
    if (t.startsWith('//')) { items.push({ kind: 'comment', text: t }); continue; }
    if (t.startsWith('(*') ) { items.push({ kind: 'bcomment', text: t }); continue; }
    const m = mask(t);
    if (/^(VAR\w*|END_VAR|STRUCT|END_STRUCT|END_TYPE|TYPE\b|PROGRAM\b|FUNCTION_BLOCK\b|FUNCTION\b|METHOD\b|PROPERTY\b|INTERFACE\b)/.test(t)) { items.push({ kind: 'kw', text: t }); continue; }
    if (m.code.includes(';')) {
      const semi = m.code.lastIndexOf(';');
      items.push({ kind: 'stmt', text: t.slice(0, semi + 1), comment: t.slice(semi + 1).trim() });
    } else if (m.code.includes(':')) {
      buf = { text: t };
    } else items.push({ kind: 'line', text: t });
  }
  if (buf) items.push({ kind: 'line', text: buf.text });
  return items;
}

function inlineCommentText(c) {
  if (!c) return '';
  let t = c.trim();
  if (t.startsWith('//')) t = t.slice(2);
  else if (t.startsWith('(*')) t = t.replace(/^\(\*+/, '').replace(/\*+\)$/, '');
  return t.trim();
}

function renderBlock(kw, entries) {
  const vars = entries.filter(e => e.v);
  const nCol = vars.length ? Math.ceil((Math.max(...vars.map(e => e.name.length)) + 1) / 4) * 4 : 4;
  const typeTxt = e => ': ' + e.v.typ + (e.v.init ? ' := ' + e.v.init : '') + ';';
  const tCol = vars.length ? Math.ceil((Math.max(...vars.map(e => typeTxt(e).length)) + 1) / 4) * 4 : 4;
  const out = [kw, '\t'];
  for (const e of entries) {
    if (e.blank) { if (out[out.length - 1] !== '\t') out.push('\t'); continue; }
    if (e.raw != null) { out.push('\t' + e.raw); continue; }
    const nm = e.name + (e.v.at ? ' ' + e.v.at : '');
    out.push('\t' + nm + tabsTo(nm.length, Math.max(nCol, nm.length + 1)) + typeTxt(e) + tabsTo(typeTxt(e).length, tCol) + '// ' + e.comment);
  }
  if (out[out.length - 1] !== '\t') out.push('\t');
  out.push('END_VAR');
  return out;
}

// Turn the entries list of a VAR / STRUCT section into normalized entries.
function sectionEntries(items, nameWords) {
  const ents = [];
  for (const it of items) {
    if (it.kind === 'blank') { if (ents.length && !ents[ents.length - 1].blank) ents.push({ blank: true }); continue; }
    if (it.kind === 'comment') { const t = commentText(it.text); if (t) ents.push({ raw: '// ' + fixComment(t) }); continue; }
    if (it.kind === 'bcomment') { const t = inlineCommentText(it.text); if (t) ents.push({ raw: '// ' + fixComment(t) }); continue; }
    if (it.kind === 'pragma') { ents.push({ raw: it.text }); continue; }
    if (it.kind === 'stmt') {
      const v = parseVar(it.text);
      if (!v) { ents.push({ raw: it.text + (it.comment ? '\t' + it.comment : '') }); continue; }
      let c = inlineCommentText(it.comment);
      for (const n of v.names) {
        const cc = c ? fixComment(c) : nameWords(n);
        ents.push({ v, name: n, comment: cc });
      }
      continue;
    }
    ents.push({ raw: it.text });
  }
  while (ents.length && ents[0].blank) ents.shift();
  while (ents.length && ents[ents.length - 1].blank) ents.pop();
  return ents;
}

// nameWords: comment from a variable name, dropping scope / type prefix
function varWords(name) {
  let n = name.replace(/^(io|i|o|l|g|c)_/, '');
  const m = n.match(/^([a-z]+)([A-Z0-9].*)$/);
  if (m && isAlias(m[1])) n = m[2];
  return words(n);
}

function formatDecl(decl, o) {
  const body = stripHeader(decl.replace(/\r/g, '')).replace(/^ {4}|(?<=\n) {4}/g, '\t');
  const lines = body.split('\n').map(l => l.replace(/^((?:\t| {4})*) {1,3}(?=\S)/, '$1').replace(/ {4}/g, '\t'));
  const items = declItems(lines);
  const out = [];
  const lead = []; // pragmas/comments before keyword
  let i = 0;
  // leading part up to first keyword line
  while (i < items.length && items[i].kind !== 'kw') {
    const it = items[i++];
    if (it.kind === 'pragma') lead.push(it.text);
    else if (it.kind === 'comment') { const t = commentText(it.text); if (t) lead.push('// ' + fixComment(t)); }
    else if (it.kind === 'bcomment' || it.kind === 'line') lead.push(it.text);
  }
  out.push(...lead);
  const blocks = [];
  let headLine = null;
  while (i < items.length) {
    const it = items[i];
    if (it.kind !== 'kw') {
      if (it.kind === 'blank') { i++; continue; }
      if (it.kind === 'pragma' || it.kind === 'comment' || it.kind === 'bcomment') { // between blocks
        blocks.push({ loose: it.kind === 'comment' ? '// ' + fixComment(commentText(it.text)) : it.text }); i++; continue; }
      blocks.push({ loose: it.text }); i++; continue;
    }
    const t = it.text;
    const vb = t.match(VAR_BLOCK);
    if (vb) {
      const sect = []; i++;
      while (i < items.length && !(items[i].kind === 'kw' && /^END_VAR/.test(items[i].text))) sect.push(items[i++]);
      i++; // END_VAR
      const constant = /CONSTANT/.test(vb[3]);
      const ents = sectionEntries(sect, varWords);
      blocks.push({ kw: (vb[1] + vb[3]).replace(/\s+/g, ' '), ents, block: vb[1], constant });
      continue;
    }
    if (/^TYPE\b/.test(t)) {
      // DUT: struct or enum / alias
      const rest = [];
      i++;
      while (i < items.length && !(items[i].kind === 'kw' && /^END_TYPE/.test(items[i].text))) rest.push(items[i++]);
      i++;
      const si = rest.findIndex(r => r.kind === 'kw' && /^STRUCT\b/.test(r.text));
      if (si >= 0) {
        const ei = rest.findIndex(r => r.kind === 'kw' && /^END_STRUCT/.test(r.text));
        const ents = sectionEntries(rest.slice(si + 1, ei), varWords);
        const lines2 = renderBlock(rest[si].text, ents); lines2[lines2.length - 1] = 'END_STRUCT';
        headLine = t.replace(/\s*:\s*$/, ' :');
        blocks.push({ rawLines: [...lines2, 'END_TYPE'] });
      } else {
        // enum / alias: keep body, re-indent members by one tab
        headLine = t;
        const rl = [];
        for (const r of rest) {
          if (r.kind === 'blank') continue;
          let tx = r.kind === 'comment' ? '// ' + fixComment(commentText(r.text)) : r.text + (r.comment ? '\t' + r.comment : '');
          if (/^[()]/.test(tx) || /^\)/.test(tx)) rl.push(tx); else rl.push('\t' + tx);
        }
        blocks.push({ rawLines: [...rl, 'END_TYPE'], enumBody: true });
      }
      continue;
    }
    if (/^(PROGRAM|FUNCTION_BLOCK|FUNCTION|METHOD|PROPERTY|INTERFACE)\b/.test(t)) { headLine = t.replace(/\s+/g, ' '); i++; continue; }
    blocks.push({ loose: t }); i++;
  }
  // render
  const parts = [];
  if (headLine && !blocks.some(b => b.enumBody)) parts.push(headLine);
  const rendered = [];
  for (const b of blocks) {
    if (b.loose != null) { rendered.push([b.loose]); continue; }
    if (b.rawLines) {
      if (b.enumBody) rendered.push([headLine, ...b.rawLines]);
      else rendered.push([headLine, ...b.rawLines]);
      continue;
    }
    if (!b.ents.length && o.dropEmpty !== false) continue;
    rendered.push(renderBlock(b.kw, b.ents.length ? b.ents : []));
  }
  let txt = out.length ? out.join('\n') + '\n' : '';
  const isType = blocks.some(b => b.rawLines);
  if (isType) txt += rendered.map(r => r.join('\n')).join('\n\n') + '\n';
  else txt += (parts.length ? parts.join('\n') + '\n\n' : '') + rendered.map(r => r.join('\n')).join('\n\n') + '\n';
  return txt.replace(/\n{3,}/g, '\n\n');
}

// ------------------------------------------------------------------ implementation
const OPEN_END = /(\bTHEN|\bDO|\bOF|^ELSE|^REPEAT)$/;
const CLOSER = /^(ELSIF\b|ELSE\b|END_IF\b|END_FOR\b|END_WHILE\b|END_CASE\b|END_REPEAT\b|UNTIL\b)/;
const LABEL = /^([\w#.\-]+(\s*,\s*[\w#.\-]+)*(\s*\.\.\s*[\w#.\-]+)?)\s*:(?!=)/;

// split one physical line (code + optional trailing comment) into several where a block keyword has code after/before it
function splitLine(line, inCase) {
  const m = mask(line);
  const code = m.code;
  // positions to split at (index in line)
  const cuts = new Set();
  let re = /\b(THEN|DO|OF|ELSE|REPEAT)\b/g, x;
  while ((x = re.exec(code))) {
    const after = code.slice(x.index + x[0].length);
    if (/\S/.test(after.replace(/\u0001/g, ''))) cuts.add(x.index + x[0].length);
  }
  re = /\b(ELSIF|ELSE|END_IF|END_FOR|END_WHILE|END_CASE|END_REPEAT|UNTIL)\b/g;
  while ((x = re.exec(code))) {
    const before = code.slice(0, x.index);
    if (/\S/.test(before.replace(/\u0001/g, ''))) cuts.add(x.index);
  }
  if (inCase) {
    const lm = code.match(/^\s*([\w#.\-]+(\s*,\s*[\w#.\-]+)*(\s*\.\.\s*[\w#.\-]+)?)\s*:(?!=)/);
    if (lm && !/^\s*(IF|ELSIF|FOR|WHILE|CASE|REPEAT|RETURN|EXIT)\b/.test(lm[1])) {
      const after = code.slice(lm[0].length);
      if (/\S/.test(after.replace(/\u0001/g, ''))) cuts.add(lm[0].length);
    }
  }
  if (!cuts.size) return [line];
  // do not cut inside a trailing comment
  const commentStart = m.spans.length ? m.spans[0][0] : line.length;
  const pos = [...cuts].filter(c => c < commentStart && /\S/.test(code.slice(c, commentStart).replace(/\u0001/g, ''))).sort((a, b) => a - b);
  if (!pos.length) return [line];
  const res = []; let prev = 0;
  for (const p of pos) { res.push(line.slice(prev, p)); prev = p; }
  res.push(line.slice(prev));
  return res.map(s => s.trim()).filter(Boolean);
}

function fixBoolCmp(code) {
  let c = code;
  c = c.replace(/([\w.\[\]^]+)\s*=\s*TRUE\b/g, (a, v, off, s) => /[:<>]$/.test(s.slice(0, off).replace(/\s+$/, '')) ? a : v);
  c = c.replace(/([\w.\[\]^]+)\s*<>\s*FALSE\b/g, '$1');
  c = c.replace(/([\w.\[\]^]+)\s*=\s*FALSE\b/g, (a, v, off, s) => /[:<>]$/.test(s.slice(0, off).replace(/\s+$/, '')) ? a : 'NOT ' + v);
  c = c.replace(/([\w.\[\]^]+)\s*<>\s*TRUE\b/g, 'NOT $1');
  c = c.replace(/\(\s*(NOT\s+)?([\w.\[\]^]+)\s*\)(?=\s*THEN)/g, (a, n, v) => (n || '') + v);
  return c;
}

function formatImpl(impl, o) {
  let text = stripHeader(impl.replace(/\r/g, ''));
  text = text.split('\n').map(l => l.replace(/\s+$/, '').replace(/^((?:\t| {4})*) {1,3}(?=\S)/, '$1').replace(/^( {4}|\t)+/, s => '\t'.repeat(s.replace(/ {4}/g, '\t').length))).join('\n');
  // 1. collect logical lines: code lines (with trailing comment), comment lines, block comments
  const m = mask(text);
  const src = text.split('\n');
  let off = 0; const lineStart = src.map(l => { const s = off; off += l.length + 1; return s; });
  const items = [];
  for (let li = 0; li < src.length; li++) {
    const l = src[li]; const t = l.trim();
    if (!t) { items.push({ k: 'blank' }); continue; }
    const st = lineStart[li] + l.indexOf(t[0]);
    const span = m.spans.find(sp => sp[0] === st && sp[2] === 'block');
    if (span && t.startsWith('(*')) {
      // whole block comment starting here (maybe multi-line); only if nothing but whitespace follows the end
      const endLine = src.findIndex((_, k) => k >= li && lineStart[k] + src[k].length >= span[1] - 1);
      const tail = text.slice(span[1], lineStart[endLine] + src[endLine].length).trim();
      if (!tail) {
        const content = text.slice(span[0] + 2, span[1] - 2);
        items.push({ k: 'bc', content, single: endLine === li });
        li = endLine; continue;
      }
    }
    if (t.startsWith('//')) { items.push({ k: 'c', text: t }); continue; }
    // code with optional trailing comment
    const lm = mask(t);
    const sp = lm.spans.find(s => s[2] === 'line' || s[2] === 'block');
    let code = t, cmt = '';
    if (sp && sp[1] === t.length) { code = t.slice(0, sp[0]).trim(); cmt = inlineCommentText(t.slice(sp[0])); }
    items.push({ k: 'code', code, cmt });
  }
  // 2. normalize comments; convert runs of code-like // lines into (* *) blocks
  const it2 = [];
  for (let i = 0; i < items.length; i++) {
    const it = items[i];
    if (it.k === 'c') {
      const run = [];
      let j = i;
      while (j < items.length && items[j].k === 'c' && looksLikeCode(commentText(items[j].text))) run.push(items[j++]);
      if (run.length) { it2.push({ k: 'bc', content: '\n' + run.map(r => r.text.replace(/^\/\/\s?/, '')).join('\n') + '\n', code: true }); i = j - 1; continue; }
      const t = commentText(it.text);
      if (t) it2.push({ k: 'c', text: '// ' + fixComment(t) });
      continue;
    }
    if (it.k === 'bc') {
      const lines = it.content.split('\n');
      const real = lines.filter(x => x.trim());
      if (real.length <= 1 && !real.some(x => looksLikeCode(x))) {
        const t = commentText((real[0] || '').trim().replace(/^\*+|\*+$/g, ''));
        if (t) it2.push({ k: 'c', text: '// ' + fixComment(t) });
        continue;
      }
      const isCode = real.some(x => looksLikeCode(x));
      it2.push({ k: 'bc', content: it.content, code: isCode });
      continue;
    }
    if (it.k === 'code' && it.cmt) it.cmt = fixComment(commentText(it.cmt));
    it2.push(it);
  }
  // 3. split code lines at block keywords; fix boolean comparisons
  const it3 = []; let caseDepth = 0;
  for (const it of it2) {
    if (it.k !== 'code') { it3.push(it); continue; }
    const parts = splitLine(it.code, caseDepth > 0);
    parts.forEach((p, idx) => {
      const pc = fixBoolCmp(p).replace(/^(IF|ELSIF|WHILE|CASE|FOR)[ 	]+/, '$1 ');
      it3.push({ k: 'code', code: pc, cmt: idx === parts.length - 1 ? it.cmt : '' });
      const mk = mask(pc).code;
      if (/^CASE\b/.test(mk)) caseDepth++;
      if (/^END_CASE\b/.test(mk)) caseDepth = Math.max(0, caseDepth - 1);
    });
  }
  // 4. indentation
  const stack = []; // {type, depth, inElse}
  let depth = 0; let cont = false; let contDepth = 0;
  for (const it of it3) {
    if (it.k !== 'code') continue;
    const c = mask(it.code).code.trim();
    const top = stack[stack.length - 1];
    if (cont) { // continuation of a multi-line statement / condition
      it.ind = contDepth + 1; it.cont = true;
      if (/(\bTHEN|\bDO|\bOF)$/.test(c)) { cont = false; depth = contDepth + 1; if (top && top.pending) { top.pending = false; } }
      else if (/;$/.test(c)) cont = false;
      continue;
    }
    if (/^(END_IF|END_FOR|END_WHILE|END_CASE|END_REPEAT)\b/.test(c)) {
      const s = stack.pop(); const d = s ? s.depth : 0; it.ind = d; it.closer = true; depth = d; continue;
    }
    if (/^(ELSIF|ELSE)\b/.test(c) && top) {
      it.ind = top.depth; it.closer = true;
      if (top.type === 'CASE') top.inElse = true;
      if (/^ELSIF/.test(c) && !/\bTHEN$/.test(c)) { cont = true; contDepth = top.depth; }
      depth = top.depth + 1; it.opener = true; continue;
    }
    if (/^UNTIL\b/.test(c) && top) { it.ind = top.depth; it.closer = true; depth = top.depth + 1; continue; }
    if (top && top.type === 'CASE' && !top.inElse && LABEL.test(c) && !/^(IF|FOR|WHILE|CASE|REPEAT)\b/.test(c)) {
      it.ind = top.depth + 1; it.closer = true; it.opener = true; it.label = true; depth = top.depth + 2; continue;
    }
    it.ind = depth;
    const kw = (c.match(/^(IF|FOR|WHILE|CASE|REPEAT)\b/) || [])[1];
    if (kw) {
      stack.push({ type: kw, depth });
      it.opener = true;
      if (kw === 'REPEAT') { depth = depth + 1; continue; }
      if (!/(\bTHEN|\bDO|\bOF)$/.test(c)) { cont = true; contDepth = depth; }
      depth = depth + (kw === 'CASE' ? 1 : 1);
      if (kw === 'CASE') depth = depth; // labels handled above
      continue;
    }
    if (!/;$/.test(c) && !/^\w+\s*:$/.test(c)) { cont = true; contDepth = depth; }
  }
  // 5. comments take the indent of the next code line (body depth if next is END_*)
  for (let i = 0; i < it3.length; i++) {
    const it = it3[i];
    if (it.k === 'code' || it.k === 'blank') continue;
    let j = i + 1; while (j < it3.length && it3[j].k !== 'code') j++;
    const nx = it3[j];
    if (!nx) { let p = i - 1; while (p >= 0 && it3[p].k !== 'code') p--; it.ind = p >= 0 ? (it3[p].opener ? it3[p].ind + 1 : it3[p].ind) : 0; continue; }
    it.ind = nx.closer && !nx.opener ? nx.ind + 1 : nx.ind;
    it.beforeCloser = nx.closer && nx.opener && j === i + 1;
  }
  // 6. a single // comment right before ELSIF / ELSE / CASE label -> trailing comment on that line
  const it4 = [];
  for (let i = 0; i < it3.length; i++) {
    const it = it3[i];
    if (it.k === 'c' && it.beforeCloser && !it3[i + 1].cmt) { it3[i + 1].cmt = it.text.replace(/^\/\/\s*/, ''); continue; }
    it4.push(it);
  }
  // 7. render with blank lines around block bodies
  const out = [];
  const isBlank = l => /^\s*$/.test(l);
  const push = l => { if (isBlank(l) && (out.length === 0 || isBlank(out[out.length - 1]))) { if (out.length && l.length > out[out.length - 1].length) out[out.length - 1] = l; return; } out.push(l); };
  const T = n => '\t'.repeat(Math.max(0, n));
  let lastCodeOpener = null;
  for (let i = 0; i < it4.length; i++) {
    const it = it4[i];
    if (it.k === 'blank') { push('__BLANK__'); continue; }
    if (it.k === 'c') { push(T(it.ind) + it.text); continue; }
    if (it.k === 'bc') {
      const d = it.ind || 0;
      const lines = it.content.replace(/^\s*\n/, '').replace(/\n\s*$/, '').split('\n');
      const minInd = Math.min(...lines.filter(x => x.trim()).map(x => (x.match(/^\t*/) || [''])[0].length));
      push(T(d) + '(*');
      for (const x of lines) {
        if (!x.trim()) { push(T(d + 1) + '__KEEP__'); continue; }
        const rel = (x.match(/^\t*/) || [''])[0].length - (isFinite(minInd) ? minInd : 0);
        const tx = x.trim();
        push(T(d + 1 + Math.max(0, rel)) + (it.code ? tx : fixComment(tx)));
      }
      push(T(d) + '*)');
      continue;
    }
    // code
    if (it.closer && !it.cont) {
      const prevCode = (() => { for (let k = out.length - 1; k >= 0; k--) if (!isBlank(out[k]) && out[k] !== '__BLANK__') return out[k]; return ''; })();
      if (!(it.label && /\bOF\s*(\/\/.*)?$/.test(prevCode.trim()))) push(T(it.ind + 1) + '');
    }
    push(T(it.ind) + it.code + (it.cmt ? '\t// ' + it.cmt : ''));
    if (it.label) push(T(it.ind + 1) + '');
    else if (it.opener && !it.cont && OPEN_END.test(mask(it.code).code.trim().replace(/\u0001+$/, '').trim())) push(T(it.ind + 1) + '');
    if (it.cont && /(\bTHEN|\bDO|\bOF)$/.test(mask(it.code).code.trim())) push(T(it.ind) + '');
  }
  // resolve markers: __BLANK__ -> blank with indent of next non-blank line; __KEEP__ -> blank inside (* *)
  const fin = [];
  for (let i = 0; i < out.length; i++) {
    let l = out[i];
    if (l.endsWith('__KEEP__')) { fin.push(l.replace('__KEEP__', '')); continue; }
    if (l === '__BLANK__' || isBlank(l)) {
      let j = i + 1; while (j < out.length && (out[j] === '__BLANK__' || isBlank(out[j]))) j++;
      const nxt = out[j] || '';
      let ind = (nxt.match(/^\t*/) || [''])[0].length;
      // before a closer keyword the blank belongs to the body
      if (/^\t*(ELSIF|ELSE|END_\w+|UNTIL)\b/.test(nxt)) ind += 1;
      const maxBlank = isBlank(l) && l !== '__BLANK__' ? l : null;
      if (fin.length && isBlank(fin[fin.length - 1])) { if (maxBlank && maxBlank.length > fin[fin.length - 1].length) fin[fin.length - 1] = maxBlank; continue; }
      fin.push(maxBlank != null ? maxBlank : T(ind));
      continue;
    }
    fin.push(l);
  }
  while (fin.length && isBlank(fin[0])) fin.shift();
  while (fin.length && isBlank(fin[fin.length - 1])) fin.pop();
  return '\n' + fin.join('\n') + '\n';
}

module.exports = { titleCase, words, varWords, newVarName, newObjName, typePrefix, baseName, scopeOf, header, formatDecl, formatImpl, mask, parseVar, VAR_BLOCK, declItems, stripHeader, fixComment, commentText };
