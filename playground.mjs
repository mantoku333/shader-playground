import { createServer } from 'node:http';
import { existsSync, mkdirSync, readdirSync, readFileSync, watch, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

process.chdir(fileURLToPath(new URL('.', import.meta.url)));
const read = path => readFileSync(path, 'utf8');
const live = !process.argv.includes('--build');
const reload = '<script>new EventSource("/changes").onmessage=()=>location.reload()</script>';

function pages() {
  const files = new Map();
  const cards = [];
  const names = readdirSync('shaders').filter(f => /^[a-z0-9][a-z0-9_-]*\.glsl$/.test(f));
  for (const file of names.sort().reverse()) {
    const name = file.slice(0, -5);
    const title = name.replaceAll('-', ' ').replace(/\b[a-z]/g, c => c.toUpperCase());
    const source = read('shaders/' + file);
    const custom = 'viewer/' + name + '.html';
    const template = read(existsSync(custom) ? custom : 'viewer/default.html');
    const page = template.replaceAll('__TITLE__', title)
      .replace('__SOURCE__', () => source.replace(/<\/script/gi, '<\\/script'));
    const target = 'play-' + name + '.html';
    files.set(target, page);
    const png = 'previews/' + name + '.png';
    let cover = '<span>GLSL</span>';
    if (existsSync(png)) {
      cover = '<img alt="" src="' + png + '">';
      files.set(png, readFileSync(png));
    }
    cards.push('<a href="' + target + '">' + cover + '<strong>' + title + ' ↗</strong></a>');
  }
  files.set('index.html', read('viewer/index.html').replace('__CARDS__',cards.join('\n')));
  return files;
}

if (!live) {
  mkdirSync('dist/previews', {recursive:true});
  for (const [name, data] of pages()) writeFileSync('dist/' + name, data);
  console.log('Open dist/index.html');
} else {
  const port = Number(process.env.PORT || 5173);
  const clients = new Set();
  let files = pages();
  let timer;
  for (const dir of ['shaders','viewer','previews']) {
    watch(dir, () => {
      clearTimeout(timer);
      timer = setTimeout(() => {
        try {
          files = pages();
          for (const c of clients) c.write('data: reload\n\n');
        } catch (e) { console.error(e.message); }
      }, 120);
    });
  }
  createServer((req, res) => {
    res.setHeader('Cache-Control', 'no-store');
    if (req.url === '/changes') {
      res.writeHead(200, {'Content-Type':'text/event-stream'});
      res.write(': ready\n\n');
      clients.add(res);
      res.on('close', () => clients.delete(res));
      return;
    }
    const file = req.url === '/' ? 'index.html' : req.url.slice(1);
    if (!files.has(file)) return res.writeHead(404).end();
    if (file.endsWith('.png')) return res.writeHead(200, {'Content-Type':'image/png'}).end(files.get(file));
    res.writeHead(200, {'Content-Type':'text/html; charset=utf-8'});
    res.end(files.get(file).replace('</html>', reload + '</html>'));
  }).listen(port,'127.0.0.1',()=>console.log('http://127.0.0.1:' + port));
}
