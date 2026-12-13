// Figuras nuevas de la version 2 del informe (SVG -> PNG)
// Uso: node figuras.js  (necesita @resvg/resvg-js)
const fs = require('fs');
const path = require('path');
const { Resvg } = require('@resvg/resvg-js');

const OUT = path.join(__dirname, '..', 'figuras');
const AZUL = '#2f6f8f', AZUL_OSC = '#1f4e66', FONDO = '#eef4f8', GRIS = '#555555';

const esc = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

// Parte un texto en lineas de como mucho n caracteres
function wrap(text, n) {
  const out = []; let cur = '';
  for (const w of text.split(' ')) {
    if ((cur + ' ' + w).trim().length > n && cur) { out.push(cur); cur = w; } else cur = (cur + ' ' + w).trim();
  }
  if (cur) out.push(cur);
  return out;
}

function txt(x, y, s, o = {}) {
  const a = [`x="${x}"`, `y="${y}"`, `font-family="${o.font || 'Arial'}"`, `font-size="${o.size || 14}"`,
    `fill="${o.fill || '#000'}"`, `text-anchor="${o.anchor || 'start'}"`];
  if (o.bold) a.push('font-weight="bold"');
  if (o.italic) a.push('font-style="italic"');
  return `<text ${a.join(' ')}>${esc(s)}</text>`;
}

function rect(x, y, w, h, fill, stroke, r = 6) {
  return `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" fill="${fill}"${stroke ? ` stroke="${stroke}" stroke-width="1.6"` : ''}/>`;
}

function arrow(x1, y1, x2, y2, o = {}) {
  const dash = o.dash ? ' stroke-dasharray="7 5"' : '';
  const c = o.color || '#333', w = o.width || 2, L = 8 + 3 * w, B = 3 + 1.6 * w;
  const d = Math.hypot(x2 - x1, y2 - y1), ux = (x2 - x1) / d, uy = (y2 - y1) / d;
  const bx = x2 - ux * L, by = y2 - uy * L;
  const p = [[x2, y2], [bx - uy * B, by + ux * B], [bx + uy * B, by - ux * B]].map((q) => q.map((v) => v.toFixed(1)).join(',')).join(' ');
  return `<line x1="${x1}" y1="${y1}" x2="${bx.toFixed(1)}" y2="${by.toFixed(1)}" stroke="${c}" stroke-width="${w}"${dash}/><polygon points="${p}" fill="${c}"/>`;
}
const line = (x1, y1, x2, y2, c = AZUL, w = 1.6) => `<line x1="${x1}" y1="${y1}" x2="${x2}" y2="${y2}" stroke="${c}" stroke-width="${w}"/>`;

// Caja con cabecera de color y lista de lineas
function caja(x, y, w, titulo, lineas, o = {}) {
  const hs = o.hsize || 16, ls = o.lsize || 14, lh = ls + 6;
  const tl = wrap(titulo, o.hchars || 40);
  const hh = tl.length * (hs + 4) + 14;
  const h = hh + lineas.length * lh + (lineas.length ? 12 : 0);
  let s = rect(x, y, w, h, FONDO, AZUL) + rect(x, y, w, hh, AZUL, null);
  if (lineas.length) s += `<rect x="${x}" y="${y + hh - 6}" width="${w}" height="6" fill="${AZUL}"/>`;
  tl.forEach((t, i) => { s += txt(x + w / 2, y + 8 + hs + i * (hs + 4), t, { size: hs, bold: true, fill: '#fff', anchor: 'middle' }); });
  lineas.forEach((t, i) => {
    const mono = t.startsWith('`');
    s += txt(x + 12, y + hh + 6 + (i + 1) * lh - 5, mono ? t.slice(1) : t, { size: mono ? ls - 1 : ls, font: mono ? 'Courier New' : 'Arial' });
  });
  return { svg: s, h };
}

function svgDoc(w, h, body) {
  return `<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">
<defs><marker id="punta" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#333"/></marker></defs>
<rect width="${w}" height="${h}" fill="#fff"/>
${body}
</svg>`;
}

function guardar(nombre, w, h, body) {
  const svg = svgDoc(w, h, body);
  fs.writeFileSync(path.join(OUT, nombre + '.svg'), svg);
  const png = new Resvg(svg, { fitTo: { mode: 'zoom', value: 2.5 }, font: { loadSystemFonts: true, defaultFontFamily: 'Arial' } }).render().asPng();
  fs.writeFileSync(path.join(OUT, nombre + '.png'), png);
  console.log(nombre, w, h);
}

