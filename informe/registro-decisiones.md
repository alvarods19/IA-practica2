# Registro de decisiones y avances

Aquí anotamos las decisiones de diseño y los avances a medida que los hacemos, para después explicarlos bien en el informe. Cada entrada dice qué fase de la metodología toca, por qué se decidió y qué hay que contar en el informe.

**Estados:** `aplicado` (ya está hecho) · `abierto` (lo hemos visto pero aún no hemos decidido o no lo hemos cambiado) · `descartado`.

| # | Fecha | Tema | Fase | Estado |
|---|---|---|---|---|
| D1 | 2026-12-08 | Subclases de `Enfermedad` → atributo `grupo_patologico` | Conceptualización / formalización | aplicado |
| D2 | 2026-12-08 | `tolerancia_impacto` y `necesita_apoyo` en el perfil abstracto | Conceptualización (abstracción) | aplicado (2026-12-12): `necesita_apoyo` → `estabilidad` |
| D3 | 2026-12-12 | Qué conocimiento del experto entra en la v2 y qué se deja fuera | Conceptualización | aplicado |
| D4 | 2026-12-12 | Derivación al médico como segunda salida posible | Conceptualización / implementación | aplicado |
| D5 | 2026-12-12 | Escala de Borg 6-20, rango de esfuerzo objetivo e intensidad | Formalización / implementación | aplicado |
| D6 | 2026-12-12 | Días ligeros: programas de 3 a 7 días; duraciones según el experto | Implementación (asociación) | aplicado |
| D7 | 2026-12-12 | Parte principal en bloques ordenados (equilibrio, fuerza, resistencia) | Implementación (refinamiento) | aplicado |
| D8 | 2026-12-12 | Subclase `Actividad`, material y catálogo ampliado | Formalización (ontología) | aplicado |
| D9 | 2026-12-12 | Variedad, avisos personales y fecha de revisión | Implementación | aplicado |
| D10 | 2026-12-12 | Ajustes de la abstracción: capacidad funcional | Implementación (abstracción) | aplicado |
| D11 | 2026-12-12 | Juegos de prueba de la v2 (8 casos) y `.rdf` generado desde los `.clp` | Pruebas / formalización | aplicado (salidas validadas con CLIPS 6.30) |
| D12 | 2026-12-12 | REF15: sin actividades adaptadas sentado para personas capaces | Implementación (refinamiento) / pruebas | aplicado |
| D13 | 2026-12-12 | Informe final en castellano y en `.docx` | Informe | aplicado (faltan los huecos) |
| D14 | 2026-12-13 | Segunda versión del informe: estilo formal y estructura según la rúbrica | Informe | aplicado (pendiente de revisión del grupo) |
| D15 | 2026-12-18 | Dos casos límite con sesiones incompletas (detectados al preparar la entrevista) | Pruebas | abierto |

---

## D1. Las subclases de `Enfermedad` pasan a ser un atributo `grupo_patologico`

- **Fecha:** 2026-12-08
- **Fase:** conceptualización (ontología) y formalización (traducción a CLIPS)
- **Estado:** aplicado

**Contexto.** `Enfermedad` tenía tres subclases disjuntas: `Cardiorrespiratoria`, `Metabolica` y `Osteoarticular`. Ninguna tenía propiedades propias: todas solo heredaban `nombre`. El único motivo para tenerlas era que las reglas de abstracción pudieran preguntar `(is-a Cardiorrespiratoria)`. Los comentarios de la ontología lo decían así: *"sirve para razonar por grupo"*.

El profesor nos dijo que solo se crea una subclase si tiene algo propio que no tenga la superclase. Entre los errores típicos de la práctica están estos:
- poner clases en la ontología "porque sí";
- dividir una clase porque así es más fácil la fase de abstracción;
- tratar la ontología como una estructura pensada para programar después.

Nuestras subclases caían en estos tres errores.

**Decisión.** Quitamos las tres subclases y añadimos a `Enfermedad` una propiedad de datos **funcional** `grupo_patologico` con los valores `cardiorrespiratorio`, `metabolico` y `osteoarticular`.
- Al ser funcional, cada enfermedad tiene un solo grupo, que es lo que antes aseguraba la disjunción (`AllDisjointClasses`). No perdemos ninguna restricción.
- Los valores son los mismos símbolos que ya usaba `perfil.grupos_patologicos`, así que ahora la ontología y el perfil hablan igual.

**Alternativa descartada (por ahora).** Mantener las subclases y darles propiedades propias, por ejemplo una `zona_afectada` para las osteoarticulares. No la hemos aplicado porque la entrevista con el experto no nos ha dado ese conocimiento: inventarnos slots para justificar la jerarquía sería el mismo error con otra forma. Si más adelante el experto aporta conocimiento propio de un grupo, podemos recuperar la subclase de ese grupo.

**Cambios hechos.**
- `ontologia/ontologia_practica2.rdf`:
  - quitadas las tres clases y el axioma `AllDisjointClasses`;
  - añadida la propiedad `grupo_patologico` (dominio `Enfermedad`, funcional, rango enumerado);
  - los 7 individuos de enfermedad pasan a ser de tipo `Enfermedad`, cada uno con su grupo.
