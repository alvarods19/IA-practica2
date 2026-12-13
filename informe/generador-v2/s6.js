// Conclusiones, declaracion de IA, referencias y anexos
const fs = require('fs');
const { p, h1, h2, h3, bl, nl, tbl, cap, code } = require('./lib');

const concl = [
  h1('7. Conclusiones'),
  p('Se ha construido un sistema basado en el conocimiento que, a partir de once preguntas, decide si una persona mayor puede empezar un programa de ejercicio y, en ese caso, genera una semana de sesiones adaptada a ella. El conocimiento procede de una entrevista estructurada a un experto simulado, se ha formalizado en una ontología y en un conjunto de reglas, y se ha implementado en CLIPS siguiendo el método de clasificación heurística. Esta sección resume los resultados, las limitaciones y las posibles mejoras.'),
  h2('7.1 Resultados'),
  ...bl([
    'El sistema resuelve los ocho juegos de prueba con resultados coherentes con el criterio del experto: en los cuatro casos que se pueden comparar con los suyos coinciden el nivel, la intensidad, el orden de la parte principal y las exclusiones.',
    'La seguridad va primero: cualquier motivo de derivación detiene el proceso, y las restricciones de varias enfermedades se combinan quedándose siempre con la más fuerte.',
    'El método de clasificación heurística separa con claridad la descripción de la persona (abstracción), las decisiones abstractas (asociación) y la construcción del programa (refinamiento), y cada etapa es un módulo de CLIPS.',
    'El conocimiento del dominio está en la ontología (techos de Borg, avisos, contraindicaciones, indicaciones, objetivos que benefician a cada enfermedad), así que las reglas son genéricas y añadir una enfermedad o un ejercicio no obliga a tocarlas.',
    'Todas las decisiones se pueden explicar: la salida muestra el perfil, la regla que activa cada objetivo, el motivo de cada descarte y las reglas que explican la puntuación de cada ejercicio.',
    'Todas las sesiones generadas duran lo previsto (entre 0 y 2 minutos más) y tienen las tres fases.',
  ]),
  h2('7.2 Limitaciones'),
  ...bl([
    '**Alcance reducido del conocimiento.** Se ha dejado fuera parte de lo que dio el experto (sección 3.4): el PAR-Q completo, la medicación y la tensión arterial, las pruebas funcionales, la zona de frecuencia cardiaca, el programa provisional, la supervisión obligatoria y la fase distinta por componente.',
    '**Duración máxima de 60 minutos.** El enunciado admite sesiones de hasta 90 minutos, pero el experto solo las justifica con objetivos de volumen que el sistema no pregunta (H39). Por eso no se generan sesiones de 75 o 90 minutos.',
    '**Actividades largas en sesiones cortas.** Una actividad de 20-25 minutos no cabe en el bloque aeróbico de una sesión de 45 minutos, de modo que la natación o el aquagym solo aparecen en sesiones de 60 minutos o en días ligeros (JP5).',
    '**Restricciones semanales no comprobadas.** No se comprueba que no haya dos sesiones intensas seguidas ni las 48 horas entre sesiones de fuerza del mismo grupo muscular (H38, H44), ni los mínimos semanales de aeróbico (H58). El montaje es voraz y no revisa la semana completa.',
    '**Criterios conservadores.** Una tolerancia al impacto nula descarta también caminar (JP2); el bloque de equilibrio se rellena aunque no sea prioritario, a veces con ejercicios de puntuación 0 (JP3).',
    '**Umbrales sin validar.** Varios umbrales son criterio del experto y no están en los documentos (fragilidad, riesgo de caídas, techos por edad, reparto del tiempo); además, el experto es un LLM, no un profesional real.',
    '**Una sola semana.** El sistema genera una semana tipo; la progresión de las semanas siguientes se reduce a la fecha de revisión.',
  ]),
  h2('7.3 Trabajo futuro'),
  ...bl([
    'Una etapa de **revisión** de la semana completa (proponer-y-revisar completo), con el orden de corrección del experto (seguridad → mínimos → descansos → volumen → variedad).',
    'Permitir que una **actividad sustituya un bloque o una sesión completa** (H53), y preguntar por la actividad que la persona ya practica.',
    'Añadir la **supervisión** como tercera salida (programa supervisado) y el **programa provisional** mientras falta la autorización médica.',
    'Preguntas opcionales para estimar mejor la capacidad (levantarse de la silla, equilibrio), y más enfermedades (insuficiencia cardiaca, deterioro cognitivo).',
    'Validar los umbrales con un profesional real.',
  ]),
];

