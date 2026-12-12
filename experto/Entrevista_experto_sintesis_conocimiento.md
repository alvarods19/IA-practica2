# Síntesis del conocimiento obtenido en la entrevista

**Cómo leer este documento.** Las referencias (Dx p.N) son las páginas de los documentos que citó el experto. "CE" significa criterio del experto: algo que no está en los documentos y que es práctica suya. R1-R6 indica la ronda de la entrevista de la que sale cada dato.

---

## 1. Identificación

**Objetivo.** El sistema genera un programa semanal de ejercicio para personas de 65 años o más. El programa tiene de 3 a 7 sesiones de 30 a 90 min. Cada sesión tiene tres partes (calentamiento, parte principal y vuelta a la calma), y las sesiones de la semana son variadas pero coherentes. El programa se adapta a la edad, la capacidad funcional, las enfermedades, las caídas y las preferencias de la persona.

**Entradas.** Las responde la persona o su cuidador mediante preguntas:
- edad, sexo, peso y talla;
- las 7 respuestas del PAR-Q;
- enfermedades con su estado de control y la medicación (6 familias);
- tensión arterial (TA) habitual;
- actividad actual y una escalera de capacidad expresada como actividades cotidianas;
- funcionalidad en la vida diaria y ayuda técnica;
- caídas y miedo a caer;
- pruebas opcionales: levantarse de la silla, apoyo sobre un pie y tándem, 4 m de marcha;
- autorización médica;
- preferencias, hábitos, material, días disponibles y minutos por sesión.

**Salidas.** El sistema produce una de estas tres:
1. un **programa semanal** (normal o adaptado), con calendario, sesiones detalladas, intensidad (Borg y zona de FC), avisos personales, material imprescindible, plan de progresión y fecha de revisión;
2. un **programa provisional** de contenido fijo, mientras falta la autorización médica;
3. una **derivación** al médico o al fisioterapeuta, con pautas de actividad cotidiana.

**Viabilidad.** El dominio es adecuado para un sistema basado en el conocimiento:
- La tarea es acotada y se resuelve en minutos con conocimiento experto.
- Existen fuentes escritas: guías SEGG/ACSM y manuales de prescripción, recogidos en los documentos D1-D5.
- Hay un experto disponible.
- Gran parte del conocimiento es heurístico y está expresado en umbrales.

Limitaciones aceptadas:
- No hay seguimiento entre sesiones: el sistema evalúa a la persona una sola vez.
- Los datos funcionales son autodeclarados, así que la clasificación queda marcada como "estimada".
- Los casos clínicamente complejos se excluyen y se derivan.

**Fuentes.**
- Experto: fisioterapeuta especializado en ejercicio para mayores.
- Documentos que cita el experto: D1 (ejercicio en el anciano frágil y por enfermedades), D2 (guía de actividad física para mayores y perfiles de dependencia), D3 (rehabilitación cardiaca y catálogo de movilidad y estiramientos), D4 (programa de ejercicio de la SEGG y catálogo de fuerza, equilibrio y flexibilidad) y D5 (manual de prescripción: PAR-Q, zonas, fases, factores de riesgo).

---

## 2. Conceptos del dominio

### 2.1 Persona (datos de entrada)

| Atributo | Valores |
|---|---|
| Edad / tramo | años; 65-74 / 75-84 / ≥ 85 |
| Sexo | H / M (solo para los kg de partida) |
| IMC | SEEDO: < 18,5; 18,5-24,9; 25-29,9; 30-34,9; 35-39,9; ≥ 40 |
| PAR-Q (numeración de D5) | P1 corazón, P2 dolor torácico con la actividad, P3 dolor torácico en el último mes, P4 mareo o pérdida de conocimiento, P5 articulaciones, P6 medicación para la TA o el corazón, P7 otra razón; cada una Sí/No |
| Medicación | betabloqueantes o verapamilo; diuréticos; vasodilatadores (IECA, ARA II, calcioantagonistas, alfabloqueantes); insulina u orales; estatinas o fibratos; tranquilizantes o hipnóticos |
| TA en reposo | normal < 130/85; normal-alta 130-139/85-89; grado 1 140-159/90-99; grado 2 160-179/100-109; grado 3 ≥ 180/110; desconocida |
| Actividad | días y minutos por semana; pasos/día (< 5.000; 5.000-7.499; 7.500-10.000; > 10.000); horas sentado (≤ 4 / 4-8 / > 8) |
| Actividad previa | tipo, días, minutos, si puede hablar mientras la hace |
| Escalera de capacidad | aseo / caminar tranquilo / un piso / dos pisos / trotar |
| Vida diaria | se asea y se viste solo; usa el transporte público solo; hace la compra, limpia y cocina |
| Ayuda técnica | ninguna / bastón / andador / silla de ruedas |
| Silla (prueba o preguntas P1-P3) | sin brazos / con brazos / no puede |
| Equilibrio (prueba o preguntas B1-B5) | normal / anormal / muy alterado |
| Marcha (prueba de 4 m o preguntas M1-M3) | ≥ 0,8 / 0,6-0,8 / < 0,6 m/s |
| Fried | pérdida de peso no intencionada, cansancio, baja actividad (la debilidad y la lentitud salen de la silla y la marcha) |
| Caídas en 12 meses | número; con lesión; con mareo o síncope |
| Miedo a caer | "¿le preocupa caerse?"; "¿ha dejado de hacer algo por miedo?" |
| Autorización médica | sí / no |
| Contexto | vive solo, cuidador, solo o en grupo, interior o exterior, horario, acceso a piscina o centro, material, tabaco, alcohol, sueño, alimentación |
| Disponibilidad | días por semana y minutos por sesión |

### 2.2 Enfermedad

**Atributos comunes:** controlada o estable (sí/no), subtipo o grado, complicaciones.

**Atributos derivados:**
- marcas de exclusión que activa;
- rango de Borg propio;
- componentes prioritarios y su dosis;
- orden fuerza/aeróbico;
- avisos;
- material imprescindible;
- nivel en la jerarquía de gravedad.

**Las 10 enfermedades imprescindibles**, con las preguntas condicionales de cada una:

