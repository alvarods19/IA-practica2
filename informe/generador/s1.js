// Portada, introduccion e identificacion
const { Paragraph, TextRun, AlignmentType, TableOfContents } = require('docx');
const { p, h1, h2, h3, bl, tbl, cap, runs, hueco, FONT, pb } = require('./lib');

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
  p('Las partes marcadas como [[texto]] (subrayadas y resaltadas en amarillo) son datos que debe completar el grupo antes de la entrega: nombres, prompt del experto, títulos de los documentos de referencia y versiones de las herramientas de IA. *Borrar esta nota al terminar.*'),
];

const intro = [
  h1('1. Introducción'),
  p('Este documento describe el desarrollo de un **sistema basado en el conocimiento (SBC)** que, a partir de los datos de una persona de 65 años o más, genera un **programa semanal de ejercicio físico** adaptado a su edad, su forma física, su riesgo de caídas y sus enfermedades crónicas. El programa tiene de 3 a 7 sesiones a la semana, de 30 a 90 minutos como máximo, y cada sesión se divide en calentamiento, parte principal y estiramientos. Cada ejercicio se prescribe con su duración y, si es de fuerza, con series y repeticiones.'),
  p('El conocimiento experto se ha obtenido **entrevistando a un modelo de lenguaje (LLM)** que hacía el papel de fisioterapeuta especializado en ejercicio para personas mayores, alimentado con cinco documentos de referencia. De esa entrevista salen 61 heurísticas (H1-H61) que las reglas del sistema citan por su código.'),
  p('El sistema se ha construido con **Protégé** (ontología en OWL) y **CLIPS** (motor de reglas, con COOL para los objetos). El método de resolución es la **clasificación heurística** (abstracción de datos, asociación heurística y refinamiento), completada con un **montaje constructivo** de las sesiones. Cuando la persona no debe empezar un programa sin valoración médica, el sistema no genera programa y la deriva al médico explicando los motivos.'),
  h2('1.1 Estructura del documento'),
  p('El documento sigue las fases de la metodología de ingeniería del conocimiento. El nivel de detalle aumenta de una sección a la siguiente:'),
  ...bl([
    '**Identificación** (sección 2): el problema, la viabilidad de resolverlo con un SBC, las fuentes de conocimiento y los objetivos.',
    '**Conceptualización** (sección 3): cómo se obtuvo el conocimiento del experto, los conceptos del dominio, los subproblemas, la información que se pide al usuario y la resolución a alto nivel.',
    '**Formalización** (sección 4): la ontología (diagrama, clases, atributos y relaciones) y el método de razonamiento, con la abstracción, la asociación y el refinamiento.',
    '**Implementación** (sección 5): ficheros, módulos de CLIPS, reglas y funciones principales, algoritmo de montaje, desarrollo incremental y forma de ejecución.',
    '**Juegos de prueba** (sección 6): 8 casos (JP1-JP8) con su arquetipo, la traza original de la ejecución y una valoración.',
    '**Conclusiones** (sección 7), **declaración de uso de IA** (sección 8), **referencias** (sección 9) y **anexos** (prompt y preguntas del experto, catálogo de ejercicios y trazabilidad entre heurísticas y reglas).',
  ]),
];

