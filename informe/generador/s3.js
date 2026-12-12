// Formalizacion: ontologia y razonamiento
const { p, h1, h2, h3, bl, nl, tbl, cap, img } = require('./lib');

const formal = [
  h1('4. Formalización'),
  p('En esta fase los conceptos se convierten en una **ontología** (clases, atributos y relaciones) y el método de resolución se concreta en términos de esas estructuras. La ontología recoge el **conocimiento del dominio**, que no depende de ninguna persona concreta; las **heurísticas** se guardan en las reglas (sección 5) y las **conclusiones intermedias** del razonamiento (el perfil abstracto, la solución abstracta…) no forman parte de la ontología, porque describen el razonamiento sobre una persona y no el dominio.'),

  h2('4.1 Construcción de la ontología'),
  p('La ontología se diseñó en **Protégé 5** (OWL, formato RDF/XML) y se tradujo a clases de CLIPS (COOL). Se siguieron estos pasos:'),
  ...nl([
    '**Enumerar los términos** que aparecen en la conceptualización y en la entrevista (persona, enfermedad, ejercicio, objetivo, sesión…) y decidir cuáles son clases y cuáles atributos.',
    '**Definir las clases y su jerarquía.** Se buscó una jerarquía mínima: una subclase solo se crea si tiene atributos o relaciones propios que la superclase no tiene.',
    '**Definir las propiedades de objeto** (relaciones entre clases) con su dominio y su rango: `padece`, `enfermedad`, `beneficia_a`, `trabaja_objetivo`, `indicado_para`, `contraindicado_para`, `para`, `sesiones`, `ejercicios` y `ejercicio`.',
    '**Definir las propiedades de datos** con su tipo, su rango numérico o su lista de valores permitidos (`owl:oneOf`), y marcar como **funcionales** las que solo pueden tener un valor (36 de 38).',
    '**Crear las instancias** del conocimiento del dominio: 8 enfermedades, 4 objetivos y 47 ejercicios y actividades (59 individuos).',
    '**Documentar** cada clase, propiedad e individuo con un `rdfs:comment`.',
    '**Traducir a CLIPS.** La primera versión se exportó con *owl2clips* y su salida se corrigió a mano (tipos, valores permitidos, multislots). Desde la segunda versión se mantienen los dos lados sincronizados: los nombres de clases, slots e instancias coinciden exactamente, porque las reglas los usan.',
    '**Revisar el diseño** a la vista de los errores típicos (secciones 4.5 y 5.11): se eliminaron tres subclases de `Enfermedad` que no aportaban nada y se añadió la subclase `Actividad`, que sí tiene una propiedad propia.',
  ]),
  p('[[opcional: insertar aquí una captura de Protégé con la jerarquía de clases y las propiedades (pestañas Classes / Object properties)]]'),

  h2('4.2 Diagrama de la ontología'),
  img('/home/alvaro/IA-practica2/informe/figuras/ontologia.png', 600, 432),
  cap('Figura 1. Clases de la ontología con sus atributos principales y sus relaciones. Las flechas llenas son propiedades de objeto; la flecha vacía indica subclase; * indica un atributo multivaluado.'),

  h2('4.3 Descripción de las clases'),
  p('Se describen los atributos de cada clase con sus valores. No se explican los atributos obvios (edad, nombre…).'),

  h3('Persona'),
  p('La persona que pide el programa. Es la única clase que se rellena con las respuestas del usuario.'),
  ...tbl(['Atributo', 'Tipo y valores', 'Significado'], [
    ['edad, altura_cm, peso_kg', 'entero 65-120; entero 100-220; real 30-250', 'Datos básicos.'],
    ['nivel_de_forma', 'sedentario | moderado | activo', 'Nivel de actividad física actual.'],
    ['nivel_borg', 'entero 6-20', 'Esfuerzo percibido al caminar 10 minutos a paso normal.'],
    ['num_caidas', 'entero ≥ 0', 'Caídas en los últimos 12 meses.'],
    ['zonas_moviles *', 'tren_superior, tren_inferior', 'Partes del cuerpo que puede mover (tren inferior = puede ponerse de pie y dar unos pasos).'],
    ['sintomas_alarma', 'si | no', 'Dolor en el pecho, mareo o pérdida de conocimiento con el esfuerzo.'],
    ['material_disponible *', 'pesas, banda_elastica, bicicleta_estatica, piscina', 'Material e instalaciones que tiene, además de una silla.'],
    ['padece *', '→ Padecimiento', 'Enfermedades que tiene, cada una con su gravedad.'],
  ], [3, 4, 6]),

  h3('Enfermedad'),
  p('Enfermedad crónica que condiciona el ejercicio. Sus instancias son conocimiento del dominio (no dependen de la persona).'),
  ...tbl(['Atributo', 'Tipo y valores', 'Significado'], [
    ['grupo_patologico', 'cardiorrespiratorio | metabolico | osteoarticular (funcional)', 'Grupo al que pertenece; determina, por ejemplo, el orden de la parte principal o si una gravedad 3 obliga a derivar.'],
    ['borg_maximo', 'entero 6-20 (20 por defecto)', 'Techo de esfuerzo que impone la enfermedad (H29).'],
    ['aviso', 'texto', 'Instrucción de seguridad que se muestra a quien la padece (H60).'],
  ], [3, 4, 6]),

  h3('Padecimiento'),
  p('Relación entre una persona y una enfermedad, con un atributo propio. No puede ser un atributo de `Persona` ni de `Enfermedad`, porque la gravedad depende de los dos: la misma enfermedad puede estar controlada en una persona y no en otra. Es una **relación reificada**.'),
  ...tbl(['Atributo', 'Tipo y valores', 'Significado'], [
    ['enfermedad', '→ Enfermedad', 'Qué enfermedad es.'],
    ['gravedad', 'entero 0-3', '0 controlada, 1 leve, 2 moderada, 3 grave o no controlada.'],
  ], [3, 4, 6]),

  h3('Objetivo'),
  ...tbl(['Atributo', 'Tipo y valores', 'Significado'], [
    ['nombre', 'resistencia | fortalecimiento_muscular | equilibrio | flexibilidad', 'Capacidad física.'],
    ['beneficia_a *', '→ Enfermedad', 'Enfermedades para las que trabajar este objetivo es beneficioso. Con esta relación, las reglas priorizan objetivos sin conocer cada enfermedad por su nombre.'],
  ], [3, 4, 6]),

  h3('Ejercicio'),
  p('Elemento del catálogo. Los atributos describen cómo es el ejercicio, no a quién se le da: esa decisión es de las reglas.'),
  ...tbl(['Atributo', 'Tipo y valores', 'Significado'], [
    ['nombre, descripcion', 'texto', 'Lo que se muestra al usuario.'],
    ['fases_posibles *', 'calentamiento, principal, estiramiento', 'Partes de la sesión en las que puede ir.'],
    ['intensidad', '0 ligera | 1 moderada | 2 vigorosa', 'Esfuerzo que exige (se compara con el techo de Borg).'],
    ['duracion_base', 'minutos', 'Duración de referencia.'],
    ['repeticiones_base', 'entero (0 si va por tiempo)', 'Repeticiones por serie en los ejercicios de fuerza.'],
    ['zonas_requeridas *', 'tren_superior, tren_inferior', 'Qué hay que poder mover para hacerlo.'],
    ['posicion', 'sentado | apoyo_estable | de_pie', 'Cómo se hace: sentado, de pie con apoyo (silla, encimera, agua) o de pie sin apoyo.'],
    ['impacto', 'nulo | bajo | alto', 'Impacto sobre articulaciones y huesos.'],
    ['material *', 'pesas, banda_elastica, bicicleta_estatica, piscina', 'Lo que necesita (vacío si basta con una silla).'],
    ['trabaja_objetivo *', '→ Objetivo', 'Capacidades que trabaja.'],
    ['indicado_para *', '→ Enfermedad', 'Enfermedades para las que es especialmente recomendable.'],
    ['contraindicado_para *', '→ Enfermedad', 'Enfermedades con las que no se debe hacer (marcas de exclusión de H47).'],
  ], [3, 4, 6]),

  h3('Actividad (subclase de Ejercicio)'),
  p('Actividad o deporte (paseo, natación, tai chi…). Hereda todos los atributos de `Ejercicio`, de modo que se filtra, se puntúa y se coloca en las sesiones con las mismas reglas. Tiene un atributo propio, `en_grupo` (si | no), que usa la regla REF12: con fragilidad o riesgo de caídas alto se prefieren las actividades en grupo, porque dan supervisión y compañía (H17, H23). Además, las actividades se tratan de forma distinta al montar las sesiones: no se acortan para encajar en un bloque y son la parte principal de los días ligeros.'),

  h3('Programa, Sesion y EjercicioPrescrito'),
  p('Son la **solución concreta**. Se crean durante el montaje y no tienen instancias en la ontología.'),
  ...tbl(['Clase', 'Atributos', 'Significado'], [
    ['Programa', 'para (→ Persona), nivel (inicial | mejora | mantenimiento), dias_por_semana (3-7), duracion_sesion (30-90), intensidad_maxima (0-2), borg_min, borg_max (6-20), semanas_revision, sesiones * (→ Sesion)', 'Programa semanal de una persona.'],
    ['Sesion', 'dia_semana (0 lunes … 6 domingo), tipo (completa | ligera), duracion_total, ejercicios * (→ EjercicioPrescrito)', 'Lo que se hace un día.'],
    ['EjercicioPrescrito', 'ejercicio (→ Ejercicio), fase, duracion, series, repeticiones', 'Un ejercicio del catálogo con la dosis para esta persona. Separa el ejercicio genérico (catálogo) de su uso concreto, que cambia de una persona a otra.'],
  ], [2.5, 6, 4]),

  h2('4.4 Instancias del dominio'),
  p('**Enfermedades.** Ocho, tres de cada grupo salvo el metabólico. La obesidad no es una instancia porque se deduce del IMC.'),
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
  p('**Objetivos.** Cuatro, con la relación `beneficia_a`: la resistencia beneficia a hipertensión, cardiopatía, EPOC, diabetes y colesterol; el fortalecimiento, a diabetes, osteoporosis, artrosis y lumbalgia; el equilibrio, a la osteoporosis; y la flexibilidad, a osteoporosis, artrosis y lumbalgia.'),
  p('**Catálogo.** 39 ejercicios y 8 actividades. Por fases: 7 de calentamiento (respiración, movilidad, marcha sentado, pedaleo sentado…), 36 posibles en la parte principal (8 aeróbicos, 13 de fuerza con los bloques A/B del experto, 7 de equilibrio y las 8 actividades) y 8 estiramientos. Cada uno tiene sus contraindicaciones e indicaciones según las marcas de exclusión de H47. La tabla completa está en el Anexo B.'),

  h2('4.5 Decisiones de diseño de la ontología'),
  ...bl([
    '**Sin subclases de Enfermedad.** En el prototipo, `Enfermedad` tenía las subclases `Cardiorrespiratoria`, `Metabolica` y `Osteoarticular`, sin ningún atributo propio; existían solo para que las reglas pudieran preguntar por el grupo. Es un error típico: dividir una clase para facilitar la programación. Se sustituyeron por el atributo funcional `grupo_patologico`, que conserva la misma restricción (cada enfermedad pertenece a un solo grupo).',
    '**Subclase Actividad.** Se justifica porque tiene un atributo propio (`en_grupo`) que una regla usa, y porque el enunciado distingue los ejercicios de las actividades y deportes.',
    '**Padecimiento como clase.** La gravedad es un atributo de la relación persona-enfermedad, no de ninguna de las dos.',
    '**El conocimiento de las enfermedades está en la ontología.** El techo de Borg, el aviso y las contraindicaciones están en las instancias, no en las reglas. Así, una regla genérica («si padece una enfermedad con techo T, el techo del programa no pasa de T») sirve para todas, y añadir una enfermedad no obliga a escribir reglas nuevas.',
    '**Sin clases para el problema abstracto.** No hay una «persona abstracta»: el perfil y la solución abstracta son hechos intermedios del razonamiento (sección 4.6).',
  ]),

  h2('4.6 Razonamiento: clasificación heurística'),
  p('El método elegido es la **clasificación heurística** con un **refinamiento constructivo**. Se eligió porque es como razona el experto (clasifica primero a la persona y aplica después las tablas de cada clase) y porque el espacio de soluciones abstractas es pequeño (tres niveles, un número de días y minutos, unos objetivos), mientras que el programa concreto se construye combinando muchos ejercicios bajo restricciones. El esquema es:'),
  ...tbl(['Datos concretos', '→ Abstracción →', 'Perfil abstracto', '→ Asociación →', 'Solución abstracta', '→ Refinamiento →', 'Solución concreta'], [
    ['Persona y sus padecimientos', '', 'perfil', '', 'solución, objetivos prioritarios, bloques', '', 'Programa, sesiones y ejercicios prescritos'],
  ], [3, 2, 2.5, 2, 3, 2, 3], { size: 16 }),

  h3('4.6.1 Abstracción de datos'),
  p('Convierte los datos de la persona en categorías cualitativas que el experto usa para razonar. La abstracción **solo describe a la persona**: no decide nada sobre los ejercicios. Por ejemplo, `estabilidad = inestable` dice que la persona no se sostiene de pie con seguridad; la consecuencia («de pie, solo ejercicios con apoyo») se saca más tarde, en el refinamiento.'),
  ...tbl(['Atributo del perfil', 'A partir de', 'Valores y criterio', 'Heur.'], [
    ['franja_edad', 'edad', 'joven 65-74, avanzada 75-84, muy_avanzada ≥ 85', 'tramos del experto'],
    ['tolerancia_esfuerzo', 'nivel_borg', 'alta ≤ 11, media 12-14, baja 15-17, muy_baja ≥ 18 (≈ menos de 3 METs)', 'H11'],
    ['imc', 'peso, altura', 'delgado < 18,5, saludable < 25, sobrepeso < 30, obesidad ≥ 30', 'SEEDO'],
    ['riesgo_caidas', 'caídas, edad, movilidad', 'alto: ≥ 2 caídas, o 1 caída con ≥ 85 años; medio: 1 caída, ≥ 85 años o no puede ponerse de pie; bajo: el resto', 'H15, H16'],
    ['capacidad_funcional', 'forma, tolerancia, movilidad', 'Suma de puntos: forma (0-2) + tolerancia (media 1, alta 2) + zonas móviles (0-2). ≤ 1 muy_baja; ≤ 3 baja; ≤ 5 media; 6 alta. Si es sedentaria, como máximo baja', 'H11, H24, H25'],
    ['riesgo_clinico', 'padecimientos', 'alto: alguna gravedad 3 o ≥ 3 enfermedades; medio: alguna gravedad 2 o 2 enfermedades; bajo: el resto', 'H56'],
    ['grupos_patologicos', 'padecimientos', 'Grupos de las enfermedades que padece', '—'],
    ['tolerancia_impacto', 'enfermedades osteoarticulares, IMC, edad', 'nula: osteoarticular de gravedad ≥ 2 o ≥ 85 años; baja: alguna osteoarticular, sobrepeso/obesidad o 75-84 años; normal: el resto', 'H47 (marca I)'],
    ['perfil_fragilidad', 'edad, IMC, forma, riesgo de caídas', 'Criterios cumplidos de 4 (≥ 85, delgadez, sedentarismo, riesgo alto): 0 no_fragil, 1-2 pre_fragil, 3-4 fragil (inspirado en Fried)', 'H13'],
    ['estabilidad', 'movilidad, riesgo de caídas', 'no_se_sostiene si no puede ponerse de pie; inestable con riesgo medio o alto; estable en el resto', 'H17'],
  ], [3, 3, 8, 1.6], { size: 16 }),

  h3('4.6.2 Asociación heurística'),
  p('Relaciona el perfil con una **solución abstracta**. Primero se resuelve la seguridad y, si hay programa, se fijan los parámetros:'),
  ...tbl(['Elemento de la solución', 'Cómo se decide', 'Heur.'], [
    ['Opción: programa o derivar', 'Se deriva si hay síntomas de alarma, una enfermedad cardiorrespiratoria o metabólica grave o no controlada, o una tolerancia al esfuerzo muy baja. Se guardan todos los motivos.', 'H1, H2, H20'],
    ['Nivel', 'inicial: capacidad baja o muy baja, riesgo clínico alto o fragilidad; mejora: capacidad media (sin riesgo alto) o alta con riesgo medio; mantenimiento: capacidad alta y riesgo bajo.', 'H24, H25'],
    ['Sesiones completas y minutos', 'inicial 3 × 40; mejora 4 × 45; mantenimiento 5 × 60. Con ≥ 85 años, máximo 45 min; frágil o tolerancia baja, 30 min.', 'H36, H37'],
    ['Días ligeros', '+1 con enfermedad metabólica, +1 con obesidad, sin pasar del máximo de días (4 con ≥ 85; 5 en fase inicial o frágiles; 7 en el resto).', 'H37, H38'],
    ['Rango de Borg', 'Por nivel: 10-12, 12-13, 12-14. Techos: frágil 11, tolerancia baja 12, ≥ 75 años 13, cada enfermedad el suyo. Gana el más bajo; si el suelo supera el techo, gana el techo.', 'H29, H55'],
    ['Intensidad máxima', 'Techo ≤ 12 → 0 (ligera); 13 → 1 (moderada); ≥ 14 → 2 (vigorosa).', 'H28'],
    ['Objetivos prioritarios', 'Equilibrio (alta) con riesgo de caídas; los que benefician a sus enfermedades (alta); resistencia con sobrepeso; fuerza y flexibilidad con delgadez; flexibilidad siempre (mínima). Si nada tiene prioridad alta, resistencia y fuerza como objetivos generales.', 'H17, H33, H58'],
    ['Orden de la parte principal', 'Equilibrio → fuerza → resistencia; con enfermedad cardiorrespiratoria, equilibrio → resistencia → fuerza.', 'H42'],
    ['Reparto del tiempo', '65-74 sin fragilidad ni riesgo: 15/25/60 (equilibrio/fuerza/resistencia). Resto: 30/40/30.', 'H34, H43'],
    ['Variedad', 'Baja en fase inicial, ≥ 85, frágiles o riesgo alto; alta en el resto.', 'H46'],
    ['Revisión', 'Fase inicial: 4 semanas (65-74), 6 (75-84), 8 (≥ 85 o frágil); otras fases: 12.', 'H26, H60'],
  ], [3, 9, 1.5], { size: 16 }),
  p('Todos los ajustes son **monótonos**: solo pueden bajar un valor (minutos, techo de Borg), nunca subirlo. Así el resultado no depende del orden en que se apliquen las reglas y, cuando hay varias enfermedades, se impone siempre la restricción más fuerte, como pide el experto (H55).'),

  h3('4.6.3 Refinamiento'),
  p('Concreta la solución abstracta en ejercicios. Aquí se pueden usar a la vez datos concretos de la persona (enfermedades, movilidad, material) y del perfil y la solución abstracta. Tiene tres pasos:'),
  ...nl([
    '**Filtrado.** Cada ejercicio del catálogo es un candidato. Se descarta, anotando el motivo, si: está contraindicado para alguna de sus enfermedades; su intensidad supera la máxima; requiere mover una zona que la persona no puede mover; su impacto es mayor del que tolera; es de pie sin apoyo y la persona es inestable (o no es sentado y no se sostiene de pie); necesita material que no tiene; o es una actividad adaptada sentado y la persona es capaz y estable.',
    '**Puntuación.** Cada candidato válido suma: el peso de cada objetivo prioritario que trabaja (3, 2 o 1); 2 por cada enfermedad de la persona para la que está indicado; 1 si su intensidad es la máxima permitida (estímulo suficiente); y 2 si es una actividad en grupo y la persona es frágil o tiene riesgo de caídas alto.',
    '**Montaje.** Se construye el programa: se reparten los días (sesiones completas en días alternos; días ligeros empezando por el sábado), y cada sesión se llena fase a fase (calentamiento ≈ 15 %, parte principal hasta ≈ 85 %, estiramientos hasta el final). La parte principal de las sesiones completas se divide en tres bloques, uno por objetivo, con el orden y los porcentajes de la asociación. En cada momento se añade el **mejor candidato que cabe**: el de mayor puntuación una vez descontada una penalización por las veces que ya se ha usado en la semana (más fuerte si la variedad es alta). Los días ligeros llevan solo ejercicios de intensidad ligera y una actividad como parte principal.',
  ]),
  p('El montaje es un algoritmo **voraz** guiado por la puntuación y por las restricciones de tiempo. Es suficiente porque las restricciones son locales a cada bloque (el tiempo) y la penalización por uso reparte los ejercicios buenos entre los días de la semana. Corresponde a la parte «proponer» del esquema proponer-y-revisar del experto; la revisión se reduce a comprobar al cerrar cada sesión que la duración y las fases son correctas (se avisa si no).'),

  h2('4.7 Correspondencia entre subproblemas y método'),
  ...tbl(['Subproblema', 'Etapa del método', 'Módulo CLIPS', 'Estructura que produce'], [
    ['S1 Obtención de datos', 'Datos del problema', 'PREGUNTAS', 'Persona, Padecimiento'],
    ['S2 Caracterización', 'Abstracción', 'ABSTRACCION', 'perfil'],
    ['S3 Seguridad', 'Asociación heurística', 'ASOCIACION (AH0)', 'solucion.opcion, motivos'],
    ['S4 Parámetros', 'Asociación heurística', 'ASOCIACION (AH1-AH15)', 'solucion, objetivo-prioritario, bloque-principal'],
    ['S5 Selección', 'Refinamiento', 'FILTRADO, PUNTUACION', 'candidato'],
    ['S6 Construcción', 'Refinamiento (montaje)', 'MONTAJE', 'Programa, Sesion, EjercicioPrescrito'],
    ['S7 Presentación', 'Explicación', 'SALIDA', 'Texto por pantalla'],
  ], [3, 3, 3, 4]),

  h2('4.8 Decisiones de diseño tomadas por recomendación del experto'),
  p('Varias decisiones de diseño no son nuestras, sino que las propuso el experto durante la entrevista cuando se le plantearon alternativas:'),
  ...tbl(['Decisión', 'Recomendación del experto'], [
    ['Escala de Borg 6-20', 'Usarla como referencia única de intensidad, con etiquetas verbales; el control por frecuencia cardiaca no es fiable en muchos mayores (betabloqueantes, fragilidad, ≥ 85 años).'],
    ['Derivación como salida', 'No dar ningún programa (ni siquiera uno suave) con síntomas de alarma o enfermedad no controlada; en su lugar, pautas de actividad cotidiana y consulta médica.'],
    ['Mínimo de 3 × 30 min', 'La fase inicial y los perfiles frágiles usan 3 sesiones de 30 minutos con el esfuerzo real fraccionado en bloques de 5 minutos; los casos que necesitarían sesiones más cortas se derivan.'],
    ['Días 6 y 7 ligeros', 'Para cubrir de 3 a 7 días sin sobrecargar: los días añadidos son ligeros (paseo y movilidad).'],
    ['No pasar de 60 min', 'Solo se justifica con objetivos de volumen que el sistema no pregunta (H39); por eso no se generan sesiones de 75 o 90 minutos.'],
    ['Orden fijo de la parte principal', 'El equilibrio siempre al principio, cuando la persona está menos cansada; el orden fuerza/aeróbico depende de la enfermedad.'],
    ['Variedad según el perfil', 'Las personas en fase inicial, frágiles o mayores de 85 aprenden mejor repitiendo la misma sesión las primeras semanas.'],
    ['Comunicación del riesgo', 'El riesgo de caídas no se comunica en crudo: se traduce en instrucciones («junto a una silla estable», «mejor acompañado»).'],
    ['Fecha de revisión', 'El programa caduca: se fija una fecha de revisión y se avisa de que hay que revisarlo antes si hay una caída, un ingreso o un cambio de medicación.'],
  ], [3, 9]),
];

module.exports = { formal };