| Enfermedad | Preguntas condicionales |
|---|---|
| HTA | — |
| Diabetes | tipo, insulina, si reconoce sus hipoglucemias, complicaciones (retinopatía, neuropatía periférica o autonómica, nefropatía, pie), años de evolución |
| Cardiopatía isquémica | tiempo desde el último evento, prueba de esfuerzo, riesgo, FC máxima de la prueba |
| Insuficiencia cardiaca | estable en el último mes, grado de disnea ≈ NYHA |
| EPOC | oxígeno, ingresos, inhalador, valoración del neumólogo |
| Obesidad | perímetro de cintura |
| Dislipemia | — |
| Osteoporosis u osteopenia | fractura vertebral o de cadera |
| Artrosis o prótesis de rodilla o cadera | localización, lado |
| Deterioro cognitivo | grado, cuidador |

**Segunda línea** (para una versión posterior): depresión, artritis reumatoide, secuelas de ictus, Parkinson, lumbalgia, incontinencia, déficit visual o auditivo e insuficiencia renal crónica.

### 2.3 Ejercicio (catálogo de D3/D4 + N1-N10, CE)

| Atributo | Valores |
|---|---|
| Componente principal y secundario | aeróbico, fuerza, equilibrio, flexibilidad, movilidad, coordinación |
| Región / grupo muscular | miembro inferior (cuádriceps, isquiotibiales, glúteo, aductor/abductor, pantorrilla, tobillo); miembro superior (hombro, bíceps, tríceps, pectoral, muñeca); tronco; cuello; cuerpo completo |
| Patrón de fuerza | empuje de piernas, cadera, pantorrilla, empuje de brazos, tracción de brazos |
| Posición | sentado; de pie con apoyo de 2 manos; de pie con 1 mano; sin apoyo; suelo; agua |
| Material | ninguno, silla, mesa, toalla, mancuernas, lastres, banda, pica, colchoneta, escalón, bicicleta estática, cinta, piscina |
| Impacto | ninguno / bajo / alto |
| Nivel de apoyo | 2 manos → 1 mano → 1 dedo → sin apoyo → ojos cerrados |
| Variantes | enlace a la variante más fácil y a la más difícil |
| Parte de la sesión | calentamiento, principal, vuelta a la calma |
| Dosificación | unidad (repeticiones, segundos, minutos), lateralidad, dosis por defecto, tiempo aproximado |
| Marcas de exclusión | S suelo; G giros; V isométrico o Valsalva; CB cabeza baja; C90 cadera > 90°, cruzar o rotar; FC flexión o rotación de columna; I impacto; R flexión profunda de rodilla; U una pierna u ojos cerrados; A agarre o carga en las manos; B brazos por encima de la cabeza con carga; X complejidad |

**Ejercicios ancla** (fijos en todas las sesiones): levantarse de la silla y flexión plantar.

**Bloques de fuerza:**
- A = silla, extensión de rodilla, flexión plantar, elevación lateral de brazos y bíceps;
- B = silla, extensión de cadera, elevación lateral de pierna, flexión de hombros y tríceps.

### 2.4 Actividad o deporte

| Atributo | Valores |
|---|---|
| Intensidad | METs |
| Impacto | ninguno / bajo / alto |
| Componentes que trabaja | — |
| Sustituye una sesión | sí / parcial / no |
| Indicaciones y contraindicaciones | — |
| Requisitos | instalación, monitor, grupo |

**Lista (18 actividades):** caminar, marcha nórdica, senderismo, bicicleta estática, bicicleta de calle, natación, aquagym, baile, Tai Chi, yoga o pilates adaptado, gimnasia del centro de mayores, fisioterapia preventiva, petanca, golf, tenis de dobles, escaleras, jardinería y trote.

**Desaconsejadas** (D4 p.28):
- Adaptables para quien ya las practica: atletismo, alpinismo, esquí, artes marciales.
- Nunca: lucha, hockey, patinaje y cualquier competición.

### 2.5 Objetivo (14 objetivos)

| Código | Objetivo |
|---|---|
| O1 | Prevenir caídas |
| O2 | Mejorar el equilibrio |
| O3 | Ganar fuerza y masa muscular |
| O4 | Mantener la autonomía |
| O5 | Mejorar la resistencia aeróbica |
| O6 | Controlar la TA |
| O7 | Controlar la glucemia |
| O8 | Mejorar el perfil lipídico |
| O9 | Reducir peso |
| O10 | Mantener la densidad ósea |
| O11 | Mejorar la movilidad articular |
| O12 | Reducir el dolor |
| O13 | Mejorar el ánimo |
| O14 | Socializar |

Opcionales: disnea, cognición, continencia.

**Atributos de cada objetivo:** los datos que lo activan, el componente que mejor lo trabaja y su nivel de prioridad (1 seguridad o enfermedad; 2 autonomía O1-O4; 3 aeróbico y metabólicos; 4 O11-O14).

### 2.6 Sesión, programa y fase

- **Sesión**: tipo (estructurada, ligera o actividad), duración, partes con minutos, orden de la parte principal, bloque de fuerza A/B, ejercicios con su dosis, Borg objetivo y zona de FC.
- **Programa semanal**: tipo (normal, adaptado o provisional), días, sesiones por día, fase, objetivos ordenados, avisos, material, plan de progresión, fecha de revisión, marcas "estimado" y "supervisión".
- **Fase**: inicial, mejora o mantenimiento. Se asigna **por componente** (regla N-f): una persona puede estar en mantenimiento aeróbico y en fase inicial de fuerza.

### 2.7 Conclusiones intermedias (conceptos abstractos)

| Conclusión | Valores |
|---|---|
| Aptitud | apto / provisional / no apto |
| Opción | a (normal) / b (adaptado) / c (derivar) |
| Supervisión | no / recomendada / obligatoria |
| Perfil funcional | independiente activo, independiente sedentario, frágil, dependiente leve, dependiente moderado, muy dependiente |
| Frágil | sí / no |
| Capacidad en METs | < 3 / 3-5 / 5-7 / ≥ 7 |
| SPPB estimada | 0-6 |
| Riesgo de caída | bajo / moderado / alto |
| Fase | por componente |
| Techo y suelo de Borg | escala 6-20 |
| Método de control | FC + Borg / Borg / test del habla |
| Zona de FC | dos valores en lpm, o "no aplica" |
| Tratar como hipertenso | sí / no |
| Clasificación estimada | sí / no |
| Marcas activas | — |
| Orden fuerza/aeróbico | — |
| Objetivos ordenados | — |
| Modalidades permitidas | — |
| Actividad previa | cuenta / no cuenta / sustituir |
| Variedad | sí / no |
| Días y minutos, plantilla, reparto F/E/A | — |
| Avisos personales | — |
| Material imprescindible | — |