// ---------- Figura: descomposicion del problema (vertical, para A4) ----------
function descomposicion() {
  const sub = [
    ['Obtención de datos', ['Datos personales y físicos', 'Movilidad y caídas', 'Enfermedades y gravedad', 'Material disponible']],
    ['Caracterización de la persona', ['Capacidad y tolerancia al esfuerzo', 'Riesgo de caídas y estabilidad', 'Riesgo clínico', 'Tolerancia al impacto', 'Fragilidad']],
    ['Valoración de la seguridad', ['Motivos de derivación', 'Programa o derivación']],
    ['Determinación de los parámetros', ['Fase', 'Días y duración', 'Rango de esfuerzo', 'Objetivos prioritarios', 'Estructura de la parte principal']],
    ['Selección de ejercicios', ['Descarte de los no aptos', 'Ordenación por idoneidad']],
    ['Construcción de las sesiones', ['Reparto de los días', 'Llenado de las fases', 'Dosificación de los ejercicios']],
    ['Presentación del resultado', ['Programa o derivación', 'Justificación', 'Avisos personales']],
  ];
  const W = 960, FS = 19, CH = 52;
  let s = '';
  s += rect(10, 10, W - 20, 54, AZUL_OSC, null);
  s += txt(W / 2, 45, 'Generar un programa semanal de ejercicio', { size: 22, bold: true, fill: '#fff', anchor: 'middle' });
  const xs = 34, bx = 60, bw = 300, cx = bx + bw + 40, cw = W - 10 - cx;
  let y = 90, ultimo = 0;
  sub.forEach(([t, hijos], i) => {
    const hl = wrap(hijos.join('  ·  '), CH);
    const tl = wrap(`${i + 1}. ${t}`, 26);
    const h = Math.max(tl.length * 25 + 20, hl.length * 25 + 20);
    s += rect(bx, y, bw, h, AZUL, null);
    tl.forEach((l, k) => { s += txt(bx + 14, y + h / 2 - (tl.length - 1) * 12.5 + 7 + k * 25, l, { size: FS + 1, bold: true, fill: '#fff' }); });
    s += rect(cx, y, cw, h, FONDO, AZUL, 4);
    hl.forEach((l, k) => { s += txt(cx + 14, y + h / 2 - (hl.length - 1) * 12.5 + 7 + k * 25, l, { size: FS }); });
    s += line(xs, y + h / 2, bx, y + h / 2) + line(bx + bw, y + h / 2, cx, y + h / 2, AZUL, 1.2);
    ultimo = y + h / 2;
    y += h + 14;
  });
  s += line(xs, 64, xs, ultimo);
  guardar('descomposicion', W, y, s);
}

// ---------- Figura: esquema de la clasificacion heuristica ----------
function clasificacion() {
  const W = 1340, O = { hsize: 23, lsize: 21 };
  const L = 30, R = 870, BW = 440;
  let s = '';
  const perfil = caja(L, 20, BW, 'Perfil abstracto', ['Franja de edad', 'Índice de masa corporal', 'Tolerancia al esfuerzo', 'Capacidad funcional', 'Riesgo de caídas', 'Riesgo clínico', 'Tolerancia al impacto', 'Fragilidad', 'Estabilidad'], O);
  const sol = caja(R, 20, BW, 'Solución abstracta', ['Opción: programa o derivación', 'Fase', 'Días completos y ligeros, minutos', 'Rango de esfuerzo e intensidad', 'Objetivos prioritarios', 'Orden y reparto de la parte principal', 'Variedad y revisión'], O);
  const yb = 20 + perfil.h + 150;
  const datos = caja(L, yb, BW, 'Datos de la persona', ['Edad, altura y peso', 'Nivel de actividad y esfuerzo percibido', 'Caídas y movilidad', 'Síntomas de alarma', 'Material disponible', 'Enfermedades y su gravedad'], O);
  const prog = caja(R, yb, BW, 'Programa semanal', ['Sesiones completas y ligeras', 'Calentamiento, parte principal', 'y estiramientos', 'Ejercicios con su duración,', 'series y repeticiones'], O);
  const yd = yb + 70;
  const der = caja(530, yd, 290, 'Derivación al médico', ['Motivos', 'Pautas mientras tanto'], O);
  s += perfil.svg + sol.svg + datos.svg + prog.svg + der.svg;
  // abstraccion (sube)
  const xa = L + 150;
  s += arrow(xa, yb - 4, xa, 20 + perfil.h + 4, { width: 3 });
  s += txt(xa + 16, yb - 80, 'Abstracción', { size: 23, bold: true });
  s += txt(xa + 16, yb - 52, 'Caracterización de la persona', { size: 20, italic: true, fill: GRIS });
  // asociacion (horizontal)
  const ya = 20 + perfil.h / 2;
  const xm = (L + BW + R) / 2;
  s += arrow(L + BW + 4, ya, R - 4, ya, { width: 3 });
  s += txt(xm, ya - 16, 'Asociación heurística', { size: 23, bold: true, anchor: 'middle' });
  s += txt(xm, ya + 32, 'Valoración de la seguridad', { size: 20, italic: true, fill: GRIS, anchor: 'middle' });
  s += txt(xm, ya + 58, 'Determinación de los parámetros', { size: 20, italic: true, fill: GRIS, anchor: 'middle' });
  // refinamiento (baja)
  const xr = R + BW - 80, ys = 20 + sol.h;
  s += arrow(xr, ys + 4, xr, yb - 4, { width: 3 });
  s += txt(xr - 14, ys + 46, 'Refinamiento', { size: 23, bold: true, anchor: 'end' });
  s += txt(xr - 14, ys + 74, 'Selección de ejercicios', { size: 20, italic: true, fill: GRIS, anchor: 'end' });
  s += txt(xr - 14, ys + 100, 'Construcción de las sesiones', { size: 20, italic: true, fill: GRIS, anchor: 'end' });
  // derivacion
  s += arrow(R + 30, ys + 4, 790, yd - 4, { dash: true });
  s += txt(700, yd - 46, 'si hay motivos', { size: 20, italic: true, fill: GRIS, anchor: 'middle' });
  s += txt(700, yd - 20, 'de derivación', { size: 20, italic: true, fill: GRIS, anchor: 'middle' });
  // pies
  const yp = yb + Math.max(datos.h, prog.h) + 40;
  s += txt(L + BW / 2, yp, 'Obtención de datos', { size: 20, italic: true, fill: GRIS, anchor: 'middle' });
  const xd = 675, xp = R + BW / 2;
  s += line(xd, yd + der.h + 4, xd, yp - 26, '#999', 1.2) + line(xp, yb + prog.h + 4, xp, yp - 26, '#999', 1.2) + line(xd, yp - 26, xp, yp - 26, '#999', 1.2);
  s += txt((xd + xp) / 2, yp, 'Presentación del resultado', { size: 20, italic: true, fill: GRIS, anchor: 'middle' });
  guardar('clasificacion-heuristica', W, yp + 18, s);
}

