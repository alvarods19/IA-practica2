# Plan de trabajo — Práctica SBC (IA, UPC 2026/27 1Q)

> Sistema basado en el conocimiento que genera un programa de ejercicio (3–7 sesiones de 30–90 min) para personas de 65 años o más, según su edad, nivel de forma y enfermedades.
> Herramientas: **CLIPS** (motor), **Protégé** (ontología), **NotebookLM** + un segundo LLM (experto simulado).

---

## 0. Fechas clave

| Fecha | Qué |
|---|---|
| **Vie 4 dic, 23:59** | Entrega voluntaria del primer prototipo (recomendado hacerla) |
| **Dom 13 dic** | Entrega de la documentación + código (Racó) |
| **16–18 dic** | Entrega presencial (día que fije el profesor) |

Quedan unas 2 semanas: hay que trabajar en paralelo desde hoy.

---

## 1. QUÉ HACER AHORA MISMO (sáb 28 – dom 29 nov)

### 1.1 Organización del equipo (1 h, todos juntos)
- [ ] Crear un repositorio git (GitHub/GitLab) con esta estructura:
  ```
  /ontologia      → .pprj/.owl de Protégé y la exportación a CLIPS
  /clips          → código .clp (un fichero por módulo si queréis)
  /pruebas        → casos de entrada y salidas originales del programa
  /experto        → registro de la entrevista con los LLM y enlaces a las conversaciones
  /informe        → documento final
  ```
- [ ] Crear un documento compartido para el informe con el índice de la sección 9 (vacío).
- [ ] Repartir los roles (sección 8) y fijar **2 reuniones por semana** (p. ej. lunes y jueves, 30 min). Abrir un fichero `actas.md` donde se apunte qué se decide en cada una; sirve para la competencia de trabajo en equipo.
- [ ] Repartir los 5 documentos entre los 3 miembros para **hojearlos** (no leerlos enteros). El objetivo es saber qué hay en cada uno y poder comprobar si el LLM se inventa algo. El documento de 130 págs se reparte entre dos personas.

### 1.2 Configurar el experto (30 min, la persona de rol A)
- [ ] En el Notebook de Gemini: si la versión permite configurar el chat (opción de estilo o rol **personalizado**), pegad ahí el contexto de la sección 2.1. Si no lo permite, pegadlo como primer mensaje de la conversación.
- [ ] Montad el mismo contexto en un **segundo LLM** con los 5 PDF adjuntos: un Project de Claude, un GPT personalizado o un Gem de Gemini. Os sirve para contrastar respuestas, como recomienda el enunciado.
- [ ] Crear el fichero `/experto/registro.md` con la tabla de la sección 2.3.

### 1.3 Primeras rondas de entrevista (sáb–dom)
- [ ] Rondas 1 a 3 de la sección 2.2, en el Notebook y en el segundo LLM.
- [ ] Rellenar el registro **a la vez** que preguntáis, no al final.

---

## 2. El experto LLM

### 2.1 Contexto (prompt de rol)

```
Vamos a hacer un ejercicio de roles. Tú eres un fisioterapeuta especialista en
ejercicio físico para personas mayores, con más de 20 años de experiencia
diseñando programas de ejercicio para personas de 65 años o más, incluidas
personas con enfermedades crónicas (cardiovasculares, respiratorias, diabetes,
obesidad, osteoporosis, colesterol alto, problemas musculoesqueléticos), con
historial de caídas o con movilidad reducida. Tu objetivo profesional es que
mantengan una vida saludable e independiente.

Yo soy un ingeniero del conocimiento sin formación sanitaria. Te voy a
entrevistar para extraer tu conocimiento y construir un sistema experto basado
en reglas que, a partir de los datos de una persona mayor, genere un programa
de ejercicio de entre 3 y 7 sesiones semanales de 30 a 90 minutos.

Cómo debes responder:
1. Basa tus respuestas en los documentos de referencia. Indica cuándo una
   afirmación sale de ellos y cuándo es criterio profesional tuyo que no
   aparece en los documentos.
2. Sé preciso y directo. Cuando existan, da valores concretos: rangos de edad,
   valores de escalas (p. ej. Borg), series, repeticiones, minutos, días por
   semana, intensidades.
3. Si la respuesta es "depende", enumera de qué factores depende y cómo
   influye cada uno.
4. Explica tu razonamiento: qué información necesitas de la persona, cómo la
   obtienes (preguntas, tests, escalas), en qué orden tomas las decisiones y
   qué criterios usas para priorizar, adaptar o descartar ejercicios.
5. Habla como un profesional del ejercicio, no como un informático: no me
   propongas clases, ontologías, reglas ni código; de eso me encargo yo.
6. Si una pregunta es ambigua o le falta información, pregúntame antes de
   responder.
7. Cuando te plantee un caso concreto, razona como en una consulta: qué
   preguntarías, qué concluyes y qué programa propondrías, justificando cada
   elección.
```