const ia = [
  h1('8. Declaración de uso de inteligencia artificial'),
  p('En esta práctica se han usado herramientas de IA generativa con estas finalidades:'),
  ...tbl(['Herramienta y versión', 'Finalidad', 'Partes afectadas'], [
    ['[[p. ej. NotebookLM, versión / fecha de uso]]', 'Hacer de **experto** en la adquisición del conocimiento, con los documentos D1-D5 como fuentes (es parte del enunciado).', 'Conocimiento del sistema (heurísticas H1-H61), secciones 3 y 4, Anexo A.'],
    ['[[nombre y versión del segundo LLM]]', 'Contrastar las respuestas del experto.', 'Sección 3.1.'],
    ['[[p. ej. Claude (Anthropic), mediante Claude Code; modelo y versión]]', '[[revisar y completar: apoyo en la programación de la versión v2 en CLIPS, scripts auxiliares (generación del .rdf y del diagrama de la ontología), revisión de las salidas y redacción del borrador de este informe]]', '[[secciones y ficheros afectados]]'],
  ], [3, 5, 3]),
  p('**Revisión y responsabilidad.** [[completar con lo que haya hecho el grupo, p. ej.: Todo el contenido generado con ayuda de IA ha sido revisado por los integrantes del grupo, que han ejecutado el sistema, comprobado las salidas y corregido el texto. El grupo asume la responsabilidad del contenido entregado y es capaz de explicar cualquier parte del sistema en la entrevista.]]'),
];

const refs = [
  h1('9. Referencias'),
  ...nl([
    'D1: [[autores, título, editorial o institución, año]] (ejercicio en el anciano frágil y por enfermedades).',
    'D2: [[autores, título, editorial o institución, año]] (guía de actividad física para mayores y perfiles de dependencia).',
    'D3: [[autores, título, editorial o institución, año]] (rehabilitación cardiaca; catálogo de movilidad y estiramientos).',
    'D4: [[autores, título, editorial o institución, año]] (programa de ejercicio de la SEGG; catálogo de fuerza, equilibrio y flexibilidad).',
    'D5: [[autores, título, editorial o institución, año]] (manual de prescripción de ejercicio: PAR-Q, zonas, fases, factores de riesgo).',
    'CLIPS Reference Manual, Volume I: Basic Programming Guide (versión 6.3). https://www.clipsrules.net',
    'Protégé 5. Stanford Center for Biomedical Informatics Research. https://protege.stanford.edu',
    'Enunciado de la práctica: «Práctica de Sistemas Basados en el Conocimiento», Intel·ligència Artificial, Departament de Ciències de la Computació, Grau en Enginyeria Informàtica, UPC, curso 2026/27 1Q.',
  ]),
];

// Anexo A
const preguntas = [
  ['R1', '¿Qué decisiones toma al diseñar un programa y en qué orden? ¿Cuáles dependen de otras?'],
  ['R1', '¿Qué información mínima necesita? ¿Cuáles son imprescindibles y cuáles solo afinan, y con qué categorías?'],
  ['R1', '¿En qué casos no recomendaría ejercicio sin supervisión médica, con umbrales concretos? ¿En cuáles lo limitaría?'],
  ['R1', 'Si falta un dato o la persona no sabe responder, ¿qué hace?'],
  ['R2', 'Por cada perfil funcional, ¿programa normal, adaptado de 3 × 30 min o derivar? ¿Qué datos cambian la opción?'],
  ['R2', 'Mientras falta la autorización médica, ¿no dar programa, dar uno provisional o dar el completo con aviso? ¿Con qué contenido?'],
  ['R2', '¿Qué escala de Borg usa? ¿Qué rango por fase y perfil? ¿Cómo influye la edad (> 70, > 80)?'],
  ['R2', '¿Con qué criterios y umbrales asigna la fase inicial, de mejora o de mantenimiento, y qué cambia entre ellas?'],
  ['R2', '¿Cómo combina caídas, miedo, ayuda técnica, fármacos y pruebas en un nivel de riesgo de caída, y qué cambia en el programa con cada nivel?'],
  ['R3', '¿Qué preguntas sustituyen a las pruebas de la silla, el equilibrio y la marcha, y cómo estima los METs con actividades cotidianas?'],
  ['R3', '¿Qué características de un ejercicio usa para elegirlo o descartarlo, y con qué valores?'],
  ['R3', '¿Qué objetivos puede tener un programa, qué los activa y cuáles se refuerzan o compiten entre sí?'],
  ['R4', 'Con varias enfermedades de recomendaciones opuestas, ¿qué regla aplica? (Con tres combinaciones de ejemplo.)'],
  ['R4', '¿Cómo elige los días (3-7) y la duración (30-90 min)? ¿Qué recorta si falta tiempo?'],
  ['R5', 'Paso a paso con una persona nueva: preguntas, datos, conclusión de cada paso y cuándo termina el proceso. ¿En qué orden aplica los criterios y cuándo vuelve atrás?'],
  ['R5', '¿Qué comprueba antes de entregar el programa (mínimos y máximos semanales) y qué corrige primero si algo falla?'],
];

