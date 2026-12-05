// Restyle one CODESYS project through bridge.js (see README.md).
// usage: node restyle.js <project.project> "<Project label>" [plan|apply]
// env:   RESTYLE_DATE=YYYY-MM-DD (header date, default today), RESTYLE_HOLDER (copyright holder)
'use strict';
const fs = require('fs'); const http = require('http'); const path = require('path');
const F = require('./fmt'); const { finish } = require('./finish'); const { buildTypes } = require('./types'); const { parseObjects } = require('./parse');

const call = (action, args) => new Promise(res => {
  const req = http.request({ host: '127.0.0.1', port: +(process.env.BRIDGE_PORT || 8765), method: 'POST', timeout: 1800000 }, r => {
    let s = ''; r.setEncoding('utf8'); r.on('data', c => s += c); r.on('end', () => res(s)); });
  req.on('error', e => res('ERR ' + e.message));
  req.end(JSON.stringify(args ? { action, args } : { action }));
});
const DATE = process.env.RESTYLE_DATE || new Date().toISOString().slice(0, 10);
const HOLDER = process.env.RESTYLE_HOLDER || 'IGNI Code';
const [, , PROJ, LABEL, MODE = 'plan'] = process.argv;
const KEY = path.basename(PROJ, '.project');
const LOG = path.join(__dirname, 'runs', KEY + '.log');
fs.mkdirSync(path.join(__dirname, 'runs'), { recursive: true });
const log = (...a) => { const s = a.join(' '); console.log(s); fs.appendFileSync(LOG, s + '\n'); };
const report = { project: KEY, skippedObj: [], skippedVar: [], renamedObj: [], renamedVar: 0, notes: [] };

const ST_KINDS = ['program', 'function_block', 'function', 'method', 'action', 'gvl', 'dut', 'property', 'property_get', 'property_set', 'interface', 'persistent_vars'];

async function readAll() {
  const tree = await call('get_project_tree');
  const lines = tree.split('\n').slice(1);
  const nodes = []; const stack = [];
  for (const line of lines) {
    const m = line.match(/^(\s*)(.+?)\s+\[([\w:]+)\](\s+\[non-ST\])?/); if (!m) continue;
    const depth = m[1].length / 2; stack.length = depth; stack[depth] = m[2];
    const [kind, sub] = m[3].split(':');
    nodes.push({ path: stack.slice(0, depth + 1).join('/'), name: m[2], kind, sub, nonST: !!m[4], depth });
  }
  const paths = nodes.filter(n => ST_KINDS.includes(n.kind) || /^(get|set)$/i.test(n.name)).map(n => n.path);
  const txt = await call('read_objects', { paths });
  const objs = parseObjects(txt);
  for (const o of objs) { const n = nodes.find(x => x.path === o.path); if (n) { o.sub = n.sub; o.nonST = n.nonST; o.name = n.name; } else o.name = o.path.split('/').pop(); }
  return { nodes, objs };
}

const wordRe = w => new RegExp('(?<![\\w.])' + w + '\\b', 'gi');
function replaceWord(s, oldN, newN, qualifiedOnly) {
  if (s == null) return s;
  const m = F.mask(s).code; // do not touch comments / strings
  const re = qualifiedOnly ? new RegExp('(?<![\\w.])' + oldN + '(?=\\s*\\.)', 'gi') : new RegExp('(?<![\\w])' + oldN + '\\b', 'gi');
  let out = '', last = 0, x;
  while ((x = re.exec(m))) { out += s.slice(last, x.index) + newN; last = x.index + x[0].length; }
  return out + s.slice(last);
}

function parseTasks(t) {
  return t.split('\n').map(l => l.match(/^(\S[^:]*): .*?; calls (.*)$/)).filter(Boolean).map(m => ({ name: m[1], calls: m[2].split(/,\s*/) }));
}

