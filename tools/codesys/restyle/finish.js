// Second formatting pass on an implementation that fmt.formatImpl already laid out:
// typed literals, CASE ELSE, TAB alignment of multi-line conditions and call parameters,
// "// --- Section ---" headers. Pure text; the type lookup comes from types.js.
'use strict';

const TAB = 4;
const T = n => '\t'.repeat(Math.max(0, n));
const isBlank = l => /^\s*$/.test(l);
const indentOf = l => (l.match(/^\t*/) || [''])[0].length;
const vcol = s => { let c = 0; for (const ch of s) c = ch === '\t' ? (Math.floor(c / TAB) + 1) * TAB : c + 1; return c; };
const tabsTo = (s, col) => { let out = s; while (vcol(out) < col) out += '\t'; return out; };
const nextStop = c => (Math.floor(c / TAB) + 1) * TAB;

// code part of a line: strings masked (same length), comment cut off
function codeOf(line) {
  const m = line.replace(/'[^']*'|"[^"]*"/g, s => s[0] + '\u0001'.repeat(s.length - 2) + s[s.length - 1]);
  const i = m.indexOf('//');
  return i >= 0 ? m.slice(0, i) : m;
}
function commentOf(line) {
  const c = codeOf(line);
  return line.slice(c.length);
}
// indexes of lines inside multi-line (* *) blocks
function blockCommentLines(lines) {
  const skip = new Set(); let inside = false;
  lines.forEach((l, i) => {
    const s = l.trim();
    if (inside) { skip.add(i); if (s.includes('*)')) inside = false; }
    else if (s.startsWith('(*') && !s.includes('*)')) { skip.add(i); inside = true; }
  });
  return skip;
}

// ------------------------------------------------------------------ typed literals
const OP_BEFORE = /(<=|>=|<>|<|>|(?<![:<>])=|\+|-|\*|\/|\bMOD|\bTO|\bBY|^\s*FOR\s+[\w.]+\s*:=)\s*$/;
const OP_AFTER = /^\s*(<=|>=|<>|<|>|=(?!>)|\+|-|\*|\/|\bMOD\b)/;
const INT_TYPES = ['SINT', 'USINT', 'INT', 'UINT', 'DINT', 'UDINT', 'LINT', 'ULINT', 'BYTE', 'WORD', 'DWORD', 'LWORD'];
const REAL_TYPES = ['REAL', 'LREAL'];

function sameLen(s, ch) { return ch.repeat(s.length); }

// operand (variable path or call) that ends at position e (exclusive) in s
function operandLeft(s, e) {
  let i = e; while (i > 0 && /\s/.test(s[i - 1])) i--;
  const end = i;
  if (s[i - 1] === ')') { // call result: NAME( ... )
    let d = 0, k = i - 1;
    for (; k >= 0; k--) { if (s[k] === ')') d++; else if (s[k] === '(') { d--; if (d === 0) break; } }
    const m = s.slice(0, k).match(/([A-Za-z_][\w.]*)\s*$/);
    return m ? { call: m[1] } : null;
  }
  let k = i;
  while (k > 0 && /[\w.\]\[^]/.test(s[k - 1])) {
    if (s[k - 1] === ']') { let d = 0; for (k = k - 1; k >= 0; k--) { if (s[k] === ']') d++; else if (s[k] === '[') { d--; if (d === 0) break; } } continue; }
    k--;
  }
  const tok = s.slice(k, end);
  return /^[A-Za-z_]/.test(tok) ? { path: tok } : null;
}
function operandRight(s, b) {
  let i = b; while (i < s.length && /\s/.test(s[i])) i++;
  const m = s.slice(i).match(/^(NOT\s+)?([A-Za-z_][\w.]*(\[[^\]]*\])?(\.[\w]+(\[[^\]]*\])?)*)(\s*\()?/);
  if (!m || /^(AND|OR|XOR|THEN|DO|OF|TO|BY|MOD|NOT|ELSE|END_\w+)$/.test(m[2])) return null;
  return m[6] ? { call: m[2] } : { path: m[2] };
}

const SIGNED = { USINT: 'SINT', UINT: 'INT', UDINT: 'DINT', ULINT: 'LINT', BYTE: 'SINT', WORD: 'INT', DWORD: 'DINT', LWORD: 'LINT' };
function literalFor(n, typ) {
  if (INT_TYPES.includes(typ)) return (n.startsWith('-') && SIGNED[typ] ? SIGNED[typ] : typ) + '#' + n;
  if (REAL_TYPES.includes(typ)) return typ + '#' + n + (n.includes('.') ? '' : '.0');
  if (typ === 'TIME' && !n.includes('.')) return 'DINT#' + n;      // TIME * / DINT
  if (typ === 'LTIME' && !n.includes('.')) return 'LINT#' + n;
  return null;
}