### 2.8 Relaciones principales

- La Persona **padece** Enfermedades y cada Enfermedad **activa** marcas, avisos, objetivos y un techo de Borg.
- La Persona **tiene** una conclusión de Riesgo de caída, que **restringe** la posición y los ejercicios y **activa** O1-O2.
- El Ejercicio **lleva** marcas, **trabaja** componentes y grupos musculares, **requiere** material y **tiene** variantes más fácil y más difícil.
- El Objetivo **se trabaja con** componentes y actividades.
- El Programa **se compone de** Sesiones; la Sesión **contiene** Partes y la Parte **contiene** Ejercicios con su dosis.
- La Actividad previa **puede sustituir** Sesiones.
- La Fase (por componente) **determina** la dosis y la intensidad.

---

## 3. Subproblemas y proceso de resolución

### 3.1 Flujo (R5 con las correcciones de R5 y R6)

Cada paso pregunta solo lo que necesita, y un paso que termina el proceso evita todas las preguntas posteriores.

| Paso | Qué se hace | Puede terminar el proceso |
|---|---|---|
| 1 | Datos básicos: IMC, tramo de edad, FCmáx | Si < 65 años, queda fuera de alcance |
| 2 | Filtro de seguridad: PAR-Q | P2, P3 o P4 = Sí → no hay programa |
| 3 | Enfermedades, medicación y TA, con preguntas condicionales | Contraindicación absoluta o no controlada → no hay programa |
| 4 | Autorización médica (solo si hay motivo) | Aptitud apto / provisional / no apto. El provisional **no** se salta los pasos 5, 6 y 8 (corrección N-i, R6) |
| 5 | Actividad actual y capacidad en METs | < 3 METs → c |
| 6 | Funcionalidad: vida diaria, ayuda técnica, silla, marcha, equilibrio, Fried, SPPB estimada | Muy dependiente, silla de ruedas, necesita a otra persona para levantarse, no camina 5 min o SPPB estimada 0-1 → c |
| 7 | Caídas y miedo → riesgo de caída | Se calcula **antes** de la opción (corrección de R5). Caída con síncope → vuelve al paso 2 |
| 8 | Decisión de alcance y supervisión, con las combinaciones de enfermedades | Opción c o combinación de "derivar" → fin |
| 9 | Fase por componente, techo y suelo de Borg, método de control y zona de FC | No |
| 10 | Objetivos activados y su orden, preferencias y hábitos | No |
| 11 | Días y minutos (tabla base + modificadores + disponibilidad), plantilla semanal, reparto F/E/A, orden de las partes | No |
| 12 | Construcción: filtro por marcas, posición y material → selección → dosis → rotación A/B → actividad previa | No |
| 13 | Comprobación final → corrección → avisos, material, progresión, fecha de revisión y marcas | No |

### 3.2 Vueltas atrás

- **No queda ningún ejercicio** de piernas o de equilibrio tras el filtro: se baja a la variante sentado. Si sigue sin haber, a → b; si ya estaba en b, b → c.
- **No hay ninguna modalidad aeróbica**: se usa N1 (marcha sentado) o N8 (pedaleo sentado). Si no es posible, a → b → c.
- **Un mínimo semanal no cabe en el tiempo disponible**: se redistribuye con el orden de recorte. Si aun así no cabe, se entrega con el aviso "por debajo del mínimo recomendado".
- **La dosis de la fase supera el techo de una enfermedad**: gana el techo y la fase no cambia.
- **La supervisión es obligatoria pero la persona dice que no la tendrá**: se mantiene el aviso. Solo las combinaciones de "derivar" paran el proceso.

### 3.3 Metodología de resolución

El problema es **híbrido**:

1. **Pasos 1-11: clasificación heurística.**
   - **Abstracción de datos**: las respuestas se convierten en abstracciones cualitativas. Por ejemplo, "sube un piso pero no dos" → 3-5 METs; las preguntas B1-B5 → equilibrio "anormal"; la suma de silla, equilibrio y marcha → SPPB estimada; la combinación de factores → riesgo de caída alto; la TA desconocida → "tratar como hipertenso".
   - **Asociación heurística**: las abstracciones se asocian a una solución abstracta: opción a/b/c, supervisión, fase, techo de Borg, objetivos, días × minutos y plantilla.
   - **Refinamiento**: la solución abstracta se concreta en la plantilla semanal y el reparto F/E/A.
   El experto razona exactamente así: primero clasifica a la persona (perfil, riesgo, fase) y después aplica tablas asociadas a cada clase.

2. **Pasos 12-13: diseño por propuesta y revisión.**
   - Se **propone** una semana: ejercicios del catálogo filtrado según el orden de preferencia, más la dosis inicial.
   - Se **verifican restricciones**: mínimos y máximos semanales, marcas, 48 h entre sesiones de fuerza del mismo grupo, techo de intensidad, calentamiento y vuelta a la calma.
   - Se **revisa** con un orden fijo de correcciones: seguridad → mínimos → descansos → volumen → variedad.
   Este es el esquema propose-and-revise. La solución no está en un conjunto cerrado de respuestas precalculadas: se construye combinando elementos bajo restricciones.

---

## 4. Heurísticas clave

### S1. Seguridad y aptitud

