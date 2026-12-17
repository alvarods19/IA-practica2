const fs = require('fs');
const { Document, Packer, Footer, Paragraph, TextRun, AlignmentType, PageNumber, LevelFormat } = require('docx');
const { FONT } = require('./lib');
const s1 = require('./s1'), s2 = require('./s2'), s3 = require('./s3'), s4 = require('./s4'), s5 = require('./s5'), s6 = require('./s6');

const H = (size, before, after) => ({ run: { font: FONT, size, bold: true, color: '000000' }, paragraph: { spacing: { before, after }, keepNext: true, keepLines: true } });

const doc = new Document({
  creator: 'Grupo de la práctica',
  title: 'Práctica 2: Sistema basado en el conocimiento',
  features: { updateFields: true },
  styles: {
    default: {
      document: { run: { font: FONT, size: 22, color: '000000' } },
      heading1: H(32, 240, 200),
      heading2: H(26, 280, 120),
      heading3: H(23, 200, 100),
    },
  },
  numbering: { config: [
    { reference: 'vinetas', levels: [
      { level: 0, format: LevelFormat.BULLET, text: '•', alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 567, hanging: 283 } } } },
      { level: 1, format: LevelFormat.BULLET, text: '–', alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 1134, hanging: 283 } } } },
    ] },
    { reference: 'numeros', levels: [
      { level: 0, format: LevelFormat.DECIMAL, text: '%1.', alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 567, hanging: 340 } } } },
    ] },
  ] },
  sections: [
    { properties: { page: { size: { width: 11906, height: 16838 }, margin: { top: 1418, bottom: 1418, left: 1418, right: 1418 } } },
      children: s1.portada },
    { properties: { page: { size: { width: 11906, height: 16838 }, margin: { top: 1418, bottom: 1418, left: 1418, right: 1418 }, pageNumbers: { start: 2 } } },
      footers: { default: new Footer({ children: [new Paragraph({ alignment: AlignmentType.CENTER, children: [new TextRun({ children: [PageNumber.CURRENT], font: FONT, size: 18 })] })] }) },
      children: [
        ...s1.indice, ...s1.nota, ...s1.intro, ...s1.ident, ...s2.concep, ...s3.formal, ...s4.impl, ...s5.pruebas,
        ...s6.concl, ...s6.ia, ...s6.refs, ...s6.anexoA, ...s6.anexoB, ...s6.anexoC,
      ] },
  ],
});
const OUT = require('path').join(__dirname, '..', 'informe-practica2-v2.docx');
Packer.toBuffer(doc).then((b) => { fs.writeFileSync(OUT, b); console.log('ok', OUT, b.length); });