const anexoA = [
  h1('Anexo A. Entrevista al experto'),
  h2('A.1 Prompt de rol del experto'),
  p('[[pegar aquí el prompt de rol completo que se dio al LLM experto]]'),
  h2('A.2 Preguntas más relevantes de la entrevista'),
  ...tbl(['Ronda', 'Pregunta'], preguntas, [1, 10]),
  h2('A.3 Fragmentos de la entrevista'),
  p('[[opcional: pegar 2 o 3 fragmentos literales de las respuestas del experto que muestren cómo se obtuvo una heurística (no conversaciones enteras), por ejemplo la respuesta sobre el orden fuerza/aeróbico (H42) o sobre los criterios de derivación (H1, H2)]]'),
];

// Anexo B: catalogo
const cat = JSON.parse(fs.readFileSync(__dirname + '/catalogo.json', 'utf8'));
const ab = { calentamiento: 'C', principal: 'P', estiramiento: 'E' };
const ob = { obj_resistencia: 'R', obj_fortalecimiento: 'F', obj_equilibrio: 'Eq', obj_flexibilidad: 'Fl' };
const en = { hipertension: 'HTA', cardiopatia: 'Card', epoc: 'EPOC', diabetes: 'DM', colesterol: 'Col', osteoporosis: 'Ost', artrosis: 'Art', lumbalgia: 'Lumb' };
const ps = { sentado: 'sentado', apoyo_estable: 'apoyo', de_pie: 'de pie' };
const mt = { pesas: 'pesas', banda_elastica: 'banda', bicicleta_estatica: 'bici', piscina: 'piscina' };
const j = (v, m) => (v ? v.map((x) => m[x] || x).join(' ') : '');
const filas = cat.filter((r) => r.clase === 'Ejercicio' || r.clase === 'Actividad').map((r) => [
  r.nombre[0] + (r.clase === 'Actividad' ? ' (A' + (r.en_grupo && r.en_grupo[0] === 'si' ? ', grupo)' : ')') : ''),
  j(r.fases_posibles, ab), r.intensidad[0],
  r.repeticiones_base ? `${r.duracion_base[0]}′ / ${r.repeticiones_base[0]} rep` : `${r.duracion_base[0]}′`,
  ps[r.posicion[0]], r.impacto[0], j(r.trabaja_objetivo, ob), j(r.indicado_para, en), j(r.contraindicado_para, en), j(r.material, mt),
]);
const anexoB = [
  h1('Anexo B. Catálogo de ejercicios y actividades'),
  p('Instancias de `Ejercicio` y `Actividad` (fichero `clips/instancias.clp`). Abreviaturas: fases C calentamiento, P principal, E estiramiento; intensidad 0 ligera, 1 moderada, 2 vigorosa; objetivos R resistencia, F fortalecimiento, Eq equilibrio, Fl flexibilidad; (A) actividad. Enfermedades: HTA hipertensión, Card cardiopatía, EPOC, DM diabetes, Col colesterol, Ost osteoporosis, Art artrosis, Lumb lumbalgia.'),
  ...tbl(['Nombre', 'Fases', 'Int.', 'Min / rep', 'Posición', 'Impacto', 'Objetivos', 'Indicado para', 'Contraindicado', 'Material'], filas,
    [4.6, 1.1, 0.7, 1.7, 1.4, 1.2, 1.5, 2.3, 2.1, 1.2], { size: 14 }),
];