function typeLiterals(lines, ctx, log) {
  const skip = blockCommentLines(lines);
  return lines.map((line, li) => {
    if (skip.has(li)) return line;
    let code = codeOf(line);
    if (!/\d/.test(code)) return line;
    const rest = line.slice(code.length);
    // mask array indexes and literals that already carry a type / base
    let mk = code.replace(/\[[^\]]*\]/g, s => '[' + sameLen(s.slice(2), 'X') + ']');
    mk = mk.replace(/\b\w*#[\w.]+/g, s => sameLen(s, 'L'));
    const target = (code.match(/^\s*([A-Za-z_][\w.\[\]]*)\s*:=/) || [])[1];
    const forVar = (code.match(/^\s*FOR\s+([\w.]+)\s*:=/) || [])[1];
    const reps = [];
    const re = /(?<![\w#.])(\d+(?:\.\d+)?)(?![\w#.])/g; let x;
    while ((x = re.exec(mk))) {
      const before = mk.slice(0, x.index), after = mk.slice(x.index + x[0].length);
      if (!(OP_BEFORE.test(before) || OP_AFTER.test(after))) continue;
      // unary minus: "-1" after ":=", "(", "," or an operator
      let start = x.index, num = x[1];
      const um = before.match(/(^|:=|\(|,|<=|>=|<>|<|>|=|\*|\/|\bMOD|\bTO|\bBY)\s*-\s*$/);
      if (um) { start = before.lastIndexOf('-'); num = '-' + num; }
      // type: the operand across the operator, else the assignment target / loop variable
      const cands = [];
      const l = operandLeft(code, start); const r = operandRight(code, x.index + x[0].length);
      const bOp = before.slice(0, um ? start : x.index).match(/(<=|>=|<>|<|>|=|\+|-|\*|\/|\bMOD)\s*$/);
      if (bOp) { const lo = operandLeft(code, (um ? start : x.index) - bOp[0].length); if (lo) cands.push(lo); }
      const aOp = after.match(/^\s*(<=|>=|<>|<|>|=|\+|-|\*|\/|\bMOD\b)/);
      if (aOp) { const ro = operandRight(code, x.index + x[0].length + aOp[0].length); if (ro) cands.push(ro); }
      if (forVar && /\b(TO|BY)\s*-?\s*$|:=\s*-?\s*$/.test(before)) cands.unshift({ path: forVar });
      if (target) cands.push({ path: target });
      if (forVar) cands.push({ path: forVar });
      void l; void r;
      // last resort: any numeric variable in the same line
      for (const id of code.replace(/'[^']*'/g, '').match(/(?<![\w#.])[A-Za-z_][\w.]*(?![\w(])/g) || []) cands.push({ path: id });
      for (const cm of code.matchAll(/([A-Za-z_][\w.]*)\s*\(/g)) cands.push({ call: cm[1] });
      let typ = null;
      for (const c of cands) { typ = c.call ? ctx.callType(c.call) : ctx.pathType(c.path); if (typ && (INT_TYPES.includes(typ) || REAL_TYPES.includes(typ) || /^L?TIME$/.test(typ))) break; typ = null; }
      const lit = typ && literalFor(num, typ);
      if (!lit) { log && log('untyped ' + num + ' in: ' + line.trim()); continue; }
      reps.push({ s: start, e: x.index + x[0].length, lit });
    }
    for (const r of reps.reverse()) code = code.slice(0, r.s) + r.lit + code.slice(r.e);
    // time literals with upper case units
    code = code.replace(/\b(L?TIME|T|LT)#([0-9A-Za-z_.]+)/g, (a, p, v) => p + '#' + v.toUpperCase());
    return code + rest;
  });
}

// ------------------------------------------------------------------ CASE ELSE
const LABEL_RE = /^([\w#.\-]+(?:\s*,\s*[\w#.\-]+)*(?:\s*\.\.\s*[\w#.\-]+)?)\s*:(?!=)/;
const stripType = v => v.replace(/^\w+#/, '');

function caseElse(lines, allText) {
  const skip = blockCommentLines(lines);
  const stack = []; const ins = [];
  lines.forEach((line, i) => {
    if (skip.has(i)) return;
    const s = codeOf(line).trim();
    let m;
    if ((m = s.match(/^CASE\s+(.+?)\s+OF$/))) stack.push({ k: 'CASE', i, sel: m[1].replace(/^\((.*)\)$/, '$1').trim(), d: indentOf(line), els: false });
    else if (/^IF\b/.test(s)) stack.push({ k: 'IF' });
    else if (/^(FOR|WHILE)\b/.test(s) || s === 'REPEAT') stack.push({ k: 'LOOP' });
    else if (s === 'ELSE' && stack.length) stack[stack.length - 1].els = true;
    else if (/^END_(IF|CASE|FOR|WHILE|REPEAT)\b/.test(s) && stack.length) {
      const top = stack.pop();
      if (top.k === 'CASE' && !top.els) ins.push({ at: i, top });
    }
  });
  for (const { at, top } of ins.reverse()) {
    const d = top.d;
    const labels = [];
    for (let k = top.i + 1; k < at; k++) {
      if (indentOf(lines[k]) !== d + 1) continue;
      const lm = codeOf(lines[k]).trim().match(LABEL_RE);
      if (lm) lm[1].split(/\s*,\s*/).forEach(v => labels.push(stripType(v.split('..')[0].trim())));
    }
    let body = ['// No Action for Other Values'];
    const sel = top.sel;
    if (/^[A-Za-z_][\w.]*$/.test(sel) && labels.length) {
      const esc = sel.replace(/\./g, '\\.');
      const asg = [...allText.matchAll(new RegExp('(?<![\\w.])' + esc + '\\s*:=\\s*([^;]+);', 'g'))].map(a => a[1].trim());
      const known = asg.length && asg.every(v => labels.includes(stripType(v)) || /^[A-Za-z_][\w.]*$/.test(v) && !/^-?\d/.test(v) && !labels.includes(v) && !/[+\-*/]/.test(v) && !/^\w+\.\w+$/.test(v) && v !== sel ? (labels.includes(stripType(v)) || /^[A-Za-z_]\w*$/.test(v)) : labels.includes(stripType(v)));
      if (known) body = [sel + ' := ' + labels[0] + ';\t// Unknown State: Back to ' + labels[0]];
    }
    const block = [T(d) + 'ELSE', T(d + 1), ...body.map(b => T(d + 1) + b), T(d + 1)];
    // the line before END_CASE is the blank that closes the last label body
    lines.splice(at, 0, ...block);
  }
  return lines;
}

// ------------------------------------------------------------------ alignment
const COND_OPEN = /^(\t*)(IF|ELSIF|WHILE)\s+/;
const COND_END = /\b(THEN|DO)\s*$/;
const LINE_OP = /\s*\b(AND_THEN|OR_ELSE|AND|OR|XOR|THEN|DO)\s*$/;
const LEAD_OP = /^\s*(AND_THEN|OR_ELSE|AND|OR|XOR)\b\s*/;
const CALL_OPEN = /^\t*(?:[\w.\[\]^]+\s*:=\s*)?[A-Za-z_][\w.\[\]]*\($/;
const PARAM = /^(\t+)(\w+)\s*(:=|=>)\s*/;

function alignConditions(lines) {
  const skip = blockCommentLines(lines);
  for (let i = 0; i < lines.length; i++) {
    if (skip.has(i)) continue;
    const c0 = codeOf(lines[i]);
    const m = c0.match(COND_OPEN);
    if (!m || COND_END.test(c0.trim())) continue;
    let j = i + 1;
    while (j < lines.length && j - i < 40 && !COND_END.test(codeOf(lines[j]).trim())) j++;
    if (j >= lines.length) continue;
    const d = m[1].length, kw = m[2];
    const opCol = vcol(T(d) + kw + '\t');
    const contInd = Math.round(opCol / TAB);
    // collect operand texts and trailing comments; move leading AND/OR to the previous line end
    const segs = [];
    for (let k = i; k <= j; k++) {
      let code = codeOf(lines[k]).trim(); const cm = commentOf(lines[k]).trim();
      if (k === i) code = code.replace(/^(IF|ELSIF|WHILE)\s+/, '');
      const lead = code.match(LEAD_OP);
      if (lead && segs.length) { segs[segs.length - 1].op = segs[segs.length - 1].op || lead[1]; code = code.slice(lead[0].length); }
      if (!code && !cm) continue;
      const tail = code.match(LINE_OP);
      let op = null;
      if (tail) { op = tail[1]; code = code.slice(0, code.length - tail[0].length).trimEnd(); }
      if (!code && op && segs.length && !segs[segs.length - 1].op) { segs[segs.length - 1].op = op; if (cm) segs[segs.length - 1].cm = cm; continue; }
      segs.push({ code, op, cm });
    }
    const first = T(d) + kw + '\t';
    const texts = segs.map((s, n) => (n === 0 ? first : T(contInd)) + s.code);
    const col = Math.max(...texts.map((t, n) => segs[n].op ? nextStop(vcol(t)) : 0));
    const out = texts.map((t, n) => {
      const s = segs[n];
      let l = s.op ? tabsTo(t + '\t', col) + s.op : t;
      if (s.op && vcol(t) >= col) l = t + '\t' + s.op;
      return l + (s.cm ? '\t' + s.cm : '');
    });
    lines.splice(i, j - i + 1, ...out);
    i += out.length - 1;
  }
  return lines;
}

function alignCalls(lines) {
  const skip = blockCommentLines(lines);
  for (let i = 0; i < lines.length; i++) {
    if (skip.has(i) || !CALL_OPEN.test(codeOf(lines[i]).trimEnd())) continue;
    const params = [];
    let j = i + 1;
    for (; j < lines.length && j - i < 60; j++) {
      const c = codeOf(lines[j]);
      if (PARAM.test(c)) params.push(j);
      if (c.trimEnd().endsWith(');')) break;
    }
    if (!params.length) continue;
    const col = Math.max(...params.map(k => { const m = lines[k].match(PARAM); return nextStop(vcol(m[1] + m[2])); }));
    for (const k of params) {
      const m = lines[k].match(PARAM);
      lines[k] = tabsTo(m[1] + m[2] + '\t', col) + m[3] + ' ' + lines[k].slice(m[0].length);
    }
    i = j;
  }
  return lines;
}

// ------------------------------------------------------------------ sections
const SEC = /^(\t*)\/\/ --- (.+) ---$/;
function sections(lines, defaultName) {
  const skip = blockCommentLines(lines);
  // standalone top-level comment between blank lines -> section header
  for (let i = 0; i < lines.length; i++) {
    if (skip.has(i)) continue;
    const l = lines[i];
    if (!/^\/\/ /.test(l) || SEC.test(l) || /^\/\/\s*-{2,}/.test(l)) continue;
    const prevBlank = i === 0 || lines.slice(0, i).every(isBlank) || isBlank(lines[i - 1]);
    const nextBlank = i + 1 < lines.length && isBlank(lines[i + 1]);
    if (prevBlank && nextBlank) lines[i] = '// --- ' + l.slice(3).trim() + ' ---';
  }
  // a header right after another header (nothing between) is a step comment above the code
  for (let i = 0, prev = -1; i < lines.length; i++) {
    if (isBlank(lines[i])) continue;
    const m = lines[i].match(/^\/\/ --- (.+) ---$/);
    if (m && prev >= 0 && /^\/\/ --- .+ ---$/.test(lines[prev])) {
      lines[i] = '// ' + m[1];
      while (i + 1 < lines.length && isBlank(lines[i + 1])) lines.splice(i + 1, 1);
    }
    prev = i;
  }
  // first content line must be a header
  let first = lines.findIndex((l, i) => !isBlank(l));
  if (first < 0) return lines;
  if (!SEC.test(lines[first])) {
    if (/^\/\/ /.test(lines[first]) && !/^\/\/\s*-{2,}/.test(lines[first])) lines[first] = '// --- ' + lines[first].slice(3).trim() + ' ---';
    else lines.splice(first, 0, '// --- ' + defaultName + ' ---', '');
  }
  // blank lines around top-level headers
  const out = [];
  for (let i = 0; i < lines.length; i++) {
    const l = lines[i];
    if (/^\/\/ --- .+ ---$/.test(l)) {
      while (out.length && isBlank(out[out.length - 1])) out.pop();
      if (out.length) out.push('', '', '');
      out.push(l, '');
      while (i + 1 < lines.length && isBlank(lines[i + 1])) i++;
      continue;
    }
    out.push(l);
  }
  return out;
}

// impl: text from fmt.formatImpl ('\n' + lines + '\n'); ctx: { pathType, callType, kind }
function finish(impl, ctx, log) {
  let lines = impl.replace(/^\n/, '').replace(/\n$/, '').split('\n');
  lines = typeLiterals(lines, ctx, log);
  lines = caseElse(lines, lines.join('\n'));
  lines = alignConditions(lines);
  lines = alignCalls(lines);
  if (['program', 'function_block', 'function', 'method', 'action'].includes(ctx.kind)) lines = sections(lines, 'Main Logic');
  while (lines.length && isBlank(lines[0])) lines.shift();
  while (lines.length && isBlank(lines[lines.length - 1])) lines.pop();
  return '\n' + lines.join('\n') + '\n';
}

module.exports = { finish, typeLiterals, caseElse, alignConditions, alignCalls, sections, codeOf };