> Este prompt va al informe (conceptualización o anexo) junto con las preguntas más relevantes.

### 2.2 Batería de preguntas por rondas

**Ronda 1 — Visión general (→ Identificación)**
1. ¿Qué decisiones tomas cuando diseñas un programa de ejercicio para una persona mayor?
2. ¿Qué información mínima necesitas de la persona antes de recomendar nada?
3. ¿Cómo es el resultado que entregas? ¿Qué contiene un programa y una sesión?
4. ¿En qué casos no recomendarías ejercicio sin supervisión médica?

**Ronda 2 — La persona (→ conceptos y atributos de Persona)**
1. ¿Qué enfermedades afectan más a la elección de ejercicios en personas mayores?
2. ¿Cómo mides el nivel de esfuerzo que puede hacer una persona? ¿Qué escalas o tests usas?
3. ¿Cómo influye la escala de Borg en la recomendación para mayores de 70 años?
4. ¿Qué preguntas haces sobre hábitos de vida (sedentarismo, actividad actual)?
5. ¿Cómo determinas si alguien está en nivel inicial, de mejora o de mantenimiento?
6. ¿Qué cambia entre una persona de 65, de 75 y de 85 años?
7. ¿Qué preguntas haces sobre caídas y movilidad, y cómo influyen las respuestas?

**Ronda 3 — Ejercicios y actividades (→ conceptos de Ejercicio, Actividad, Objetivo…)**
1. ¿Cómo clasificas los ejercicios (por objetivo, por parte del cuerpo, por material…)?
2. ¿Qué objetivos puede tener un ejercicio y con qué problemas de salud se relaciona cada uno?
3. ¿Cómo se estructura una sesión? ¿Qué partes tiene y cuánto dura cada una?
4. ¿Qué parámetros defines para cada ejercicio (series, repeticiones, duración, intensidad, descanso)?
5. ¿Qué actividades o deportes pueden sustituir o complementar los ejercicios, y para quién?
6. ¿Qué material se usa y qué alternativas hay si la persona no lo tiene?

**Ronda 4 — Criterios y heurísticas (→ reglas)**
1. ¿Qué ejercicios están contraindicados para cada enfermedad?
2. ¿Cuáles son los ejercicios contraindicados para una persona que ha tenido una caída?
3. ¿Cuáles son los mejores ejercicios para personas con poca movilidad?
4. Si una persona tiene varias enfermedades, ¿cómo priorizas los objetivos?
5. ¿Cómo decides el número de días por semana y la duración de cada sesión?
6. ¿Cuántas repeticiones recomiendas según el nivel de esfuerzo actual?
7. ¿Cómo haces que las sesiones de la semana sean variadas pero coherentes?

**Ronda 5 — Proceso de resolución (→ subproblemas y flujo de razonamiento)**
1. Explícame paso a paso cómo diseñas un programa para una persona que viene por primera vez.
2. ¿En qué orden aplicas los criterios? ¿Qué descartas primero?
3. ¿Qué conclusiones intermedias sacas antes de elegir ejercicios concretos (p. ej. "riesgo de caída alto")?

**Ronda 6 — Casos concretos (→ ejemplos de conocimiento + juegos de prueba)**
Plantead entre 5 y 7 perfiles; los casos de la sección 6 os sirven de base. Por ejemplo:
- ¿Qué recomendarías a una mujer de 70 años con hipertensión y diabetes?
- ¿Qué criterios usarías para un hombre de 65 años con mal estado físico?
- Mujer de 82 años, osteoporosis, se cayó hace 6 meses, camina con bastón.
Guardad cada respuesta: es la **salida esperada** contra la que comparar vuestro sistema.

**Ronda 7 — Validación (→ formalización, más adelante)**
- Explicadle con palabras de su ámbito vuestra descomposición del problema y vuestros criterios, y pedidle que los critique: qué falta y qué está mal.

### 2.3 Plantilla de registro (`/experto/registro.md`)

