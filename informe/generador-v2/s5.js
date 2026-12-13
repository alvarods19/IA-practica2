// Juegos de prueba
const fs = require('fs');
const path = require('path');
const { p, h1, h2, h3, bl, nl, tbl, cap, code } = require('./lib');

const DIR = path.join(__dirname, '..', '..', 'pruebas') + '/';
const MAT = ['pesas', 'banda elástica', 'bicicleta estática', 'piscina'];
const ENF = ['Hipertensión arterial', 'Cardiopatía isquémica', 'EPOC', 'Diabetes tipo 2', 'Colesterol alto', 'Osteoporosis', 'Artrosis (rodilla o cadera)', 'Dolor lumbar crónico'];
const GRAV = ['controlada', 'leve', 'moderada', 'grave o no controlada'];

// Tabla de entrada a partir del fichero casoN.txt
function entrada(n) {
  const a = fs.readFileSync(`${DIR}caso${n}.txt`, 'utf8').trim().split('\n').map((s) => s.trim());
  let i = 0;
  const rows = [
    ['Edad', a[i++] + ' años'], ['Altura', a[i++] + ' cm'], ['Peso', a[i++] + ' kg'],
    ['Nivel de actividad', a[i++]], ['Borg al caminar 10 min', a[i++]], ['Caídas (12 meses)', a[i++]],
    ['Mueve los brazos', a[i++]], ['Se pone de pie', a[i++]], ['Síntomas de alarma', a[i++]],
  ];
  const mat = [];
  while (a[i] !== '0') mat.push(MAT[+a[i++] - 1]);
  i++;
  rows.push(['Material', mat.length ? mat.join(', ') : 'ninguno']);
  const enf = [];
  while (a[i] !== '0') { const e = ENF[+a[i++] - 1]; enf.push(`${e} (${GRAV[+a[i++]]})`); }
  rows.push(['Enfermedades', enf.length ? enf.join('; ') : 'ninguna']);
  rows.push(['Fichero de entrada', `pruebas/caso${n}.txt: ` + a.filter((x) => x !== '(exit)').join(' ')]);
  return tbl(['Pregunta', 'Respuesta'], rows, [3, 8]);
}

function traza(n) {
  const t = fs.readFileSync(`${DIR}salida${n}.txt`, 'utf8').replace(/\s+$/, '');
  return [p(`**Traza de la ejecución** (salida original, \`pruebas/salida${n}.txt\`; las respuestas no aparecen en pantalla porque se leen del fichero de entrada):`, { keepNext: true }), ...code(t, 14)];
}

function jp(n, titulo, arquetipo, prueba, valoracion, extra = []) {
  return [
    h2(`JP${n}. ${titulo}`),
    p(`**Arquetipo.** ${arquetipo}`),
    p(`**Aspectos evaluados.** ${prueba}`),
    ...entrada(n),
    ...traza(n),
    p('**Valoración.**', { keepNext: true }),
    ...valoracion.map((v) => (Array.isArray(v) ? bl(v) : [p(v)])).flat(),
    ...extra,
  ];
}