| # | Heurística | Origen |
|---|---|---|
| H1 | Si PAR-Q P2, P3 o P4 = Sí → no hay programa hasta la valoración médica; solo pautas de actividad cotidiana | R2, R6; D5 p.62-63 + CE |
| H2 | Si hay contraindicación absoluta (lista ACSM: angina inestable, IC aguda, arritmia no controlada, infarto reciente complicado, etc.) o una enfermedad imprescindible no controlada → no hay programa | R1; D1 p.69-70 |
| H3 | Si TA ≥ 160/105 → no hay programa hasta que esté controlada con fármacos | R1, R2; D5 p.41 |
| H4 | Si es diabético y no reconoce sus hipoglucemias → no hay programa | R1; D5 p.49 |
| H5 | Si hay cardiopatía, IC o EPOC sin valoración del especialista → no apto | R2; D1 p.24, p.59 |
| H6 | Si hay motivo de autorización (> 69 años sin hábito de actividad, cualquier "Sí" del PAR-Q que no sea P2-P4, diabetes, prótesis, obesidad con factores de riesgo, TA 140-159/90-99 sin control) y no tiene autorización → programa provisional: ≤ 4 semanas, 3 días no consecutivos × 30 min, Borg 9-11, sin cargas, aeróbico en bloques de 5 min, aviso fijo | R2; D5 p.13, p.44, p.62-63 + CE |
| H7 | Si es diabético con autorización pero sin prueba de esfuerzo → programa completo con techo de Borg 12; para pasar a la fase de mejora se pide la prueba | R6 (N-b); D5 p.49 |
| H8 | Si la TA es desconocida → tratar como hipertenso: intensidad moderada como máximo, calentamiento ≥ 7 min, vuelta a la calma ≥ 10 min, sin Valsalva | R1; D5 p.41-42 |
| H9 | Si falta un dato de seguridad → elegir la categoría de más riesgo y la intensidad más baja de la fase inicial, y anotarlo | R1, CE |

### S2. Abstracción funcional

| # | Heurística | Origen |
|---|---|---|
| H10 | Si hay resultado de una prueba, manda la prueba. Si solo hay preguntas, se usa la equivalencia y, ante la duda, la categoría peor, pero **nunca** "no puede" ni "< 0,6 m/s" por duda | R3, CE |
| H11 | La capacidad es el nivel más alto que hace de forma habitual sin parar ni ahogarse. Solo se asea o no camina 5 min → < 3 METs. Caminar tranquilo 10-15 min → ≈ 3. Un piso o paso ligero → 3-5. Dos pisos o bailar → 5-7. Trotar → ≥ 7. Si dice "sí, pero ahogándose" → el nivel inferior | R3; D5 p.24 + CE |
| H12 | SPPB estimada = silla (2/1/0) + equilibrio (2/1/0) + marcha (2/1/0). 6 → a; 4-5 → b (a si es activo); 2-3 → b con supervisión; 0-1 → c | R3, CE |
| H13 | Si hay ≥ 3 criterios de Fried, o marcha < 0,6 m/s → frágil. Para Fried, la lentitud es < 0,8 m/s y la debilidad es "se levanta con brazos" | R1, R6 (N-e); D1 p.16-17 + CE |
| H14 | Perfil por la vida diaria: no se asea ni se viste solo → muy dependiente. Dificultad con el transporte público → dependiente leve. Además, con la compra, la limpieza o la cocina → moderado. Sedentario = < 30 min/día y < 3 días/semana | R1; D2 p.41-50 |

### S3. Riesgo de caída

| # | Heurística | Origen |
|---|---|---|
| H15 | Riesgo **moderado** si se cumple uno de: 1 caída sin lesión, miedo a caer, bastón, tranquilizantes o hipnóticos, prueba de equilibrio anormal, se levanta con brazos, ≥ 85 años | R2, CE; D2 p.48 |
| H16 | Riesgo **alto** si se cumple uno de: ≥ 2 caídas, caída con lesión o con síncope, andador, marcha < 0,6 m/s o SPPB ≤ 6, no se levanta ni con brazos, o ≥ 2 criterios moderados | R2, CE |
| H17 | Riesgo moderado o alto → equilibrio en **todas** las sesiones. Alto → empezar sentado, de pie solo con apoyo de dos manos, siempre acompañado, sin marcas U, G ni S; recomendar grupo de prevención de caídas | R2; D1 p.17, p.20; D4 p.19 |
| H18 | Si vive solo y el riesgo es alto → nada de equilibrio de pie sin alguien en casa; recomendar teleasistencia | R3, CE |

### S4. Alcance y supervisión

| # | Heurística | Origen |
|---|---|---|
| H19 | Opción por perfil: activo o sedentario → a; frágil o dependiente leve → b; dependiente moderado → b solo si cumple las demás condiciones, si no c; muy dependiente → c. Siempre manda la condición más restrictiva | R2; D2 p.44-52 |
| H20 | < 3 METs, no se levanta sin ayuda de otra persona, no camina 5 min o silla de ruedas → c. 3-5 METs → b; en una persona independiente esa b solo fracciona el aeróbico, sin sesiones sentado (N-a) | R2, R6; D5 p.31, p.34 |
| H21 | Deterioro cognitivo sin cuidador que no puede seguir instrucciones escritas → c | R2, CE |
| H22 | Supervisión **obligatoria** con: cardiopatía o IC + EPOC; cardiopatía o IC + insulina; EPOC con oxígeno + frágil; fractura vertebral + riesgo alto; neuropatía + riesgo alto; ≥ 3 enfermedades imprescindibles + frágil. **Derivar** con: deterioro cognitivo + insulina o cardiopatía sin cuidador; IC con disnea a esfuerzos mínimos + otra enfermedad imprescindible | R4, CE |
| H23 | Frágil o SPPB estimada 2-3 → supervisión o grupo recomendado | R2; D2 p.44; D1 p.18 |

### S5. Fase

| # | Heurística | Origen |
|---|---|---|
| H24 | Fase **inicial** si se cumple cualquiera de: sedentario, < 5.000 pasos, < 7 METs, frágil o dependiente, se levanta con brazos o marcha < 0,6, pausa ≥ 4 semanas, viene de programa provisional. Ante criterios discrepantes, la fase más baja | R2; D5 p.13, p.33, p.35 |
| H25 | Fase de **mejora** si se cumplen todas: ≥ 3 días × 30 min desde hace ≥ 1 mes, 5.000-10.000 pasos, aguanta 20 min continuos con Borg ≤ 13 y se levanta sin brazos. **Mantenimiento**: 4-5 días × 45-60 min desde ≈ 6 meses, o > 10.000 pasos, o ≥ 7 METs | R2; D5 p.33-34 + CE |
| H26 | Duración mínima de la fase inicial: 4 semanas (65-74), 6 (75-84), 8-10 (≥ 85 o frágil). Fase de mejora: 6-12 meses | R2; D5 p.34, p.66 + CE |
| H27 | Hospitalización, cirugía, evento cardiaco o caída con lesión → vuelta a la fase inicial y autorización médica | R2; D1 p.12; D2 p.51 |