- `clips/ontologia.clp`: quitados los tres `defclass`; `Enfermedad` tiene ahora el slot `grupo_patologico` (SYMBOL con `allowed-symbols`).
- `clips/instancias.clp`: las enfermedades son `of Enfermedad (grupo_patologico ...)`.
- `clips/reglas.clp`:
  - las reglas `grupo-cardiorrespiratorio`, `grupo-metabolico` y `grupo-osteoarticular` se juntan en una sola, `ABSTRACCION::grupo-patologico`;
  - `max-gravedad-grupo` recibe el símbolo del grupo (`osteoarticular`) en lugar de una clase.

**Pendiente.**
- [ ] Abrir el `.rdf` en Protégé y comprobar que el razonador no da errores. (2026-12-12: `ontologia/owlDoc/` se ha borrado y de momento no se usa; el diagrama de la ontología está en `informe/figuras/ontologia.png`. El `.rdf` ya es el de la v2, ver D11.)
- [ ] Actualizar `ontologia/README.md` y `ontologia/protege-explicado.md`. Todavía explican las subclases y la disjunción como si fueran el diseño actual. (2026-12-12: tienen un aviso al principio; el informe los sustituye.)
- [x] Ejecutar en CLIPS los casos de `pruebas/`. Ya no aplica: la v2 cambia la salida y las preguntas; los casos se rehacen en D11.

**Para el informe.** En la conceptualización hay que explicar por qué el grupo patológico es un atributo y no una jerarquía: los grupos no tienen propiedades propias, y la ontología describe el dominio, no cómo lo vamos a programar. Se puede añadir que lo planteamos primero como jerarquía y que lo corregimos al revisar el diseño. Esto muestra que hemos razonado la ontología.

---

## D2. `tolerancia_impacto` y `necesita_apoyo`: ¿abstraemos o ya estamos resolviendo?

- **Fecha:** 2026-12-08
- **Fase:** conceptualización (abstracción de datos)
- **Estado:** aplicado (2026-12-12). `tolerancia_impacto` se queda; `necesita_apoyo` pasa a llamarse `estabilidad` (opción 1).

**Contexto.** Otro error típico es *empezar a resolver el problema en la fase de abstracción*. El perfil abstracto (`deftemplate perfil`) debería describir a la persona, no decidir ya qué ejercicios le tocan. Hay dos atributos cuyos valores se parecen mucho a atributos de `Ejercicio`:

| Atributo del perfil | Valores | Se cruza con | Dónde se usa |
|---|---|---|---|
| `tolerancia_impacto` | `nula` / `baja` / `normal` | `Ejercicio.impacto` (`nulo` / `bajo` / `alto`) | `FILTRADO::REF3-impacto-nulo`, `REF3-impacto-bajo` |
| `necesita_apoyo` | `ninguno` / `apoyo_estable` / `sentado` | `Ejercicio.posicion` (`de_pie` / `apoyo_estable` / `sentado`) | `FILTRADO::REF3-solo-sentado`, `REF3-apoyo-estable` |

**Valoración.**
- `tolerancia_impacto` **es defendible**. Describe una capacidad de la persona: cuánto impacto aguantan sus articulaciones. Sale de datos suyos: la gravedad de sus enfermedades osteoarticulares, el IMC y la franja de edad. La decisión de qué ejercicios se descartan se toma después, en el refinamiento (REF3), que es donde toca.
- `necesita_apoyo` **es más dudoso**. Un valor como `sentado` se lee más como "haz ejercicios sentado", que ya es una decisión sobre la solución, que como un rasgo de la persona. Además usa casi los mismos símbolos que `Ejercicio.posicion`.

**Decisión.** De momento no cambiamos ninguno de los dos.

**Opciones si lo revisamos más adelante.**
1. Cambiar los valores de `necesita_apoyo` para que describan a la persona y no la postura del ejercicio. Por ejemplo: `autonomo` / `necesita_apoyo_de_pie` / `no_se_sostiene_de_pie`.
2. Quitar `necesita_apoyo` del perfil y que las reglas REF3 usen directamente `Persona.zonas_moviles` y `perfil.riesgo_caidas`. En el refinamiento se pueden usar a la vez datos concretos y abstractos, así que es válido.

**Decisión final (2026-12-12).** Aplicamos la opción 1. El atributo pasa a ser `estabilidad` con los valores `estable` / `inestable` / `no_se_sostiene`, que describen a la persona (si se sostiene de pie con seguridad) y no la postura del ejercicio. La lógica no cambia:
- no puede ponerse de pie → `no_se_sostiene`;
- se pone de pie pero tiene riesgo de caídas medio o alto → `inestable` (H17 del experto: con riesgo, de pie solo con apoyo);
- si no → `estable`.