function briefFor(o, parentName) {
  const n = o.name;
  const w = F.words(n.replace(/^(PRG|FB|FN|GVL|ST|EN|I)_/, ''));
  switch (o.kind === 'dut' ? o.sub : o.kind) {
    case 'program': return n === 'PRG_Main' ? 'Main Program' : w + ' Program';
    case 'function_block': return w + ' Function Block';
    case 'function': return w + ' Function';
    case 'gvl': return /Global|Variables/.test(w) || w === 'GVL' ? 'Global Variables' : w + ' Global Variables';
    case 'struct': return w + ' Structure';
    case 'enum': return w + ' Enumeration';
    case 'interface': return w + ' Interface';
    case 'method': return w + ' Method Of ' + parentName;
    case 'action': return w.replace(/ Action$/, '') + ' Action Of ' + parentName;
    case 'property': return w + ' Property Of ' + parentName;
    default: return w + ' Accessor Of ' + parentName;
  }
}

async function dryEach(renames, kind) {
  const ok = [], bad = [];
  for (let i = 0; i < renames.length; i += 10) {
    const chunk = renames.slice(i, i + 10);
    const r = await call('batch', { calls: chunk.map(x => ({ action: 'rename_symbol', args: { dry_run: true, ...x } })), continueOnError: true });
    const parts = r.split(/^\[\d+\/\d+\] rename_symbol:?.*$/m).slice(1);
    chunk.forEach((x, k) => {
      const p = parts[k] || 'MISSING';
      const nc = (p.match(/Would not change[^\n]*/) || [''])[0];
      const ncReal = nc.replace(/CallTask__\w+ \(no location\),?\s*/g, '').replace(/Would not change \(do these by hand\):\s*\.?$/, '');
      const err = /ERROR|error|Error|stops|can't|cannot|not found|No variable/.test(p) && !/Would rename/.test(p);
      if (/Would rename/.test(p) && !ncReal.trim()) ok.push(x);
      else bad.push({ ...x, why: (err ? p.trim().split('\n')[0] : ncReal).slice(0, 200) });
    });
  }
  return { ok, bad };
}