### S6. Intensidad y método de control

| # | Heurística | Origen |
|---|---|---|
| H28 | Escala Borg 6-20 con equivalencias: ligera 10-11 ≈ 35-54 % FCmáx; moderada 12-13 ≈ 55-69 %; vigorosa 14-16 ≈ 70-89 % | R2; D5 p.29 |
| H29 | Rango por fase: inicial 10-12 (frágil 10-11); mejora 12-13; mantenimiento 12-14 (frágil 12-13). Techo por edad: 14 / 13-14 / 13. Si hay enfermedad, manda su rango: cardiopatía 11-13, HTA 12-13, EPOC 11-14. El techo final es el mínimo de todos | R2; D1 p.19, p.25, p.33, p.60; D5 p.68 + CE |
| H30 | FCmáx = 208 − 0,7 × edad. Fase inicial al 50-60 %; mejora al 60-70 %; mantenimiento ≤ 75 % en mayores. Karvonen si se conoce la FC de reposo | R1, R2; D5 p.22-23, p.68-69 |
| H31 | Solo Borg o test del habla con: betabloqueantes, neuropatía autonómica, ejercicio en el agua, arritmia o marcapasos, no sabe tomarse el pulso, frágil o ≥ 85 años. Con deterioro cognitivo, solo test del habla. Excepción: betabloqueantes + prueba de esfuerzo hecha con la medicación → zona de FC de la prueba (N-c) | R2, R6; D5 p.26, p.42, p.53; D1 p.24-26 |
| H32 | EPOC → no usar la fórmula de FCmáx; controlar por Borg, disnea y saturación > 90 % | R3; D1 p.61-62 |

### S7. Objetivos

| # | Heurística | Origen |
|---|---|---|
| H33 | Activación de objetivos: caídas, miedo, osteoporosis o ≥ 75 años → O1. Frágil, se levanta con brazos o pérdida de peso → O3. HTA → O6. Diabetes → O7. IMC ≥ 30 → O9. Osteoporosis → O10. Vive solo → O14 | R3; D4 p.7-8; D1 p.13-17 |
| H34 | Prioridad: seguridad y enfermedad (fijan el techo) → autonomía O1-O4 (≥ 50 % de la parte principal en frágiles y ≥ 75 años) → aeróbico y metabólicos → O11-O14 integrados en otras partes. Los objetivos que pide la persona suben dentro de su nivel, sin pasar por delante de uno superior | R3, R5, CE |
| H35 | Si es frágil y obeso → O9 se subordina a O3 y O1: nunca adelgazar sin entrenar fuerza | R3; D5 p.44 |

### S8. Días y duración

| # | Heurística | Origen |
|---|---|---|
| H36 | Base: inicial 3 × 30-45 min (opción b: 3 × 30); mejora 3 → 5 × 45-60 (b: 3-4 × 30-45); mantenimiento 4-5 × 45-60 (b: 3-4 × 45). Nunca por debajo de 3 × 30 | R4; D5 p.33-34 + CE |
| H37 | Modificadores en orden: ≥ 85 años → como máximo 4 días y 45 min; 75-84 → como máximo 60 min. Obesidad, diabetes o dislipemia → +1-2 días ligeros. HTA → 4-5 días. Cardiopatía, IC o EPOC sin supervisión → 3 días estructurados y ≤ 60 min. La actividad previa que cuenta ocupa un día. Se usa el menor entre lo recomendado y lo disponible | R4; D5 p.32, p.41; D1 p.44 |
| H38 | 6-7 días solo si los días añadidos son ligeros (paseo con Borg ≤ 11 + movilidad). Como máximo 5 días en fase inicial, frágiles, ≥ 85 años o cardiopatía sin supervisión. No más de 3 sesiones intensas, ni dos seguidas | R4; D5 p.31; D2 p.8 |
| H39 | Pasar de 60 min solo si: es independiente, está en mejora o mantenimiento, tiene < 85 años, **y** tiene un objetivo de volumen o hace una actividad de 45 min + fuerza. Una sesión de más de 60 min se puede repartir en dos momentos del día (N-h). El aeróbico continuo nunca pasa de 60 min | R4, R6; D5 p.69 |
| H40 | Si tiene menos tiempo, se recorta en este orden: actividades complementarias y flexibilidad de la parte principal → minutos de aeróbico (a paseos de ≥ 10 min) → ejercicios de fuerza (hasta 4-5) → días (hasta 3). Nunca se recortan el calentamiento, la vuelta a la calma, la fuerza 2 días ni el equilibrio con riesgo. Si tiene más tiempo, el sobrante se propone como actividad ligera libre | R4, CE |

### S9. Estructura de la sesión y distribución semanal

| # | Heurística | Origen |
|---|---|---|
| H41 | Reparto de la sesión (calentamiento / principal / vuelta a la calma): 30 → 7/18/5; 45 → 8/30/7; 60 → 10/40/10; 75 → 10/52/13; 90 → 12/63/15. Con HTA o vasodilatadores, calentamiento ≥ 7 y vuelta a la calma ≥ 10 | R4; D5 p.35-36, p.41-42 |
| H42 | Orden de la parte principal: equilibrio → fuerza → aeróbico. Si hay cardiopatía, IC o EPOC: aeróbico → fuerza | R1, R4; D1 p.19, p.24, p.60; D5 p.36 |
| H43 | Reparto F/E/A de la parte principal: ≈ 25/15/60 en 65-74 años y ≈ 40/30/30 en ≥ 85 o frágiles | R2, CE |
| H44 | Fuerza en días no consecutivos por grupo muscular (48 h). Fase inicial en días alternos. ≥ 1 día sin ejercicio estructurado. En diabéticos, ≤ 2 días seguidos sin actividad | R4; D4 p.9; D5 p.33, p.48 |
| H45 | Plantillas: 3 días = L-X-V completas; 4 = + sábado ligero; 5 = L-X-V con fuerza y equilibrio + M-J aeróbico y flexibilidad; 6-7 = + días ligeros | R4; D4 p.9, p.11 |
| H46 | Variedad: fuerza en bloques A/B alternos; equilibrio sin repetir en sesiones seguidas (salvo los ejercicios ancla); modalidad aeróbica alterna. **Sin variedad** con deterioro cognitivo (siempre), en fase inicial (2-4 semanas) y con ≥ 85 años, frágiles o riesgo alto (4 semanas) | R5, CE; D2 p.38 |