La traducción a "solo ejercicios sentados" o "de pie solo con apoyo" la hacen `FILTRADO::REF3-solo-sentado` y `REF3-apoyo-estable`, es decir, el refinamiento. `tolerancia_impacto` se queda como estaba, porque ya describía una capacidad de la persona.

**Cambios hechos.** `clips/main.clp` (slot `estabilidad` en `perfil`), `clips/reglas.clp` (reglas `ABSTRACCION::estabilidad-*`, las dos REF3 y la salida).

**Para el informe.** Al presentar el perfil abstracto, justificar `tolerancia_impacto` y `estabilidad` como características de la persona (qué tolera y si se sostiene) y citar las heurísticas del experto de las que salen (H15-H17, H47). Dejar claro que el descarte de ejercicios se hace en el refinamiento, no en la abstracción. Se puede contar como ejemplo de revisión del diseño: el nombre antiguo, `necesita_apoyo = sentado`, ya era una decisión sobre la solución.

---

## D3. Qué conocimiento del experto entra en la v2 y qué se deja fuera

- **Fecha:** 2026-12-12
- **Fase:** conceptualización
- **Estado:** aplicado

**Contexto.** La síntesis de la entrevista (`experto/Entrevista_experto_sintesis_conocimiento.md`) tiene 61 heurísticas (H1-H61), 14 objetivos, 10 enfermedades imprescindibles, un PAR-Q completo, pruebas funcionales, zonas de FC, etc. Es una práctica académica y el profesor avisa de no hacer demasiadas preguntas: hay que quedarse con lo que da un sistema completo y coherente sin disparar la complejidad.

**Decisión.** Entra en la v2:

| Conocimiento del experto | Heurísticas | Dónde |
|---|---|---|
| Derivar al médico (síntomas de alarma, enfermedad no controlada, capacidad muy baja) | H1, H2, H11, H20 | D4 |
| Escala de Borg 6-20, rango objetivo por fase, techos por edad y enfermedad | H28, H29, H55 | D5 |
| Días y minutos por fase, máximos por edad y fragilidad, días ligeros | H36-H38 | D6 |
| Orden y reparto de la parte principal | H42, H43, H34 | D7 |
| Actividades, actividades en grupo para frágiles, material disponible | 2.4, H17, H23, H48, H54 | D8 |
| Contraindicaciones por enfermedad (marcas de exclusión) | H47 | D8 |
| Variedad según el perfil, avisos personales, fecha de revisión | H46, H60, H61, H26 | D9 |
| Tramos de edad, riesgo de caídas, fragilidad (ya estaban en la v1) | H13, H15-H17 | — |

Se deja fuera, a propósito:
- el PAR-Q completo (7 preguntas), la medicación y la tensión arterial: se resumen en una sola pregunta de síntomas de alarma y en la gravedad de cada enfermedad;
- las pruebas funcionales (silla, equilibrio, marcha) y la SPPB estimada: la capacidad se estima con el nivel de actividad, el Borg y la movilidad, que ya preguntábamos;
- la zona de frecuencia cardiaca: el control se hace solo con Borg, que el experto acepta como método único en mayores (H31);
- el programa provisional sin autorización médica y la supervisión obligatoria: añaden dos salidas más y muchas preguntas condicionales;
- la fase por componente (N-f), los kg de partida y la jerarquía de gravedad completa;
- los 14 objetivos de salud: se mantienen los 4 componentes físicos del enunciado; la relación con las enfermedades (`beneficia_a`) recoge lo que necesitan las reglas.

**Alternativas.** Implementar el flujo de 13 pasos del experto entero. Descartado: multiplica las preguntas y las reglas sin cambiar el método (sigue siendo clasificación heurística + montaje).

**Para el informe.** En la conceptualización, presentar lo que dijo el experto y después qué hemos seleccionado y por qué (alcance del sistema). Las exclusiones van en las limitaciones de las conclusiones.

---

## D4. Derivación al médico como segunda salida posible

- **Fecha:** 2026-12-12
- **Fase:** conceptualización (salidas del sistema) e implementación (asociación)
- **Estado:** aplicado

**Contexto.** El experto distingue tres salidas: programa, programa provisional y derivación (H1, H2, H20). La v1 siempre generaba un programa, incluso con una enfermedad grave.

**Decisión.** Dos salidas: **programa** o **derivar**. Se deriva si se cumple alguno de estos motivos, y se listan todos los que se cumplen:
- H1: dolor en el pecho, mareos o pérdidas de conocimiento con el esfuerzo (pregunta nueva, resumen del PAR-Q);
- H2: una enfermedad cardiorrespiratoria o metabólica con gravedad 3, que ahora significa "grave o no controlada";
- H11/H20: capacidad muy baja (caminar 10 min le cuesta Borg 18 o más, menos de 3 METs).

Una enfermedad osteoarticular grave no deriva: limita el impacto y la intensidad, pero se puede hacer ejercicio adaptado.

Tampoco se deriva a una persona que no puede ponerse de pie si no hay ningún otro motivo: el experto la derivaría (H20, "no se levanta sin ayuda"), pero el enunciado pide tener en cuenta las limitaciones de movilidad, así que se le da un programa todo sentado (JP4). Se explica como decisión de diseño en la valoración de JP4.

