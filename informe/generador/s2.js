// Conceptualizacion (alto nivel: sin ontologia ni codigo)
const { p, h1, h2, h3, bl, nl, tbl, cap } = require('./lib');

const concep = [
  h1('3. Conceptualización'),
  p('En esta fase se describe el problema a alto nivel: cómo se obtuvo el conocimiento, qué conceptos maneja el dominio, en qué subproblemas se divide, qué se pregunta al usuario y cómo se resuelve de manera informal. Las clases, los atributos y el código se dejan para las secciones 4 y 5.'),

  h2('3.1 Adquisición del conocimiento: entrevista al experto'),
  p('El experto es un LLM configurado con un **prompt de rol** (Anexo A) que le pide actuar como fisioterapeuta especializado en ejercicio para personas mayores, responder solo a partir de los documentos cargados (D1-D5), citar la página de la que sale cada dato e indicar cuándo una respuesta es criterio propio y no está en los documentos. La herramienta fue [[herramienta, p. ej. NotebookLM]], que restringe las respuestas a las fuentes cargadas y reduce las respuestas inventadas.'),
  p('La entrevista se hizo en **seis rondas** (R1-R6), de lo general a lo concreto:'),
  ...tbl(['Ronda', 'Tema', 'Qué se obtuvo'], [
    ['R1', 'Decisiones y datos mínimos', 'Qué decide el experto y en qué orden; qué datos son imprescindibles; cuándo no recomendaría ejercicio sin médico; qué hace si falta un dato.'],
    ['R2', 'Perfiles, fases e intensidad', 'Opción por perfil funcional, escala de Borg y rangos por fase, criterios de fase inicial / mejora / mantenimiento, riesgo de caídas.'],
    ['R3', 'Abstracción y ejercicios', 'Preguntas que sustituyen a las pruebas físicas, estimación de la capacidad, características de los ejercicios para elegirlos o descartarlos, objetivos.'],
    ['R4', 'Multimorbilidad y volumen', 'Cómo combinar enfermedades con recomendaciones opuestas; cómo elegir días y duración; qué recortar si falta tiempo.'],
    ['R5', 'Caso paso a paso', 'Flujo completo de resolución con una persona nueva y comprobaciones antes de entregar el programa.'],
    ['R6', 'Casos y correcciones', 'Siete casos resueltos por el experto, que sirven de referencia para los juegos de prueba, y correcciones a respuestas anteriores.'],
  ], [1, 3, 8]),
  p('Después de cada ronda se registraron las respuestas y, al final, se elaboró una **síntesis por bloques** con las heurísticas numeradas (H1-H61), el flujo de resolución y las decisiones de diseño que recomendó el experto. Las preguntas más relevantes están en el Anexo A. Las respuestas dudosas se contrastaron con un segundo LLM; las discrepancias entre documentos las resolvió el propio experto (por ejemplo, el orden fuerza/aeróbico: los documentos dan órdenes distintos para frágiles y para cardiópatas, y el experto lo resolvió en función de la enfermedad).'),

  h2('3.2 Conceptos del dominio'),
  ...bl([
    '**Persona mayor.** Alguien de 65 años o más. Lo relevante para el ejercicio es su edad, su composición corporal (peso y altura), su nivel de actividad, cuánto le cuesta un esfuerzo estándar, su movilidad, sus caídas recientes, si tiene síntomas de alarma con el esfuerzo y el material del que dispone.',
    '**Enfermedad crónica.** Condiciona el ejercicio de tres formas: limita la intensidad (cada enfermedad cardiorrespiratoria tiene un techo de esfuerzo), prohíbe ciertos ejercicios (contraindicaciones) y hace recomendables otros (indicaciones). Se agrupan en cardiorrespiratorias, metabólicas y osteoarticulares, porque cada grupo tiene consecuencias parecidas. Cada persona la padece con una **gravedad** (controlada, leve, moderada o grave/no controlada).',
    '**Ejercicio.** Elemento del catálogo con una o varias partes de la sesión en las que puede ir, una intensidad, una duración o un número de repeticiones de referencia, la posición en que se hace (sentado, de pie con apoyo, de pie sin apoyo), el impacto que produce, el material que necesita y las capacidades que trabaja.',
    '**Actividad o deporte.** Un tipo de ejercicio más largo y con entidad propia (paseo, marcha nórdica, natación, aquagym, tai chi, baile, gimnasia en silla, golf) que puede sustituir o complementar a los ejercicios. Algunas se hacen **en grupo**, lo que aporta supervisión y compañía.',
    '**Objetivo.** Capacidad física que se quiere mejorar: **resistencia**, **fortalecimiento muscular**, **equilibrio** y **flexibilidad**. Cada objetivo beneficia a unas enfermedades concretas (la resistencia a la hipertensión y la diabetes, el equilibrio a la osteoporosis…).',
    '**Programa semanal.** Lo que entrega el sistema: un nivel (fase inicial, de mejora o de mantenimiento), un número de días, una duración por sesión, un rango de esfuerzo en la escala de Borg y una fecha de revisión.',
    '**Sesión.** Lo que se hace un día: calentamiento, parte principal y estiramientos. Puede ser **completa** o **ligera** (30 minutos, con una actividad suave como parte principal).',
    '**Escala de Borg (6-20).** Escala de esfuerzo percibido: 6 es ningún esfuerzo, 11 ligero, 13 algo duro, 15 duro y 20 máximo. El experto la usa como referencia para la intensidad (H28).',
    '**Derivación.** Salida alternativa al programa: la persona no debe empezar sin una valoración médica.',
  ]),

  h2('3.3 Problemas y subproblemas'),
  p('El problema general («generar un programa de ejercicio adecuado») se descompone en subproblemas que se resuelven en orden. Cada uno usa el resultado de los anteriores:'),
  ...tbl(['#', 'Subproblema', 'Pregunta que responde', 'Resultado'], [
    ['S1', 'Obtención de datos', '¿Qué sabemos de la persona?', 'Datos concretos: edad, peso, caídas, enfermedades con su gravedad…'],
    ['S2', 'Caracterización (abstracción)', '¿Cómo es esta persona en términos que use el experto?', 'Perfil: franja de edad, tolerancia al esfuerzo, IMC, riesgo de caídas, capacidad funcional, riesgo clínico, tolerancia al impacto, fragilidad, estabilidad.'],
    ['S3', 'Seguridad', '¿Puede empezar un programa sin ver al médico?', 'Programa o derivación (con sus motivos).'],
    ['S4', 'Parámetros del programa', '¿Cuánto ejercicio, con qué intensidad y con qué prioridades?', 'Nivel, días completos y ligeros, minutos, rango de Borg, intensidad máxima, objetivos prioritarios, orden y reparto de la parte principal, variedad y revisión.'],
    ['S5', 'Selección de ejercicios', '¿Qué ejercicios del catálogo son aptos y cuáles convienen más?', 'Lista de ejercicios válidos con una puntuación; lista de descartados con su motivo.'],
    ['S6', 'Construcción de las sesiones', '¿Qué se hace cada día y cuánto tiempo?', 'Programa semanal con sesiones, fases, ejercicios, minutos, series y repeticiones.'],
    ['S7', 'Presentación y explicación', '¿Cómo se comunica el resultado?', 'Listado por pantalla con la justificación y los avisos personales.'],
  ], [1, 4, 6, 9]),

  h2('3.4 Información que se pide al usuario'),
  p('Uno de los errores típicos de este tipo de sistemas es hacer demasiadas preguntas. El experto proponía un cuestionario muy completo (PAR-Q de 7 preguntas, medicación, tensión arterial, pruebas de silla, equilibrio y marcha, criterios de fragilidad…). Se ha reducido a **once preguntas**, cada una con al menos un uso en el razonamiento:'),
  ...tbl(['Pregunta', 'Respuesta', 'Para qué se usa'], [
    ['Edad', '65-120 años', 'Franja de edad → riesgo de caídas, fragilidad, techo de esfuerzo, duración máxima, reparto de la parte principal.'],
    ['Altura y peso', 'cm y kg', 'Índice de masa corporal → tolerancia al impacto, fragilidad (delgadez), objetivos, días ligeros.'],
    ['Nivel de actividad actual', 'sedentario / moderado / activo', 'Capacidad funcional y fragilidad.'],
    ['Esfuerzo que nota al caminar 10 min a paso normal', 'Borg 6-20', 'Tolerancia al esfuerzo → capacidad; derivación si es casi máximo.'],
    ['Caídas en los últimos 12 meses', 'número', 'Riesgo de caídas → equilibrio prioritario, ejercicios con apoyo, actividades en grupo.'],
    ['¿Puede mover los brazos con normalidad?', 'sí / no', 'Movilidad: descarta ejercicios que requieren el tren superior.'],
    ['¿Puede ponerse de pie y dar unos pasos, aunque sea con ayuda?', 'sí / no', 'Movilidad y estabilidad: si no, todo el programa es sentado.'],
    ['¿Dolor en el pecho, mareos o pérdidas de conocimiento con el esfuerzo?', 'sí / no', 'Resumen del PAR-Q: si es sí, derivación (H1).'],
    ['Material e instalaciones (además de una silla)', 'lista: pesas, banda elástica, bicicleta estática, piscina', 'Descarta los ejercicios que necesitan algo que no tiene.'],
    ['Enfermedades', 'lista de 8', 'Contraindicaciones, indicaciones, techo de esfuerzo, objetivos, orden de la parte principal, avisos.'],
    ['Gravedad de cada enfermedad', '0 controlada … 3 grave o no controlada', 'Riesgo clínico, tolerancia al impacto y derivación (H2).'],
  ], [5, 4, 9]),

  h2('3.5 Alcance: qué conocimiento del experto se ha incorporado'),
  p('La síntesis de la entrevista contiene mucho más conocimiento del que cabe en una práctica académica. Se ha seleccionado el que da un sistema completo y coherente sin disparar el número de preguntas ni de reglas:'),
  ...tbl(['Incorporado', 'Heurísticas'], [
    ['Derivación al médico por síntomas de alarma, enfermedad no controlada o capacidad muy baja', 'H1, H2, H11, H20'],
    ['Escala de Borg 6-20, rango objetivo por fase, techos por edad y por enfermedad, combinación de techos', 'H28, H29, H55'],
    ['Días y minutos por fase, máximos por edad y fragilidad, días ligeros por perfil metabólico', 'H36, H37, H38, H39'],
    ['Orden y reparto del tiempo de la parte principal (equilibrio, fuerza, resistencia)', 'H34, H42, H43'],
    ['Riesgo de caídas y sus consecuencias (equilibrio, apoyo, grupo)', 'H15, H16, H17, H23'],
    ['Contraindicaciones de los ejercicios por enfermedad (marcas de exclusión)', 'H47'],
    ['Preferencias para elegir ejercicios; material disponible', 'H48, H54'],
    ['Variedad según el perfil, avisos personales y fecha de revisión', 'H26, H46, H60, H61'],
  ], [7, 2]),
  p('Se ha dejado fuera, de forma deliberada: el PAR-Q completo, la medicación y la tensión arterial (se resumen en la pregunta de síntomas de alarma y en la gravedad de cada enfermedad); las pruebas funcionales y la SPPB estimada (la capacidad se estima con el nivel de actividad, el Borg y la movilidad); la zona de frecuencia cardiaca (el control se hace solo con Borg, que el experto acepta como método único en mayores, H31); el programa provisional sin autorización médica y la supervisión obligatoria; la fase distinta por componente; y los 14 objetivos de salud del experto, que se reducen a los cuatro componentes físicos del enunciado. Estas exclusiones se recogen como limitaciones en la sección 7.'),

  h2('3.6 Metodología de resolución a alto nivel'),
  p('El experto razona en dos etapas, y así se ha resuelto el problema:'),
  ...nl([
    '**Clasificación heurística** (subproblemas S2-S4). Primero se **abstraen** los datos de la persona en categorías cualitativas («riesgo de caídas alto», «tolerancia al esfuerzo media»…). Después, una **asociación heurística** relaciona ese perfil con una solución abstracta: programa o derivación, nivel, número de días, minutos, rango de esfuerzo, objetivos prioritarios. El experto lo describe así: «primero clasifico a la persona y después aplico las tablas de cada clase».',
    '**Refinamiento con montaje constructivo** (subproblemas S5-S6). La solución abstracta se concreta en ejercicios: se **descartan** los no aptos, se **ordenan** los aptos según su idoneidad y se **construyen** las sesiones día a día, fase a fase, eligiendo en cada momento el mejor ejercicio que cabe. El experto lo llama «proponer una semana y revisarla»: la solución no está en una lista cerrada de programas, sino que se construye combinando elementos bajo restricciones.',
  ]),
  p('El resultado se muestra **por pantalla** como un listado de ejercicios organizado por días y fases, precedido del perfil y de las decisiones tomadas.'),

  h2('3.7 Resolución informal: un ejemplo'),
  p('Para ilustrar el proceso, así resolvería el sistema (y el experto) el caso de una **mujer de 70 años, 1,60 m y 78 kg, sedentaria, que nota un esfuerzo de 13 al caminar 10 minutos, sin caídas, con hipertensión y diabetes leves**, sin material en casa (es el juego de prueba JP1):'),
  ...nl([
    '**Datos.** Se le hacen las once preguntas.',
    '**Abstracción.** 70 años → franja joven (65-74). IMC 30,5 → obesidad. Borg 13 → tolerancia media. Sedentaria → capacidad baja (una persona sedentaria siempre empieza por la fase inicial, H24). Sin caídas y puede caminar → riesgo bajo y estable. Dos enfermedades leves → riesgo clínico medio. Grupos: cardiorrespiratorio (hipertensión) y metabólico (diabetes).',
    '**Seguridad.** No tiene síntomas de alarma, ninguna enfermedad es grave y caminar no le supone un esfuerzo casi máximo → se genera programa.',
    '**Parámetros.** Fase inicial → 3 sesiones de 40 minutos y Borg 10-12 (H36, H29). Por la diabetes y la obesidad, dos días ligeros más (H37) → 5 días. Techo de Borg 12 → solo ejercicios de intensidad ligera. Objetivos: resistencia (hipertensión, diabetes, sobrepeso) y fuerza (diabetes), con la flexibilidad siempre presente. Como tiene una enfermedad cardiorrespiratoria, en la parte principal el aeróbico va antes que la fuerza (H42); por la edad, el reparto es 15 % equilibrio, 60 % resistencia y 25 % fuerza (H43).',
    '**Selección.** Se descartan la sentadilla con peso y el press de hombros (contraindicados con hipertensión por el esfuerzo con apnea), los ejercicios de intensidad moderada o vigorosa y los que necesitan material que no tiene. Los demás se puntúan: caminar a ritmo suave suma por trabajar la resistencia y por estar indicado para hipertensión y diabetes.',
    '**Construcción.** Lunes, miércoles y viernes, sesiones completas de 40 minutos; martes y sábado, días ligeros de 30 minutos con una actividad suave (gimnasia en silla en grupo) como parte principal. Cada sesión empieza con marcha suave o pedaleo sentado, sigue con equilibrio, aeróbico (un paseo de 20 minutos o caminar y aeróbic de brazos) y fuerza, y termina con respiración y estiramientos.',
    '**Presentación.** Se muestran las decisiones, los ejercicios descartados y por qué, el programa y los avisos (no hacer la sesión con tensión de 160/100 o más; medir la glucosa antes; revisar el programa en 4 semanas).',
  ]),

  h2('3.8 Ejemplos de conocimiento experto'),
  p('Algunas de las heurísticas obtenidas en la entrevista, tal como las formuló el experto (la lista completa de las que usa el sistema, con la regla que las implementa, está en el Anexo C):'),
  ...tbl(['Código', 'Heurística', 'Fuente'], [
    ['H1', 'Si tiene dolor torácico con la actividad, dolor torácico reciente o mareo / pérdida de conocimiento → no hay programa hasta la valoración médica; solo pautas de actividad cotidiana.', 'D5 + criterio del experto'],
    ['H16', 'Riesgo de caída alto si: 2 o más caídas, caída con lesión o síncope, andador, marcha muy lenta, no se levanta ni con brazos, o 2 o más criterios de riesgo moderado.', 'Criterio del experto'],
    ['H17', 'Con riesgo moderado o alto, equilibrio en todas las sesiones. Con riesgo alto, de pie solo con apoyo y recomendar un grupo de prevención de caídas.', 'D1, D4'],
    ['H24', 'Fase inicial si cumple cualquiera de: sedentario, menos de 5.000 pasos, frágil o dependiente… Ante criterios discrepantes, la fase más baja.', 'D5'],
    ['H29', 'Rango de Borg por fase: inicial 10-12 (frágil 10-11), mejora 12-13, mantenimiento 12-14. Techo por edad. Si hay enfermedad manda su rango (cardiopatía 11-13, HTA 12-13, EPOC 11-14). El techo final es el mínimo de todos.', 'D1, D5'],
    ['H38', '6-7 días solo si los días añadidos son ligeros (paseo con Borg ≤ 11 + movilidad). Como máximo 5 días en fase inicial, frágiles o 85 años o más.', 'D5, D2'],
    ['H42', 'Orden de la parte principal: equilibrio → fuerza → aeróbico. Con cardiopatía, insuficiencia cardiaca o EPOC: aeróbico antes que fuerza.', 'D1, D5'],
    ['H43', 'Reparto fuerza / equilibrio / aeróbico de la parte principal: ≈ 25/15/60 en 65-74 años y ≈ 40/30/30 con 85 o más o frágiles.', 'Criterio del experto'],
    ['H46', 'Sin variedad (sesiones iguales) en fase inicial, con 85 años o más, frágiles o riesgo alto, durante las primeras semanas.', 'D2 + criterio del experto'],
    ['H47', 'Se excluye todo ejercicio con una marca activa: HTA, cardiopatía o EPOC → sin Valsalva; osteoporosis → sin flexión de columna ni impacto; artrosis de rodilla → sin flexión profunda ni impacto.', 'D1, D4, D5'],
  ], [1.2, 8, 2]),
  p('El experto también señaló qué umbrales son **criterio propio** y no están validados por los documentos (cortes de fragilidad, criterios de riesgo de caída, techos por edad, reparto del tiempo). Se indica en la columna «Fuente».'),
];

module.exports = { concep };
