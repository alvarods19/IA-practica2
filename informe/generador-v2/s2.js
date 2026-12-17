// Conceptualizacion (alto nivel: sin ontologia ni codigo). Version 2 del informe
const path = require('path');
const { p, h1, h2, bl, nl, tbl, cap, img } = require('./lib');

const FIG = path.join(__dirname, '..', 'figuras');

const concep = [
  h1('3. Conceptualización'),
  p('Esta sección describe el problema a alto nivel: cómo se obtuvo el conocimiento, qué conceptos intervienen, en qué subproblemas se divide y cómo se resuelve. La representación formal y el código se tratan en las secciones 4 y 5.'),

  h2('3.1 Adquisición del conocimiento'),
  p('El experto es un modelo de lenguaje configurado con un **prompt de rol** que le pide actuar como fisioterapeuta especializado en ejercicio para personas mayores. El prompt le indica que responda solo a partir de los documentos D1-D5, que cite la página de cada dato y que señale cuándo una respuesta es criterio propio. Se usó [[herramienta, p. ej. NotebookLM]], que limita las respuestas a las fuentes cargadas y reduce así las respuestas inventadas. El Anexo A reproduce el prompt y las preguntas principales.'),
  p('La entrevista se hizo en **seis rondas**, de lo general a lo concreto. La primera estableció qué decide el experto, en qué orden, con qué datos mínimos y en qué casos no recomendaría ejercicio sin valoración médica. La segunda trató los perfiles funcionales, la escala de Borg, las fases del programa y el riesgo de caídas. La tercera se centró en cómo sustituir las pruebas físicas por preguntas y en qué características de un ejercicio sirven para elegirlo o descartarlo. La cuarta abordó la combinación de enfermedades con recomendaciones opuestas y el reparto de días y minutos. En la quinta el experto resolvió paso a paso el caso de una persona nueva, y en la sexta resolvió siete casos que después sirvieron de referencia para los juegos de prueba.'),
  p('Las respuestas de cada ronda se registraron y, al final, se sintetizaron por bloques en 61 heurísticas numeradas (H1-H61), un flujo de resolución y un conjunto de recomendaciones de diseño. Las respuestas dudosas se contrastaron con un segundo modelo de lenguaje. Cuando los documentos se contradecían, se pidió al experto que resolviera la discrepancia. Así ocurrió, por ejemplo, con el orden entre el trabajo de fuerza y el aeróbico, que los documentos proponen de forma distinta para personas frágiles y para personas con cardiopatía.'),

  h2('3.2 Conceptos del dominio'),
  ...bl([
    '**Persona mayor.** Persona de 65 años o más. Para prescribir ejercicio importan su edad, su peso y su altura, su nivel de actividad, el esfuerzo que le supone una actividad estándar, su movilidad, sus caídas recientes, los síntomas que nota al hacer esfuerzo y el material del que dispone.',
    '**Enfermedad crónica.** Condiciona el ejercicio de tres formas: limita la intensidad del esfuerzo, impide ciertos ejercicios, que quedan contraindicados, y hace recomendables otros. Las enfermedades se agrupan en cardiorrespiratorias, metabólicas y osteoarticulares, porque cada grupo tiene consecuencias parecidas. Cada persona padece la enfermedad con una **gravedad**: controlada, leve, moderada o grave.',
    '**Ejercicio.** Elemento del catálogo. Se caracteriza por las partes de la sesión en las que puede ir, su intensidad, su duración o su número de repeticiones de referencia, la posición en que se hace, el impacto que produce, el material que necesita y las capacidades que trabaja.',
    '**Actividad.** Ejercicio más largo y con entidad propia, como el paseo, la natación, el tai chi o el baile. Puede sustituir o complementar a los ejercicios, y algunas actividades se hacen **en grupo**, lo que aporta supervisión y compañía.',
    '**Objetivo.** Capacidad física que se quiere mejorar: **resistencia**, **fortalecimiento muscular**, **equilibrio** o **flexibilidad**. Trabajar cada objetivo resulta beneficioso para determinadas enfermedades.',
    '**Riesgo de caídas.** Probabilidad de que la persona sufra una caída. El experto la estima a partir de las caídas previas, la edad y la movilidad, y condiciona la posición de los ejercicios y la importancia del equilibrio.',
    '**Fragilidad.** Estado de pérdida de reserva física que hace a la persona más vulnerable. Se reconoce por criterios como la edad muy avanzada, la delgadez, el sedentarismo o las caídas repetidas.',
    '**Escala de Borg.** Escala de esfuerzo percibido que va de 6, ningún esfuerzo, a 20, esfuerzo máximo. El experto la usa como referencia de la intensidad.',
    '**Programa semanal.** Resultado del sistema. Se define por la fase en que se encuentra la persona, que puede ser inicial, de mejora o de mantenimiento; el número de días; la duración de las sesiones; el rango de esfuerzo y la fecha de revisión.',
    '**Sesión.** Lo que se hace un día: calentamiento, parte principal y estiramientos. Puede ser **completa** o **ligera**. Una sesión ligera dura 30 minutos y tiene una actividad suave como parte principal.',
    '**Derivación.** Salida alternativa al programa, cuando la persona no debe empezar sin una valoración médica.',
  ]),

  h2('3.3 Heurísticas del experto'),
  p('El conocimiento obtenido del experto tiene forma de **heurísticas**: reglas prácticas que relacionan características de la persona con decisiones sobre el programa. La tabla siguiente recoge algunas de las más representativas, tal como las formuló el experto. El Anexo C relaciona todas las que usa el sistema con las reglas que las implementan.'),
  ...tbl(['Código', 'Heurística', 'Fuente'], [
    ['H1', 'Si tiene dolor torácico con la actividad, dolor torácico reciente o mareo o pérdida de conocimiento, no hay programa hasta la valoración médica; solo pautas de actividad cotidiana.', 'D5 y criterio del experto'],
    ['H16', 'Riesgo de caída alto si: 2 o más caídas, caída con lesión o síncope, andador, marcha muy lenta, no se levanta ni con brazos, o 2 o más criterios de riesgo moderado.', 'Criterio del experto'],
    ['H17', 'Con riesgo moderado o alto, equilibrio en todas las sesiones. Con riesgo alto, de pie solo con apoyo y recomendar un grupo de prevención de caídas.', 'D1, D4'],
    ['H24', 'Fase inicial si cumple cualquiera de estos criterios: sedentario, menos de 5.000 pasos, frágil o dependiente. Ante criterios discrepantes, la fase más baja.', 'D5'],
    ['H29', 'Rango de Borg por fase: inicial 10-12, o 10-11 si es frágil; mejora 12-13; mantenimiento 12-14. Techo por edad. Si hay enfermedad, manda su rango: cardiopatía 11-13, hipertensión 12-13, EPOC 11-14. El techo final es el mínimo de todos.', 'D1, D5'],
    ['H38', 'Programas de 6 o 7 días solo si los días añadidos son ligeros: paseo con Borg 11 o menos y movilidad. Como máximo 5 días en fase inicial, en frágiles o con 85 años o más.', 'D5, D2'],
    ['H42', 'Orden de la parte principal: equilibrio, fuerza y aeróbico. Con cardiopatía, insuficiencia cardiaca o EPOC, el aeróbico antes que la fuerza.', 'D1, D5'],
    ['H43', 'Reparto del tiempo de la parte principal entre fuerza, equilibrio y aeróbico: 25/15/60 entre 65 y 74 años; 40/30/30 con 85 años o más o con fragilidad.', 'Criterio del experto'],
    ['H46', 'Sesiones iguales, sin variedad, durante las primeras semanas en fase inicial, con 85 años o más, en frágiles o con riesgo de caídas alto.', 'D2 y criterio del experto'],
    ['H47', 'Se excluye todo ejercicio con una marca activa. Hipertensión, cardiopatía o EPOC: sin maniobra de Valsalva. Osteoporosis: sin flexión de columna ni impacto. Artrosis de rodilla: sin flexión profunda ni impacto.', 'D1, D4, D5'],
  ], [1.2, 8, 2]),
  p('El experto distinguió entre las heurísticas respaldadas por los documentos y las que son criterio propio, como los umbrales de fragilidad, los criterios de riesgo de caídas, los techos de esfuerzo por edad y el reparto del tiempo. La columna «Fuente» recoge esta distinción.'),

  h2('3.4 Alcance del conocimiento'),
  p('La síntesis de la entrevista contiene más conocimiento del que cabe en una práctica académica. Se ha seleccionado el que permite un sistema completo y coherente sin aumentar en exceso el número de preguntas ni de reglas. El sistema incorpora:'),
  ...bl([
    'los criterios de derivación al médico (H1, H2, H11, H20);',
    'el control de la intensidad con la escala de Borg, con un rango por fase y techos por edad y por enfermedad (H28, H29, H55);',
    'el número de días y la duración de las sesiones según la fase, la edad y la fragilidad, con días ligeros para el perfil metabólico (H36-H39);',
    'el orden y el reparto del tiempo de la parte principal entre equilibrio, fuerza y resistencia (H34, H42, H43);',
    'el riesgo de caídas y sus consecuencias sobre el programa (H15-H17, H23);',
    'las contraindicaciones de los ejercicios por enfermedad (H47);',
    'las preferencias para elegir ejercicios y el material disponible (H48, H54);',
    'la variedad de las sesiones, los avisos personales y la fecha de revisión (H26, H46, H60, H61).',
  ]),
  p('El resto se ha excluido de forma deliberada. El cuestionario PAR-Q completo, la medicación y la tensión arterial se resumen en una pregunta sobre síntomas de alarma y en la gravedad de cada enfermedad. Las pruebas funcionales se sustituyen por una estimación de la capacidad a partir del nivel de actividad, el esfuerzo percibido y la movilidad. La intensidad se controla solo con la escala de Borg, sin zonas de frecuencia cardiaca, porque el experto la acepta como método único en personas mayores (H31). Tampoco se modelan el programa provisional sin autorización médica, la supervisión obligatoria ni una fase distinta para cada componente del programa. Por último, los catorce objetivos de salud que propuso el experto se reducen a las cuatro capacidades físicas del enunciado. La sección 7 recoge estas exclusiones como limitaciones.'),

  h2('3.5 Descomposición del problema'),
  p('El problema general se descompone en siete subproblemas que se resuelven en secuencia, de modo que cada uno parte del resultado de los anteriores. La figura 1 muestra la descomposición y los aspectos que resuelve cada subproblema.'),
  img(path.join(FIG, 'descomposicion.png'), 560, 410),
  cap('Figura 1. Descomposición del problema en subproblemas, en orden de resolución.'),
  p('**Obtención de datos.** Recoge la información de la persona mediante un cuestionario breve: datos físicos, nivel de actividad, esfuerzo percibido, caídas, movilidad, síntomas de alarma, material disponible y enfermedades con su gravedad. Son datos concretos y, en su mayoría, numéricos.'),
  p('**Caracterización de la persona.** Traduce los datos a las categorías cualitativas con las que razona el experto: franja de edad, índice de masa corporal, tolerancia al esfuerzo, capacidad funcional, riesgo de caídas, riesgo clínico, tolerancia al impacto, fragilidad y estabilidad. Este subproblema solo describe a la persona; todavía no decide nada sobre el programa.'),
  p('**Valoración de la seguridad.** Decide si la persona puede empezar un programa sin valoración médica. Hay tres motivos para derivarla: síntomas de alarma con el esfuerzo, una enfermedad cardiorrespiratoria o metabólica grave o no controlada y una capacidad de esfuerzo muy baja. Cada motivo es suficiente por sí solo, y si se cumplen varios se recogen todos. Si se deriva, la resolución pasa directamente a la presentación del resultado.'),
  p('**Determinación de los parámetros.** Fija las características globales del programa: la fase, el número de sesiones completas y ligeras, su duración, el rango de esfuerzo admitido, las capacidades físicas prioritarias y la estructura de la parte principal, es decir, el orden de sus bloques y el tiempo de cada uno. Cuando varias características de la persona imponen límites distintos, prevalece siempre el más restrictivo.'),
  p('**Selección de ejercicios.** Determina qué ejercicios del catálogo son aptos para la persona y cuáles le convienen más. Primero descarta los que no son aptos por contraindicación, intensidad, movilidad, impacto, estabilidad o material. Después ordena los restantes según su adecuación a los objetivos prioritarios y a las enfermedades de la persona.'),
  p('**Construcción de las sesiones.** Asigna las sesiones a los días de la semana y las llena fase a fase con los ejercicios más adecuados que caben en el tiempo disponible, con la dosis de cada uno. Es un subproblema constructivo: la solución no se elige de una lista cerrada, sino que se compone respetando restricciones de duración, estructura y variedad.'),
  p('**Presentación del resultado.** Muestra el programa o la derivación, junto con la justificación de las decisiones y los avisos de seguridad personales.'),

  h2('3.6 Datos de entrada'),
  p('Un error frecuente en este tipo de sistemas es hacer demasiadas preguntas. El experto proponía un cuestionario muy completo, con el PAR-Q, la medicación, la tensión arterial, pruebas de levantarse de la silla, de equilibrio y de marcha, y criterios de fragilidad. Se ha reducido a **once preguntas**, y cada una interviene en al menos una decisión del sistema. Se agrupan en cinco bloques:'),
  ...bl([
    '**Datos personales:** edad, altura y peso. Determinan la franja de edad y el índice de masa corporal, que influyen en casi todas las decisiones.',
    '**Condición física:** nivel de actividad habitual y esfuerzo que la persona nota al caminar diez minutos a paso normal, expresado en la escala de Borg. Sirven para estimar su capacidad funcional y su tolerancia al esfuerzo.',
    '**Movilidad y caídas:** número de caídas en el último año, si puede mover los brazos con normalidad y si puede ponerse de pie y dar unos pasos, aunque sea con ayuda. Determinan el riesgo de caídas, la estabilidad y los ejercicios que la persona puede hacer.',
    '**Salud:** si tiene dolor en el pecho, mareos o pérdidas de conocimiento con el esfuerzo, qué enfermedades crónicas padece y con qué gravedad. Intervienen en la valoración de la seguridad, en la intensidad y en la selección de ejercicios.',
    '**Entorno:** material e instalaciones de que dispone, además de una silla. Las opciones son pesas, banda elástica, bicicleta estática y piscina.',
  ]),
  p('Las enfermedades se eligen de una lista de ocho, y la gravedad se indica con cuatro niveles: controlada, leve, moderada y grave o no controlada.'),

  h2('3.7 Metodología de resolución'),
  p('La forma de razonar del experto sugiere el método. Según sus propias palabras, primero clasifica a la persona y después aplica los criterios de cada clase. Por eso el problema se resuelve en dos etapas:'),
  ...nl([
    '**Clasificación heurística.** Los datos de la persona se abstraen en categorías cualitativas, como un riesgo de caídas alto o una tolerancia al esfuerzo media. Después, una asociación heurística relaciona ese perfil con una solución abstracta: programa o derivación y, si hay programa, su fase, sus días, sus minutos, su intensidad y sus objetivos. Esta etapa cubre la caracterización, la valoración de la seguridad y la determinación de los parámetros.',
    '**Refinamiento con montaje constructivo.** La solución abstracta se concreta en ejercicios: se descartan los no aptos, se ordenan los demás por idoneidad y se construyen las sesiones día a día y fase a fase. El experto describe este paso como proponer una semana y revisarla. Esta etapa cubre la selección de ejercicios y la construcción de las sesiones.',
  ]),
  p('El resultado se muestra por pantalla como un listado de ejercicios organizado por días y fases, precedido del perfil de la persona y de las decisiones tomadas.'),

  h2('3.8 Proceso de resolución'),
  p('A continuación se describe de manera informal cómo se resuelve un caso, siguiendo el orden de los subproblemas.'),
  p('**Cuestionario.** El sistema hace las once preguntas en un orden fijo. Las respuestas numéricas se validan dentro de su rango, las respuestas de lista se introducen de una en una y, por cada enfermedad, se pregunta su gravedad.'),
  p('**Perfil de la persona.** Con las respuestas se construye el perfil. Algunos rasgos se obtienen directamente de un dato, como la franja de edad o la tolerancia al esfuerzo, que depende del esfuerzo percibido al caminar. Otros combinan varios datos: la capacidad funcional suma el nivel de actividad, la tolerancia al esfuerzo y la movilidad, y la fragilidad cuenta cuántos criterios cumple la persona entre la edad muy avanzada, la delgadez, el sedentarismo y el riesgo de caídas alto.'),
  p('**Seguridad.** Antes de decidir nada sobre el ejercicio se comprueban los motivos de derivación. Si se cumple alguno, el sistema muestra los motivos y unas pautas de actividad cotidiana, y no genera programa.'),
  p('**Parámetros.** La fase se deduce de la capacidad funcional, el riesgo clínico y la fragilidad, y cada fase tiene unos valores de partida de días, minutos y esfuerzo. Sobre ellos se aplican ajustes que solo pueden reducirlos: la edad muy avanzada, la fragilidad o una tolerancia baja acortan las sesiones, y la edad y cada enfermedad imponen un techo de esfuerzo. Las enfermedades metabólicas y la obesidad añaden días ligeros. Las capacidades prioritarias se deducen del riesgo de caídas, las enfermedades y el peso, y la estructura de la parte principal depende de la edad, la fragilidad y la presencia de una enfermedad cardiorrespiratoria.'),
  p('**Ejercicios.** Cada ejercicio del catálogo se compara con la persona y con los parámetros. Se descarta si está contraindicado para alguna de sus enfermedades, si es más intenso de lo permitido, si exige mover una parte del cuerpo que la persona no mueve, si tiene más impacto del que tolera, si exige más estabilidad de la que tiene o si necesita material del que no dispone. Los restantes reciben una puntuación según los objetivos prioritarios que trabajan y las enfermedades para las que están indicados.'),
  p('**Semana.** Las sesiones completas se colocan en días alternos y los días ligeros en los días libres. Cada sesión se llena en orden: calentamiento, parte principal por bloques y estiramientos. En cada paso se elige el ejercicio de mayor puntuación que cabe en el tiempo restante. Para variar las sesiones se penalizan los ejercicios ya usados en la semana; la penalización es menor en los perfiles que, según el experto, se benefician de repetir las mismas sesiones.'),
  p('Como ejemplo, se considera una mujer de 70 años, de 1,60 m y 78 kg, sedentaria, que nota un esfuerzo de 13 al caminar, sin caídas y con hipertensión y diabetes leves. Su perfil la sitúa en la franja de 65 a 74 años, con obesidad, tolerancia al esfuerzo media, capacidad baja por ser sedentaria, riesgo de caídas bajo y riesgo clínico medio. No hay motivos de derivación. Le corresponde la fase inicial: tres sesiones de 40 minutos con un esfuerzo de 10 a 12 en la escala de Borg, más dos días ligeros por la diabetes y la obesidad. La hipertensión hace que el trabajo aeróbico preceda al de fuerza y descarta los ejercicios de fuerza con carga, como la sentadilla con peso. El resultado son sesiones completas el lunes, el miércoles y el viernes, y días ligeros el martes y el sábado. Este caso corresponde al juego de prueba JP1.'),
];

module.exports = { concep };