**Cambios hechos.**
- `Persona.sintomas_alarma` (si/no) en ontología, `.clp` y pregunta.
- `solucion.opcion` (`programa`/`derivar`) y `solucion.motivos_derivacion`.
- Reglas `ASOCIACION::AH0-*`. `AH0-programa` solo se cumple si no hay ningún motivo, así que no hace falta `salience`.
- Los módulos FILTRADO y MONTAJE solo trabajan si `opcion = programa`. SALIDA imprime la derivación con los motivos y unas pautas.

**Para el informe.** Es una excepción importante para la cobertura (rúbrica). Explicar que la decisión de seguridad es lo primero que hace la asociación y que es un caso de "seguridad primero" del experto (H59).

---

## D5. Escala de Borg 6-20, rango de esfuerzo objetivo e intensidad

- **Fecha:** 2026-12-12
- **Fase:** formalización e implementación
- **Estado:** aplicado

**Contexto.** La v1 preguntaba el Borg en la escala CR-10 (0-10) y la intensidad máxima de los ejercicios salía de una tabla por nivel. El experto razona con la escala 6-20 (decisión 4 de la entrevista) y da rangos por fase, techos por edad y por enfermedad.

**Decisión.**
- La pregunta usa la escala 6-20. `tolerancia_esfuerzo`: alta ≤ 11, media 12-14, baja 15-17, muy baja ≥ 18.
- La solución tiene un rango objetivo `borg_min`-`borg_max`: inicial 10-12, mejora 12-13, mantenimiento 12-14 (H29). Ajustes, siempre a la baja: frágil → techo 11; tolerancia baja → 12; 75 años o más → 13; cada enfermedad tiene su techo (`Enfermedad.borg_maximo`: hipertensión 13, cardiopatía 13, EPOC 14). Gana el techo más bajo; si el suelo queda por encima, gana el techo (H55).
- La intensidad máxima de los ejercicios sale del techo (H28): ≤ 12 → 0 (ligera), 13 → 1 (moderada), ≥ 14 → 2 (vigorosa).

**Cambios hechos.** `Persona.nivel_borg` (rango 6-20), `Enfermedad.borg_maximo`, `Programa.borg_min/borg_max`; reglas `AH11-*`; la salida imprime el rango en los avisos.

**Para el informe.** El techo por enfermedad está en la ontología (es conocimiento del dominio) y la regla que lo aplica es genérica: no depende de qué enfermedad sea. Ejemplo de cómo se combinan restricciones en multimorbilidad (H55).

---

## D6. Días ligeros: programas de 3 a 7 días; duraciones según el experto

- **Fecha:** 2026-12-12
- **Fase:** implementación (asociación y montaje)
- **Estado:** aplicado

**Contexto.** La v1 solo generaba 3, 4 o 5 días y sesiones de 35, 50 o 70 min. El enunciado pide de 3 a 7 días y de 30 a 90 min. El experto dice que los días 6 y 7 solo pueden ser ligeros (H38) y que no se pasa de 60 min salvo casos concretos (H39).

**Decisión.**
- Sesiones completas por fase (H36): inicial 3 × 40 min, mejora 4 × 45, mantenimiento 5 × 60.
- Ajustes (H37, H36): 85 años o más → como máximo 45 min y 4 días; frágil o tolerancia baja → 30 min.
- Máximo de días (H37, H38): 4 con 85 años o más; 5 en fase inicial o frágiles; 7 en el resto.
- Días ligeros (H37): +1 con enfermedad metabólica (diabetes, colesterol) y +1 con obesidad, sin pasar del máximo. Un día ligero dura 30 min: calentamiento, una actividad de intensidad 0 (paseo, aquagym, gimnasia en silla) y estiramientos (H38).
- Reparto de días (H44, H45): las sesiones completas en días alternos; los ligeros empiezan por el sábado y después los días entre sesiones.
- No se pasa de 60 min. Lo justificamos con H39: más de 60 min solo con objetivos de volumen que el sistema no pregunta.

**Cambios hechos.** `solucion.sesiones_completas` y `sesiones_ligeras`; `Sesion.tipo` (`completa`/`ligera`); `Programa.dias_por_semana` es el total. Reglas `parametros-*`, `AH4-*`, `AH5-dias-ligeros`, `MONTAJE::crear-programa`, `REF13-*`. Se quita la antigua AH5 (sobrepeso → 5 días de 45 min).

**Para el informe.** Explicar cómo se cubre el rango de 3 a 7 días del enunciado sin contradecir al experto, y por qué la duración no pasa de 60.

---

## D7. Parte principal en bloques ordenados (equilibrio, fuerza, resistencia)

- **Fecha:** 2026-12-12
- **Fase:** implementación (refinamiento, montaje)
- **Estado:** aplicado