(async () => {
  log('==== ' + new Date().toISOString() + ' ' + PROJ + ' mode=' + MODE);
  await call('close_project', { discardChanges: true });
  log(await call('open_project', { path: PROJ, discardChanges: true }));
  const base = await call('compile');
  log('BASELINE ' + (base.match(/Build: .*/) || [base.slice(0, 300)])[0]);
  if (!/Build: 0 error/.test(base)) log(base);
  let { nodes, objs } = await readAll();
  const tasksTxt = await call('list_tasks');
  const tasks = parseTasks(tasksTxt);
  const graphText = objs.filter(o => o.graphical).map(o => o.rawImpl || '').join('\n');

  // ---------- 0. drop empty named arguments in calls ("Set_Unit:= ," / "Q=> )"): they do nothing,
  // but cross-reference renames can't see them and the build would fail after a rename
  {
    let n = 0;
    for (const o of objs) {
      if (o.impl == null || o.graphical) continue;
      const ni = dropEmptyArgs(o.impl);
      if (ni !== o.impl) { n++; if (MODE !== 'plan') await call('write_object', { path: o.path, implementation: ni, skipHeaderCheck: true }); o.impl = ni; }
    }
    if (n) { const c0 = await call('compile'); log('empty call arguments dropped in ' + n + ' object(s): ' + (c0.match(/Build: .*/) || [''])[0]); }
  }
  // ---------- 1. POU renames (program / FB / function / interface) through cross references
  const mainTask = tasks.find(t => /main/i.test(t.name)) || tasks[0];
  const pouRen = [];
  for (const o of objs) {
    if (!['program', 'function_block', 'function', 'interface'].includes(o.kind)) continue;
    if (/^PRG_HMI_/.test(o.name)) { report.skippedObj.push(o.name + ' (generated by hmi_export_codesys, the visualization binds it)'); continue; }
    let nn = F.newObjName(o.name, o.kind);
    if (o.kind === 'program' && mainTask && mainTask.calls.includes(o.name) && /^(PLC_PRG|MainProgram|Main|Main_Program|MainPrg|PRG_Main)$/i.test(o.name)) nn = 'PRG_Main';
    if (nn !== o.name && !objs.some(x => x.name === nn)) pouRen.push({ kind: 'pou', owner: o.path, newName: nn, old: o.name });
  }
  // DUT renames (cross references can't do types): plain text
  const dutRen = [];
  for (const n of nodes.filter(n => n.kind === 'dut' || n.kind === 'gvl')) {
    const k = n.kind === 'gvl' ? 'gvl' : n.sub;
    const nn = F.newObjName(n.name, k);
    if (nn === n.name || nodes.some(x => x.name === nn)) continue;
    if (wordRe(n.name).test(graphText)) { report.skippedObj.push(n.name + ' -> ' + nn + ' (used in a graphical body)'); continue; }
    dutRen.push({ path: n.path, old: n.name, newName: nn, gvl: n.kind === 'gvl' });
  }
  const pd = await dryEach(pouRen.map(({ old, ...x }) => x), 'pou');
  const pouOk = pouRen.filter(x => pd.ok.some(y => y.owner === x.owner));
  // a POU nothing refers to (not called by a task or other code) can simply be renamed as an object
  for (const b of pd.bad.filter(b => /No references/.test(b.why))) {
    const x = pouRen.find(y => y.owner === b.owner);
    if (MODE !== 'plan') { const r = await call('rename_object', { path: x.owner, newName: x.newName }); log('rename_object ' + x.old + ': ' + r.split('\n')[0]); }
    report.renamedObj.push(x.old + ' -> ' + x.newName);
  }
  pd.bad = pd.bad.filter(b => !/No references/.test(b.why));
  pd.bad.forEach(b => report.skippedObj.push(pouRen.find(x => x.owner === b.owner).old + ' -> ' + b.newName + ' (' + b.why + ')'));
  log('POU renames ok: ' + pouOk.map(x => x.old + '->' + x.newName).join(', '));
  log('DUT/GVL renames: ' + dutRen.map(x => x.old + '->' + x.newName).join(', '));
  log('Skipped objects: ' + report.skippedObj.join(' | '));
  if (MODE === 'plan') { await planVars(); return; }

  if (pouOk.length) {
    const r = await call('rename_symbol', { renames: pouOk.map(({ old, ...x }) => x) });
    log('rename pous: ' + r.split('\n').slice(0, 4).join(' / '));
    if (/ERROR|undid|undone/i.test(r) && !/Renamed/i.test(r)) log(r);
    // fix task calls (order kept)
    for (const t of tasks) {
      const ren = t.calls.map(c => { const p = pouOk.find(x => x.old === c); return p ? p.newName : c; });
      if (ren.join() === t.calls.join()) continue;
      const own = t.calls.filter(c => !c.includes('.'));
      const r2 = await call('configure_task', { name: t.name, remove_calls: own });
      let r3 = await call('configure_task', { name: t.name, add_calls: ren.filter(c => !c.includes('.')) });
      if (!/^Updated/.test(r3)) { log('TASK FIX FAILED, restoring: ' + r3); r3 = await call('configure_task', { name: t.name, add_calls: own }); }
      log('task ' + t.name + ': ' + r2.split('\n')[0] + ' / ' + r3.split('\n')[0]);
    }
    report.renamedObj.push(...pouOk.map(x => x.old + ' -> ' + x.newName));
  }
  for (const d of dutRen) {
    ({ nodes, objs } = await readAll());
    const writes = [];
    for (const o of objs) {
      const nd = replaceWord(o.decl, d.old, d.newName, d.gvl), ni = o.graphical ? o.impl : replaceWord(o.impl, d.old, d.newName, d.gvl);
      if (nd !== o.decl || ni !== o.impl) writes.push({ o, nd, ni });
    }
    const wr = async (o, decl, impl, p) => {
      const args = { path: p, skipHeaderCheck: true };
      if (decl != null) args.declaration = decl;
      if (impl != null && !o.graphical) args.implementation = impl;
      return call('write_object', args);
    };
    await call('rename_object', { path: d.path, newName: d.newName });
    const np = p => p === d.path ? d.path.replace(/[^/]+$/, d.newName) : p;
    for (const w of writes) await wr(w.o, w.nd, w.ni, np(w.o.path));
    const cc = await call('compile');
    if (/Build: 0 error/.test(cc)) { report.renamedObj.push(d.old + ' -> ' + d.newName); log('renamed ' + d.old + ' -> ' + d.newName); continue; }
    // undo
    await call('rename_object', { path: np(d.path), newName: d.old });
    for (const w of writes) await wr(w.o, w.o.decl, w.o.impl, w.o.path);
    report.skippedObj.push(d.old + ' -> ' + d.newName + ' (build errors, e.g. visualization: ' + ((cc.split(/\r?\n/).find(l => /error/i.test(l) && !/^Build:/.test(l)) || '').trim().slice(0, 150)) + ')');
    log('UNDO ' + d.old + ': ' + cc.slice(0, 600));
  }
  let c1 = await call('compile');
  log('AFTER OBJECT RENAMES ' + (c1.match(/Build: .*/) || [''])[0]);
  if (!/Build: 0 error/.test(c1)) { log(c1); log('STOP'); return; }

  // ---------- 2. variable renames
  ({ nodes, objs } = await readAll());
  const vr = planVarRenames(objs);
  log('variable renames planned: ' + vr.length);
  const vd = await dryEach(vr.map(({ old, ...x }) => x), 'variable');
  vd.bad.forEach(b => report.skippedVar.push(b.owner + '.' + b.name + ' -> ' + b.newName + ' (' + b.why + ')'));
  log('variable renames ok: ' + vd.ok.length + ', skipped: ' + vd.bad.length);
  if (vd.ok.length) {
    let done = 0;
    for (let i = 0; i < vd.ok.length; i += 40) {
      const chunk = vd.ok.slice(i, i + 40);
      const r = await call('rename_symbol', { renames: chunk, check: true });
      if (/^Renamed/m.test(r) && !/undone/i.test(r)) { done += chunk.length; continue; }
      log('chunk undone, one by one: ' + r.split(/\r?\n/).slice(0, 3).join(' / '));
      for (const x of chunk) {
        const r1 = await call('rename_symbol', { ...x, check: true });
        if (/^Renamed/m.test(r1) && !/undone/i.test(r1)) done++;
        else report.skippedVar.push(x.owner + '.' + x.name + ' -> ' + x.newName + ' (' + r1.split(/\r?\n/).slice(0, 2).join(' ').slice(0, 160) + ')');
      }
    }
    log('variables renamed: ' + done);
    report.renamedVar = done;
  }
  c1 = await call('compile');
  log('AFTER VAR RENAMES ' + (c1.match(/Build: .*/) || [''])[0]);
  if (!/Build: 0 error/.test(c1)) { log(c1); log('STOP'); return; }

  // ---------- 3. format every ST object
  ({ nodes, objs } = await readAll());
  const types = buildTypes(objs);
  const calls = [];
  for (const o of objs) {
    const parent = o.path.split('/').slice(-2, -1)[0] || '';
    // keep a Brief written earlier; only objects without a header get a generated one
    const oldBrief = ((o.decl || o.impl || '').match(/^\* Brief\s*:\s*(.+)$/m) || [])[1];
    const brief = oldBrief ? oldBrief.trim() : briefFor(o, parent);
    const hdr = F.header(o.name, LABEL, brief, DATE, HOLDER);
    const args = { path: o.path, skipHeaderCheck: true };
    if (o.decl != null && o.decl.trim() !== '' ) args.declaration = hdr + F.formatDecl(o.decl, o);
    else if (o.decl != null && o.kind !== 'action') args.declaration = hdr;
    if (o.impl != null && !o.graphical) {
      const parentObj = objs.find(x => x.path === o.path.split('/').slice(0, -1).join('/'));
      const fi = finish(F.formatImpl(o.impl, o), types.ctxFor(o, parentObj), m => log('  ' + o.path + ': ' + m));
      args.implementation = (o.kind === 'action' || o.decl == null) ? hdr + fi.replace(/^\n/, '') : fi;
    }
    if (args.declaration || args.implementation) calls.push({ action: 'write_object', args });
  }
  fs.writeFileSync(path.join(__dirname, 'runs', KEY + '.writes.json'), JSON.stringify(calls, null, 1));
  for (let i = 0; i < calls.length; i += 40) {
    const r = await call('batch', { calls: calls.slice(i, i + 40), continueOnError: true });
    const errs = r.split('\n').filter(l => /error|fail|refus/i.test(l));
    if (errs.length) log('write batch: ' + errs.join(' | ').slice(0, 2000));
  }
  c1 = await call('compile');
  log('AFTER FORMAT ' + (c1.match(/Build: .*/) || [''])[0]);
  if (!/Build: 0 error\(s\), 0 warning/.test(c1)) { log(c1); log('NOT SAVED'); fs.writeFileSync(path.join(__dirname, 'runs', KEY + '.report.json'), JSON.stringify(report, null, 1)); return; }
  log(await call('save_project'));
  fs.writeFileSync(path.join(__dirname, 'runs', KEY + '.report.json'), JSON.stringify(report, null, 1));
  log('DONE ' + KEY);

  async function planVars() {
    const vr = planVarRenames(objs);
    log('variable renames planned: ' + vr.length);
    for (const v of vr) log('  ' + v.owner + ': ' + v.name + ' -> ' + v.newName);
  }
})();