| ID | Modelo | Pregunta | Resumen de la respuesta | Conocimiento extraído (concepto / atributo / relación / heurística) | Fuente (doc, pág.) | Decisión tomada |
|---|---|---|---|---|---|---|
| P01 | NotebookLM | ¿Qué enfermedades…? | … | Concepto `Enfermedad` con subtipos… | Doc 2, p. 14 | Se crea la jerarquía de enfermedades |

- Guardad el **enlace compartible** de cada conversación, para citarlo en la declaración de uso de IA.
- Cuando los dos LLM discrepen, anotadlo: es material para justificar decisiones.
- Cada decisión que tome el experto se marca en el informe con una frase del tipo "según el experto…".

---

## 3. Identificación (lun 30 nov, 1–2 h, rol A)

Escribid la sección del informe con:
- [ ] Descripción del problema **con vuestras palabras**, sin copiar el enunciado.
- [ ] **Análisis de viabilidad**: por qué no es algorítmico, por qué hay conocimiento experto disponible y por qué el tamaño es abordable.
- [ ] **Fuentes de conocimiento**: los 5 documentos (una línea por documento con su enfoque), el experto LLM y el sentido común.
- [ ] Objetivos del sistema y descripción de la salida (programa → sesiones → ejercicios con sus parámetros).

---

## 4. Conceptualización (sáb 28 nov – mar 1 dic, roles A + B)

A partir del registro de la entrevista:
- [ ] **Glosario de conceptos**: persona, enfermedad, objetivo, ejercicio, actividad, sesión, programa, nivel, material, parte del cuerpo, escala de esfuerzo, etc., cada uno con sus características.
- [ ] **Relaciones informales**: por ejemplo, "un ejercicio trabaja un objetivo", "una enfermedad contraindica un ejercicio", "un objetivo previene o mejora una enfermedad".
- [ ] **Descomposición en subproblemas**, refinada hasta las tareas elementales. Por ejemplo:
  1. Obtener datos de la persona
  2. Evaluar su estado: nivel de forma, riesgos, restricciones
  3. Determinar los objetivos prioritarios
  4. Determinar los parámetros del programa: días, duración, intensidad
  5. Seleccionar ejercicios y actividades compatibles
  6. Construir las sesiones (calentamiento → principal → vuelta a la calma) con variedad
  7. Presentar el programa
- [ ] **Flujo de razonamiento**: un diagrama de qué conocimiento se usa en cada paso. Distinguid evidencias (datos), hipótesis (conclusiones intermedias) y acciones.
- [ ] **Ejemplos de conocimiento experto** sacados de la entrevista: entre 5 y 10 heurísticas literales.

---

## 5. Formalización (lun 30 nov – jue 3 dic, versión 1; se refina hasta el 9 dic)

### 5.1 Ontología en Protégé (rol B)
Seguid los pasos de *Ontology Development 101* y explicad cada paso en el informe:
1. **Dominio y alcance.** Escribid las preguntas de competencia, por ejemplo:
   - ¿Qué ejercicios están contraindicados para una persona con osteoporosis?
   - ¿Qué ejercicios trabajan el equilibrio sin material?
   - ¿Qué objetivos son prioritarios para alguien que se ha caído?
   - ¿Cuántos días y cuántos minutos corresponden al nivel inicial?
2. **Reutilización**: comentad si existe alguna ontología reutilizable. Aunque no la uséis, el análisis cuenta.
3. **Enumerar términos**, partiendo del glosario.
4. **Jerarquía de clases** (de arriba abajo o mixta).
5. **Slots/propiedades**: atributos simples y **relaciones entre clases**. Las relaciones son lo que lleva a la nota máxima.
6. **Facetas**: tipos, rangos, cardinalidades y valores permitidos.
7. **Instancias**: al principio pocas, las justas para el prototipo, y después muchas (sobre todo ejercicios).

- [ ] Documentad **cada clase y cada slot** dentro de Protégé (comentarios), para generar la documentación automáticamente.
- [ ] Haced un grafo de la jerarquía (OntoGraf o similar) para el informe.
- [ ] Exportad a CLIPS (`defclass` + `definstances`) con el procedimiento que se explica en la presentación de Protégé del laboratorio. **Probadlo ya con la v1**: no lo dejéis para el final.