### S10. Selección y dosis

| # | Heurística | Origen |
|---|---|---|
| H47 | Se excluye todo ejercicio con una marca activa. Por ejemplo: HTA, cardiopatía o EPOC → V; prótesis de cadera → C90; osteoporosis vertebral → FC, I, CB; retinopatía → V, CB, I; artrosis de rodilla → R, I; riesgo alto → S, U, G | R3, R4; D4 p.12, p.22-27; D5 p.41, p.49-50; D1 p.68 |
| H48 | Preferencia entre ejercicios que pasan el filtro: posición más estable → material disponible (o sustituto) → objetivo prioritario (a igualdad, el que sirve a más objetivos) → cubrir los 5 patrones de fuerza → preferencias → variedad | R5, CE |
| H49 | La preferencia de la persona no anula los mínimos (fuerza 2 días, equilibrio si hay riesgo) pero decide cómo se cubren. Por ejemplo, "no me gustan las pesas" → fuerza con el peso del cuerpo | R5, R6, CE |
| H50 | Dosis de fuerza: "elija un peso con el que le sobren unas 3 repeticiones", Borg 11-13. Más de 15 repeticiones fáciles = demasiado ligero; menos de 8 = demasiado pesado. Frágil: haría ≥ 25 → 8-12 repeticiones con Borg 9-11. HTA o cardiopatía: haría ≥ 20 → 10-15. Ritmo 3-1-3; descanso ≈ 1 min (2-3 min en cardiopatía y EPOC) | R5; D1 p.19, p.26, p.43; D2 p.31; D4 p.12-13 |
| H51 | Kg de partida en brazos / piernas: mujer frágil 0-0,5 / 0; mujer independiente 0,5-1 / 0-0,5; hombre frágil 0,5 / 0; hombre independiente 1-2 / 0,5-1 | R5, CE |
| H52 | Número de ejercicios por sesión: fuerza 4-8 (frágil 6-8 como máximo); equilibrio 2-4; estiramientos 4-8, de 10-30 s × 3-5; movilidad 6-10 de 1 × 5-6 | R4; D4 p.22; D5 p.37 |
| H53 | La actividad previa **cuenta** como sesión aeróbica si es aconsejable y sin restricciones, tiene Borg ≥ 12 y bloques de ≥ 10 min. Si es ligera, se mantiene sin contar. Si está contraindicada, se sustituye por la más parecida. Un deporte "con precaución" se mantiene si ya lo practicaba, tiene autorización y riesgo bajo (N-d) | R3, R6; D5 p.30; D4 p.29 |
| H54 | Material por defecto: silla, mesa, toalla, sin pesas. Botella de 0,5 l ≈ 0,5 kg. Sin peso → 15-20 repeticiones lentas | R4; D4 p.9, p.12 |

### S11. Multimorbilidad

| # | Heurística | Origen |
|---|---|---|
| H55 | Las restricciones se suman. La intensidad toma el techo más bajo (si el suelo queda por encima del techo, gana el techo). Si una enfermedad exige solo Borg, todo el programa se controla con Borg. El volumen semanal lo fija la enfermedad que pide más, pero la dosis por sesión la fija la más grave; el volumen extra va en días ligeros. Fase y progresión: las más lentas | R4, CE; D5 p.32 |
| H56 | Jerarquía de gravedad: no controlada > IC > cardiopatía > EPOC > diabetes con insulina o complicaciones > deterioro cognitivo > osteoporosis con fractura > HTA > diabetes sin insulina > artrosis o prótesis > obesidad > dislipemia | R4, CE |
| H57 | Betabloqueante + insulina → más controles de glucemia y siempre acompañado | R4; D5 |

### S12. Comprobación final y avisos

| # | Heurística | Origen |
|---|---|---|
| H58 | Mínimos semanales. Aeróbico: ≥ 45-60 / 90-120 / 150 min según la fase (b: ≥ 30-45), con un máximo de 300. Fuerza: 2-3 días. Equilibrio: ≥ 2 sesiones con riesgo bajo, todas si es moderado o alto. Flexibilidad: ≥ 2-3 días. Intensas: ≤ 3 (0 en fase inicial, frágiles, ≥ 85 años, cardiopatía, IC o EPOC) | R5; D1 p.41; D5 p.31, p.38 |
| H59 | Orden de corrección si falla algo: seguridad → mínimos → descansos → volumen → variedad. Nunca se entrega con un fallo de seguridad | R5, CE |
| H60 | Avisos: solo los de 4.C y 4.D que afectan a la persona. Por ejemplo: glucemia < 100 → hidratos; > 250 con cetonas o > 300 → no hacer la sesión; TA ≥ 160/100 → no hacer la sesión; ganancia de ≥ 2 kg en 1-3 días en IC; inhalador en EPOC; medicación de rescate en cardiopatía. Además, material imprescindible por enfermedad, fecha de revisión (4-6 semanas en fase inicial) y "clasificación estimada" si procede | R1, R4, R5; D1 p.27-28; D5 p.49-52, p.66 |
| H61 | El riesgo de caída no se comunica "en crudo": se traduce en instrucciones. Sí se comunican la aptitud provisional, la supervisión, la fase (en palabras), el Borg y la zona de FC, y los objetivos | R5, CE; D4 p.8 |

---

## 5. Los 7 casos como juegos de prueba