// Anexo C: trazabilidad
const anexoC = [
  h1('Anexo C. Trazabilidad de las heurísticas'),
  p('Heurísticas de la entrevista (síntesis por bloques, H1-H61) que usa el sistema y reglas o elementos que las implementan.'),
  ...tbl(['Heurística', 'Contenido resumido', 'Implementación'], [
    ['H1', 'Síntomas de alarma con el esfuerzo → no hay programa', 'AH0-sintomas-alarma; Persona.sintomas_alarma'],
    ['H2', 'Enfermedad no controlada → no hay programa', 'AH0-enfermedad-no-controlada; Padecimiento.gravedad = 3'],
    ['H11', 'Capacidad a partir de actividades cotidianas; < 3 METs', 'tolerancia-esfuerzo-*; AH0-capacidad-muy-baja'],
    ['H13', 'Fragilidad por criterios (Fried)', 'perfil-fragilidad (banda-fragilidad)'],
    ['H15, H16', 'Riesgo de caída moderado y alto', 'riesgo-caidas-*'],
    ['H17', 'Con riesgo: equilibrio en todas las sesiones, de pie con apoyo, grupo', 'AH6-equilibrio, estabilidad-*, REF3-apoyo-estable, REF12, avisos'],
    ['H20', 'Capacidad muy baja → derivar; sin sesiones sentado para independientes', 'AH0-capacidad-muy-baja, REF15-actividad-adaptada'],
    ['H23', 'Frágil → grupo recomendado', 'REF12-actividad-en-grupo'],
    ['H24, H25', 'Criterios de fase inicial, mejora y mantenimiento', 'banda-capacidad, AH1, AH2, AH3'],
    ['H26', 'Duración mínima de la fase inicial', 'AH13-revision (semanas-revision)'],
    ['H28', 'Equivalencias Borg ↔ intensidad', 'AH11-intensidad (intensidad-de-borg), REF2'],
    ['H29', 'Rango de Borg por fase, edad y enfermedad', 'parametros-*, AH4-fragilidad-o-tolerancia, AH11-techo-borg-*; Enfermedad.borg_maximo'],
    ['H33', 'Activación de objetivos', 'AH6-AH9; Objetivo.beneficia_a'],
    ['H34', 'Prioridad de la autonomía en frágiles y ≥ 75', 'AH15-reparto-autonomia'],
    ['H36', 'Días y minutos base por fase', 'parametros-*'],
    ['H37', 'Modificadores: ≥ 85 años, metabólicos (días ligeros)', 'AH4-edad-muy-avanzada, AH5-dias-ligeros, dias-maximos'],
    ['H38', 'Días 6-7 solo ligeros; máximos por perfil', 'dias-maximos, AH5, REF13, admisible-ligera'],
    ['H39', 'No pasar de 60 min salvo objetivos de volumen', 'Duraciones de parametros-* (máximo 60)'],
    ['H42', 'Orden de la parte principal', 'AH14-orden-*'],
    ['H43', 'Reparto del tiempo de la parte principal', 'AH15-reparto-*, porcentaje-bloque, REF14'],
    ['H44, H45', 'Días alternos; plantillas semanales', 'dias-de-la-semana, dias-ligeros'],
    ['H46', 'Variedad según el perfil', 'AH12-variedad-*, mejor-que'],
    ['H47', 'Exclusión por marcas (Valsalva, impacto, flexión de columna…)', 'Ejercicio.contraindicado_para, REF1, REF3-impacto-*'],
    ['H48', 'Preferencias para elegir: posición, material, objetivos', 'REF4, REF11, REF7-9'],
    ['H54', 'Material por defecto: silla', 'REF11-material, Persona.material_disponible'],
    ['H55', 'Combinación de restricciones: gana el techo más bajo', 'AH4 y AH11 monótonas, AH11-suelo-borg'],
    ['H58', 'Mínimos semanales (flexibilidad siempre)', 'AH9-flexibilidad-minima, bloques en todas las sesiones'],
    ['H59', 'Seguridad primero', 'AH0 antes que el resto de la asociación'],
    ['H60, H61', 'Avisos personales; el riesgo se comunica como instrucciones', 'imprimir-avisos; Enfermedad.aviso'],
  ], [1.6, 6, 6], { size: 16 }),
];

module.exports = { concl, ia, refs, anexoA, anexoB, anexoC };