### 5.2 Método de resolución de problemas (roles A + C)
- [ ] Justificad el uso de **clasificación heurística**:
  - **Abstracción**: datos de la persona → perfil (nivel, riesgos, restricciones).
  - **Asociación heurística**: perfil → tipo de programa (objetivos, tipos de ejercicio permitidos, días, duración).
  - **Refinamiento**: tipo de programa → ejercicios concretos.
- [ ] Explicad que el montaje de las sesiones tiene componente de **resolución constructiva** (combinar elementos respetando restricciones de tiempo, estructura y variedad).
- [ ] Haced una tabla que relacione cada subproblema de la sección 4 con su fase del método y su módulo CLIPS.

---

## 6. Implementación en CLIPS (rol C, con apoyo de todos)

### 6.1 Arquitectura de módulos
```
MAIN          → arranque y control (focus)
PREGUNTAS     → funciones de pregunta con validación (numérica, sí/no, opciones)
ABSTRACCION   → datos crudos → perfil (nivel, riesgo de caída, restricciones…)
ASOCIACION    → perfil → objetivos prioritarios, días, duración, intensidad
CONSTRUCCION  → selección de ejercicios y montaje de sesiones
SALIDA        → impresión del programa (y, si da tiempo, justificación)
```
Recomendaciones (salen de la rúbrica):
- `deftemplate` para hechos intermedios (perfil, objetivos…) y objetos (`defclass`) para la ontología. Evitad hechos *unordered* sueltos y **variables globales**.
- Que el trabajo lo hagan **cadenas de reglas** que aprovechan el emparejamiento de patrones, no reglas con todo el algoritmo en la parte derecha.
- Control del flujo con `focus` y módulos. Usad `salience` solo cuando haga falta y justificadlo.
- Comentad el código: también se entrega.

### 6.2 Prototipos incrementales
| Versión | Fecha objetivo | Alcance |
|---|---|---|
| **v1** | **jue 3 dic** (entrega el 4) | 5–6 preguntas (edad, actividad actual, 2–3 enfermedades, caídas) → regla simple de nivel → filtrar ejercicios por contraindicación → imprimir 3 sesiones. Ya debe recorrer **todos los módulos**, aunque cada uno sea mínimo. |
| **v2** | mar 8 dic | Todas las enfermedades del dominio, priorización de objetivos, estructura calentamiento/principal/vuelta a la calma, duración y días según nivel. |
| **v3** | jue 10 dic | Variedad entre días, actividades alternativas (caminar, natación…), casos excepcionales (varias enfermedades, movilidad muy reducida, edad muy avanzada) y explicación de la salida. |

- Etiquetad cada versión en git (`v1`, `v2`, `v3`) y anotad qué cambió: el informe tiene que describir el desarrollo incremental.

---

## 7. Juegos de prueba (mié 9 – vie 11 dic, todos)

La rúbrica pide **6 o más casos, distintos entre sí, incluyendo casos no usados en el desarrollo, y explicar cómo se han elegido**.

Casos candidatos:
1. 66 años, sano, activo → nivel de mantenimiento, programa largo.
2. 68 años, sedentario, sin enfermedades → nivel inicial.
3. 70 años, hipertensión + diabetes (el ejemplo del enunciado).
4. 75 años, EPOC o problema respiratorio → resistencia adaptada.
5. 78 años, osteoporosis + caída reciente → equilibrio, nada de impacto.
6. 85 años, movilidad muy reducida → ejercicios sentado, sesiones cortas.
7. 72 años, obesidad + artrosis de rodilla → bajo impacto (natación, bici estática).
8. Varias enfermedades a la vez, con objetivos en conflicto (caso límite).

Para cada caso:
- [ ] Escenario y **por qué se ha elegido** (qué parte del conocimiento pone a prueba).
- [ ] Entrada (respuestas a las preguntas).
- [ ] **Salida original** del programa, copiada del terminal tal cual.
- [ ] Explicación de la salida a partir del conocimiento (qué reglas se activaron y por qué).
- [ ] Si es posible, comparación con lo que dijo el experto LLM en la ronda 6.

Marcad qué casos se usaron durante el desarrollo y cuáles son nuevos.

---

## 8. Reparto de roles

| Rol | Responsable | Tareas principales |
|---|---|---|
| **A — Experto y conocimiento** | … | Entrevistas con los LLM, registro, identificación, conceptualización, anexo LLM, declaración de IA |
| **B — Ontología** | … | Protégé, instancias (muchos ejercicios), exportación a CLIPS, documentación de la ontología y grafo |
| **C — Motor CLIPS** | … | Módulos, reglas, preguntas, salida, ejecución de las pruebas |