| Caso | Entradas resumidas | Salida esperada |
|---|---|---|
| 1 | Mujer de 70 años, IMC 28; HTA controlada con IECA; DM2 con metformina sin complicaciones; con autorización y sin prueba de esfuerzo; sedentaria; sube 1 piso; silla, equilibrio y marcha normales; 0 caídas; prefiere grupo; 4 días × 45 min; botellas | Apta; independiente sedentaria; 3-5 METs → b por capacidad (N-a); riesgo bajo; fase inicial; Borg 11-12 (techo 12, N-b); FC 80-95 lpm; marca V; vuelta a la calma ≥ 10 min. L-X-V sesión de 45 min (calentamiento 7, equilibrio 3, fuerza en circuito de 5 ejercicios × 1 serie de 12-15, aeróbico 2 × 8 min, vuelta a la calma 10) + sábado paseo de 30 min; sin variedad 4 semanas; avisos de glucemia, pies y TA; tensiómetro y glucómetro |
| 2 | Hombre de 65 años, IMC 33, cintura 112 cm; dislipemia con estatina; TA desconocida; fumador; nunca ha hecho ejercicio y sin autorización; 3.500 pasos; para a mitad de un piso; silla con esfuerzo; marcha 0,6-0,8; "no me gustan las pesas"; 5 días × 60 min; bicicleta estática | Provisional (obesidad + factores de riesgo); ≈ 3 METs; SPPB estimada 4; frágil 3/5 (obesidad sarcopénica); b; tratar como hipertenso; Borg 9-11, ≤ 89 lpm; marcas V, I. Provisional L-X-V × 30 min (bicicleta 2 × 5 min, fuerza con el peso del cuerpo, equilibrio con dos manos) + 2 paseos libres; aviso de medir la TA. Después: 5 días, fuerza "funcional" sin pesas |
| 3 | Mujer de 82 años; osteoporosis con fractura de D12; lorazepam; 1 caída hace 6 meses con hematoma; miedo a caer; bastón; silla con brazos; B5 = se agarra; llega justo al paso de cebra; vive sola; 3 días × 30-40 min | Apta; dependiente moderada; frágil; SPPB estimada 2; riesgo alto; b con supervisión **obligatoria** (fractura vertebral + riesgo alto); fase inicial 8-10 semanas; Borg 10-11; control por Borg y test del habla, ≤ 90 lpm; marcas S, FC, CB, I, U, G. L-X-V × 37 min (calentamiento sentada, equilibrio con dos manos o sentada, 5 ejercicios de fuerza × 1 incluido N9, marcha con bastón 2 × 5 min) + 2 paseos acompañados; avisos de lorazepam, hogar y teleasistencia |
| 4 | Hombre de 76 años; infarto hace 2 años; prueba de esfuerzo de riesgo bajo con bisoprolol (FC máx. 128, reposo 58); artrosis de rodilla; tenis de dobles 2 días + paseos; 8.000 pasos; pruebas normales; piscina; 5 días × 60 min; mancuernas de 2 kg y banda | Apto; independiente activo; a; supervisión recomendada al inicio; riesgo bajo; fase de mejora; Borg 11-13; zona 86-100 lpm con la FC de la prueba (N-c), ≤ 96 lpm en fuerza; aeróbico antes que fuerza; marcas V, R, I; tenis mantenido (N-d). L caminar + fuerza A; X natación + fuerza B; V aeróbico + equilibrio + flexibilidad; M-J tenis; ≈ 190 min aeróbicos; medicación de rescate |
| 5 | Mujer de 68 años; prótesis de cadera izquierda; osteopenia; camina 60 min/día + aquagym 2 días; > 10.000 pasos; sin fuerza previa; 6 días × 90 min; lastres, banda, colchoneta, piscina | Apta; activa; a; riesgo bajo; mantenimiento en aeróbico e **inicial en fuerza** (N-f); Borg 12-14; zona 104-120 lpm; marcas C90 e I. 6 días: M y J fuerza + equilibrio (45, mañana) + aquagym (45, tarde) (N-h); L y V caminata de 60; S fuerza A + caminata; X día ligero; fuerza 3 días; ≈ 200 min aeróbicos; el tiempo de más no se convierte en más intensidad |
| 6 | Mujer de 87 años; pérdida de 4 kg; HTA con diurético y sin cifras; artrosis; sin autorización (cita en 3 semanas); andador; se apoya en los muebles; 1 caída al girarse; dependiente moderada; camina 10 min y se cansa; vive con su hija | **Derivar** (c): < 3 METs y SPPB estimada 1. Frágil 5/5; riesgo alto. No hay provisional (N-i). Pautas cotidianas asistidas por la hija; adelantar la cita médica. Cambia a provisional b solo si cambian **los dos** criterios |
| 7 | Hombre de 79 años; IC con ingreso hace 5 semanas y cambio de medicación; disnea al vestirse; DM2 con insulina; deterioro cognitivo leve; vive solo; 2 caídas, una con mareo; camina 5-10 min con pausas | **Derivar / no hay programa**. Cinco motivos, cada uno suficiente: P4 = Sí, IC sin prueba con cambio de betabloqueante, disnea con esfuerzos mínimos + otra enfermedad, deterioro cognitivo + insulina viviendo solo, < 3 METs. Rehabilitación cardiaca; pautas de peso diario, levantarse en tres tiempos, glucemia y teleasistencia |

**Pruebas derivadas:**
- **Caso 7**: cinco variantes, cada una con un solo motivo activo; todas deben dar "derivar".
- **Caso 6**: comprobar la conjunción METs ≥ 3 **y** SPPB estimada ≥ 2 para cambiar la decisión, y la corrección N-i.
- **Multimorbilidad** (R4): HTA + cardiopatía → 4 días (3 estructurados de 45-60 min con aeróbico primero + 1 ligero), Borg 11-13. DM2 + obesidad + artrosis → 5 días, fuerza 3 días, sin impacto ni marca R. EPOC + osteoporosis vertebral + frágil → b, 3 × 30 min, aeróbico antes que fuerza, Borg 10-11.

---

## 6. Decisiones de diseño tomadas por recomendación del experto

