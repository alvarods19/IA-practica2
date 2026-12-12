# El código CLIPS explicado, fichero a fichero

> **Aviso (2026-12-12):** este documento describe la **v1**. La v2 cambia la ontología y las reglas (subclase `Actividad`, material, Borg 6-20, derivación, días ligeros, bloques de la parte principal...). Los cambios están en `informe/registro-decisiones.md` (D2-D11) y el `.rdf` actual se genera desde los `.clp`.

Este documento explica qué hace cada fichero de `clips/` y cada parte de su código: las plantillas, las clases, las instancias, las funciones y todas las reglas. Cómo se ejecuta y se prueba está en [clips-explicado.md](clips-explicado.md).

Los ejemplos usan el **caso 1** ([caso1.txt](../pruebas/caso1.txt)): una persona de 70 años, 160 cm y 78 kg, sedentaria, con Borg 5, sin caídas, con movilidad completa y con hipertensión y diabetes leves.

---

## 0. Lo mínimo de CLIPS para leer el código

| Construcción | Qué es | Dónde se usa |
|---|---|---|
| `deftemplate` | Plantilla de un **hecho** con slots (como un `struct`) | Conclusiones intermedias: `perfil`, `solucion`, `candidato`... |
| `defclass` | Clase de objetos COOL, con herencia | La ontología: `Persona`, `Ejercicio`, `Programa`... |
| `definstances` | Objetos que se crean al hacer `(reset)` | El catálogo: enfermedades, objetivos y ejercicios |
| `defrule` | Regla *si (parte izquierda) → entonces (parte derecha)* | Todo el razonamiento |
| `deffunction` | Función auxiliar | Preguntas, cálculos y la impresión |
| `defmodule` | Agrupa reglas. Solo se ejecutan las del módulo que tiene el *focus* | Una fase de la resolución por módulo |

Patrones que se repiten en las reglas:

- `(object (is-a Persona) (edad ?e))`: encaja con un objeto de la clase `Persona` y guarda su edad en `?e`.
- `?e&:(< ?e 75)`: la variable tiene que cumplir además la condición que va detrás de `&:`.
- `~desconocido`: cualquier valor **menos** `desconocido`. `alto|medio`: uno de los dos.
- `$?` encaja con cero o más valores de un multislot. Así, `(zonas_moviles $? tren_inferior $?)` significa "contiene `tren_inferior`".
- `(not ...)`: no existe ningún hecho u objeto que encaje.
- `(test ...)`: comprobación arbitraria.
- `?p <- (perfil ...)`: guarda la dirección del hecho para poder hacer `modify` o `retract` en la parte derecha.
- `(send ?obj get-nombre)`: lee un slot de un objeto. Existe porque los slots se declaran con `create-accessor read-write`.

**Valor por defecto con `allowed-symbols`.** Si un slot `SYMBOL` tiene `allowed-symbols` y no tiene `default`, su valor por defecto es el **primer símbolo de la lista**. El código se apoya en esto:
- todos los atributos del `perfil` empiezan en `desconocido`;
- `solucion` empieza con `nivel desconocido`;
- un `candidato` nace con `valido si`.

---

## 1. Ficheros y orden de carga

| Orden | Fichero | Contenido |
|---|---|---|
| — | [run.clp](run.clp) | `(clear)`, carga los cuatro ficheros, `(reset)` y `(run)` |
| 1 | [main.clp](main.clp) | Módulo `MAIN`, plantillas intermedias y regla de arranque |
| 2 | [ontologia.clp](ontologia.clp) | Las 8 clases de la ontología |
| 3 | [instancias.clp](instancias.clp) | 7 enfermedades, 4 objetivos y 28 ejercicios |
| 4 | [reglas.clp](reglas.clp) | Funciones auxiliares y los 7 módulos de reglas |

El orden importa: las clases usan módulos ya definidos, las instancias usan las clases y las reglas usan todo lo anterior. `load*` es como `load`, pero no muestra un mensaje por cada construcción.

---

## 2. [main.clp](main.clp): módulo MAIN y hechos intermedios

### `(defmodule MAIN (export ?ALL))` ([línea 10](main.clp#L10))
`MAIN` exporta todo lo que contiene: plantillas, clases y funciones. Cada módulo de [reglas.clp](reglas.clp) hace `(import MAIN ?ALL)`, así que todos ven las mismas plantillas y funciones. Las clases de [ontologia.clp](ontologia.clp) no llevan prefijo de módulo, por lo que también quedan en `MAIN`.

