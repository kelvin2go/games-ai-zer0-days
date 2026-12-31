// PROTOTYPE - NOT FOR PRODUCTION
const { readFileSync } = require('node:fs');
const http = require('node:http');
const path = require('node:path');

const root = path.resolve(__dirname, '..');
const files = new Map([
  ['/', ['index.html', 'text/html']],
  ['/game.js', ['game.js', 'text/javascript']],
  ['/config.js', ['config.js', 'text/javascript']],
  ['/call.wav', ['call.wav', 'audio/wav']],
]);
const server = http.createServer((req, res) => {
  const file = files.get(req.url);
  if (!file) return res.writeHead(404).end();
  const [name, type] = file;
  const data = readFileSync(path.join(root, name));
  const headers = { 'Content-Type': type, 'Accept-Ranges': 'bytes' };
  const range = /^bytes=(\d+)-(\d*)$/.exec(req.headers.range || '');
  if (range) {
    const start = Number(range[1]);
    const end = range[2] ? Math.min(Number(range[2]), data.length - 1) : data.length - 1;
    if (start > end) return res.writeHead(416, { 'Content-Range': `bytes */${data.length}` }).end();
    return res.writeHead(206, {
      ...headers,
      'Content-Length': end - start + 1,
      'Content-Range': `bytes ${start}-${end}/${data.length}`,
    }).end(data.subarray(start, end + 1));
  }
  return res.writeHead(200, { ...headers, 'Content-Length': data.length }).end(data);
});

module.exports = server;

if (require.main === module) {
  server.listen(Number(process.env.PORT ?? 8000), '127.0.0.1', () => {
    console.log(`AI Crisis Desk: http://127.0.0.1:${server.address().port}/`);
  });
}