1. **Evaluación única.** El sistema evalúa una sola vez. Los controles antes de cada sesión (4.C) y durante la sesión (4.D) se entregan como **instrucciones escritas personalizadas**, y el programa lleva **fecha de revisión** ("el programa caduca").
2. **Tres salidas posibles**: programa (a o b), programa **provisional** y **derivación** con pautas cotidianas. Se descarta el "programa completo válido tras la autorización" porque la persona lo empezaría igualmente.
3. **Encaje con el mínimo de 3 × 30 min.** La fase inicial y la opción b usan 3 × 30 min con solo 10-15 min de esfuerzo real, fraccionado en bloques de 5 min con pausas. Los casos que necesitarían sesiones de 5-10 min (< 3 METs, muy dependientes) se derivan.
4. **Escala de Borg 6-20** como referencia, con etiquetas verbales y equivalencias % FCmáx / FCR. FCmáx con la fórmula de Tanaka.
5. **Pruebas funcionales opcionales** con equivalencias por preguntas y "SPPB estimada" de 0 a 6. Programa marcado como "clasificación estimada". Ante la duda, la categoría peor, sin llegar nunca a los valores que llevan a derivar.
6. **Numeración del PAR-Q de D5** (P4 = mareo o pérdida de conocimiento).
7. **Primera versión con 10 enfermedades**; las 8 de segunda línea quedan para después.
8. **Catálogo** de D3 y D4, con las marcas de exclusión codificadas y los ejercicios nuevos N1-N10 justificados por el experto (variantes sentado, postural N9, remo N10).
9. **Fase por componente** (N-f).
10. **El sistema reparte los días**: la persona solo indica cuántos días y cuántos minutos tiene.
11. **Sesiones de más de 60 min** divisibles en dos momentos del día (N-h).
12. **El riesgo de caída se comunica de forma implícita**; el perfil, la SPPB y los METs son internos.
13. **El programa provisional no se salta los criterios de derivación** (N-i).
14. **Orden de cálculo**: el riesgo de caída y la SPPB se calculan antes que la opción a/b/c; la comprobación final va antes de los avisos.

---

## 7. Dudas y discrepancias abiertas

**Discrepancias entre documentos, resueltas por el experto (conviene citarlas en la memoria):**
- **Orden fuerza/aeróbico**: D1 frágil (fuerza primero) frente a D1 cardiopatía (aeróbico primero). Se resuelve por enfermedad.
- **Repeticiones**: 8-12 (D2), 8-15 (D4), 10-15 (D5). Se empieza en 10-15.
- **TA para suspender la sesión**: > 160/100 (D1 p.27) frente a ≥ 180/110 (D1 p.33). Se adopta 160/100 y se reserva 180/110 para derivar.
- **Intensidad de mantenimiento**: 70-75 % (D5) frente a ≤ 75 % / Borg 13-14 en mayores.
- **Días de aeróbico en diabetes**: 4-7 (D5 p.54) frente a 3-5.
- **Volumen en cardiopatía**: D1 frente a D3; se progresa de D1 a D3 con autorización.
- **Intensidad aeróbica para el hueso**: 70-85 % (D1 p.67), limitada por el techo de la persona.
- **Fase inicial de D5** (2 × 12-20 min) por debajo del mínimo del sistema.

**Umbrales que son criterio del experto** (no validados por los documentos): cortes de la SPPB y de la SPPB estimada, Fried ≥ 3, equivalencias pregunta → prueba, escalera de METs, criterios de riesgo de caída, techos por edad, reparto F/E/A, kg de partida, tiempos por ejercicio, jerarquía de gravedad y combinaciones de supervisión o derivación. Habría que indicarlo en la memoria y, si es posible, contrastarlos.

**Ambigüedades por resolver al formalizar:**
- Frontera entre dependiente leve y moderado (caso 3, que se resolvió con la categoría peor).
- Si un hematoma cuenta como "lesión" en una caída.
- Cuándo una persona "independiente" con 3-5 METs es b solo por capacidad (N-a) y qué cambia exactamente frente a la opción a.
- Duración del programa provisional si la cita médica tarda más de 4 semanas.

**Alcance:**
- El sistema genera **una semana tipo**; la progresión de las semanas siguientes va como texto.
- No hay reevaluación automática tras eventos como caídas o ingresos; solo se avisa de que hay que volver a generar el programa.

**Otros:** el catálogo de ejercicios debe completarse con las dosis por defecto y los tiempos aproximados de cada uno.

---

## 8. Preguntas más relevantes de la entrevista

1. (R1) ¿Qué decisiones toma al diseñar un programa y en qué orden? ¿Cuáles dependen de otras?
2. (R1) ¿Qué información mínima necesita? ¿Cuáles son imprescindibles y cuáles solo afinan, y con qué categorías?
3. (R1) ¿En qué casos no recomendaría ejercicio sin supervisión médica, con umbrales concretos? ¿En cuáles lo limitaría?
4. (R1) Si falta un dato o la persona no sabe responder, ¿qué hace?
5. (R2) Por cada perfil funcional, ¿programa normal, adaptado de 3 × 30 min o derivar? ¿Qué datos cambian la opción?
6. (R2) Mientras falta la autorización médica, ¿no dar programa, dar uno provisional o dar el completo con aviso? ¿Con qué contenido?
7. (R2) ¿Qué escala de Borg usa? ¿Qué rango por fase y perfil? ¿Cómo influye la edad (> 70, > 80)?
8. (R2) ¿Con qué criterios y umbrales asigna la fase inicial, de mejora o de mantenimiento, y qué cambia entre ellas?
9. (R2) ¿Cómo combina caídas, miedo, ayuda técnica, fármacos y pruebas en un nivel de riesgo de caída, y qué cambia en el programa con cada nivel?
10. (R3) ¿Qué preguntas sustituyen a las pruebas de la silla, el equilibrio y la marcha, y cómo estima los METs con actividades cotidianas?
11. (R3) ¿Qué características de un ejercicio usa para elegirlo o descartarlo, y con qué valores?
12. (R3) ¿Qué objetivos puede tener un programa, qué los activa y cuáles se refuerzan o compiten entre sí?
13. (R4) Con varias enfermedades de recomendaciones opuestas, ¿qué regla aplica? (Con tres combinaciones de ejemplo.)
14. (R4) ¿Cómo elige los días (3-7) y la duración (30-90 min)? ¿Qué recorta si falta tiempo?
15. (R5) Paso a paso con una persona nueva: preguntas, datos, conclusión de cada paso y cuándo termina el proceso. ¿En qué orden aplica los criterios y cuándo vuelve atrás?
16. (R5) ¿Qué comprueba antes de entregar el programa (mínimos y máximos semanales) y qué corrige primero si algo falla?
