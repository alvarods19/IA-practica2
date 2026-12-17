// Formalizacion: ontologia y razonamiento. Version 2 del informe
const path = require('path');
const { p, h1, h2, h3, bl, tbl, cap, img } = require('./lib');

const FIG = path.join(__dirname, '..', 'figuras');

const formal = [
  h1('4. Formalización'),
  p('Esta sección formaliza los conceptos y el proceso de resolución de la sección anterior. Primero presenta la ontología, que representa el conocimiento del dominio, y después el método de razonamiento con el que el sistema la utiliza.'),
  p('La ontología solo contiene conocimiento del dominio, independiente de cualquier persona concreta. Las heurísticas se representan como reglas, y las conclusiones intermedias sobre una persona, como su perfil, forman parte del razonamiento y no de la ontología.'),

  h2('4.1 Construcción de la ontología'),
  p('La ontología se construyó a partir de los conceptos de la sección 3.2 y de las heurísticas del experto. Para cada concepto se decidió si debía ser una clase, un atributo o una relación, con un criterio general: la ontología describe el dominio, no el razonamiento ni la forma de programarlo. A continuación se justifican las decisiones principales.'),

  h3('Selección de las clases'),
  p('Las clases corresponden a los conceptos del dominio que tienen identidad propia y se relacionan entre sí: la persona, la enfermedad, el objetivo y el ejercicio. `Objetivo` es una clase, y no un simple valor simbólico, porque tiene una relación propia: cada objetivo beneficia a determinadas enfermedades, y las reglas usan esa relación para decidir qué capacidades priorizar.'),
  p('La solución concreta también se representa con clases: `Programa`, `Sesion` y `EjercicioPrescrito`. El ejercicio prescrito se separa del ejercicio del catálogo porque describen cosas distintas. El ejercicio del catálogo describe cómo es el ejercicio; el prescrito, cuánto lo hace una persona concreta en una sesión concreta. Un mismo ejercicio puede aparecer prescrito con dosis distintas en varias sesiones y para varias personas.'),
  p('Algunos conceptos de la conceptualización no son clases. El riesgo de caídas, la fragilidad o la fase del programa son conclusiones sobre una persona y no conocimiento del dominio, así que se representan como hechos del razonamiento. Tampoco hay una clase para la persona abstracta: los datos concretos y el perfil abstracto describen a la misma persona, y duplicar la clase sería redundante. La obesidad no es una instancia de enfermedad porque se deduce del índice de masa corporal.'),

  h3('Jerarquía de clases'),
  p('La jerarquía se ha mantenido mínima: una subclase solo se justifica si tiene atributos o relaciones propios. En el prototipo, `Enfermedad` tenía las subclases `Cardiorrespiratoria`, `Metabolica` y `Osteoarticular`, que no añadían ningún atributo y existían solo para que las reglas pudieran consultar el grupo de una enfermedad. Dividir una clase para facilitar la programación es un error de diseño, de modo que las subclases se sustituyeron por el atributo funcional `grupo_patologico`. Este atributo conserva la misma restricción: cada enfermedad pertenece a un solo grupo.'),
  p('La única subclase es `Actividad`, que especializa `Ejercicio`. Se justifica por su atributo propio, `en_grupo`, que una regla usa para favorecer las actividades en grupo en personas frágiles, y porque el enunciado distingue los ejercicios de las actividades y deportes. Al heredar todos los atributos de `Ejercicio`, las actividades se filtran y se puntúan con las mismas reglas que los ejercicios.'),

  h3('Relaciones'),
  p('La relación entre persona y enfermedad tiene un atributo propio, la gravedad, que no pertenece a ninguna de las dos: la misma enfermedad puede estar controlada en una persona y no en otra. Por eso se reifica en la clase `Padecimiento`, que enlaza una persona con una enfermedad y guarda la gravedad.'),
  p('El conocimiento que vincula ejercicios y enfermedades se representa con relaciones entre instancias: `indicado_para` y `contraindicado_para`. Del mismo modo, `trabaja_objetivo` enlaza cada ejercicio con las capacidades que trabaja, y `beneficia_a` enlaza cada objetivo con las enfermedades a las que beneficia. Gracias a estas relaciones, las reglas no necesitan nombrar enfermedades ni ejercicios concretos.'),

  h3('Atributos'),
  p('Los atributos de `Ejercicio` describen cómo es cada ejercicio y no a quién se le debe dar: las fases en las que puede ir, su intensidad, la posición, el impacto, el material y las partes del cuerpo que exige mover. Se eligieron a partir de las características que el experto usa para elegir o descartar un ejercicio. Decidir si un ejercicio conviene a una persona corresponde a las reglas.'),
  p('Con el mismo criterio, el conocimiento propio de cada enfermedad se guarda en sus instancias: el techo de esfuerzo que impone y el aviso de seguridad que se muestra a quien la padece. Así, una sola regla genérica aplica el techo de cualquier enfermedad, y añadir una enfermedad nueva no obliga a escribir reglas.'),
  p('Los atributos con un conjunto cerrado de valores se definen como enumeraciones, y los numéricos, con su rango. Los que solo admiten un valor se han declarado funcionales.'),

  h3('Proceso de construcción'),
  p('La ontología se diseñó en Protégé y se tradujo a clases de CLIPS. La primera versión se exportó con owl2clips y su salida se corrigió a mano. Durante el desarrollo, el diseño se revisó a la vista de los errores típicos: se eliminaron las subclases de `Enfermedad` y se añadió la subclase `Actividad`. En la versión final, el fichero OWL se regeneró a partir de las clases de CLIPS para que los nombres de clases, propiedades e instancias coincidan exactamente en los dos lados. Cada clase, propiedad e instancia está documentada con un comentario.'),
  p('[[opcional: insertar aquí una captura de Protégé con la jerarquía de clases y las propiedades]]'),

  h2('4.2 Diagrama de la ontología'),
  img(path.join(FIG, 'ontologia.png'), 600, 432),
  cap('Figura 2. Clases de la ontología con sus atributos principales y sus relaciones. Las flechas llenas son propiedades de objeto, la flecha vacía indica una subclase y el asterisco, un atributo multivaluado.'),

  h2('4.3 Descripción de las clases'),
  p('Se describen los atributos de cada clase con sus valores, salvo los que no necesitan explicación.'),

  h3('Persona'),
  p('La persona que pide el programa. Es la única clase que se rellena con las respuestas del usuario.'),
  ...tbl(['Atributo', 'Tipo y valores', 'Significado'], [
    ['edad, altura_cm, peso_kg', 'entero 65-120; entero 100-220; real 30-250', 'Datos básicos.'],
    ['nivel_de_forma', 'sedentario | moderado | activo', 'Nivel de actividad física actual.'],
    ['nivel_borg', 'entero 6-20', 'Esfuerzo percibido al caminar 10 minutos a paso normal.'],
    ['num_caidas', 'entero ≥ 0', 'Caídas en los últimos 12 meses.'],
    ['zonas_moviles *', 'tren_superior, tren_inferior', 'Partes del cuerpo que puede mover. El tren inferior indica que puede ponerse de pie y dar unos pasos.'],
    ['sintomas_alarma', 'si | no', 'Dolor en el pecho, mareo o pérdida de conocimiento con el esfuerzo.'],
    ['material_disponible *', 'pesas, banda_elastica, bicicleta_estatica, piscina', 'Material e instalaciones de que dispone, además de una silla.'],
    ['padece *', '→ Padecimiento', 'Enfermedades que tiene, cada una con su gravedad.'],
  ], [3, 4, 6]),

  h3('Enfermedad'),
  p('Enfermedad crónica que condiciona el ejercicio. Sus instancias son conocimiento del dominio.'),
  ...tbl(['Atributo', 'Tipo y valores', 'Significado'], [
    ['grupo_patologico', 'cardiorrespiratorio | metabolico | osteoarticular', 'Grupo al que pertenece. Determina, entre otras cosas, el orden de la parte principal y si una gravedad máxima obliga a derivar.'],
    ['borg_maximo', 'entero 6-20; 20 por defecto', 'Techo de esfuerzo que impone la enfermedad (H29).'],
    ['aviso', 'texto', 'Instrucción de seguridad que se muestra a quien la padece (H60).'],
  ], [3, 4, 6]),

  h3('Padecimiento'),
  p('Relación reificada entre una persona y una enfermedad.'),
  ...tbl(['Atributo', 'Tipo y valores', 'Significado'], [
    ['enfermedad', '→ Enfermedad', 'Enfermedad que padece la persona.'],
    ['gravedad', 'entero 0-3', '0 controlada, 1 leve, 2 moderada, 3 grave o no controlada.'],
  ], [3, 4, 6]),

  h3('Objetivo'),
  ...tbl(['Atributo', 'Tipo y valores', 'Significado'], [
    ['nombre', 'resistencia | fortalecimiento_muscular | equilibrio | flexibilidad', 'Capacidad física.'],
    ['beneficia_a *', '→ Enfermedad', 'Enfermedades para las que trabajar este objetivo es beneficioso.'],
  ], [3, 4, 6]),

  h3('Ejercicio'),
  p('Elemento del catálogo de ejercicios.'),
  ...tbl(['Atributo', 'Tipo y valores', 'Significado'], [
    ['nombre, descripcion', 'texto', 'Lo que se muestra al usuario.'],
    ['fases_posibles *', 'calentamiento, principal, estiramiento', 'Partes de la sesión en las que puede ir.'],
    ['intensidad', '0 ligera | 1 moderada | 2 vigorosa', 'Esfuerzo que exige.'],
    ['duracion_base', 'minutos', 'Duración de referencia.'],
    ['repeticiones_base', 'entero; 0 si va por tiempo', 'Repeticiones por serie en los ejercicios de fuerza.'],
    ['zonas_requeridas *', 'tren_superior, tren_inferior', 'Partes del cuerpo que hay que poder mover para hacerlo.'],
    ['posicion', 'sentado | apoyo_estable | de_pie', 'Sentado, de pie con apoyo o de pie sin apoyo.'],
    ['impacto', 'nulo | bajo | alto', 'Impacto sobre articulaciones y huesos.'],
    ['material *', 'pesas, banda_elastica, bicicleta_estatica, piscina', 'Material que necesita; vacío si basta con una silla.'],
    ['trabaja_objetivo *', '→ Objetivo', 'Capacidades que trabaja.'],
    ['indicado_para *', '→ Enfermedad', 'Enfermedades para las que es especialmente recomendable.'],
    ['contraindicado_para *', '→ Enfermedad', 'Enfermedades con las que no se debe hacer (H47).'],
  ], [3, 4, 6]),

  h3('Actividad'),
  p('Subclase de `Ejercicio` que representa una actividad o deporte. Hereda todos sus atributos y añade `en_grupo` (si | no), que indica si la actividad se practica en grupo. Además, las actividades se tratan de forma distinta al montar las sesiones: no se acortan para encajar en un bloque y son la parte principal de los días ligeros.'),

  h3('Programa, Sesion y EjercicioPrescrito'),
  p('Representan la solución concreta. Se crean durante el montaje y no tienen instancias en la ontología.'),
  ...tbl(['Clase', 'Atributos', 'Significado'], [
    ['Programa', 'para (→ Persona), nivel (inicial | mejora | mantenimiento), dias_por_semana (3-7), duracion_sesion (30-90), intensidad_maxima (0-2), borg_min, borg_max (6-20), semanas_revision, sesiones * (→ Sesion)', 'Programa semanal de una persona.'],
    ['Sesion', 'dia_semana (0 lunes … 6 domingo), tipo (completa | ligera), duracion_total, ejercicios * (→ EjercicioPrescrito)', 'Lo que se hace un día.'],
    ['EjercicioPrescrito', 'ejercicio (→ Ejercicio), fase, duracion, series, repeticiones', 'Un ejercicio del catálogo con la dosis para esta persona.'],
  ], [2.5, 6, 4]),

  h2('4.4 Instancias del dominio'),
  p('**Enfermedades.** Hay ocho: tres de cada grupo, salvo el metabólico, que tiene dos.'),
  ...tbl(['Instancia', 'Grupo', 'Techo de Borg', 'Aviso'], [
    ['Hipertensión arterial', 'cardiorrespiratorio', '13', 'No hacer la sesión con 160/100 o más; no aguantar la respiración al hacer fuerza.'],
    ['Cardiopatía isquémica', 'cardiorrespiratorio', '13', 'Llevar la medicación de rescate; parar con dolor u opresión en el pecho.'],
    ['EPOC', 'cardiorrespiratorio', '14', 'Llevar el inhalador; parar si falta el aire hasta no poder hablar.'],
    ['Diabetes tipo 2', 'metabólico', '—', 'Medir la glucosa antes (< 100 tomar azúcar; > 250 no hacer la sesión); revisar los pies.'],
    ['Colesterol alto', 'metabólico', '—', '—'],
    ['Osteoporosis', 'osteoarticular', '—', 'No doblar ni girar la espalda con peso; evitar saltos y golpes.'],
    ['Artrosis (rodilla o cadera)', 'osteoarticular', '—', 'No doblar del todo las rodillas; si duele más de 2 horas después, menos repeticiones.'],
    ['Dolor lumbar crónico', 'osteoarticular', '—', 'Espalda recta, sin movimientos bruscos.'],
  ], [3, 2.5, 1.5, 6]),
  p('**Objetivos.** Hay cuatro, relacionados con las enfermedades mediante `beneficia_a`. La resistencia beneficia a la hipertensión, la cardiopatía, la EPOC, la diabetes y el colesterol. El fortalecimiento beneficia a la diabetes, la osteoporosis, la artrosis y la lumbalgia. El equilibrio beneficia a la osteoporosis, y la flexibilidad, a la osteoporosis, la artrosis y la lumbalgia.'),
  p('**Catálogo.** Contiene 39 ejercicios y 8 actividades. Por fases, hay 7 ejercicios de calentamiento, 36 elementos posibles en la parte principal y 8 estiramientos. Los de la parte principal son 8 aeróbicos, 13 de fuerza, 7 de equilibrio y las 8 actividades. Cada elemento tiene sus contraindicaciones e indicaciones según las marcas de exclusión de H47. El Anexo B contiene el catálogo completo.'),

  h2('4.5 Método de resolución'),
  p('El método elegido es la **clasificación heurística**, con un **refinamiento constructivo** para obtener la solución concreta. La elección se basa en tres razones:'),
  ...bl([
    'Es la forma de razonar del experto, que primero clasifica a la persona y después aplica a cada clase sus criterios.',
    'El espacio de soluciones abstractas es pequeño: dos opciones, tres fases y un número limitado de valores para los días, los minutos, el esfuerzo y los objetivos. Es el escenario adecuado para asociar perfiles con soluciones.',
    'La solución concreta, en cambio, no se puede enumerar, porque hay demasiadas combinaciones de ejercicios. Por eso se construye en el refinamiento, combinando ejercicios bajo restricciones de tiempo, estructura y variedad.',
  ]),
  p('La figura 3 muestra el esquema del método y la etapa en que se resuelve cada subproblema de la sección 3.5. La obtención de datos produce los datos concretos de la persona. La caracterización corresponde a la abstracción, que genera el perfil. La valoración de la seguridad y la determinación de los parámetros forman la asociación heurística, que genera la solución abstracta. Si esta indica una derivación, el proceso termina; si no, el refinamiento, formado por la selección de ejercicios y la construcción de las sesiones, genera el programa. Por último, la presentación muestra el resultado y su justificación.'),
  img(path.join(FIG, 'clasificacion-heuristica.png'), 600, 331),
  cap('Figura 3. Esquema de la clasificación heurística aplicada al problema. En cursiva, los subproblemas que se resuelven en cada etapa.'),

  h2('4.6 Abstracción de datos'),
  p('La abstracción convierte los datos de la persona en el perfil abstracto. Se limita a describir a la persona. Por ejemplo, el atributo `estabilidad` indica si la persona se sostiene de pie con seguridad, pero la consecuencia sobre los ejercicios se decide en el refinamiento. La tabla siguiente define cada atributo del perfil.'),
  ...tbl(['Atributo del perfil', 'Se obtiene de', 'Valores y criterio', 'Heur.'], [
    ['franja_edad', 'edad', 'joven 65-74, avanzada 75-84, muy_avanzada ≥ 85', '—'],
    ['tolerancia_esfuerzo', 'nivel_borg', 'alta ≤ 11, media 12-14, baja 15-17, muy_baja ≥ 18', 'H11'],
    ['imc', 'peso, altura', 'delgado < 18,5, saludable < 25, sobrepeso < 30, obesidad ≥ 30', 'SEEDO'],
    ['riesgo_caidas', 'caídas, edad, movilidad', 'alto: ≥ 2 caídas, o 1 caída con ≥ 85 años; medio: 1 caída, ≥ 85 años o no puede ponerse de pie; bajo: el resto', 'H15, H16'],
    ['capacidad_funcional', 'forma, tolerancia, movilidad', 'Suma de puntos: forma 0-2, tolerancia media 1 o alta 2, zonas móviles 0-2. Hasta 1 muy_baja; hasta 3 baja; hasta 5 media; 6 alta. Una persona sedentaria tiene como máximo capacidad baja.', 'H11, H24, H25'],
    ['riesgo_clinico', 'padecimientos', 'alto: alguna gravedad 3 o ≥ 3 enfermedades; medio: alguna gravedad 2 o 2 enfermedades; bajo: el resto', 'H56'],
    ['grupos_patologicos', 'padecimientos', 'Grupos de las enfermedades que padece', '—'],
    ['tolerancia_impacto', 'enfermedades, IMC, edad', 'nula: osteoarticular de gravedad ≥ 2 o ≥ 85 años; baja: alguna osteoarticular, sobrepeso u obesidad, o 75-84 años; normal: el resto', 'H47'],
    ['perfil_fragilidad', 'edad, IMC, forma, riesgo de caídas', 'Criterios cumplidos entre cuatro (≥ 85 años, delgadez, sedentarismo, riesgo alto): 0 no_fragil, 1-2 pre_fragil, 3-4 fragil', 'H13'],
    ['estabilidad', 'movilidad, riesgo de caídas', 'no_se_sostiene si no puede ponerse de pie; inestable con riesgo medio o alto; estable en el resto', 'H17'],
  ], [3, 3, 8, 1.6], { size: 16 }),

  h2('4.7 Asociación heurística'),
  p('La asociación relaciona el perfil con una solución abstracta. Primero resuelve la seguridad y, si hay programa, fija sus parámetros.'),
  p('**Seguridad.** Se deriva al médico si hay síntomas de alarma, si alguna enfermedad cardiorrespiratoria o metabólica es grave o no está controlada, o si la tolerancia al esfuerzo es muy baja (H1, H2, H20). Se registran todos los motivos que se cumplen. Si no se cumple ninguno, se genera programa.'),
  p('**Fase.** La fase es inicial si la capacidad funcional es baja o muy baja, si el riesgo clínico es alto o si la persona es frágil. Es de mantenimiento si la capacidad es alta y el riesgo clínico, bajo. En el resto de casos es de mejora (H24, H25).'),
  p('**Volumen.** Cada fase tiene un volumen de partida: tres sesiones de 40 minutos en la fase inicial, cuatro de 45 en la de mejora y cinco de 60 en la de mantenimiento (H36). Las sesiones se acortan a 45 minutos a partir de los 85 años y a 30 minutos en personas frágiles o con tolerancia baja (H37). Las enfermedades metabólicas y la obesidad añaden un día ligero cada una, sin superar el máximo de días del perfil: cuatro a partir de 85 años, cinco en la fase inicial o con fragilidad y siete en el resto (H37, H38).'),
  p('**Intensidad.** El rango de esfuerzo de partida depende de la fase: 10-12 en la inicial, 12-13 en la de mejora y 12-14 en la de mantenimiento. Sobre él actúan varios techos: 11 para personas frágiles, 12 con tolerancia baja, 13 a partir de 75 años y el propio de cada enfermedad. Prevalece el techo más bajo y, si el límite inferior del rango lo supera, se rebaja hasta el techo (H29, H55). El techo final determina la intensidad máxima de los ejercicios: ligera hasta 12, moderada con 13 y vigorosa a partir de 14 (H28).'),
  p('**Objetivos prioritarios.** El equilibrio es prioritario si hay riesgo de caídas, y también lo son los objetivos que benefician a las enfermedades de la persona. El sobrepeso prioriza la resistencia, y la delgadez, la fuerza y la flexibilidad. La flexibilidad está siempre presente con prioridad mínima. Si ningún objetivo resulta prioritario, se trabajan la resistencia y la fuerza como objetivos generales (H17, H33, H58).'),
  p('**Estructura de la parte principal.** La parte principal se divide en tres bloques: equilibrio, fuerza y resistencia, en este orden. Con una enfermedad cardiorrespiratoria, la resistencia pasa por delante de la fuerza (H42). Entre los 65 y los 74 años, sin fragilidad ni riesgo de caídas, el tiempo se reparte en un 15 % para el equilibrio, un 25 % para la fuerza y un 60 % para la resistencia; en el resto de casos, en un 30 %, un 40 % y un 30 % (H34, H43).'),
  p('**Variedad y revisión.** Las sesiones no varían en la fase inicial, a partir de 85 años, con fragilidad o con riesgo de caídas alto, porque estas personas aprenden mejor repitiendo (H46). La revisión del programa se fija a las 4, 6 u 8 semanas en la fase inicial, según la edad y la fragilidad, y a las 12 semanas en las demás fases (H26, H60).'),
  p('Todos los ajustes son **monótonos**: solo pueden reducir un valor, nunca aumentarlo. Así el resultado no depende del orden en que se apliquen y, cuando hay varias enfermedades, prevalece siempre la restricción más fuerte, como pide el experto (H55).'),

  h2('4.8 Refinamiento'),
  p('El refinamiento concreta la solución abstracta en ejercicios. En esta etapa se usan a la vez los datos concretos de la persona, como sus enfermedades, su movilidad o su material, y el perfil y la solución abstracta. Consta de tres pasos.'),
  p('**Filtrado.** Cada ejercicio del catálogo es un candidato. Se descarta, anotando el motivo, en cualquiera de estos casos:', { keepNext: true }),
  ...bl([
    'está contraindicado para alguna enfermedad de la persona;',
    'su intensidad supera la máxima permitida;',
    'requiere mover una parte del cuerpo que la persona no puede mover;',
    'su impacto supera el que la persona tolera;',
    'se hace de pie sin apoyo y la persona es inestable, o no se hace sentado y la persona no se sostiene de pie;',
    'necesita material del que la persona no dispone;',
    'es una actividad adaptada para hacer sentado y la persona tiene capacidad alta y es estable.',
  ]),
  p('**Puntuación.** Cada candidato válido suma el peso de cada objetivo prioritario que trabaja, que es 3, 2 o 1 según la prioridad; 2 puntos por cada enfermedad de la persona para la que está indicado; 1 punto si su intensidad es la máxima permitida, porque da un estímulo suficiente; y 2 puntos si es una actividad en grupo y la persona es frágil o tiene riesgo de caídas alto.'),
  p('**Montaje.** Las sesiones completas se reparten en días alternos y los días ligeros ocupan los días libres, empezando por el sábado. Cada sesión se llena fase a fase: el calentamiento ocupa en torno al 15 % del tiempo, la parte principal llega hasta el 85 % y los estiramientos completan la sesión. En las sesiones completas, la parte principal se divide en los tres bloques de la asociación, con su orden y su porcentaje. En cada paso se añade el mejor candidato que cabe: el de mayor puntuación una vez descontada una penalización por las veces que ya se ha usado en la semana, que es más fuerte cuando la variedad es alta. Los días ligeros solo admiten ejercicios de intensidad ligera y tienen una actividad como parte principal.'),
  p('El montaje es un algoritmo **voraz** guiado por la puntuación y por las restricciones de tiempo. Es suficiente porque las restricciones son locales a cada bloque y la penalización por uso reparte los mejores ejercicios entre los días de la semana. Corresponde a la parte de propuesta del esquema de proponer y revisar que sigue el experto. La revisión se reduce a comprobar, al cerrar cada sesión, que su duración y sus fases son correctas.'),

  h2('4.9 Decisiones de diseño recomendadas por el experto'),
  p('Varias decisiones de diseño se tomaron siguiendo las recomendaciones del experto cuando se le plantearon alternativas:'),
  ...bl([
    '**Escala de Borg como única medida de intensidad.** El experto desaconsejó el control por frecuencia cardiaca, poco fiable en muchas personas mayores por los betabloqueantes, la fragilidad o la edad muy avanzada.',
    '**Derivación como salida alternativa.** Con síntomas de alarma o una enfermedad no controlada no debe darse ningún programa, ni siquiera uno suave, sino pautas de actividad cotidiana y la recomendación de consultar al médico.',
    '**Mínimo de tres sesiones de 30 minutos.** La fase inicial y los perfiles frágiles usan este mínimo, con el esfuerzo fraccionado en bloques de cinco minutos. Los casos que necesitarían sesiones más cortas se derivan.',
    '**Días sexto y séptimo ligeros.** Permiten llegar a siete días semanales sin sobrecargar a la persona.',
    '**Sesiones de 60 minutos como máximo.** Las sesiones más largas solo se justifican con objetivos de volumen que el sistema no pregunta (H39).',
    '**Orden fijo de la parte principal.** El equilibrio va al principio, cuando la persona está menos cansada, y el orden entre fuerza y resistencia depende de la enfermedad.',
    '**Variedad según el perfil.** Las personas en fase inicial, frágiles o mayores de 85 años aprenden mejor repitiendo la misma sesión durante las primeras semanas.',
    '**Comunicación del riesgo mediante instrucciones.** El riesgo de caídas no se comunica en crudo, sino mediante indicaciones como hacer los ejercicios junto a una silla estable o acompañado.',
    '**Fecha de revisión.** El programa caduca y debe revisarse antes de la fecha prevista si hay una caída, un ingreso o un cambio de medicación.',
  ]),
];

module.exports = { formal };