// ---------- Figura: modulos de CLIPS (vertical) ----------
function modulos() {
  const mods = [
    ['PREGUNTAS', 'Cuestionario', 'Persona, Padecimiento'],
    ['ABSTRACCION', 'Perfil de la persona', 'perfil'],
    ['ASOCIACION', 'Seguridad y parámetros', 'solucion, objetivo-prioritario, bloque-principal'],
    ['FILTRADO', 'Descarte de no aptos', 'candidato (valido, motivo)'],
    ['PUNTUACION', 'Ordenación de los aptos', 'candidato (puntuacion)'],
    ['MONTAJE', 'Construcción de las sesiones', 'Programa, Sesion, EjercicioPrescrito'],
    ['SALIDA', 'Presentación del resultado', 'texto por pantalla'],
  ];
  const W = 1000, bx = 190, bw = 230, h = 64, gap = 36, y0 = 60, dx = bx + bw + 30;
  let s = '';
  s += txt(10, 30, 'Etapa', { size: 18, bold: true, fill: GRIS });
  s += txt(bx + bw / 2, 30, 'Módulo', { size: 18, bold: true, fill: GRIS, anchor: 'middle' });
  s += txt(dx, 30, 'Tarea y estructuras que produce', { size: 18, bold: true, fill: GRIS });
  const Y = (i) => y0 + i * (h + gap);
  [[0, 0, 'Datos'], [1, 1, 'Abstracción'], [2, 2, 'Asociación'], [3, 5, 'Refinamiento'], [6, 6, 'Presentación']].forEach(([a, b, t]) => {
    const ya = Y(a) + 4, yb2 = Y(b) + h - 4;
    s += line(170, ya, 170, yb2, GRIS, 1.6) + line(170, ya, 178, ya, GRIS, 1.6) + line(170, yb2, 178, yb2, GRIS, 1.6);
    s += txt(160, (ya + yb2) / 2 + 7, t, { size: 20, bold: true, fill: GRIS, anchor: 'end' });
  });
  mods.forEach(([m, d, p], i) => {
    const y = Y(i);
    s += rect(bx, y, bw, h, AZUL, null);
    s += txt(bx + bw / 2, y + h / 2 + 8, m, { size: 21, bold: true, fill: '#fff', anchor: 'middle' });
    if (i < mods.length - 1) s += arrow(bx + bw / 2, y + h + 2, bx + bw / 2, y + h + gap - 2, { width: 2.5 });
    s += rect(dx, y, W - 10 - dx, h, FONDO, AZUL, 4);
    s += txt(dx + 14, y + 27, d, { size: 19 });
    s += txt(dx + 14, y + 52, p, { size: 17, font: 'Courier New' });
    s += line(bx + bw, y + h / 2, dx, y + h / 2, AZUL, 1.2);
  });
  guardar('modulos', W, Y(mods.length) - gap + 10, s);
}

descomposicion();
clasificacion();
modulos();