**Contexto.** En la v1 la parte principal se llenaba solo por puntuación: el orden de los ejercicios era arbitrario y podía faltar un componente. El enunciado pide coherencia en la secuencia de cada sesión, y el experto da un orden (H42) y un reparto del tiempo (H43).

**Decisión.**
- La asociación crea tres hechos `bloque-principal` con el orden y el porcentaje de cada objetivo:
  - orden general: equilibrio → fuerza → resistencia; con enfermedad cardiorrespiratoria: equilibrio → resistencia → fuerza (H42, simplificado al grupo patológico);
  - reparto general (65-74 años, sin fragilidad ni riesgo): 15 % equilibrio, 25 % fuerza, 60 % resistencia; en el resto (75+, frágil o con riesgo de caídas): 30/40/30 (H43, H34).
- El montaje recorre los bloques en ese orden. En cada uno solo entran ejercicios que trabajan su objetivo y, entre ellos, el de más puntuación.
- Los ejercicios por tiempo (caminar, pedalear...) se acortan a lo que queda del bloque, con un mínimo de 5 min (el experto fracciona el aeróbico en bloques de 5 min). Sin esto, en sesiones de 30 min el bloque aeróbico se quedaba vacío.

**Cambios hechos.** Plantilla `bloque-principal`; slots `bloque` y `orden` en `montaje`; reglas `AH14-*`, `AH15-*`, `REF14-*`, `pasar-a-estiramiento`; funciones `limite-bloque`, `duracion-efectiva`, `elegible`.

**Para el informe.** Es la parte más "constructiva" del refinamiento: explicarla con un ejemplo de los minutos de una sesión. Garantiza que todas las sesiones completas tienen equilibrio, fuerza y resistencia, y que el equilibrio va siempre al principio (H17).

---

## D8. Subclase `Actividad`, material y catálogo ampliado

- **Fecha:** 2026-12-12
- **Fase:** formalización (ontología)
- **Estado:** aplicado

**Contexto.**
- El enunciado dice que los ejercicios se pueden sustituir o complementar con actividades o deportes (golf, natación, caminar) y habla de ejercicios con elementos (pesas, colchonetas...). La v1 no tenía ninguna de las dos cosas.
- El profesor avisa de que con pocas instancias el sistema no puede hacerlo bien: la v1 tenía 28 ejercicios y las sesiones salían casi iguales.

**Decisión.**
- **Clase `Actividad`**, subclase de `Ejercicio`. Hereda todos sus slots y tiene uno propio, `en_grupo`, que usa una regla (REF12: con fragilidad o riesgo de caídas alto se prefieren las actividades en grupo, H17, H23). Así cumple el criterio del profesor: la subclase tiene algo propio que la superclase no tiene. 8 actividades: paseo, marcha nórdica, natación, aquagym, tai chi (antes era un ejercicio), baile, gimnasia en silla y golf.
- **Material**: `Ejercicio.material` (pesas, banda elástica, bicicleta estática, piscina) y `Persona.material_disponible`, con una pregunta de lista. REF11 descarta lo que necesita material que no tiene. La silla se da por supuesta y las pesas se pueden sustituir por botellas de agua (H54).
- **Catálogo**: 39 ejercicios + 8 actividades. Se añaden los bloques de fuerza A/B del experto (cadera, brazos), más equilibrio con apoyo, marcha sentado y estiramientos.
- **Enfermedades**: se añade la cardiopatía isquémica (imprescindible para el experto). Cada enfermedad tiene `borg_maximo` y `aviso`. La obesidad no es una instancia porque sale del IMC; deterioro cognitivo e insuficiencia cardiaca quedan fuera (no encajan en los grupos o llevarían a derivar siempre).
- **Contraindicaciones** según las marcas de H47: Valsalva o carga sobre la cabeza (hipertensión, cardiopatía, EPOC), impacto, flexión de columna (osteoporosis), giros (golf con osteoporosis o lumbalgia).

**Cambios hechos.** `ontologia.clp`, `instancias.clp` y `ontologia_practica2.rdf` (ver D11).

**Para el informe.** Justificar la única subclase con su propiedad propia y la regla que la usa, y contrastarla con D1 (allí las subclases no tenían nada propio). Las relaciones `indicado_para`, `contraindicado_para`, `trabaja_objetivo` y `beneficia_a` son las que dan valor a la ontología.

---

## D9. Variedad, avisos personales y fecha de revisión

- **Fecha:** 2026-12-12
- **Fase:** implementación
- **Estado:** aplicado

**Decisión.**
- **Variedad (H46).** `solucion.variedad`: `baja` en fase inicial, con 85 años o más, frágiles o riesgo de caídas alto, porque el experto prefiere repetir la misma sesión las primeras semanas; `alta` en el resto. Cambia la penalización por repetir un ejercicio al elegir el mejor candidato: baja → 1 punto por uso, alta → 3. Con variedad baja, las sesiones se parecen pero rotan los ejercicios igual de buenos.
- **Avisos (H60, H61).** Al final del programa: el rango de Borg, el aviso de cada enfermedad (`Enfermedad.aviso`) y las instrucciones que salen del perfil. El riesgo de caídas no se dice tal cual: se traduce en "haga los ejercicios junto a una silla o una encimera" o "le conviene un grupo con monitor".
- **Revisión (H26, H60).** `Programa.semanas_revision`: fase inicial 4 semanas (65-74), 6 (75-84) u 8 (85+ o frágil); mejora o mantenimiento 12 (criterio propio).