function planVarRenames(objs) {
  const kinds = {};
  for (const o of objs) {
    if (o.kind === 'dut') kinds[o.name] = o.sub;
    else if (o.kind === 'function_block') kinds[o.name] = 'fb';
    else if (o.kind === 'interface') kinds[o.name] = 'interface';
  }
  const allNames = new Set(objs.map(o => o.name.toLowerCase()));
  const out = [];
  for (const o of objs) {
    if (o.decl == null) continue;
    const ownerKind = o.kind === 'dut' ? (o.sub === 'struct' ? 'struct' : null) : (/^(property_get|property_set)$/.test(o.kind) || /^(get|set)$/i.test(o.name)) ? 'method' : o.kind;
    if (!ownerKind) continue;
    if (o.kind === 'interface') continue;
    const items = F.declItems(F.stripHeader(o.decl).split('\n'));
    let block = null, constant = false;
    if (ownerKind === 'struct') block = 'STRUCT';
    const vars = [];
    for (const it of items) {
      if (it.kind === 'kw') {
        const vb = it.text.match(F.VAR_BLOCK);
        if (vb) { block = vb[1]; constant = /CONSTANT/.test(vb[3]); continue; }
        if (/^END_VAR/.test(it.text)) { block = ownerKind === 'struct' ? 'STRUCT' : null; continue; }
        continue;
      }
      if (it.kind !== 'stmt' || !block) continue;
      const v = F.parseVar(it.text); if (!v) continue;
      for (const n of v.names) vars.push({ name: n, typ: v.typ, block, constant });
    }
    const existing = new Set(vars.map(v => v.name.toLowerCase()));
    const taken = new Set();
    for (const v of vars) {
      if (ownerKind === 'function' && v.name.toLowerCase() === o.name.toLowerCase()) continue;
      const nn = F.newVarName(v.name, v.typ, v.block === 'STRUCT' ? 'VAR' : v.block, v.constant, ownerKind, kinds);
      if (nn === v.name) continue;
      if ((existing.has(nn.toLowerCase()) && nn.toLowerCase() !== v.name.toLowerCase()) || taken.has(nn.toLowerCase()) || allNames.has(nn.toLowerCase())) continue;
      taken.add(nn.toLowerCase());
      out.push({ kind: 'variable', owner: o.path, name: v.name, newName: nn });
    }
  }
  return out;
}

function dropEmptyArgs(impl) {
  const m = F.mask(impl).code;
  // name := , | name => , | name := ) | name => )
  // an empty argument and the comma after it ("a:= , "), or, as the last argument, the comma before it (", a:= ")
  const re = /\b\w+[ \t]*(:=|=>)\s*,\s*|,\s*\b\w+[ \t]*(:=|=>)\s*(?=\))|(?<=\()\s*\b\w+[ \t]*(:=|=>)\s*(?=\))/g;
  let out = '', last = 0, x;
  while ((x = re.exec(m))) {
    out += impl.slice(last, x.index); last = x.index + x[0].length;
  }
  out += impl.slice(last);
  return out.replace(/\(\s*,\s*/g, '(');
}
