// Portada, introduccion e identificacion (version 2 del informe)
const { Paragraph, TextRun, AlignmentType, TableOfContents } = require('docx');
const { p, h1, h2, bl, tbl, runs, FONT } = require('./lib');

const portada = [
  new Paragraph({ spacing: { before: 2400 }, children: [] }),
  new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 200 }, children: [new TextRun({ text: 'Inteligencia Artificial', font: FONT, size: 28 })] }),
  new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 600 }, children: runs('Grado en Ingeniería Informática — Departament de Ciències de la Computació — UPC — Curso 2026/27, primer cuatrimestre', { size: 22 }) }),
  new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 240 }, children: [new TextRun({ text: 'Práctica 2: Sistema basado en el conocimiento', font: FONT, size: 40, bold: true })] }),
  new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 1400 }, children: [new TextRun({ text: 'Programas de ejercicio físico personalizados para personas mayores', font: FONT, size: 30 })] }),
  new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 120 }, children: runs('Grupo: [[número o nombre del grupo]]', { size: 24 }) }),
  new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 120 }, children: runs('Integrantes: [[nombre y apellidos de los tres integrantes]]', { size: 24 }) }),
  new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 120 }, children: runs('Profesor/a: [[nombre del profesor o profesora de laboratorio]]', { size: 24 }) }),
  new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 120 }, children: runs('Fecha de entrega: [[fecha]]', { size: 24 }) }),
];

const indice = [
  new Paragraph({ pageBreakBefore: true, spacing: { after: 240 }, children: [new TextRun({ text: 'Índice', font: FONT, size: 32, bold: true })] }),
  new TableOfContents('Índice', { hyperlink: true, headingStyleRange: '1-2' }),
  p('*Si el índice aparece vacío, en Word: clic derecho sobre él → Actualizar campos (en LibreOffice: Herramientas → Actualizar → Actualizar todo).*', { run: { size: 18 } }),
];

const nota = [
  p('**Nota sobre los huecos de este documento**', { keepNext: true }),
  p('Las partes marcadas como [[texto]] son datos que debe completar el grupo antes de la entrega: nombres, prompt del experto, títulos de los documentos de referencia y versiones de las herramientas de IA. *Borrar esta nota al terminar.*'),
];

const intro = [
  h1('1. Introducción'),
  p('Este documento describe el desarrollo de un **sistema basado en el conocimiento (SBC)** que genera programas semanales de ejercicio físico para personas de 65 años o más. A partir de los datos de una persona, el sistema decide si puede empezar un programa sin valoración médica y, en ese caso, construye una semana de 3 a 7 sesiones adaptada a su edad, su forma física, su riesgo de caídas y sus enfermedades crónicas.'),
  p('El conocimiento experto se ha obtenido entrevistando a un modelo de lenguaje que hacía el papel de fisioterapeuta especializado en ejercicio para personas mayores, apoyado en cinco documentos de referencia. La ontología se ha diseñado con **Protégé** y el sistema se ha implementado en **CLIPS**. El método de resolución es la **clasificación heurística**, completada con un montaje constructivo de las sesiones.'),
  p('El desarrollo sigue la metodología de ingeniería del conocimiento, y el documento se organiza según sus fases. Las secciones 2 y 3 plantean el problema: la identificación analiza su viabilidad y fija los objetivos del sistema, y la conceptualización describe el dominio y el proceso de resolución a alto nivel. Las secciones 4 y 5 desarrollan la solución con un nivel de detalle creciente: la formalización presenta la ontología y el método de razonamiento, y la implementación describe el sistema en CLIPS. La sección 6 valida el sistema con ocho juegos de prueba y la sección 7 resume los resultados y las conclusiones. Cierran el documento la declaración de uso de inteligencia artificial, las referencias y tres anexos con la entrevista al experto, el catálogo de ejercicios y la relación entre las heurísticas y las reglas.'),
];