**Cambios hechos.** Reglas `AH12-*`, `AH13-revision`, `SALIDA::imprimir-avisos`; `mejor-que` recibe la variedad.

**Para el informe.** La variedad es un buen ejemplo de conocimiento del experto que matiza el enunciado ("sesiones variadas"): explicarlo en la valoración de los juegos de prueba con sesiones parecidas.

---

## D10. Ajustes de la abstracción: capacidad funcional

- **Fecha:** 2026-12-12
- **Fase:** implementación (abstracción)
- **Estado:** aplicado

**Contexto.** En la v1, una persona sedentaria con buena tolerancia al esfuerzo sumaba 4 puntos y salía con capacidad `media` (fase de mejora). El experto dice que sedentario → fase inicial (H24). Además, `alta` empezaba en 5 puntos, de modo que una persona moderadamente activa podía acabar en mantenimiento.

**Decisión.** En `banda-capacidad`: una persona sedentaria no pasa de `baja`, y `alta` exige el máximo (6 puntos: activo, tolerancia alta y movilidad completa). Con la nueva escala de Borg, `muy_baja` cuenta 0 puntos.

**Para el informe.** Mostrar la tabla de puntos de la capacidad funcional y citar H24 y H25.

---

## D11. Juegos de prueba de la v2 y `.rdf` generado desde los `.clp`

- **Fecha:** 2026-12-12
- **Fase:** pruebas y formalización
- **Estado:** aplicado: las 8 salidas se han generado con CLIPS 6.30 y se han revisado

**Juegos de prueba.** 8 casos (`pruebas/casoN.txt`). Los 4 primeros son los de la v1, adaptados a las preguntas nuevas (Borg 6-20, síntomas, material). Los 4 últimos son nuevos, no se usaron durante el desarrollo, y salen de los casos y las combinaciones de multimorbilidad del experto:

| Caso | Arquetipo | Qué pone a prueba | Desarrollo |
|---|---|---|---|
| 1 | Mujer de 70, obesidad, hipertensión y diabetes leves, sedentaria | Fase inicial, días ligeros (5 días), orden cardiorrespiratorio | v1 |
| 2 | Mujer de 82, osteoporosis moderada, 1 caída | Riesgo de caídas, impacto nulo, de pie solo con apoyo, reparto 30/40/30 | v1 |
| 3 | Hombre de 67, activo y sano, con pesas y bicicleta | Mantenimiento, intensidad vigorosa, objetivos generales, variedad alta | v1 |
| 4 | Mujer de 88, no se pone de pie, hipertensión | Todo sentado, 30 min, 85+ | v1 |
| 5 | Hombre de 76, cardiopatía y artrosis, activo, con piscina | Techo de Borg por enfermedad, contraindicaciones, actividades | nuevo |
| 6 | Mujer de 68, obesidad, diabetes y colesterol | 6 días (2 ligeros), multimorbilidad metabólica | nuevo |
| 7 | Mujer de 80, osteoporosis grave, lumbalgia, 2 caídas, delgada | Fragilidad, riesgo alto, actividades en grupo, 30 min | nuevo |
| 8 | Hombre de 79, cardiopatía grave, síntomas, Borg 18 | Derivación con tres motivos | nuevo |

- Variantes del caso 8 (`caso8a`, `caso8b`, `caso8c`), cada una con un solo motivo de derivación (síntomas, cardiopatía grave, Borg 18): las tres derivan con su motivo. El experto pedía comprobarlo en su caso 7 ("cada motivo es suficiente").
- Las salidas de la v1 están en `pruebas/v1/` (con sus entradas), para contar el desarrollo incremental.
- `pruebas/ejecutar.sh` ejecuta todos los casos y guarda `salidaN.txt`.

**Ontología.** `ontologia/ontologia_practica2.rdf` se ha regenerado con un script a partir de `ontologia.clp` e `instancias.clp`, conservando los comentarios. Así los nombres de clases, propiedades e individuos coinciden exactamente en los dos lados (9 clases, 48 propiedades, 59 individuos). El diagrama está en `informe/figuras/ontologia.png` (y `.svg`).

**Comprobado sin CLIPS.**
- Paréntesis equilibrados.
- Cada slot de cada instancia existe en su clase, las referencias entre instancias existen y los símbolos son de los permitidos.
- Los slots de los patrones de las reglas existen en su plantilla o su clase.
- El `.rdf` es XML bien formado.