const pruebas = [
  h1('6. Juegos de prueba'),
  h2('6.1 Criterio de selección'),
  p('Los juegos de prueba se eligieron para cubrir los **arquetipos de usuario** más frecuentes y las **excepciones** del razonamiento: cada nivel (inicial, mejora, mantenimiento), cada grupo de enfermedades, los dos órdenes de la parte principal, los dos repartos del tiempo, los distintos números de días (3, 4, 5 y 6), las limitaciones de movilidad, el riesgo de caídas y la fragilidad, y la derivación al médico. Varios se inspiran en los casos que resolvió el experto en la entrevista, lo que permite comparar la salida con la suya.'),
  p('Los cuatro primeros son los del prototipo v1, adaptados a las preguntas nuevas, y se usaron durante el desarrollo. Los cuatro últimos (**JP5-JP8**) son **nuevos**: no se usaron para ajustar el sistema. Todos se ejecutan con `sh pruebas/ejecutar.sh` y su salida original está en `pruebas/salidaN.txt`.'),
  ...tbl(['JP', 'Arquetipo', 'Resultado', 'Aspectos que cubre', 'Origen'], [
    ['1', 'Mujer 70, obesidad, hipertensión y diabetes leves, sedentaria', 'Inicial, 3 × 40 + 2 ligeros, Borg 10-12', 'Días ligeros, orden cardiorrespiratorio, multimorbilidad', 'v1'],
    ['2', 'Mujer 82, osteoporosis moderada, 1 caída', 'Mejora, 4 × 45, Borg 12-13', 'Riesgo de caídas, apoyo, impacto nulo, reparto 30/40/30', 'v1'],
    ['3', 'Hombre 67, activo y sano, con pesas y bicicleta', 'Mantenimiento, 5 × 60, Borg 12-14', 'Intensidad vigorosa, objetivos generales (AH10), variedad alta', 'v1'],
    ['4', 'Mujer 88, no se pone de pie, hipertensión', 'Inicial, 3 × 30, todo sentado', '≥ 85 años, movilidad reducida, sin variedad', 'v1'],
    ['5', 'Hombre 76, cardiopatía y artrosis, activo, con piscina', 'Mejora, 4 × 45, Borg 12-13', 'Techo por enfermedad, contraindicaciones combinadas', 'nuevo'],
    ['6', 'Mujer 68, obesidad, diabetes y colesterol', 'Mejora, 4 × 45 + 2 ligeros', '6 días, perfil metabólico, orden general', 'nuevo'],
    ['7', 'Mujer 80, frágil, osteoporosis grave, lumbalgia, 2 caídas', 'Inicial, 3 × 30, Borg 10-11', 'Fragilidad, riesgo alto, enfermedad grave que no deriva', 'nuevo'],
    ['8', 'Hombre 79, cardiopatía grave, síntomas de alarma, Borg 18', 'Derivación (3 motivos)', 'Seguridad: salida alternativa', 'nuevo'],
  ], [0.6, 4.5, 3.5, 4.5, 1.2], { size: 16 }),
  p('En las trazas, cada ejercicio va seguido de su descripción y de su puntuación con las reglas que la explican. «Puntuación 0: sin bonificación, completa el bloque» indica un ejercicio que no trabaja ningún objetivo prioritario ni está indicado para sus enfermedades, pero que es el mejor que cabe para completar un bloque obligatorio.'),

  ...jp(1, 'Mujer de 70 años con hipertensión y diabetes',
    'Mujer de 70 años, 1,60 m y 78 kg (IMC 30,5), sedentaria, que nota un esfuerzo de 13 al caminar. Sin caídas, sin material. Hipertensión y diabetes tipo 2, las dos leves. Es el perfil más habitual de persona mayor que empieza a hacer ejercicio por indicación médica.',
    'Fase inicial; días ligeros por perfil metabólico; orden cardiorrespiratorio de la parte principal; contraindicaciones de la hipertensión; avisos de dos enfermedades.',
    [
      '**Perfil.** Al ser sedentaria, la capacidad funcional queda en `baja` aunque su tolerancia al esfuerzo sea media (H24: sedentario → fase inicial). El IMC da obesidad y, con él, tolerancia al impacto baja. No es frágil (solo cumple un criterio, el sedentarismo).',
      '**Solución abstracta.** Fase inicial: 3 sesiones de 40 minutos y Borg 10-12. El techo de la hipertensión (13) no cambia nada porque el de la fase ya es más bajo; con techo 12 solo se admiten ejercicios de intensidad ligera. La diabetes y la obesidad suman dos días ligeros (H37) y se llega a 5 días, el máximo en fase inicial (H38). Como la hipertensión es cardiorrespiratoria, la parte principal va en orden equilibrio → resistencia → fuerza (H42), con el reparto 15/60/25 de su franja de edad (H43).',
      '**Ejercicios.** El press de hombros y la sentadilla con peso se descartan por la hipertensión (maniobra de Valsalva, H47), y los de intensidad moderada o vigorosa por el techo de Borg. El aeróbico es el bloque más largo (un paseo de 20 minutos o caminar + aeróbic de brazos), y caminar a ritmo suave y el pedaleo sentado puntúan alto por estar indicados para la hipertensión y la diabetes.',
      '**Semana.** Lunes, miércoles y viernes, sesiones completas (40-41 min); martes y sábado, días ligeros de 30 minutos con gimnasia en silla en grupo. Con variedad baja (fase inicial), las sesiones completas repiten la misma estructura y la misma actividad principal (paseo de 20 minutos el lunes y el viernes). Los avisos recuerdan no hacer la sesión con la tensión alta y medir la glucosa, y fijan la revisión en 4 semanas (fase inicial, 65-74 años, H26).',
      '**Comparación con el experto.** Su caso 1 (mujer de 70 años, HTA y diabetes, sedentaria, IMC 28) propone L-X-V en fase inicial con Borg 11-12, un paseo el sábado, sin variedad 4 semanas y avisos de glucemia y tensión. La salida coincide en lo esencial; tiene un día ligero más porque esta persona es obesa (el experto añade un día ligero por la obesidad) y las sesiones son de 40 minutos en lugar de 45.',
      'El resultado es **adecuado**.',
    ]),

  ...jp(2, 'Mujer de 82 años con osteoporosis y una caída',
    'Mujer de 82 años, 1,55 m y 52 kg (IMC 21,6), moderadamente activa, Borg 14 al caminar. Una caída en el último año. Osteoporosis moderada. Tiene una banda elástica.',
    'Riesgo de caídas medio y sus consecuencias (equilibrio prioritario, de pie solo con apoyo); tolerancia al impacto nula; contraindicaciones de la osteoporosis; reparto de autonomía 30/40/30; techo de Borg por edad.',
    [
      '**Perfil.** La caída da un riesgo medio y, con él, estabilidad `inestable` (H15, H17). La osteoporosis moderada (gravedad 2) da tolerancia al impacto nula. Capacidad media (moderada + tolerancia media + movilidad completa).',
      '**Solución abstracta.** Fase de mejora: 4 sesiones de 45 minutos (lunes, martes, jueves y sábado), Borg 12-13 (el techo de 13 lo pone la edad, H29). Equilibrio, fuerza y flexibilidad tienen prioridad alta, porque la caída activa el equilibrio y los tres benefician a la osteoporosis. Reparto 30/40/30 por la edad (H34, H43).',
      '**Filtrado.** Es el caso con más descartes de los tres tipos: por osteoporosis (rotación e inclinaciones de tronco, golf, sentadilla, press, escalón, trote: flexión o rotación de columna con carga e impacto, H47); por impacto (caminar, paseo, marcha nórdica, baile); y por estabilidad (tai chi y flexiones contra la pared, que son de pie sin apoyo).',
      '**Semana.** Todas las sesiones empiezan la parte principal con equilibrio y fuerza de piernas con apoyo (extensión de cadera, elevación de talones, sentarse y levantarse de la silla, apoyo sobre una pierna), que puntúan 8 por trabajar dos objetivos prioritarios y estar indicados para la osteoporosis. Levantarse de la silla y elevar los talones aparecen en tres de las cuatro sesiones, igual que los «ejercicios ancla» del experto. Con variedad alta, el resto rota entre sesiones. Los avisos piden hacer los ejercicios junto a una silla o una encimera, mejor acompañada: es la forma de comunicar el riesgo de caídas sin decirlo en crudo (H61).',
      '**Limitación observada.** El bloque aeróbico solo puede usar ejercicios sentados (aeróbic de brazos, marcha y pedaleo sentado), porque caminar tiene impacto bajo y su tolerancia es nula. Es una decisión conservadora: el experto habría permitido caminar con apoyo. Además, esos ejercicios puntúan 0 porque la resistencia no es un objetivo prioritario; entran solo para cubrir el bloque.',
      'El resultado es **adecuado y seguro**, aunque más conservador que el criterio del experto en la parte aeróbica.',
    ]),

  ...jp(3, 'Hombre de 67 años activo y sano',
    'Hombre de 67 años, 1,75 m y 72 kg (IMC 23,5), activo, Borg 9 al caminar. Sin caídas ni enfermedades. Tiene pesas y bicicleta estática.',
    'Nivel de mantenimiento con intensidad vigorosa; regla por defecto AH10 (único uso de `salience`); variedad alta; sesiones de 60 minutos; filtro REF15.',
    [
      '**Perfil y solución.** Capacidad alta (6 puntos) y riesgo clínico bajo → mantenimiento: 5 sesiones de 60 minutos (lunes, martes, miércoles, viernes y sábado), Borg 12-14, intensidad máxima 2. Como ninguna regla da prioridad alta a ningún objetivo, se dispara AH10 y la resistencia y la fuerza pasan a ser objetivos generales (peso 2). Orden general (equilibrio → fuerza → resistencia) y reparto 15/25/60.',
      '**Ejercicios.** Solo se descarta lo que necesita piscina o banda elástica, y la gimnasia en silla (REF15). Entran los ejercicios más exigentes del catálogo: trote suave, subir y bajar un escalón, sentadilla con peso, press de hombros, y las actividades en grupo marcha nórdica y baile, que en una sesión de 60 minutos sí caben en el bloque aeróbico (25 minutos). Con variedad alta, las cinco sesiones son distintas. Las sesiones duran 60-61 minutos.',
      '**Corrección hecha a raíz de esta prueba.** En la primera ejecución aparecía la «gimnasia en silla en grupo» como actividad principal del lunes: puntuaba alto porque trabaja dos objetivos, y el filtro de intensidad solo pone un techo, no un mínimo. Se añadió el filtro REF15 a partir de H20 (las actividades sentado son para quien no puede estar de pie) y ahora se descarta, como se ve en la lista de descartados.',
      '**Limitaciones observadas.** (1) El bloque de equilibrio (15 %) se mantiene aunque no sea prioritario (el experto pide equilibrio al menos dos días incluso con riesgo bajo, H58); el sábado lo cubre «alcances sentado» con puntuación 0, que es poco adecuado para una persona tan activa. (2) Lunes y martes tienen ejercicios vigorosos los dos días; el experto pide no hacer dos sesiones intensas seguidas (H38), una restricción que no se ha implementado.',
      'El resultado es **adecuado** en volumen, intensidad y estructura; los dos detalles anteriores se recogen como mejoras.',
    ]),

  ...jp(4, 'Mujer de 88 años que no puede ponerse de pie',
    'Mujer de 88 años, 1,65 m y 60 kg (IMC 22), sedentaria, Borg 16. Sin caídas. Mueve los brazos pero no puede ponerse de pie. Hipertensión controlada. Sin material.',
    'Movilidad reducida (todo sentado y sin piernas); edad muy avanzada; tolerancia baja (30 minutos); variedad baja.',
    [
      '**Perfil.** Al no poder ponerse de pie, estabilidad `no_se_sostiene` y riesgo de caídas medio (también por la edad). Capacidad muy baja. Como no puede caminar, el Borg se interpreta como el de una actividad cotidiana equivalente: 16 da tolerancia baja, pero no lo bastante para derivar.',
      '**Solución abstracta.** Fase inicial; 30 minutos por la tolerancia baja (AH4) y Borg 10-12; 3 días (máximo 4 con 85 años o más); variedad baja (H46); revisión en 8 semanas. Orden cardiorrespiratorio por la hipertensión, con reparto de autonomía 30/30/40.',
      '**Ejercicios.** El filtro deja solo lo que se hace sentado y no requiere mover las piernas: se descartan 32 elementos del catálogo, incluidos la marcha y el pedaleo sentado. Cada sesión tiene respiración diafragmática y círculos de brazos o movilidad, equilibrio de tronco sentado (alcances o inclinaciones), aeróbic de brazos, fuerza de brazos con 1 serie y estiramientos de cuello, pecho y brazos. Lunes y viernes son idénticos, como pide el experto con 85 años o más. Las tres sesiones duran 30-31 minutos y los avisos indican hacer todo sentada en una silla estable.',
      '**Decisión de diseño.** Con todo su criterio, el experto derivaría a una persona que no se levanta sin ayuda (H20) para que la valoren en persona. Hemos preferido generar un programa sentado cuando no hay ningún otro motivo de riesgo (sin síntomas, hipertensión controlada), porque el enunciado pide tener en cuenta las limitaciones de movilidad. El sistema solo deriva por los tres motivos de la sección 4.7.',
      'Dentro de esa decisión, el resultado es **adecuado**: el programa es seguro, cabe en 30 minutos y solo usa lo que la persona puede mover.',
    ]),

  ...jp(5, 'Hombre de 76 años con cardiopatía y artrosis',
    'Hombre de 76 años, 1,72 m y 80 kg (IMC 27), activo, Borg 11. Sin caídas. Cardiopatía isquémica leve y artrosis de rodilla leve. Tiene banda elástica y acceso a piscina.',
    'Techo de Borg por enfermedad; contraindicaciones de dos grupos a la vez; orden cardiorrespiratorio; indicaciones para la artrosis; actividades con piscina.',
    [
      '**Solución abstracta.** Capacidad alta, pero dos enfermedades dan riesgo clínico medio → fase de mejora: 4 sesiones de 45 minutos y Borg 12-13. El techo de 13 lo imponen a la vez la cardiopatía (`borg_maximo` 13) y la edad: es un ejemplo de cómo se combinan las restricciones tomando la más baja (H55). La intensidad máxima es 1 (moderada).',
      '**Filtrado.** Se descartan la sentadilla con peso, el press de hombros y el trote por la cardiopatía, y subir y bajar un escalón por la artrosis (flexión profunda de rodilla e impacto, H47). La bicicleta estática, por falta de material, y la gimnasia en silla por REF15 (capacidad alta).',
      '**Semana.** Orden equilibrio → resistencia → fuerza (H42, cardiopatía) y reparto 30/30/40 (76 años). Los ejercicios indicados para la artrosis suben en la puntuación (REF5): movilidad articular y pedaleo sentado en el calentamiento, extensión de rodilla sentado y elevación lateral de pierna en la fuerza, estiramientos de cuádriceps e isquiotibiales. Avisos de la cardiopatía (medicación de rescate, parar con dolor en el pecho) y de la artrosis.',
      '**Comparación con el experto.** Su caso 4 (hombre de 76 años, infarto, artrosis de rodilla, activo) propone fase de mejora, Borg 11-13, aeróbico antes que fuerza y las mismas exclusiones (Valsalva, flexión de rodilla, impacto). La salida coincide en nivel, intensidad, orden y exclusiones.',
      '**Limitación observada.** La natación y el aquagym pasan el filtro, pero no se usan: en una sesión de 45 minutos el bloque aeróbico es de unos 9 minutos y las actividades (20-25 minutos) no se acortan. El experto haría que una actividad sustituyera una sesión o un día (H53); queda como mejora.',
      'El resultado es **adecuado**.',
    ]),

  ...jp(6, 'Mujer de 68 años con obesidad, diabetes y colesterol',
    'Mujer de 68 años, 1,65 m y 92 kg (IMC 33,8), moderadamente activa, Borg 13. Sin caídas. Diabetes tipo 2 moderada y colesterol alto leve. Tiene bicicleta estática.',
    'Programa de 6 días (4 completos y 2 ligeros); multimorbilidad metabólica; orden general con el bloque aeróbico más largo (60 %); uso del material.',
    [
      '**Solución abstracta.** Capacidad media y riesgo clínico medio → fase de mejora: 4 sesiones de 45 minutos y Borg 12-13. La enfermedad metabólica y la obesidad suman dos días ligeros y se llega a 6 días, por debajo del máximo de 7 en esta fase. Es el caso que cubre la parte alta del rango de días del enunciado: los días añadidos son ligeros, como pide el experto (H38). Orden general y reparto 15/25/60 (68 años, sin riesgo).',
      '**Semana.** Sesiones completas el lunes, martes, jueves y sábado; días ligeros el miércoles (paseo de 20 minutos) y el domingo (gimnasia en silla en grupo). Solo el viernes es de descanso, así que nunca pasa más de un día sin actividad (en diabéticos, el experto pide no más de dos, H44). En las sesiones completas el bloque aeróbico es el más largo: caminar a paso ligero o bicicleta estática de 15 minutos, que puntúan alto por estar indicados para la diabetes y el colesterol. La bicicleta entra porque la tiene; los ejercicios que necesitan piscina, pesas o banda se descartan.',
      '**Comparación con el experto.** Para «DM2 + obesidad» el experto propone 5 días y que el volumen extra vaya en días ligeros (H55). La salida sigue esa idea con 4 + 2. Aviso de la diabetes (glucosa antes de la sesión, revisar los pies).',
      'El resultado es **adecuado**.',
    ]),

  ...jp(7, 'Mujer de 80 años frágil con osteoporosis grave',
    'Mujer de 80 años, 1,58 m y 45 kg (IMC 18,0), sedentaria, Borg 15. Dos caídas en el último año. Osteoporosis grave y dolor lumbar crónico leve. Sin material.',
    'Fragilidad y riesgo de caídas alto; una enfermedad osteoarticular grave que limita pero no deriva; sesiones de 30 minutos; Borg 10-11; preferencia por actividades en grupo (REF12).',
    [
      '**Perfil.** Dos caídas → riesgo alto. Delgadez, sedentarismo y riesgo alto → frágil (3 de 4 criterios). La osteoporosis grave da riesgo clínico alto y tolerancia al impacto nula, pero no deriva: el sistema solo deriva por enfermedades cardiorrespiratorias o metabólicas no controladas, porque una enfermedad osteoarticular grave limita el ejercicio pero no lo impide.',
      '**Solución abstracta.** Fase inicial; 3 sesiones de 30 minutos (frágil, AH4); Borg 10-11 (techo de 11 por la fragilidad, H29); intensidad 0; variedad baja; revisión en 8 semanas (frágil, H26). Equilibrio, fuerza y flexibilidad con prioridad alta (riesgo de caídas, delgadez, osteoporosis y lumbalgia); reparto 30/40/30.',
      '**Ejercicios.** Se descartan 21 elementos. Las tres sesiones (lunes, miércoles y viernes, 31 minutos) repiten los ejercicios de equilibrio y fuerza de piernas con apoyo que más puntúan (extensión de cadera, elevación de talones, sentarse y levantarse: 9 puntos), con 1 serie; el aeróbico es sentado y los estiramientos favorecen la lumbalgia. No hay giros ni flexión de tronco (H47 para osteoporosis).',
      '**Actividades en grupo.** REF12 daría 2 puntos más a las actividades en grupo, pero ninguna pasa el filtro (todas tienen intensidad 1, impacto o requieren piscina). En su lugar, los avisos recomiendan un grupo con monitor o de prevención de caídas (H17), además de hacer los ejercicios con apoyo y acompañada.',
      '**Comparación con el experto.** Su caso 3 (mujer de 82 años, osteoporosis con fractura, una caída, bastón, frágil) propone fase inicial de 8-10 semanas, Borg 10-11, L-X-V de unos 37 minutos con equilibrio con apoyo de dos manos y 5 ejercicios de fuerza con 1 serie, sin flexión de columna ni impacto. La salida coincide en todo salvo en que el experto exige supervisión obligatoria, que el sistema no modela (solo la recomienda).',
      'El resultado es **adecuado**.',
    ]),

  ...jp(8, 'Hombre de 79 años con síntomas de alarma',
    'Hombre de 79 años, 1,70 m y 75 kg, sedentario, Borg 18 al caminar 10 minutos. Dos caídas. Ha tenido dolor en el pecho o mareos con el esfuerzo. Cardiopatía isquémica grave o no controlada y diabetes moderada.',
    'La salida alternativa: derivación al médico, con varios motivos a la vez; que no se ejecute el refinamiento.',
    [
      '**Resultado.** Se disparan las tres reglas de derivación: síntomas de alarma (H1), cardiopatía no controlada (H2) y capacidad muy baja (H20). Se listan los tres motivos, como hace el experto en su caso 7 («cinco motivos, cada uno suficiente»). Se muestra el perfil abstracto, que puede ser útil para el médico, y unas pautas mientras tanto. No se crean candidatos ni programa: los módulos FILTRADO y MONTAJE solo actúan si la opción es `programa`.',
      '**Cada motivo es suficiente por sí solo.** Como recomienda el experto, se ejecutaron tres variantes del mismo hombre con un solo motivo activo cada una (`pruebas/caso8a.txt`, `caso8b.txt` y `caso8c.txt`; en las demás respuestas, Borg 13, sin caídas, sin síntomas y sin enfermedades graves). Las tres derivan, cada una con su motivo:',
    ],
    [
      ...tbl(['Variante', 'Único motivo activo', 'Resultado (de pruebas/salida8x.txt)'], [
        ['8a', 'Síntomas de alarma = sí', 'derivar — H1 síntomas de alarma con el esfuerzo'],
        ['8b', 'Cardiopatía con gravedad 3', 'derivar — H2 enfermedad grave o no controlada: Cardiopatía isquémica'],
        ['8c', 'Borg 18 al caminar', 'derivar — H20 capacidad muy baja'],
      ], [1.2, 4, 7]),
      p('El resultado es **adecuado**: ante cualquier señal de riesgo, el sistema no genera ningún programa, que es lo que recomienda el experto («seguridad primero», H59).'),
    ]),
];

module.exports = { pruebas };
