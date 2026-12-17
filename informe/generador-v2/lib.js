// Funciones auxiliares para construir el informe con docx-js
const fs = require('fs');
const {
  Paragraph, TextRun, HeadingLevel, Table, TableRow, TableCell, WidthType,
  BorderStyle, ShadingType, AlignmentType, ImageRun, PageBreak, UnderlineType,
} = require('docx');

const FONT = 'Arial';
const MONO = 'Courier New';
const W = 9070; // ancho util A4 con margenes de 2,5 cm (DXA)

// Mini-marcado en linea: **negrita**, *cursiva*, `codigo`, [[hueco]]
function runs(text, base = {}) {
  const out = [];
  const re = /(\*\*[^*]+\*\*|`[^`]+`|\[\[[^\]]+\]\]|\*[^*]+\*)/g;
  let last = 0, m;
  while ((m = re.exec(text)) !== null) {
    if (m.index > last) out.push(new TextRun({ text: text.slice(last, m.index), font: FONT, ...base }));
    const t = m[0];
    if (t.startsWith('**')) out.push(new TextRun({ text: t.slice(2, -2), bold: true, font: FONT, ...base }));
    else if (t.startsWith('`')) out.push(new TextRun({ text: t.slice(1, -1), font: MONO, ...base, size: base.size ? base.size - 2 : 20 }));
    else if (t.startsWith('[[')) out.push(hueco(t.slice(2, -2), base));
    else out.push(new TextRun({ text: t.slice(1, -1), italics: true, font: FONT, ...base }));
    last = m.index + t.length;
  }
  if (last < text.length) out.push(new TextRun({ text: text.slice(last), font: FONT, ...base }));
  return out;
}

// Hueco para completar: subrayado, resaltado en amarillo y entre corchetes
function hueco(text, base = {}) {
  return new TextRun({
    text: `[COMPLETAR: ${text}]`, font: FONT, ...base,
    underline: { type: UnderlineType.SINGLE }, highlight: 'yellow',
  });
}

const p = (text, opts = {}) => new Paragraph({
  children: runs(text, opts.run || {}),
  alignment: opts.align || AlignmentType.JUSTIFIED,
  spacing: { after: opts.after ?? 120, line: 276 },
  keepNext: opts.keepNext || false,
});

const h1 = (t, pageBreak = true) => new Paragraph({ heading: HeadingLevel.HEADING_1, children: [new TextRun({ text: t, font: FONT })], pageBreakBefore: pageBreak });
const h2 = (t) => new Paragraph({ heading: HeadingLevel.HEADING_2, children: [new TextRun({ text: t, font: FONT })] });
const h3 = (t) => new Paragraph({ heading: HeadingLevel.HEADING_3, children: [new TextRun({ text: t, font: FONT })] });

const bl = (items, level = 0) => items.map((t) => Array.isArray(t)
  ? bl(t, level + 1)
  : new Paragraph({ children: runs(t), numbering: { reference: 'vinetas', level }, spacing: { after: 60, line: 276 }, alignment: AlignmentType.LEFT })).flat();

const nl = (items) => items.map((t) => new Paragraph({ children: runs(t), numbering: { reference: 'numeros', level: 0 }, spacing: { after: 60, line: 276 } }));

const border = { style: BorderStyle.SINGLE, size: 4, color: '808080' };
const borders = { top: border, bottom: border, left: border, right: border };

// Tabla: cabecera + filas; widths en proporciones (se escalan al ancho util)
function tbl(head, rows, widths, opts = {}) {
  const total = widths.reduce((a, b) => a + b, 0);
  const cw = widths.map((w) => Math.floor((w / total) * W));
  cw[cw.length - 1] += W - cw.reduce((a, b) => a + b, 0);
  const size = opts.size || 18;
  const cell = (t, i, isHead) => new TableCell({
    width: { size: cw[i], type: WidthType.DXA },
    borders,
    shading: isHead ? { fill: 'D9D9D9', type: ShadingType.CLEAR, color: 'auto' } : undefined,
    margins: { top: 50, bottom: 50, left: 90, right: 90 },
    children: String(t).split('\n').map((line) => new Paragraph({
      children: runs(line, { size, bold: isHead || undefined }),
      spacing: { after: 0 },
    })),
  });
  return [new Table({
    width: { size: W, type: WidthType.DXA },
    columnWidths: cw,
    rows: [
      new TableRow({ tableHeader: true, children: head.map((t, i) => cell(t, i, true)) }),
      ...rows.map((r) => new TableRow({ children: r.map((t, i) => cell(t, i, false)) })),
    ],
  }), new Paragraph({ spacing: { after: 120 }, children: [] })];
}

// Pie de tabla o figura
const cap = (t) => new Paragraph({ children: runs(t, { size: 18, italics: true }), alignment: AlignmentType.CENTER, spacing: { before: 60, after: 200 } });

// Bloque de codigo o traza: una linea por parrafo, monoespaciado
function code(lines, size = 16) {
  if (typeof lines === 'string') lines = lines.replace(/\r/g, '').split('\n');
  return lines.map((l, i) => new Paragraph({
    children: [new TextRun({ text: l.length ? l : ' ', font: MONO, size })],
    spacing: { after: 0, line: 240 },
    shading: { fill: 'F2F2F2', type: ShadingType.CLEAR, color: 'auto' },
    border: { left: { style: BorderStyle.SINGLE, size: 6, color: 'A6A6A6', space: 4 } },
    keepLines: true,
  })).concat([new Paragraph({ spacing: { after: 120 }, children: [] })]);
}

function img(path, wPx, hPx) {
  return new Paragraph({
    alignment: AlignmentType.CENTER,
    children: [new ImageRun({ type: 'png', data: fs.readFileSync(path), transformation: { width: wPx, height: hPx } })],
  });
}

const pb = () => new Paragraph({ children: [new PageBreak()] });

module.exports = { p, h1, h2, h3, bl, nl, tbl, cap, code, img, pb, runs, hueco, FONT, MONO, W };