**Pendiente.**
- [x] Ejecutar `sh pruebas/ejecutar.sh` (CLIPS 6.30, `/usr/bin/clips`) y revisar las 8 salidas: no hay errores de carga ni avisos de duración. Las 7 sesiones con programa cumplen nivel, días, duración (±2 min) y Borg; el caso 8 deriva con los tres motivos. En la revisión salió un defecto en el caso 3, corregido en D12.
- [ ] Abrir el `.rdf` en Protégé y pasar el razonador.
- [ ] `clips/codigo-explicado.md` y `clips/clips-explicado.md` describen la v1 (tienen un aviso al principio).

**Para el informe.** Sección de pruebas: JP1-JP8, con el arquetipo, la traza (salida original) y la valoración de cada uno. Indicar cuáles son nuevos.

---

## D12. REF15: sin actividades adaptadas sentado para personas capaces

- **Fecha:** 2026-12-12
- **Fase:** implementación (refinamiento) y pruebas
- **Estado:** aplicado

**Contexto.** Al revisar las salidas con CLIPS 6.30, en el caso 3 (hombre de 67 años, activo y sano, nivel mantenimiento) aparecía la *Gimnasia en silla en grupo* como actividad principal. Puntuaba 4 porque trabaja dos objetivos (resistencia y fuerza), y el filtro de intensidad solo pone un techo, no un mínimo.

**Decisión.** Nueva regla de filtrado `REF15-actividad-adaptada` (H20: las sesiones sentado son para quien no puede estar de pie; a una persona independiente no se le dan): si la capacidad funcional es `alta` y la persona es `estable`, se descartan las actividades en posición `sentado`. Además, la salida explica los candidatos con puntuación 0 ("sin bonificacion, completa el bloque") en vez de mostrar una lista vacía.

**Alternativas.** (a) Quitar `obj_fortalecimiento` a la gimnasia en silla: cambia el conocimiento del dominio para arreglar un caso concreto. (b) Penalizar en la puntuación los ejercicios de intensidad baja en mantenimiento: es más general, pero haría falta otra regla para cada nivel. Se elige el filtro porque sale directamente de una heurística del experto.

**Cambios hechos.** `clips/reglas.clp` (REF15 y la impresión de la puntuación). Se han regenerado las 8 salidas: solo cambian las de los casos 2, 3 y 5. En el caso 3, la marcha nórdica sustituye a la gimnasia en silla. En el caso 5 aparece el descarte REF15 (la gimnasia en silla no se usaba).

**Para el informe.** Ejemplo del ciclo pruebas → corrección (desarrollo incremental) en la valoración de JP3.

---

## D13. Informe final en castellano y en `.docx`

- **Fecha:** 2026-12-12
- **Fase:** informe (todas las secciones)
- **Estado:** aplicado; faltan los huecos que tiene que completar el grupo

**Decisión.** El informe se entrega en **castellano** (no en catalán, como decía el plan) y en formato **Word** (`informe/informe-practica2.docx`), con un estilo estándar: Arial 11 negra para el texto, títulos en negrita, A4 con márgenes de 2,5 cm. Lo pidió el usuario.

**Estructura.** Sigue las indicaciones del profesor: identificación, conceptualización (sin ontología ni código), formalización (ontología con diagrama y razonamiento), implementación (módulos, reglas, algoritmo de montaje, v1 → v2, cómo se ejecuta), juegos de prueba JP1-JP8 (arquetipo, entrada, traza original y valoración), conclusiones, declaración de uso de IA, referencias y anexos (prompt y preguntas del experto, catálogo, trazabilidad heurística → regla).

**Huecos.** Van marcados como `[COMPLETAR: ...]`, subrayados y resaltados en amarillo: portada (grupo, integrantes, profesor, fecha), herramienta y versión del experto y del segundo LLM, títulos de D1-D5, prompt del experto, fragmentos de la entrevista (opcional), captura de Protégé (opcional) y declaración de uso de IA.

**Cómo se regenera.** `informe/generador/` tiene el script (Node, librería `docx`): `cd informe/generador && npm install docx && node build.js`. Las trazas de JP1-JP8 se leen de `pruebas/salidaN.txt`, así que si cambian las salidas basta con volver a generarlo. **Si se completan los huecos directamente en Word, no volver a generar el documento** (se perderían).

**Pendiente.**
- [ ] Completar los huecos.
- [ ] Al abrirlo en Word, aceptar la actualización de campos para que se genere el índice.
- [ ] Revisar la paginación (no se ha podido convertir a PDF en esta máquina porque la instalación de LibreOffice Writer está incompleta).

---

## D14. Segunda versión del informe: estilo formal y estructura según la rúbrica

- **Fecha:** 2026-12-13
- **Fase:** informe (secciones 1 a 4; retoques en 5 a 7 y anexos)
- **Estado:** aplicado; pendiente de que el grupo elija entre la v1 y la v2 del informe

