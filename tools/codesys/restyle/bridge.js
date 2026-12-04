// Minimal MCP stdio client exposing the codesys tool over local HTTP (127.0.0.1:BRIDGE_PORT, default 8765).
// env: CODESYS_MCP_CLI, CODESYS_EXE, CODESYS_PROFILE, CODESYS_WORKSPACE, BRIDGE_PORT
const { spawn } = require('child_process');
const http = require('http');

const cli = process.env.CODESYS_MCP_CLI || 'C:\\Tools\\codesys-mcp\\node_modules\\@codesys\\mcp-toolkit\\dist\\cli.js';
const child = spawn(process.execPath, [cli,
  '--codesys-path', process.env.CODESYS_EXE || 'C:\\Program Files\\CODESYS 3.5.21.0\\CODESYS\\Common\\CODESYS.exe',
  '--codesys-profile', process.env.CODESYS_PROFILE || 'CODESYS V3.5 SP21',
  '--workspace', process.env.CODESYS_WORKSPACE || 'C:\\Repos',
  '--show-window', '--no-autosave', '--no-autostart', '--no-viewer', '--no-shared'],
  { env: { ...process.env, __COMPAT_LAYER: 'RunAsInvoker' }, stdio: ['pipe', 'pipe', 'inherit'] });

let nextId = 1; const pending = new Map(); let buf = '';
child.stdout.on('data', d => {
  buf += d.toString('utf8');
  let i;
  while ((i = buf.indexOf('\n')) >= 0) {
    const line = buf.slice(0, i).trim(); buf = buf.slice(i + 1);
    if (!line) continue;
    let msg; try { msg = JSON.parse(line); } catch { console.log('non-json:', line); continue; }
    if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); }
  }
});
child.on('exit', c => { console.log('toolkit exited', c); process.exit(1); });

function rpc(method, params) {
  return new Promise(res => {
    const id = nextId++; pending.set(id, res);
    child.stdin.write(JSON.stringify({ jsonrpc: '2.0', id, method, params }) + '\n');
  });
}

(async () => {
  const init = await rpc('initialize', { protocolVersion: '2025-03-26', capabilities: {}, clientInfo: { name: 'bridge', version: '1' } });
  console.log('init', JSON.stringify(init.result && init.result.serverInfo));
  child.stdin.write(JSON.stringify({ jsonrpc: '2.0', method: 'notifications/initialized' }) + '\n');
  http.createServer((req, res) => {
    let body = '';
    req.on('data', c => body += c);
    req.on('end', async () => {
      try {
        const { action, args } = JSON.parse(body);
        const r = await rpc('tools/call', { name: 'codesys', arguments: args ? { action, args } : { action } });
        const out = r.error ? 'ERROR ' + JSON.stringify(r.error)
          : (r.result.content || []).map(c => c.type === 'text' ? c.text : `[${c.type}]`).join('\n');
        // save images if any
        (r.result && r.result.content || []).forEach((c, k) => {
          if (c.type === 'image') require('fs').writeFileSync(__dirname + `\\shot_${Date.now()}_${k}.png`, Buffer.from(c.data, 'base64'));
        });
        res.end(out);
      } catch (e) { res.end('BRIDGE ERROR ' + e.message); }
    });
  }).listen(+(process.env.BRIDGE_PORT || 8765), '127.0.0.1', () => console.log('listening', process.env.BRIDGE_PORT || 8765));
})();