Todos:
- Revisión cruzada: cada uno revisa el trabajo de otro antes de cada reunión.
- Implementación de reglas a partir de la v2: A y B también escriben reglas de su parte.
- Redacción del informe, cada uno de su parte.

---

## 9. Estructura del informe (sigue la rúbrica)

1. **Introducción**: problema y estructura del documento.
2. **Identificación**: descripción, viabilidad, fuentes y objetivos.
3. **Conceptualización**: conceptos, subproblemas, proceso informal de resolución, ejemplos de conocimiento experto y **uso del LLM** (prompt y preguntas clave).
4. **Formalización**: construcción de la ontología paso a paso, descripción de todas las clases y slots, grafo, método de resolución justificado y correspondencia entre subproblemas y método.
5. **Implementación**: representación de la ontología en CLIPS, módulos, reglas destacadas, control y desarrollo incremental (v1 → v2 → v3).
6. **Pruebas**: criterio de selección, casos con salida original y explicación.
7. **Conclusiones**: qué funciona, limitaciones y mejoras.
8. **Declaración de uso de IA**: herramientas y versiones, finalidad, secciones afectadas, revisión y responsabilidad.
9. **Anexos**: fragmentos relevantes de las conversaciones con los LLM (no enteras) y la documentación de Protégé.

Hay que cuidar la ortografía, poner figuras útiles (jerarquía, flujo de módulos, descomposición) y tener una buena estructura: la rúbrica las puntúa.

---

## 10. Calendario día a día

| Día | Tareas |
|---|---|
| **Sáb 28 – Dom 29 nov** | Sección 1 completa. Rondas 1–3 de entrevista. Hojear los documentos. |
| **Lun 30 nov** | Rondas 4–5. Identificación escrita. Glosario. **Reunión 1**: cerrar la descomposición en subproblemas. |
| **Mar 1 dic** | Conceptualización (borrador). Ontología v1 en Protégé. Esqueleto de módulos CLIPS. |
| **Mié 2 dic** | Exportar la ontología a CLIPS y cargarla. Reglas mínimas en cada módulo. |
| **Jue 3 dic** | **Prototipo v1 funcionando de punta a punta.** **Reunión 2.** |
| **Vie 4 dic** | **Entrega del prototipo (23:59).** Ronda 6 de entrevista (casos). |
| **Sáb 5 – Lun 7 dic** | Poblar instancias de ejercicios. v2: enfermedades, objetivos, estructura de sesión. Formalización escrita. **Reunión 3** (lun). |
| **Mar 8 dic** | v2 cerrada. Ronda 7 (validación con el experto). |
| **Mié 9 – Jue 10 dic** | v3: variedad, excepciones, explicación. Ejecutar las pruebas y guardar las salidas. **Reunión 4** (jue). |
| **Vie 11 dic** | Documentar las pruebas. Implementación escrita. |
| **Sáb 12 dic** | Informe completo: revisión cruzada, ortografía, figuras, anexos. |
| **Dom 13 dic** | **Entrega.** |
| **14–15 dic** | Preparar la defensa: cada uno debe saber explicar todo el sistema. |

---

## 11. Checklist final de la rúbrica

- [ ] La identificación no copia el enunciado; incluye un análisis de viabilidad detallado y las fuentes.
- [ ] La conceptualización tiene conceptos, subproblemas detallados, proceso informal y ejemplos de conocimiento experto.
- [ ] La construcción de la ontología está explicada paso a paso.
- [ ] La ontología tiene todos los conceptos, atributos y relaciones necesarios, está documentada al completo e incluye el grafo.
- [ ] El método de resolución está justificado y los subproblemas encajan en él.
- [ ] Los módulos corresponden a los subproblemas y las reglas siguen el método.
- [ ] El desarrollo incremental (prototipos) está descrito.
- [ ] Se usan deftemplates y objetos; no hay variables globales y el control es elaborado.
- [ ] Hay 6 o más pruebas distintas, con casos nuevos y un criterio de elección explicado.
- [ ] Cada prueba incluye la salida original y una explicación basada en el conocimiento.
- [ ] Se cubren los casos comunes y las excepciones.
- [ ] El uso del LLM está documentado (prompt, preguntas y decisiones que salen del experto), para el punto extra.
- [ ] Está incluida la declaración de uso de IA.
- [ ] El código está comentado y se entrega.