**Contexto.** Al revisar `informe-practica2.docx` se vio que en varias partes parecía un análisis intermedio y no un informe formal: títulos con forma de frase («Adquisición del conocimiento: entrevista al experto», «Resolución informal: un ejemplo», «Qué funciona»), paréntesis redundantes o que explicaban de más, objetivos que en realidad eran requisitos (preguntar solo lo necesario), una construcción de la ontología que describía cómo usar Protégé en vez de justificar el diseño, una tabla de correspondencia subproblema → método → módulo que no aportaba nada y demasiadas tablas en la sección 4. Se contrastó con la rúbrica de *Elaboración de informes* (organización en tres partes, frases cortas, figuras que ayudan sin sobrar) y con las de identificación, conceptualización y formalización.

**Decisión.** Se hace una segunda versión aparte, `informe/informe-practica2-v2.docx`, generada por `informe/generador-v2/`. La v1 no se toca.
- Títulos como sustantivos, sin dos puntos (p. ej. 3.6 *Datos de entrada*, 3.8 *Proceso de resolución*, 4.5 *Método de resolución*, 7.3 *Trabajo futuro*).
- Introducción: la estructura del documento pasa a ser un párrafo (sin el apartado 1.1) que sigue el esquema planteamiento → solución → resultados.
- Identificación: 2.4 *Objetivos del sistema* (objetivos y salidas) y 2.5 nuevo *Restricciones y requisitos* (restricciones del enunciado y requisitos de calidad: pocas preguntas, prudencia, explicabilidad, extensibilidad).
- Conceptualización reordenada: adquisición (texto en lugar de la tabla de rondas), conceptos (se añaden riesgo de caídas y fragilidad), heurísticas, alcance (lista y texto en lugar de tabla), descomposición en subproblemas (figura nueva y un párrafo por subproblema), datos de entrada (por bloques, sin la tabla «para qué se usa»), metodología y proceso de resolución informal general, con el ejemplo de JP1 al final.
- Formalización: 4.1 justifica el diseño (selección de clases, jerarquía, relaciones, atributos, proceso) e incorpora la antigua 4.5; el esquema del método es una figura que muestra en qué etapa se resuelve cada subproblema (sustituye la tabla de 4.7); la asociación y las decisiones del experto pasan de tabla a texto y lista. Se mantienen las tablas de clases, instancias y abstracción.
- Implementación: figura de los módulos en 5.3, que relaciona módulo, etapa y estructuras producidas.
- Tres figuras nuevas en `informe/figuras/` (`descomposicion`, `clasificacion-heuristica`, `modulos`, en `.svg` y `.png`), generadas por `generador-v2/figuras.js`.
- Las rutas del generador son relativas al repositorio (la v1 usaba `/home/alvaro/...`).

**Alternativas.** Corregir directamente la v1: se descartó para que el grupo pueda comparar las dos versiones.

**Cómo se regenera.** `cd informe/generador-v2 && npm install docx @resvg/resvg-js && node figuras.js && node build.js`.

**Pendiente.**
- [ ] Revisar la paginación y el tamaño de las figuras en Word (no se ha podido convertir a PDF en esta máquina).
- [ ] Decidir qué versión se entrega y completar sus huecos.

**Para el informe.** No afecta al contenido técnico; solo a la redacción y la estructura.

---

## D15. Dos casos límite con sesiones incompletas

- **Fecha:** 2026-12-18
- **Fase:** pruebas
- **Estado:** abierto (no se cambia el código entregado; se explica en la entrevista)

**Contexto.** Al preparar la entrevista (`plan/preparacion-entrevista.md`) se probaron con CLIPS 6.30 casos que no están en los juegos de prueba. Los 11 casos de `pruebas/` siguen dando exactamente las salidas guardadas, pero dos casos límite dan sesiones incompletas. El propio sistema lo detecta y lo avisa (comprobaciones de REF10 en la salida).

1. **Sin movilidad en brazos ni piernas** (80 años, sedentaria, Borg 14, hipertensión leve, responde `no` a las dos preguntas de movilidad). REF3 descarta 30 ejercicios porque exigen mover alguna zona, y las tres sesiones duran 15 min en vez de 40: "AVISO: la sesion dura 15 min y deberia durar 40 +-5".
2. **Día ligero sin actividad** (70 años, activo, Borg 10, IMC 31, osteoporosis grave, sin piscina). No hay ninguna actividad de intensidad 0 admisible: el paseo cae por el impacto (tolerancia nula), el aquagym por la piscina (REF11) y la gimnasia en silla por REF15 (capacidad alta y estable). El sábado ligero dura 23 min y no tiene parte principal: "AVISO: falta alguna fase".

**Opciones.**
- Caso 1: una regla `AH0` que derive si la persona no puede mover ninguna zona (H20: el experto la derivaría).
- Caso 2: añadir al catálogo una actividad suave sin impacto ni material, o no aplicar REF15 cuando `tolerancia_impacto` es `nula`.

**Decisión.** De momento no se toca el código: el informe y las salidas ya se entregaron con esta versión. Se reconocen como limitaciones si salen en la entrevista.

**Para el informe.** Si se hace una revisión, ponerlas en las limitaciones de las conclusiones. El caso 2 es un ejemplo de lo que avisa el profesor: con pocas instancias, la combinación de filtros puede dejar vacía una fase.
