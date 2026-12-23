import assert from 'node:assert/strict';
import { readFileSync, readdirSync } from 'node:fs';
import { Script } from 'node:vm';

const read = path => readFileSync(path, 'utf8').replaceAll('\r\n','\n');
const index = read('dist/index.html');
for (const file of readdirSync('shaders').filter(f => f.endsWith('.glsl'))) {
  const name = file.slice(0,-5);
  const target = 'play-' + name + '.html';
  assert(index.includes('href="' + target + '"'), file + ' missing from gallery');
  const html = read('dist/' + target);
  const source = read('shaders/' + file);
  assert.match(source, /void\s+mainImage\s*\(/);
  assert(html.includes(source), file + ' differs from original');
  assert(!html.includes('new EventSource('), 'Live reload in offline output');
  const script = html.match(/<script>([\s\S]*?)<\/script>/);
  assert(script, 'Missing player script');
  new Script(script[1], {filename:target});
  console.log('OK', target);
}