const ident = [
  h1('2. Identificación'),
  h2('2.1 Descripción del problema'),
  p('La actividad física regular es una de las intervenciones más eficaces para mantener la autonomía de las personas mayores: mejora la capacidad cardiorrespiratoria, la fuerza, el equilibrio y la movilidad, reduce el riesgo de caídas y ayuda a controlar enfermedades crónicas muy frecuentes a esta edad, como la hipertensión, la diabetes o la artrosis. Sin embargo, un programa genérico no sirve: la misma sesión puede ser insuficiente para una persona activa de 67 años y peligrosa para una de 85 con osteoporosis y dos caídas en el último año.'),
  p('Diseñar un programa adecuado exige combinar mucho conocimiento: qué dosis de ejercicio corresponde a cada nivel de forma, qué ejercicios están contraindicados con cada enfermedad, cómo se reparte el tiempo entre fuerza, equilibrio y resistencia, cuándo conviene trabajar sentado o con apoyo y cuándo no se debe empezar sin consultar al médico. Este conocimiento lo aplican de forma habitual fisioterapeutas y profesionales del ejercicio, y en buena parte es **heurístico**: reglas prácticas con umbrales («a partir de dos caídas, riesgo alto»; «con cardiopatía, el aeróbico antes que la fuerza»).'),
  p('El problema que resuelve el sistema es, por tanto: **dada una persona concreta, decidir si puede empezar un programa de ejercicio y, en ese caso, construir una semana tipo de sesiones seguras, coherentes y adaptadas a ella**, justificando cada decisión.'),
  h2('2.2 Viabilidad de un sistema basado en el conocimiento'),
  p('Antes de construir el sistema se analizó si el problema es adecuado para un SBC, siguiendo los criterios habituales:'),
  ...tbl(['Criterio', 'Valoración en este problema'], [
    ['Existe conocimiento experto', 'Sí. Fisioterapeutas y especialistas en ejercicio para mayores resuelven el problema a diario. Hay guías clínicas y manuales de prescripción publicados (documentos D1-D5).'],
    ['El conocimiento es explicitable', 'Sí. Se expresa con reglas y umbrales (edad, número de caídas, escala de Borg, gravedad de la enfermedad). El experto pudo enunciar 61 heurísticas concretas.'],
    ['La tarea está acotada', 'Sí. Las entradas son unos pocos datos de la persona y la salida es un programa semanal con una estructura fija (días, sesiones, fases, ejercicios).'],
    ['No hay un algoritmo exacto', 'No existe una fórmula que dé «el» programa óptimo. Hay muchas soluciones válidas y se elige una razonable aplicando preferencias y restricciones.'],
    ['Se necesita justificar la solución', 'Sí. En un ámbito de salud la persona (o su médico) debe poder ver por qué se descarta un ejercicio o por qué se deriva. Un SBC puede explicar cada paso con las reglas que lo producen.'],
    ['Coste del error', 'Moderado: por eso el sistema es conservador (ante la duda baja la intensidad) y deriva al médico en los casos de riesgo.'],
    ['Disponibilidad del experto', 'Se simula con un LLM alimentado con documentos de referencia, que permite rondas de entrevista sin límite de tiempo y contrastar las respuestas con un segundo LLM.'],
  ], [1, 3]),
  p('Se aceptan estas **limitaciones** desde el principio: el sistema evalúa a la persona una sola vez (no hay seguimiento entre sesiones), los datos son autodeclarados (no hay pruebas físicas) y los casos clínicamente complejos no se resuelven, sino que se derivan al médico.'),
  h2('2.3 Fuentes de conocimiento'),
  ...bl([
    '**Experto simulado.** Un LLM configurado como fisioterapeuta especializado en ejercicio para personas mayores: [[herramienta y versión, p. ej. NotebookLM con el modelo …]], con los cinco documentos de referencia cargados como fuentes. El prompt de rol completo está en el Anexo A.',
    '**Contraste.** Las respuestas importantes se contrastaron con un segundo LLM ([[nombre y versión del segundo LLM]]) para detectar respuestas inventadas o contradictorias.',
    '**Documentos de referencia** (los cita el experto como D1-D5; títulos completos en la sección 9):',
    [
      'D1: ejercicio en el anciano frágil y por enfermedades — [[título, autores y año]].',
      'D2: guía de actividad física para mayores y perfiles de dependencia — [[título, autores y año]].',
      'D3: rehabilitación cardiaca y catálogo de movilidad y estiramientos — [[título, autores y año]].',
      'D4: programa de ejercicio de la SEGG y catálogo de fuerza, equilibrio y flexibilidad — [[título, autores y año]].',
      'D5: manual de prescripción de ejercicio (PAR-Q, zonas de intensidad, fases, factores de riesgo) — [[título, autores y año]].',
    ],
    '**Enunciado de la práctica**, que fija las entradas mínimas (edad, forma física, enfermedades, movilidad, caídas…) y la forma de la salida.',
  ]),
  h2('2.4 Objetivos del sistema'),
  ...bl([
    'Preguntar solo los datos que el razonamiento necesita (once preguntas, algunas de lista).',
    'Decidir primero si es seguro generar un programa; si no lo es, derivar al médico con todos los motivos.',
    'Caracterizar a la persona con un perfil abstracto (franja de edad, tolerancia al esfuerzo, riesgo de caídas, fragilidad, etc.).',
    'Fijar los parámetros del programa: nivel (fase inicial, de mejora o de mantenimiento), número de días, duración de las sesiones, rango de esfuerzo en la escala de Borg, objetivos prioritarios y estructura de la parte principal.',
    'Seleccionar del catálogo los ejercicios y actividades aptos para la persona y ordenarlos por idoneidad.',
    'Construir sesiones completas (y días ligeros si hacen falta) que respeten la duración, el orden de las fases y la variedad que conviene al perfil.',
    'Mostrar el resultado por pantalla junto con su justificación: perfil, decisiones, ejercicios descartados con su motivo, puntuación de cada ejercicio elegido y avisos personales.',
  ]),
];

module.exports = { portada, indice, nota, intro, ident };