### Plantillas (`deftemplate`)
Son las **conclusiones intermedias**. No forman parte de la ontología porque no describen el dominio, sino el estado del razonamiento.

| Plantilla | Línea | Quién la crea | Para qué sirve |
|---|---|---|---|
| `perfil` | [16](main.clp#L16) | ABSTRACCION | El **problema abstracto**: 10 atributos cualitativos de la persona |
| `solucion` | [41](main.clp#L41) | ASOCIACION | La **solución abstracta**: nivel, días, duración e intensidad máxima |
| `objetivo-prioritario` | [51](main.clp#L51) | ASOCIACION | Un objetivo (`Objetivo`) con su peso (3, 2 o 1) y las reglas que lo han propuesto |
| `candidato` | [60](main.clp#L60) | FILTRADO | Un ejercicio del catálogo: si es válido, el motivo de descarte, la puntuación, sus motivos y cuántas veces se ha usado |
| `dia-pendiente` | [70](main.clp#L70) | MONTAJE | Un día de la semana que aún no tiene sesión |
| `montaje` | [74](main.clp#L74) | MONTAJE | Estado de la sesión que se está construyendo (solo hay uno a la vez) |
| `pregunta-hecha` | [89](main.clp#L89) | PREGUNTAS | Marca que una pregunta ya se ha hecho |
| `impreso` | [92](main.clp#L92) | SALIDA | Marca que algo ya se ha impreso (la cabecera o una sesión) |

Los slots de `perfil`:

| Slot | Valores | Se deduce de |
|---|---|---|
| `franja_edad` | joven, avanzada, muy_avanzada | edad |
| `tolerancia_esfuerzo` | baja, media, alta | Borg |
| `imc` | delgado, saludable, sobrepeso, obesidad | peso y altura |
| `riesgo_caidas` | bajo, medio, alto | caídas, franja de edad y movilidad |
| `capacidad_funcional` | muy_baja, baja, media, alta | nivel de forma, tolerancia y movilidad |
| `riesgo_clinico` | bajo, medio, alto | número y gravedad de las enfermedades |
| `tolerancia_impacto` | nula, baja, normal | problemas osteoarticulares, IMC y edad |
| `grupos_patologicos` | multislot: cardiorrespiratorio, metabolico, osteoarticular | grupo de cada enfermedad |
| `perfil_fragilidad` | no_fragil, pre_fragil, fragil | edad, IMC, forma y riesgo de caídas |
| `necesita_apoyo` | ninguno, apoyo_estable, sentado | movilidad y riesgo de caídas |

Hay dos multislots que sirven de **memoria de reglas ya aplicadas**: `solucion.ajustes` (AH4 y AH5) y `candidato.motivos` (REF4, REF5 y REF6). Una regla comprueba que su código no esté en la lista antes de dispararse y lo añade al hacerlo. Así no se aplica dos veces. Además, la lista sirve para explicar el resultado en la salida.

### `MAIN::inicio` ([línea 96](main.clp#L96))
Es la única regla sin condiciones, así que se dispara la primera. Imprime el título y hace:
```clips
(focus PREGUNTAS ABSTRACCION ASOCIACION FILTRADO PUNTUACION MONTAJE SALIDA)
```
`focus` apila los módulos, con PREGUNTAS arriba. CLIPS ejecuta las reglas del módulo de arriba hasta que su agenda queda vacía, lo saca de la pila y pasa al siguiente. Este es **todo el control de fases**: no hace falta ninguna regla de "cambio de fase" ni ninguna `salience` para ordenar las fases.

---

## 3. [ontologia.clp](ontologia.clp): las clases

Es la traducción a COOL de la ontología de Protégé. Todas las clases tienen:
- `(is-a USER)`: son clases de usuario;
- `(role concrete)`: se pueden crear instancias;
- `(pattern-match reactive)`: las reglas pueden encajar con sus objetos y reaccionan cuando cambian.

Las **relaciones entre clases** son slots de tipo `INSTANCE`: `slot` si son funcionales y `multislot` si no. Los **enumerados** son slots `SYMBOL` con `allowed-symbols`.

### Clases del dominio (entrada y conocimiento)

| Clase | Línea | Slots importantes |
|---|---|---|
| `Enfermedad` | [21](ontologia.clp#L21) | `nombre`, `grupo_patologico` (un solo valor de 3). Sin subclases: ver D1 en [registro-decisiones.md](../informe/registro-decisiones.md) |
| `Padecimiento` | [35](ontologia.clp#L35) | `enfermedad` (→ Enfermedad) y `gravedad` 0-3. Es la relación Persona–Enfermedad **reificada**, porque la gravedad es de la persona y no de la enfermedad |
| `Objetivo` | [47](ontologia.clp#L47) | `nombre` y `beneficia_a` (→ Enfermedad*) |
| `Ejercicio` | [59](ontologia.clp#L59) | Ver tabla siguiente |
| `Persona` | [92](ontologia.clp#L92) | `edad`, `altura_cm`, `peso_kg`, `zonas_moviles`, `nivel_de_forma`, `nivel_borg`, `num_caidas`, `padece` (→ Padecimiento*) |

Slots de `Ejercicio`. Solo contiene propiedades **intrínsecas** del ejercicio; lo que depende de la persona va en `EjercicioPrescrito`.

| Slot | Significado | Lo usa |
|---|---|---|
| `fases_posibles` | calentamiento, principal y/o estiramiento | MONTAJE |
| `intensidad` | 0 baja, 1 media, 2 alta | REF2 y REF6 |
| `duracion_base` | minutos de un bloque | MONTAJE |
| `repeticiones_base` | repeticiones por serie (0 = se hace por tiempo) | MONTAJE |
| `zonas_requeridas` | tren_superior y/o tren_inferior (vacío = casi sin movilidad) | REF3 |
| `posicion` | sentado, apoyo_estable o de_pie | REF3 |
| `impacto` | nulo, bajo o alto | REF3 |
| `trabaja_objetivo` | → Objetivo* | REF4 |
| `indicado_para` | → Enfermedad* | REF5 |
| `contraindicado_para` | → Enfermedad* | REF1 |

### Clases de la salida

```
Programa ──sesiones──▶ Sesion ──ejercicios──▶ EjercicioPrescrito ──ejercicio──▶ Ejercicio
   └──para──▶ Persona
```

| Clase | Línea | Slots |
|---|---|---|
| `Programa` | [115](ontologia.clp#L115) | `para`, `nivel`, `dias_por_semana` (3-7), `duracion_sesion` (30-90), `intensidad_maxima`, `sesiones` |
| `Sesion` | [128](ontologia.clp#L128) | `dia_semana` (0 = lunes ... 6 = domingo), `duracion_total`, `ejercicios` |
| `EjercicioPrescrito` | [137](ontologia.clp#L137) | `ejercicio`, `fase`, `duracion`, `series`, `repeticiones` |

`EjercicioPrescrito` existe porque un mismo ejercicio del catálogo puede aparecer en varias sesiones con parámetros distintos (fase, series), y eso no puede guardarse en el propio `Ejercicio`.

---

## 4. [instancias.clp](instancias.clp): el conocimiento del dominio

Contiene un solo `(definstances ontologia ...)` ([línea 10](instancias.clp#L10)). Las instancias se crean en cada `(reset)`.

### Enfermedades ([línea 12](instancias.clp#L12))
| Instancia | Grupo |
|---|---|
| `[hipertension]`, `[epoc]` | cardiorrespiratorio |
| `[diabetes]`, `[colesterol]` | metabolico |
| `[osteoporosis]`, `[artrosis]`, `[lumbalgia]` | osteoarticular |

El orden de esta lista es el orden del menú numerado de la pregunta de enfermedades.

### Objetivos ([línea 21](instancias.clp#L21))
`beneficia_a` guarda en la ontología una parte de las heurísticas del experto:
- `[obj_resistencia]` beneficia a las 4 enfermedades cardiorrespiratorias y metabólicas (AH7).
- `[obj_fortalecimiento]` y `[obj_flexibilidad]` benefician a las 3 osteoarticulares (AH8).
- `[obj_equilibrio]` beneficia solo a la osteoporosis.

Las reglas buscan los objetivos por su `nombre` (`"resistencia"`...), no por el nombre de la instancia. Por eso esos nombres no se pueden cambiar.

### Ejercicios (28)
| Bloque | Línea | Ejercicios |
|---|---|---|
| Calentamiento | [37](instancias.clp#L37) | movilidad articular sentado, respiración diafragmática (también vale para estiramiento), círculos de brazos, marcha en el sitio, caminar suave (también principal), pedaleo sentado (también principal) |
| Principal: resistencia | [80](instancias.clp#L80) | caminar ligero, bici estática, aeróbic de brazos, trote suave |
| Principal: fuerza | [111](instancias.clp#L111) | sentarse y levantarse, puntillas, extensión de rodilla, remo con banda, flexiones en la pared, press de hombros, sentadilla con peso, step |
| Principal: equilibrio | [173](instancias.clp#L173) | apoyo unipodal, transferencia de peso, alcances sentado, talón-punta, tai chi |
| Estiramiento | [210](instancias.clp#L210) | isquiotibiales, pecho, gemelos, cuello, rotación de tronco |

Ejemplos de conocimiento codificado en las instancias: el trote, la sentadilla con peso y el step están contraindicados para osteoporosis y artrosis; el press de hombros, para hipertensión; la rotación de tronco, para osteoporosis.

---

## 5. [reglas.clp](reglas.clp): funciones y módulos

### 5.1 Funciones auxiliares (en MAIN)

Se usan para entrada y salida y para cálculos puntuales. **No toman decisiones**: las decisiones las toman las reglas.

**Entrada** ([líneas 20-65](reglas.clp#L20-L65))
| Función | Qué hace |
|---|---|
| `leer` | `(read)`. Si llega `EOF` (se ha acabado el fichero del caso), imprime "Fin de la entrada." y sale |
| `pregunta-numerica` | Pregunta un número dentro de `[min, max]` y repite la pregunta hasta que la respuesta es válida |
| `pregunta-opciones` | Pregunta un símbolo de una lista y repite hasta que es válido |
| `pregunta-si-no` | Usa `pregunta-opciones` con `si no` y devuelve `TRUE` o `FALSE` |
| `pregunta-enfermedades` | Lista las `Enfermedad` numeradas y lee números hasta el 0. Por cada enfermedad pide la gravedad, crea un `Padecimiento` y lo añade a `padece` de la persona. Si se repite una enfermedad, la ignora |

**Abstracción** ([líneas 69-109](reglas.clp#L69-L109))
| Función | Qué devuelve |
|---|---|
| `calcula-imc` | peso / (altura en m)² |
| `max-gravedad` | Gravedad máxima de todos los `Padecimiento` (−1 si no hay ninguno) |
| `max-gravedad-grupo` | Lo mismo, solo con las enfermedades de un grupo (p. ej. `osteoarticular`) |
| `num-padecimientos` | Número de enfermedades de la persona |
| `banda-capacidad` | Suma de forma (0-2) + tolerancia (0-2) + zonas móviles (0-2) → ≤1 `muy_baja`, 2-3 `baja`, 4 `media`, 5-6 `alta` |
| `banda-fragilidad` | Cuenta 4 criterios inspirados en Fried: edad muy avanzada, delgadez, sedentarismo y riesgo de caídas alto → 0 `no_fragil`, 1-2 `pre_fragil`, 3-4 `fragil` |

**Asociación** ([líneas 113-126](reglas.clp#L113-L126))
| Función | Qué hace |
|---|---|
| `duracion-minima` | Duración mínima de cada nivel: inicial 30, mejora 45, mantenimiento 60 |
| `priorizar` | Si el objetivo aún no es prioritario, crea su `objetivo-prioritario`. Si ya lo es, se queda con el **peso máximo** y añade el motivo. Así, un objetivo propuesto por varias reglas tiene un solo hecho, que recoge todos los motivos |

**Montaje** ([líneas 131-173](reglas.clp#L131-L173))
| Función | Qué hace |
|---|---|
| `dias-de-la-semana` | Días concretos para N sesiones: 3 → L-X-V, 4 → L-M-J-S, 5 → L-M-X-V-S, 6 → L-S, 7 → todos. Así los días de descanso quedan repartidos |
| `nombre-dia` | 0 → Lunes ... 6 → Domingo |
| `limite-fase` | Minuto **acumulado** de la sesión en que acaba cada fase: calentamiento `max(5, 15 %)`, principal `min(85 %, duración − 5)` (deja 5 min para estirar), estiramiento = la duración |
| `siguiente-fase` | calentamiento → principal → estiramiento |
| `series-por-nivel` | 0 si el ejercicio es por tiempo; si no, 1 (inicial), 2 (mejora) o 3 (mantenimiento) |
| `cabe` | Un ejercicio cabe si la fase aún no ha llegado a su límite (o está vacía) **y** no se pasa del límite en más de 3 min |
| `mejor-que` | Compara dos candidatos (ver REF7 más abajo) |

**Salida** ([líneas 177-194](reglas.clp#L177-L194))
- `imprimir-ejercicio`: imprime el nombre, los minutos, las series × repeticiones (si las tiene), la descripción y `[puntuacion N: motivos]`, que es la justificación.
- `fases-presentes`: devuelve las fases distintas que tiene una sesión.

### 5.2 Módulo PREGUNTAS ([línea 200](reglas.clp#L200))

Obtiene el **problema concreto**.

| Regla | Condición | Acción |
|---|---|---|
| `datos-persona` | No existe ninguna `Persona` | Pregunta los datos básicos y crea `[persona]`. Las dos preguntas sí/no de movilidad se convierten en `zonas_moviles`: brazos → `tren_superior`, ponerse de pie → `tren_inferior` |
| `enfermedades` | Existe la persona y no hay `(pregunta-hecha (tema enfermedades))` | Llama a `pregunta-enfermedades` y crea la marca para no volver a preguntar |

`enfermedades` depende de que exista la persona, así que siempre se dispara después de `datos-persona`.

### 5.3 Módulo ABSTRACCION ([línea 240](reglas.clp#L240))

Pasa de los datos concretos al **perfil abstracto**. Solo describe a la persona; no decide nada sobre ejercicios.

Todas las reglas siguen el mismo esquema: `?p <- (perfil (atributo desconocido))` + una condición → `(modify ?p (atributo valor))`. Como el atributo deja de ser `desconocido`, la regla no vuelve a dispararse. Las reglas de un mismo atributo tienen condiciones **excluyentes**, así que siempre se dispara solo una.

Las reglas que dependen de otro atributo abstracto lo esperan con `~desconocido`. Por ejemplo, `riesgo_caidas` necesita `franja_edad`. Así se forma una **cadena de reglas** y no hace falta `salience`.

| Atributo | Reglas | Criterio |
|---|---|---|
| — | `crear-perfil` | Crea el `perfil` vacío (todo `desconocido`) |
| `franja_edad` | `franja-edad-joven`, `-avanzada`, `-muy-avanzada` | <75, 75-84, ≥85 |
| `tolerancia_esfuerzo` | `tolerancia-esfuerzo-baja`, `-media`, `-alta` | Borg ≥7, 4-6, ≤3 (cuanto más le cuesta, menos tolera) |
| `imc` | `imc-delgado`, `-saludable`, `-sobrepeso`, `-obesidad` | <18,5, <25, <30, ≥30 |
| `riesgo_caidas` | `riesgo-caidas-alto` | ≥2 caídas, o 1 caída con edad muy avanzada |
| | `riesgo-caidas-medio` | No es alto, y además 1 caída, o edad muy avanzada, o no puede usar las piernas |
| | `riesgo-caidas-bajo` | 0 caídas, puede usar las piernas y no tiene edad muy avanzada |
| `capacidad_funcional` | `capacidad-funcional` | `banda-capacidad` (necesita la tolerancia) |
| `riesgo_clinico` | `riesgo-clinico-alto` | Alguna enfermedad grave (3) o 3 enfermedades o más |
| | `riesgo-clinico-medio` | No es alto, y alguna moderada (2) o 2 enfermedades |
| | `riesgo-clinico-bajo` | Como mucho 1 enfermedad y gravedad ≤1 |
| `grupos_patologicos` | `grupo-patologico` | Por cada `Padecimiento`, añade el `grupo_patologico` de su enfermedad si aún no está |
| `tolerancia_impacto` | `tolerancia-impacto-nula` | Problema osteoarticular moderado o grave, o edad muy avanzada |
| | `tolerancia-impacto-baja` | No es nula, y algún problema osteoarticular, sobrepeso u obesidad, o edad avanzada |
| | `tolerancia-impacto-normal` | Joven, IMC delgado o saludable y sin problemas osteoarticulares |
| `perfil_fragilidad` | `perfil-fragilidad` | `banda-fragilidad` (necesita edad, IMC y riesgo de caídas) |
| `necesita_apoyo` | `necesita-apoyo-sentado` | No puede usar las piernas |
| | `necesita-apoyo-estable` | Puede usar las piernas y el riesgo de caídas es medio o alto |
| | `necesita-apoyo-ninguno` | Puede usar las piernas y el riesgo de caídas es bajo |

**Caso 1:** joven, tolerancia media, obesidad (IMC 30,5), riesgo de caídas bajo, capacidad baja (0 + 1 + 2 = 3), riesgo clínico medio (2 enfermedades), tolerancia al impacto baja (por la obesidad), pre-frágil (sedentaria) y sin necesidad de apoyo.

### 5.4 Módulo ASOCIACION ([línea 433](reglas.clp#L433))

Es la **asociación heurística**: del perfil abstracto a la solución abstracta. Primero, `crear-solucion` crea la `solucion` vacía.

**A) Nivel del programa (AH1-AH3, excluyentes)**
| Regla | Nivel | Condición |
|---|---|---|
| `AH1-nivel-inicial` | inicial | Capacidad muy baja o baja, **o** riesgo clínico alto, **o** frágil |
| `AH2-nivel-mejora` | mejora | No frágil, y capacidad media sin riesgo alto, o capacidad alta con riesgo medio |
| `AH3-nivel-mantenimiento` | mantenimiento | Capacidad alta, riesgo clínico bajo y no frágil |

**B) Parámetros**
`parametros-inicial`, `parametros-mejora` y `parametros-mantenimiento` aplican esta tabla cuando ya se conoce el nivel y `dias_por_semana` sigue en 0:

| Nivel | Días | Minutos | Intensidad máx. |
|---|---|---|---|
| inicial | 3 | 35 | 0 |
| mejora | 4 | 50 | 1 |
| mantenimiento | 5 | 70 | 2 |

Después, dos reglas de ajuste:
- `AH4-edad-o-tolerancia`: si la edad es muy avanzada o la tolerancia es baja, la duración baja a la mínima del nivel y la intensidad máxima a 0.
- `AH5-sobrepeso`: si hay sobrepeso u obesidad con nivel mejora o mantenimiento, pasa a 5 días y como mucho 45 min.

Las dos **solo pueden reducir** la duración (usan `min`), así que el resultado es el mismo sea cual sea el orden en que se disparen. Esperan a `dias_por_semana ~0`, es decir, a que ya estén los parámetros de la tabla. El multislot `ajustes` evita que se apliquen dos veces.

**C) Objetivos prioritarios (AH6-AH10)**
Todas usan `priorizar`. Pesos: 3 = prioridad alta, 2 = general, 1 = secundaria o mínima.

| Regla | Condición | Objetivo y peso |
|---|---|---|
| `AH6-equilibrio` | Riesgo de caídas medio o alto | equilibrio, 3 |
| `AH6-fuerza-piernas` | Ídem, y puede usar las piernas | fortalecimiento, 1 |
| `AH7-AH8-enfermedades` | Por cada `Padecimiento` cuya enfermedad está en `beneficia_a` de un objetivo | ese objetivo, 3 (motivo `AH7-8_<enfermedad>`) |
| `AH7-sobrepeso` | Sobrepeso u obesidad | resistencia, 3 |
| `AH8-delgadez` | Delgadez | fortalecimiento y flexibilidad, 3 |
| `AH9-flexibilidad-minima` | Siempre | flexibilidad, 1 |
| `AH10-objetivos-generales` | Ninguna regla ha dado peso 3 | resistencia y fortalecimiento, 2 |

`AH7-AH8-enfermedades` es una sola regla general gracias a `beneficia_a`: el conocimiento "qué objetivo beneficia a qué enfermedad" está en la ontología y no en una regla para cada enfermedad.

`AH10` es la única regla con `salience` (−10). Es una regla **por defecto**: solo puede decidir que "ninguna regla ha dado prioridad alta" cuando las demás ya se han disparado. AH10 es una propuesta nuestra, no viene del experto.

**Caso 1:** AH1 da nivel inicial, con 3 días, 35 min e intensidad 0. Resistencia queda con peso 3 (por AH7 sobrepeso, AH7-8 diabetes y AH7-8 hipertensión) y flexibilidad con peso 1 (AH9).

### 5.5 Módulo FILTRADO ([línea 553](reglas.clp#L553))

Primera parte del **refinamiento**: descarta los ejercicios que no son aptos. Como ya es refinamiento, las reglas usan a la vez la `Persona` o el `Padecimiento` (problema concreto) y el `perfil` o la `solucion` (problema abstracto).

- `crear-candidato` crea un `candidato` por cada `Ejercicio`. Nace con `valido si`.
- Las reglas REF encajan solo con candidatos `valido si` y los pasan a `valido no`, guardando en `motivo_descarte` la regla y la razón. Los descartados **no se borran**, para poder explicarlos en la salida.

| Regla | Descarta si... |
|---|---|
| `REF1-contraindicado` | El ejercicio está `contraindicado_para` alguna enfermedad de la persona |
| `REF2-intensidad` | Su `intensidad` > la `intensidad_maxima` de la solución |
| `REF3-movilidad` | Sus `zonas_requeridas` no son un subconjunto de las `zonas_moviles` de la persona (`subsetp`) |
| `REF3-impacto-nulo` | Tolerancia al impacto nula y el ejercicio tiene algún impacto |
| `REF3-impacto-bajo` | Tolerancia al impacto baja y el ejercicio tiene impacto alto |
| `REF3-solo-sentado` | La persona necesita estar sentada y el ejercicio no es sentado |
| `REF3-apoyo-estable` | La persona necesita apoyo estable y el ejercicio es de pie sin apoyo |

Si un ejercicio incumple varias condiciones, solo se guarda **el motivo de la primera regla que se dispara**, porque después el candidato ya no es `valido si`.

**Caso 1:** se descartan 9 ejercicios: 8 por REF2 (intensidad > 0) y el press de hombros por REF1 (hipertensión).

### 5.6 Módulo PUNTUACION ([línea 620](reglas.clp#L620))

Ordena los candidatos válidos sumando puntos. Cada regla añade su código a `motivos` y no se dispara si el código ya está, así no suma dos veces lo mismo.

| Regla | Suma | Código en `motivos` |
|---|---|---|
| `REF4-objetivos` | + el peso de cada objetivo prioritario que el ejercicio trabaja (`trabaja_objetivo`) | `REF4_obj_resistencia`... |
| `REF5-indicado` | +2 por cada enfermedad de la persona para la que está `indicado_para` | `REF5_diabetes`... |
| `REF6-intensidad` | +1 si su intensidad es exactamente la máxima permitida (aprovecha el margen de la persona) | `REF6` |

**Caso 1:** caminar suave = 3 (resistencia) + 2 (hipertensión) + 2 (diabetes) + 1 (intensidad 0 = máx.) = **8**.

### 5.7 Módulo MONTAJE ([línea 657](reglas.clp#L657))

Es la parte **constructiva** del refinamiento. Crea los objetos `Programa`, `Sesion` y `EjercicioPrescrito`. Se monta una sesión cada vez y, dentro de cada sesión, una fase cada vez. El estado está en el hecho `montaje`.

| Regla | Qué hace |
|---|---|
| `crear-programa` | Crea `[programa]` con los parámetros de la `solucion` y un `dia-pendiente` por cada día de `dias-de-la-semana` |
| `iniciar-sesion` | Si no hay ningún `montaje` en curso, toma el día pendiente **más pequeño**, lo retira, crea la `Sesion` (`sesion-0`, `sesion-2`...), la añade al programa y crea el `montaje` en la fase calentamiento |
| `REF7-9-anadir-ejercicio` | Añade a la fase actual **el mejor candidato** válido que se puede usar en esa fase, que aún no está en la sesión y que cabe. Crea el `EjercicioPrescrito` con la duración, las series según el nivel y las repeticiones. Suma 1 a `veces_usado` del candidato y actualiza el `montaje` (total, ejercicios de la fase, usados) |
| `avanzar-fase` | Si no cabe ningún candidato más en la fase, pasa a la siguiente con su nuevo límite |
| `REF10-cerrar-sesion` | Si en estiramiento ya no cabe nada, guarda la `duracion_total` de la sesión y retira el `montaje`. Entonces `iniciar-sesion` puede empezar el día siguiente |

**Cómo elige "el mejor" sin bucles.** La condición de `REF7-9-anadir-ejercicio` es:
```
hay un candidato ?e que sirve
y (not (and (otro candidato ?e2 que también sirve)
            (test (mejor-que ?e2 ?e))))
```
Es decir: se elige `?e` si **no existe ningún candidato mejor**. Es un "máximo" escrito de forma declarativa, con encaje de patrones en lugar de un bucle en la parte derecha.

`mejor-que` compara la **puntuación efectiva** = `puntuacion − 2 · veces_usado`. Así un ejercicio muy bueno sigue saliendo a menudo, pero va cediendo el sitio a otros y hay variedad entre los días de la semana. Si hay empate, gana el menos usado y, si sigue el empate, el nombre en orden alfabético, para que el resultado sea siempre el mismo.

`REF7-9-anadir-ejercicio` y `avanzar-fase` tienen condiciones opuestas ("cabe alguno" y "no cabe ninguno"), así que nunca compiten y no hace falta `salience`.

**Caso 1, lunes** (35 min → calentamiento hasta 5, principal hasta 30, estiramiento hasta 35):
1. Calentamiento: pedaleo sentado (8 min). Total 8. Ya pasa de 5, así que acaba la fase.
2. Principal: aeróbic de brazos (10) → 18, caminar suave (10) → 28, alcances sentado (5) → 33. Cabe porque 33 ≤ 30 + 3.
3. Estiramiento: respiración (3) → 36. Ya pasa de 35, así que se cierra la sesión.

Resultado: **36 min**, dentro del margen de ±5.

### 5.8 Módulo SALIDA ([línea 731](reglas.clp#L731))

| Regla | Qué imprime |
|---|---|
| `imprimir-cabecera` | El perfil abstracto, la solución abstracta, los objetivos prioritarios con sus motivos y los ejercicios descartados con su motivo. Después crea `(impreso (elemento cabecera))` |
| `imprimir-sesion` | Una sesión: día, duración y ejercicios agrupados por fase, cada uno con su justificación. Imprime las sesiones **en orden de día**: una sesión solo se imprime si no queda ninguna de un día anterior sin imprimir. Al final comprueba REF10 y escribe un AVISO si la duración se desvía más de ±5 min o falta alguna fase |

La salida explica el razonamiento: se ve por qué tiene ese perfil, qué nivel y objetivos se han deducido, qué se ha descartado y por qué, y cuántos puntos tiene cada ejercicio elegido.

---

## 6. Resumen de las heurísticas y dónde está cada una

| Código | Qué decide | Dónde |
|---|---|---|
| AH1-AH3 | Nivel del programa | ASOCIACION, reglas `AH1`-`AH3` |
| (tabla) | Días, duración e intensidad de cada nivel | ASOCIACION, `parametros-*` |
| AH4 | Edad muy avanzada o tolerancia baja → menos duración e intensidad 0 | ASOCIACION |
| AH5 | Sobrepeso → 5 días, ≤45 min | ASOCIACION |
| AH6 | Riesgo de caídas → equilibrio (+ fuerza de piernas) | ASOCIACION |
| AH7 | Enfermedades cardiorrespiratorias y metabólicas o sobrepeso → resistencia | `beneficia_a` + ASOCIACION |
| AH8 | Enfermedades osteoarticulares o delgadez → fuerza y flexibilidad | `beneficia_a` + ASOCIACION |
| AH9 | Flexibilidad siempre, como mínimo | ASOCIACION |
| AH10 | Persona sin prioridades → objetivos generales (propuesta nuestra) | ASOCIACION |
| REF1-REF3 | Descartar lo contraindicado, demasiado intenso o incompatible con su movilidad | FILTRADO |
| REF4-REF6 | Puntuar por objetivos, indicaciones e intensidad | PUNTUACION |
| REF7-REF9 | Elegir el mejor que cabe, con variedad | MONTAJE |
| REF10 | Duración ±5 min y las 3 fases | MONTAJE (cierre) y SALIDA (comprobación) |

---

## 7. Detalles a tener en cuenta

Son cosas que se ven al leer el código y que conviene conocer (para el informe o para la defensa):

- **Pocos ejercicios.** Hay 28. Con intensidad máxima 0 (nivel inicial) quedan muy pocos, y por eso las sesiones del caso 1 se parecen mucho entre ellas. El profesor avisa de que con pocas instancias el sistema no puede dar buenos resultados.
- **Las series no cambian la duración.** Un ejercicio de 6 min dura 6 min tanto con 1 serie como con 3.
- **Solo un motivo de descarte por ejercicio**: el de la primera regla REF que se dispara (ver FILTRADO).
- **Funciones con recorridos.** `max-gravedad`, `num-padecimientos` y `priorizar` recorren hechos o instancias dentro de funciones. Son cálculos auxiliares, no decisiones, pero si en la defensa preguntan por "algoritmos en la parte derecha", es lo que hay que saber justificar.
- **Comentario desfasado.** La cabecera de [ontologia.clp](ontologia.clp) habla de `ontologia/ontologia.owl`, pero el fichero se llama `ontologia/ontologia_practica2.rdf`.
