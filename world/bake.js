// node bake.js <look.json> <folder>: writes the cave's rock as pictures, awake and asleep, and the colours as GLSL.
const fs = require('fs'), { W, H, FIRE, relief } = require('./rock.js');
const [lookFile, out] = process.argv.slice(2), look = JSON.parse(fs.readFileSync(lookFile, 'utf8'));

// A number as two bytes; world.glsl has the way back.
const two = share => { const v = Math.round(Math.max(0, Math.min(1, share)) * 65535); return [v >> 8, v & 255]; };
const light = v => two(v / 4), height = v => two((v + 16) / 64);
const ppm = (name, w, h, at) => {
  const bytes = Buffer.alloc(w * h * 3);
  for (let i = 0; i < w * h; i++) bytes.set(at(i), i * 3);
  fs.writeFileSync(`${out}/${name}.ppm`, Buffer.concat([Buffer.from(`P6 ${w} ${h} 255\n`), bytes]));
};

for (const [name, sleeping] of [['awake', false], ['asleep', true]]) {
  const { z, MW, MH, A, B } = relief(sleeping);
  ppm(`heights-${name}`, MW, MH, i => [...height(z[i]), 0]);
  // Six blocks of W x H, one under the other: a number in red and green, a small whole number in blue.
  ppm(`rock-${name}`, W, H * 6, i => {
    const k = i % (W * H) * 4;
    return [
      () => [...light(A[k]), B[k]],          // answer to the fire, kind
      () => [...light(A[k + 1]), B[k + 1]],  // crystal light, letter
      () => [...light(A[k + 2]), 0],         // its own faint colour
      () => [...light(B[k + 3]), 0],         // crystal light nearby
      () => [...height(A[k + 3]), 0],        // height
      () => [...height(B[k + 2]), 0]         // extra: depth of water, side of a crystal, letter on the far wall
    ][Math.floor(i / (W * H))]();
  });
}

const { you } = relief(false), num = v => v.toFixed(4);
const vec = hex => `vec3(${[1, 3, 5].map(i => num(parseInt(hex.slice(i, i + 2), 16) / 255))})`;
const ramp = (name, list) => `const vec3 ${name}[${list.length}] = vec3[${list.length}](${list.map(vec)});\n`;
fs.writeFileSync(`${out}/palette.glsl`, ['ember', 'cool', 'teal', 'blue'].map(n => ramp(n.toUpperCase(), look.cave[n])).join('')
  + `const vec3 GROUND = ${vec(look.colours.ground)}, WHITE = ${vec(look.cave.white)};\n`
  + `const vec2 FIRE = vec2(${num(FIRE[0] + .5)}, ${num(FIRE[1])}), YOU_AT = vec2(${num(you[0] + .5)}, ${num(you[1] * 2 + 1)});\n`);