const ident = [
  h1('2. Identificación'),
  h2('2.1 Descripción del problema'),
  p('La actividad física regular es una de las intervenciones más eficaces para mantener la autonomía de las personas mayores. Mejora la capacidad cardiorrespiratoria, la fuerza, el equilibrio y la movilidad, reduce el riesgo de caídas y ayuda a controlar enfermedades crónicas muy frecuentes a esta edad, como la hipertensión, la diabetes o la artrosis. Sin embargo, un programa genérico no sirve: la misma sesión puede ser insuficiente para una persona activa de 67 años y peligrosa para una de 85 con osteoporosis y dos caídas en el último año.'),
  p('Diseñar un programa adecuado exige combinar mucho conocimiento: qué dosis de ejercicio corresponde a cada nivel de forma, qué ejercicios están contraindicados con cada enfermedad, cómo se reparte el tiempo entre fuerza, equilibrio y resistencia, cuándo conviene trabajar sentado o con apoyo y cuándo no se debe empezar sin consultar al médico. Fisioterapeutas y profesionales del ejercicio aplican este conocimiento a diario, y buena parte de él es **heurístico**: reglas prácticas basadas en umbrales y en la experiencia.'),
  p('El problema consiste, por tanto, en **decidir si una persona concreta puede empezar un programa de ejercicio y, en ese caso, construir una semana tipo de sesiones seguras, coherentes y adaptadas a ella**, justificando cada decisión.'),

  h2('2.2 Análisis de viabilidad'),
  p('Antes de construir el sistema se analizó si el problema es adecuado para un SBC según los criterios habituales:'),
  ...tbl(['Criterio', 'Valoración en este problema'], [
    ['Existe conocimiento experto', 'Sí. Fisioterapeutas y especialistas en ejercicio para mayores resuelven el problema a diario, y hay guías clínicas y manuales de prescripción publicados.'],
    ['El conocimiento es explicitable', 'Sí. Se expresa con reglas y umbrales sobre la edad, las caídas, el esfuerzo percibido o la gravedad de las enfermedades. El experto enunció 61 heurísticas concretas.'],
    ['La tarea está acotada', 'Sí. Las entradas son unos pocos datos de la persona y la salida es un programa semanal con una estructura fija.'],
    ['No hay un algoritmo exacto', 'No existe una fórmula que dé el programa óptimo. Hay muchas soluciones válidas y se elige una razonable aplicando preferencias y restricciones.'],
    ['Se necesita justificar la solución', 'Sí. En un ámbito de salud, la persona o su médico deben poder ver por qué se descarta un ejercicio o por qué se deriva. Un SBC puede explicar cada paso con las reglas que lo producen.'],
    ['Coste del error', 'Moderado. Por eso el sistema es conservador y deriva al médico los casos de riesgo.'],
    ['Disponibilidad del experto', 'Se simula con un modelo de lenguaje alimentado con documentos de referencia, que permite varias rondas de entrevista y contrastar las respuestas con un segundo modelo.'],
  ], [1, 3]),
  p('Desde el principio se aceptan tres **limitaciones**: el sistema evalúa a la persona una sola vez, sin seguimiento entre sesiones; los datos son autodeclarados, sin pruebas físicas; y los casos clínicamente complejos no se resuelven, sino que se derivan al médico.'),

  h2('2.3 Fuentes de conocimiento'),
  ...bl([
    '**Experto simulado.** Un modelo de lenguaje configurado como fisioterapeuta especializado en ejercicio para personas mayores, [[herramienta y versión, p. ej. NotebookLM con el modelo …]], con los cinco documentos de referencia cargados como fuentes.',
    '**Contraste.** Las respuestas importantes se contrastaron con un segundo modelo, [[nombre y versión del segundo LLM]], para detectar respuestas inventadas o contradictorias.',
    '**Documentos de referencia**, citados en la sección 9:',
    [
      'D1: ejercicio en el anciano frágil y por enfermedades.',
      'D2: guía de actividad física para mayores y perfiles de dependencia.',
      'D3: rehabilitación cardiaca y catálogo de movilidad y estiramientos.',
      'D4: programa de ejercicio de la SEGG y catálogo de fuerza, equilibrio y flexibilidad.',
      'D5: manual de prescripción de ejercicio.',
    ],
    '**Enunciado de la práctica**, que fija las entradas mínimas y la forma de la salida.',
  ]),

  h2('2.4 Objetivos del sistema'),
  p('El objetivo general es proporcionar a cada persona mayor un programa semanal de ejercicio seguro y adaptado a su situación, del mismo modo que lo haría un fisioterapeuta. Este objetivo se concreta en los siguientes:'),
  ...bl([
    'Determinar si la persona puede empezar un programa de ejercicio o si antes necesita una valoración médica.',
    'Caracterizar a la persona en los términos que usa el experto, como su capacidad funcional, su riesgo de caídas o su fragilidad.',
    'Fijar los parámetros del programa: fase, número de días, duración de las sesiones, intensidad y capacidades físicas prioritarias.',
    'Seleccionar los ejercicios y actividades adecuados para la persona y ordenarlos por idoneidad.',
    'Construir las sesiones de la semana con sus ejercicios y su dosificación.',
    'Justificar las decisiones tomadas.',
  ]),
  p('El sistema produce una de dos salidas. La habitual es un **programa semanal**, que se muestra por pantalla: para cada día, la sesión con su calentamiento, su parte principal y sus estiramientos, y para cada ejercicio, su duración o sus series y repeticiones. Junto al programa se muestran el perfil de la persona, las decisiones tomadas, los ejercicios descartados con su motivo y unos avisos personales. La otra salida es la **derivación al médico**, con la lista de motivos que la justifican.'),

  h2('2.5 Restricciones y requisitos'),
  p('El enunciado y el dominio imponen estas restricciones a la solución:'),
  ...bl([
    'El programa tiene de 3 a 7 sesiones semanales, de 30 a 90 minutos cada una.',
    'Toda sesión se divide en calentamiento, parte principal y estiramientos.',
    'Ningún ejercicio del programa puede estar contraindicado por las enfermedades o las limitaciones de movilidad de la persona.',
  ]),
  p('Además, el sistema debe cumplir estos requisitos de calidad:'),
  ...bl([
    '**Pocas preguntas.** Solo se piden los datos que alguna decisión usa realmente.',
    '**Prudencia.** Ante la duda, el sistema elige la opción más segura: menos intensidad o derivación.',
    '**Explicabilidad.** Cada decisión se puede justificar con el conocimiento que la produce.',
    '**Extensibilidad.** Añadir una enfermedad o un ejercicio al conocimiento del dominio no obliga a modificar las reglas.',
  ]),
];

module.exports = { portada, indice, nota, intro, ident };
