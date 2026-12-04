// usage: node cs.js <json-file-or-inline-json>
const fs = require('fs'); const http = require('http');
let a = process.argv[2]; if (fs.existsSync(a)) a = fs.readFileSync(a, 'utf8');
const req = http.request({ host: '127.0.0.1', port: +(process.env.BRIDGE_PORT || 8765), method: 'POST', timeout: 600000 }, r => {
  let s = ''; r.setEncoding('utf8'); r.on('data', c => s += c); r.on('end', () => console.log(s));
});
req.on('error', e => console.log('ERR', e.message));
req.end(a);
