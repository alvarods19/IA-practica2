# Las reglas de clasificación y cómo afecta un cambio

Segunda parte de la preparación de la entrevista (la primera es [preparacion-entrevista.md](preparacion-entrevista.md)). Cubre los dos puntos que el profesor dijo que había que tener claros:

- **Parte A.** El núcleo de las reglas de clasificación: saber explicarlas y escribirlas a mano.
- **Parte B.** Cómo afectaría un cambio (una enfermedad, un atributo, un objetivo…) a la ontología y a las reglas.

Todo lo marcado como **✔ comprobado** se ha probado con CLIPS 6.30 sobre una copia del código, sin tocar el de la entrega.

---

# Parte A. El núcleo de las reglas de clasificación

## A.1 La idea en una frase

Las reglas **describen** a la persona (abstracción), le **asignan un tipo de solución** (asociación) y después **eligen los ejercicios** concretos (refinamiento). Cada fase solo lee lo que ha dejado la anterior.

Con el JP2 (mujer de 82 años, osteoporosis moderada, 1 caída):

```
DATOS (Persona, Padecimiento)       edad 82, 1 caida, Borg 14, osteoporosis gravedad 2
      │  ABSTRACCION
      ▼
PERFIL (deftemplate perfil)         franja avanzada, riesgo_caidas medio,
                                    tolerancia_impacto nula, estabilidad inestable...
      │  ASOCIACION
      ▼
SOLUCION ABSTRACTA (solucion,       programa, nivel mejora, 4 x 45 min, Borg 12-13,
  objetivo-prioritario,             equilibrio peso 3, bloques 30/40/30
  bloque-principal)
      │  REFINAMIENTO = FILTRADO → PUNTUACION → MONTAJE
      ▼
SOLUCION CONCRETA (Programa,        Lunes: movilidad sentado, extension de cadera
  Sesion, EjercicioPrescrito)       con apoyo 2 x 10...
```

## A.2 Sintaxis mínima para escribir reglas a mano

Con esto se escribe cualquier regla de la práctica:

| Para… | Se escribe |
|---|---|
| Leer un hecho de plantilla | `(perfil (riesgo_caidas alto))` |
| Leer un objeto de la ontología | `(object (is-a Persona) (edad ?e))` |
| Guardar el hecho para modificarlo | `?p <- (perfil (imc desconocido))` y en la derecha `(modify ?p (imc obesidad))` |
| Condición numérica en un slot | `(edad ?e&:(>= ?e 85))` |
| "Uno de estos valores" / "distinto de" | `(riesgo_caidas alto\|medio)` / `(franja_edad ~desconocido)` |
| "El multislot contiene X" | `(zonas_moviles $? tren_inferior $?)` |
| "El multislot está vacío" | `(material)` |
| Seguir una relación entre objetos | `(object (is-a Padecimiento) (enfermedad ?enf))` y después `(object (is-a Enfermedad) (name ?enf) (nombre ?n))`: se enlazan con la misma variable |
| Condición que no es de un slot | `(test (>= (calcula-imc ?w ?h) 30))` |
| "No existe…" | `(not (objetivo-prioritario (peso 3)))` |
| Buscar un objetivo | Por su `nombre`, nunca por el nombre de la instancia: `(object (is-a Objetivo) (nombre "equilibrio") (name ?o))` |

Hay **tres trucos** que se repiten en todo el código y que conviene saber explicar:

1. **La guarda `desconocido`.** Todos los slots del perfil empiezan en `desconocido` y cada regla solo se dispara si su slot sigue así. Al hacer `modify` deja de ser `desconocido` y la regla no vuelve a dispararse. Sin esto, `modify` crea un hecho nuevo, la regla se reactiva y entra en bucle.
2. **La lista de lo ya aplicado.** Cuando la regla no rellena un valor, sino que suma o añade (puntos, motivos, ajustes), se anota su código en un multislot (`motivos`, `ajustes`) y la regla comprueba `(not (member$ CODIGO ?m))`.
3. **Los módulos dan el orden.** Cuando empieza ASOCIACION, la ABSTRACCION ya ha terminado (el `focus` va módulo a módulo). Por eso las reglas de asociación pueden leer el perfil sin comprobar que esté completo.

## A.3 Las cuatro plantillas de regla

Casi todas las reglas siguen una de estas cuatro formas. Si sabéis estas cuatro, sabéis escribir cualquiera.

### 1. Abstracción: dato concreto → rasgo del perfil

```clips
(defrule ABSTRACCION::franja-edad-muy-avanzada
   (object (is-a Persona) (edad ?e&:(>= ?e 85)))     ; dato concreto
   ?p <- (perfil (franja_edad desconocido))           ; guarda
   =>
   (modify ?p (franja_edad muy_avanzada)))            ; rasgo abstracto
```

Algunas combinan un dato concreto con otro rasgo ya abstraído. Esperan a que ese rasgo esté calculado con `~desconocido`:

```clips
(defrule ABSTRACCION::riesgo-caidas-alto
   "2 o mas caidas, o 1 caida con edad muy avanzada"
   (object (is-a Persona) (num_caidas ?c))
   ?p <- (perfil (franja_edad ?f&~desconocido) (riesgo_caidas desconocido))
   (test (or (>= ?c 2) (and (= ?c 1) (eq ?f muy_avanzada))))
   =>
   (modify ?p (riesgo_caidas alto)))
```

Y otras usan la ontología: el grupo patológico se lee de la enfermedad, siguiendo la relación `Padecimiento.enfermedad`:

```clips
(defrule ABSTRACCION::grupo-patologico
   (object (is-a Padecimiento) (enfermedad ?e))
   (object (is-a Enfermedad) (name ?e) (grupo_patologico ?gr))
   ?p <- (perfil (grupos_patologicos $?g&:(not (member$ ?gr ?g))))
   =>
   (modify ?p (grupos_patologicos ?g ?gr)))
```

### 2. Asociación: perfil → parte de la solución abstracta

```clips
(defrule ASOCIACION::AH1-nivel-inicial
   "Capacidad baja, riesgo clinico alto o fragil -> fase inicial (H24, H25)"
   (perfil (capacidad_funcional ?c) (riesgo_clinico ?r) (perfil_fragilidad ?f))
   (test (or (eq ?c muy_baja) (eq ?c baja) (eq ?r alto) (eq ?f fragil)))
   ?s <- (solucion (opcion programa) (nivel desconocido))
   =>
   (modify ?s (nivel inicial)))
```

La más elegante, porque el conocimiento está en la ontología y la regla es genérica:

```clips
(defrule ASOCIACION::AH7-AH8-enfermedades
   "Prioridad alta a los objetivos que benefician a sus enfermedades"
   (object (is-a Padecimiento) (enfermedad ?e))
   (object (is-a Objetivo) (name ?o) (beneficia_a $? ?e $?))
   =>
   (priorizar ?o 3 (sym-cat AH7-8_ (instance-name-to-symbol ?e))))
```

Hay que saber explicar por qué se usa `priorizar` y no un simple `assert`: varias reglas pueden dar prioridad al mismo objetivo (en el JP2, el equilibrio viene de AH6 y de la osteoporosis). `priorizar` mantiene **un solo** hecho por objetivo, se queda con el peso más alto y acumula los motivos.

Y la de seguridad, que decide entre las dos salidas del sistema:

```clips
(defrule ASOCIACION::AH0-sintomas-alarma
   (object (is-a Persona) (sintomas_alarma si))
   ?s <- (solucion (opcion desconocido|derivar) (motivos_derivacion $?m))
   (test (not (member$ "H1 sintomas de alarma con el esfuerzo" ?m)))
   =>
   (modify ?s (opcion derivar) (motivos_derivacion ?m "H1 sintomas de alarma con el esfuerzo")))

(defrule ASOCIACION::AH0-programa
   "Ningun motivo de derivacion -> se genera un programa"
   ?s <- (solucion (opcion desconocido))
   (object (is-a Persona) (sintomas_alarma no))
   (perfil (tolerancia_esfuerzo ~muy_baja&~desconocido))
   (not (and (object (is-a Padecimiento) (enfermedad ?e) (gravedad 3))
             (object (is-a Enfermedad) (name ?e) (grupo_patologico cardiorrespiratorio|metabolico))))
   =>
   (modify ?s (opcion programa)))
```

Fijaos en que **`AH0-programa` es la negación de todas las reglas de derivación juntas**. Es importante para la parte B (caso B.7).

### 3. Filtrado: descartar un candidato

Todas tienen la misma forma: una condición sobre la persona, una propiedad del ejercicio y el candidato todavía válido. Se marca como no válido con su motivo (no se borra, para poder explicarlo en la salida).

```clips
(defrule FILTRADO::REF1-contraindicado
   (object (is-a Padecimiento) (enfermedad ?enf))
   (object (is-a Ejercicio) (name ?e) (contraindicado_para $? ?enf $?))
   ?c <- (candidato (ejercicio ?e) (valido si))
   =>
   (modify ?c (valido no)
              (motivo_descarte (str-cat "REF1 contraindicado para " (send ?enf get-nombre)))))

(defrule FILTRADO::REF3-impacto-nulo
   (perfil (tolerancia_impacto nula))
   (object (is-a Ejercicio) (name ?e) (impacto ?i&~nulo))
   ?c <- (candidato (ejercicio ?e) (valido si))
   =>
   (modify ?c (valido no) (motivo_descarte (str-cat "REF3 impacto " ?i " (tolerancia nula)"))))
```

REF1 cruza **datos concretos** (`Padecimiento`) con la ontología; REF3 cruza **el perfil** con la ontología. En el refinamiento se pueden usar las dos cosas a la vez.

### 4. Puntuación: sumar puntos a un candidato

```clips
(defrule PUNTUACION::REF4-objetivos
   (objetivo-prioritario (objetivo ?o) (peso ?w))
   (object (is-a Ejercicio) (name ?e) (trabaja_objetivo $? ?o $?))
   ?c <- (candidato (ejercicio ?e) (valido si) (puntuacion ?p) (motivos $?m))
   (test (not (member$ (sym-cat REF4_ (instance-name-to-symbol ?o)) ?m)))
   =>
   (modify ?c (puntuacion (+ ?p ?w))
              (motivos ?m (sym-cat REF4_ (instance-name-to-symbol ?o)))))
```

Aquí se ve el truco 2: el código `REF4_obj_equilibrio` en `motivos` impide sumar dos veces y además explica la puntuación en la salida (`[puntuacion 8: REF4_obj_equilibrio ...]`).

### Y el montaje: elegir el mejor sin un bucle

No hace falta escribirla a mano, pero sí saber explicarla, porque enseña que se aprovecha el formalismo de reglas:

```clips
(defrule MONTAJE::REF7-9-anadir-ejercicio
   ...
   ?c <- (candidato (ejercicio ?e) (valido si) (puntuacion ?p) (veces_usado ?v))
   (test (elegible ?e ?u ?t ?fase ?b ?nf ?tot ?lim))
   ;; no hay otro candidato elegible que sea mejor
   (not (and (candidato (ejercicio ?e2&~?e) (valido si) (puntuacion ?p2) (veces_usado ?v2))
             (test (and (elegible ?e2 ?u ?t ?fase ?b ?nf ?tot ?lim)
                        (mejor-que ?var ?v2 ?p2 ?e2 ?v ?p ?e)))))
   =>
   ;; crea el EjercicioPrescrito y actualiza el hecho montaje
   ...)
```

"El candidato ?e, y no existe otro ?e2 mejor": el máximo lo calcula el emparejamiento de patrones. Cada disparo modifica `montaje` (minutos acumulados, ejercicios usados) y la regla se vuelve a evaluar. Cuando ya no cabe nada, otras reglas cambian de fase o de bloque.

## A.4 Las tablas de decisión (para explicarlo sin código)

Si os piden "explícame cómo decidís X", estas tablas son las reglas.

### Abstracción

| Rasgo del perfil | Regla |
|---|---|
| `franja_edad` | < 75 `joven` · 75-84 `avanzada` · ≥ 85 `muy_avanzada` |
| `tolerancia_esfuerzo` (Borg al caminar 10 min) | ≤ 11 `alta` · 12-14 `media` · 15-17 `baja` · ≥ 18 `muy_baja` |
| `imc` | < 18,5 `delgado` · < 25 `saludable` · < 30 `sobrepeso` · ≥ 30 `obesidad` |
| `riesgo_caidas` | `alto`: ≥ 2 caídas, o 1 caída con 85 o más · `medio`: 1 caída, o 85 o más, o no se pone de pie · `bajo`: el resto |
| `capacidad_funcional` | Puntos: actividad (sedentario 0, moderado 1, activo 2) + tolerancia (media 1, alta 2) + zonas que mueve (0-2). ≤ 1 `muy_baja` · ≤ 3 o sedentario `baja` · ≤ 5 `media` · 6 `alta` |
| `riesgo_clinico` | `alto`: alguna con gravedad 3 o ≥ 3 enfermedades · `medio`: alguna con gravedad 2 o 2 enfermedades · `bajo`: el resto |
| `tolerancia_impacto` | `nula`: osteoarticular con gravedad ≥ 2, o 85 o más · `baja`: alguna osteoarticular, sobrepeso u obesidad, o 75-84 · `normal`: el resto |
| `perfil_fragilidad` | Criterios cumplidos de {85 o más, delgado, sedentario, riesgo de caídas alto}: 0 `no_fragil` · 1-2 `pre_fragil` · 3-4 `fragil` |
| `estabilidad` | No se pone de pie → `no_se_sostiene` · de pie con riesgo de caídas medio o alto → `inestable` · el resto `estable` |
| `grupos_patologicos` | El `grupo_patologico` de cada enfermedad que padece |

### Asociación

| Decisión | Regla |
|---|---|
| **Derivar** (AH0) | Síntomas de alarma (H1) · enfermedad cardiorrespiratoria o metabólica con gravedad 3 (H2) · tolerancia `muy_baja` (H20). Si no hay ninguno, programa |
| **Nivel** (AH1-AH3) | `inicial`: capacidad baja o muy baja, o riesgo clínico alto, o frágil · `mantenimiento`: capacidad alta, riesgo bajo y no frágil · `mejora`: el resto |
| **Parámetros** | inicial 3 × 40 min, Borg 10-12 · mejora 4 × 45, Borg 12-13 · mantenimiento 5 × 60, Borg 12-14 |
| **Ajustes** (AH4, solo bajan) | 85 o más → ≤ 45 min · frágil o tolerancia baja → ≤ 30 min y techo de Borg 11 (frágil) o 12 |
| **Máximo de días** | 85 o más → 4 · inicial o frágil → 5 · resto → 7 |
| **Días ligeros** (AH5) | +1 con enfermedad metabólica, +1 con obesidad, sin pasar del máximo |
| **Objetivos** (AH6-AH10) | Caídas → equilibrio (peso 3) y fuerza (peso 1) · cada enfermedad → los objetivos que la benefician (3) · sobrepeso → resistencia (3) · delgadez → fuerza y flexibilidad (3) · flexibilidad siempre (1) · si nada tiene peso 3 → resistencia y fuerza (2) |
| **Techo de Borg** (AH11, solo baja) | 75 o más → 13 · `borg_maximo` de cada enfermedad · el suelo nunca por encima del techo · techo → intensidad máxima (≤ 12 → 0, 13 → 1, ≥ 14 → 2) |
| **Bloques** (AH14-AH15) | Orden equilibrio → fuerza → resistencia (con cardiorrespiratoria: equilibrio → resistencia → fuerza) · reparto 15/25/60 si 65-74 sin riesgo ni fragilidad; si no, 30/40/30 |

### Refinamiento

| Fase | Regla |
|---|---|
| Filtrado | REF1 contraindicado para una de sus enfermedades · REF2 intensidad por encima de la máxima · REF3 exige mover una zona que no mueve, o tiene más impacto del que tolera, o es de pie sin apoyo y la persona es inestable (o no es sentado y no se sostiene) · REF11 le falta el material · REF15 actividad sentado para una persona capaz y estable |
| Puntuación | REF4 + peso de cada objetivo prioritario que trabaja · REF5 +2 por cada enfermedad suya para la que está indicado · REF6 +1 si su intensidad es la máxima permitida · REF12 +2 a las actividades en grupo si es frágil o tiene riesgo de caídas alto |
| Montaje | Calentamiento (~15 %) → un bloque por objetivo en su orden y con su % → estiramientos (≥ 5 min). En cada hueco entra el mejor candidato que cabe, restando la penalización por repetir (1 o 3 según la variedad) |

## A.5 Ejercicios para practicar a mano

Intentad escribirlos sin mirar la solución. Todas las soluciones se han cargado en CLIPS y funcionan.

**E1. Abstracción.** Si la persona no puede ponerse de pie, su estabilidad es `no_se_sostiene`.

<details><summary>Solución</summary>

```clips
(defrule ABSTRACCION::estabilidad-no-se-sostiene
   (object (is-a Persona) (zonas_moviles $?z&:(not (member$ tren_inferior ?z))))
   ?p <- (perfil (estabilidad desconocido))
   =>
   (modify ?p (estabilidad no_se_sostiene)))
```
Es la del código. Fijaos en la guarda `desconocido`.
</details>

**E2. Asociación.** Si el riesgo de caídas es medio o alto, el equilibrio es un objetivo prioritario con peso 3. Escribidla **sin** la función `priorizar`.

<details><summary>Solución (✔ comprobado)</summary>

```clips
(defrule ASOCIACION::AH6-equilibrio-simple
   (perfil (riesgo_caidas alto|medio))
   (object (is-a Objetivo) (nombre "equilibrio") (name ?o))
   (not (objetivo-prioritario (objetivo ?o)))
   =>
   (assert (objetivo-prioritario (objetivo ?o) (peso 3) (motivos AH6))))
```
El `not` es la guarda. Su limitación es justo lo que resuelve `priorizar`:
- si otra regla ya ha creado el hecho del equilibrio (p. ej. AH7-8 por la osteoporosis), esta no se dispara y el motivo AH6 no queda anotado;
- con la fuerza, que recibe peso 1 de AH6 y peso 3 de AH7-8, la versión simple se quedaría con el peso de la regla que se dispare primero.
</details>

**E3. Derivación.** Si la persona no puede mover ni los brazos ni las piernas, se deriva al médico. Pista: hay que tocar **dos** reglas.

<details><summary>Solución (✔ comprobado)</summary>

```clips
(defrule ASOCIACION::AH0-sin-movilidad
   "H20: no puede mover ni los brazos ni las piernas -> derivar"
   (object (is-a Persona) (zonas_moviles))          ; multislot vacio
   ?s <- (solucion (opcion desconocido|derivar) (motivos_derivacion $?m))
   (test (not (member$ "H20 no puede mover brazos ni piernas" ?m)))
   =>
   (modify ?s (opcion derivar) (motivos_derivacion ?m "H20 no puede mover brazos ni piernas")))
```
Y en `AH0-programa` hay que añadir la condición contraria:
```clips
   (object (is-a Persona) (sintomas_alarma no) (zonas_moviles $?z&:(> (length$ ?z) 0)))
```
**Por qué hace falta la segunda parte:** sin ella, las dos reglas se activan a la vez y gana la primera que se dispara. Si `AH0-programa` va primero, pone `opcion programa` y la de derivar ya no se cumple. Lo hemos comprobado: con la estrategia por defecto (`depth`) sale "derivar", pero con `(set-strategy breadth)` sale **"programa"**. Con `AH0-programa` corregida sale "derivar" con cualquier estrategia. Es la razón por la que `AH0-programa` está escrita como la negación de todos los motivos: así el resultado no depende del orden y no hace falta `salience`.
</details>

**E4. Filtrado.** En el nivel inicial se descartan los ejercicios de más de 10 repeticiones por serie.

<details><summary>Solución (✔ comprobado: en el JP1 descarta la flexión de codos y la elevación de talones, que tienen 12)</summary>

```clips
(defrule FILTRADO::REF16-repeticiones-inicial
   (solucion (nivel inicial))
   (object (is-a Ejercicio) (name ?e) (repeticiones_base ?r&:(> ?r 10)))
   ?c <- (candidato (ejercicio ?e) (valido si))
   =>
   (modify ?c (valido no) (motivo_descarte (str-cat "REF16 " ?r " repeticiones en nivel inicial"))))
```
Usa la solución abstracta (`solucion`) y la ontología (`repeticiones_base`).
</details>

**E5. Puntuación.** +1 a los ejercicios sentado si la tolerancia al esfuerzo es baja.

<details><summary>Solución (✔ comprobado: se aplica en el JP4 y el JP7)</summary>

```clips
(defrule PUNTUACION::REF17-sentado-tolerancia-baja
   (perfil (tolerancia_esfuerzo baja))
   (object (is-a Ejercicio) (name ?e) (posicion sentado))
   ?c <- (candidato (ejercicio ?e) (valido si) (puntuacion ?p)
                    (motivos $?m&:(not (member$ REF17 ?m))))
   =>
   (modify ?c (puntuacion (+ ?p 1)) (motivos ?m REF17)))
```
Sin la guarda `REF17` en `motivos`, la regla se dispara sin parar: cada `modify` crea un hecho nuevo que la vuelve a activar.
</details>

**E6. Pregunta trampa.** "Escribid una regla para que, si tiene EPOC, se priorice la resistencia."

<details><summary>Solución</summary>

**No hace falta ninguna regla.** Basta con que la instancia `obj_resistencia` tenga `[epoc]` en `beneficia_a` (ya lo tiene), y la regla genérica AH7-8 hace el resto. Es conocimiento del dominio, así que va en la ontología, no en una regla nueva.
</details>

**E7. Pregunta trampa.** "Con 90 años o más, nada de ejercicios de pie sin apoyo."

<details><summary>Solución</summary>

Se puede escribir (es como E4, con `(object (is-a Persona) (edad ?ed&:(>= ?ed 90)))` y `(posicion de_pie)`), pero **no cambia nada**. ✔ Comprobado: con 92 años la regla no llega a descartar nada, porque con 85 o más el riesgo de caídas ya es como mínimo `medio` → `estabilidad inestable` → REF3-apoyo-estable ya ha descartado todo lo que es de pie sin apoyo. Antes de añadir una regla, mirad si el conocimiento que ya hay lo cubre.
</details>

---

# Parte B. Cómo afecta un cambio

## B.1 El principio: dónde vive cada cosa

Para saber qué hay que tocar, primero hay que saber dónde está cada tipo de conocimiento:

| Qué | Dónde | Fichero |
|---|---|---|
| Conceptos y sus atributos | Clases de la ontología | Protégé (`.rdf`) **y** `ontologia.clp` |
| Hechos del dominio (qué enfermedades hay, qué trabaja cada ejercicio, techos de Borg, avisos) | Instancias | Protégé **y** `instancias.clp` |
| Datos de la persona | Preguntas | `reglas.clp`, módulo PREGUNTAS |
| Rasgos abstractos | `deftemplate perfil` (**no** es ontología) | `main.clp` |
| Heurísticas | Reglas | `reglas.clp` |
| Tablas del experto (días máximos, reparto…) | Funciones | `reglas.clp`, arriba |

**La abstracción hace de "embudo".** Las reglas de asociación y de refinamiento leen el **perfil**, no los datos. Por eso:

- un cambio en los **datos** (una pregunta nueva) que solo cambia cómo se calcula un rasgo que ya existe se queda en PREGUNTAS + ABSTRACCION, y el resto del sistema no se entera;
- un cambio en el **conocimiento del dominio** (una enfermedad, un ejercicio) suele quedarse en las instancias, porque las reglas son genéricas: no mencionan ninguna enfermedad ni ningún ejercicio por su nombre.

Este es el mejor argumento para defender la clasificación heurística y la separación ontología/reglas: **el coste de un cambio es pequeño y localizado**.

## B.2 Procedimiento para cualquier cambio

1. **Decidir dónde va:** ¿es dominio (ontología), dato de la persona (pregunta), rasgo (perfil) o heurística (regla)? ¿Sale de una heurística del experto?
2. **Ontología:** cambiarla en Protégé **y** en `ontologia.clp` / `instancias.clp`, con **exactamente el mismo nombre**. Si es un enumerado, actualizar `allowed-symbols` en **todos** los sitios donde aparece (ver B.3.2).
3. **Pregunta**, si hace falta un dato nuevo (y solo si alguna regla lo va a usar).
4. **Reglas:** buscar con `grep` todas las que leen lo que se ha cambiado.
5. **Salida**, si hay un rasgo o una decisión nueva que mostrar o justificar.
6. **Probar:** `sh pruebas/ejecutar.sh` y `git diff pruebas/` para ver qué salidas han cambiado y comprobar que solo cambian las que tienen que cambiar. Truco: `(set-dynamic-constraint-checking TRUE)` antes de `(batch "run.clp")` para que CLIPS detecte valores no permitidos (ver B.3.2).
7. **Registro de decisiones:** nueva entrada `Dn`.

## B.3 Casos resueltos

### B.3.1 Una enfermedad nueva de un grupo que ya existe (✔ comprobado)

Ejemplo: **asma** (cardiorrespiratoria).

**Se toca:** solo las instancias (y el `.rdf`).
```clips
([asma] of Enfermedad (grupo_patologico cardiorrespiratorio) (nombre "Asma")
   (borg_maximo 13)
   (aviso "Lleve el inhalador y haga un calentamiento largo."))
```
Y añadir `[asma]` a `beneficia_a` de `obj_resistencia` y, si procede, a `indicado_para` o `contraindicado_para` de algunos ejercicios.

**Qué pasa solo, sin tocar ninguna regla** (todo comprobado):
- sale en la lista de la pregunta, que se construye con `find-all-instances`;
- la resistencia pasa a tener prioridad alta (AH7-8, por `beneficia_a`);
- el techo de Borg baja a 13 (AH11, por `borg_maximo`);
- el orden de los bloques pasa a ser el cardiorrespiratorio (AH14, por `grupo_patologico`);
- su aviso sale en la salida;
- con gravedad 3 deriva al médico (AH0, H2).

### B.3.2 Una enfermedad de un grupo nuevo (✔ comprobado)

Ejemplo: **Parkinson**, con un grupo nuevo, `neurologico`.

**Se toca:**
- `allowed-symbols` de `Enfermedad.grupo_patologico` (en `ontologia.clp` y en el rango enumerado del `.rdf`) **y** de `perfil.grupos_patologicos` (en `main.clp`): el mismo símbolo está en los dos sitios;
- la instancia.

**Cuidado:** si se olvida el `allowed-symbols`, **CLIPS no da ningún error**: carga la instancia y la ejecución sigue con un valor que no debería existir. Solo lo detecta si se activa `(set-dynamic-constraint-checking TRUE)`, y entonces da `[CSTRNCHK1] neurologico ... does not match the allowed values` (comprobado).

**Y hay que decidir qué hace el grupo nuevo en las reglas que mencionan grupos** (`grep -n "cardiorrespiratorio\|metabolico\|osteoarticular" clips/reglas.clp`):

| Regla | Pregunta que hay que hacerse |
|---|---|
| `AH0-enfermedad-no-controlada` y `AH0-programa` | ¿Un Parkinson grave deriva al médico? Si es que sí, se añade el grupo a las **dos** reglas |
| `tolerancia-impacto-*` | ¿Limita el impacto? |
| `AH5` / `ligeros-metabolicos` | ¿Pide días ligeros? |
| `AH14-orden-*` | ¿Cambia el orden de los bloques? |

Si no se toca nada, el Parkinson solo cuenta en el riesgo clínico (número de enfermedades y gravedad) y en lo que digan sus relaciones `beneficia_a`, `indicado_para` y `contraindicado_para`. Eso puede ser suficiente.

### B.3.3 Un ejercicio o una actividad nueva

**Se toca:** solo la instancia, de `Ejercicio` o de `Actividad` (esta última con `en_grupo`). Hay que rellenar bien los slots que usan las reglas:

| Slot | Lo usa |
|---|---|
| `fases_posibles` | El montaje (en qué fase puede entrar) |
| `trabaja_objetivo` | REF4 y el montaje: para entrar en la parte principal tiene que trabajar el objetivo de un bloque |
| `intensidad`, `impacto`, `posicion`, `zonas_requeridas`, `material` | Los filtros REF2, REF3 y REF11 |
| `indicado_para` / `contraindicado_para` | REF5 / REF1 |
| `duracion_base`, `repeticiones_base` | El montaje y las series |

Ninguna regla cambia. Es la respuesta a "¿y si tuvierais más ejercicios?": basta con añadir instancias (el profesor insiste en que muchas veces el problema es que faltan instancias).

### B.3.4 Un material nuevo

Ejemplo: **colchoneta** (el enunciado la menciona).

**Se toca:**
- el valor en `allowed-symbols` de `Ejercicio.material` y de `Persona.material_disponible` (`ontologia.clp` y `.rdf`);
- la lista de la pregunta, que está escrita en `PREGUNTAS::datos-persona`, en la llamada a `pregunta-lista`;
- los ejercicios que la usan.

REF11 **no cambia**: compara conjuntos (`subsetp`) sin saber qué materiales existen.

Pregunta de seguimiento posible: "¿y los ejercicios en el suelo para alguien que no se puede levantar?". Eso ya no es un material, es una restricción nueva. Haría falta saber si la persona se levanta del suelo (un dato nuevo o un rasgo del perfil) y un filtro REF nuevo, como en B.3.5 y B.3.6.

### B.3.5 Un dato nuevo de la persona que afina un rasgo que ya existe (✔ comprobado)

Ejemplo: **miedo a caer** (el experto lo pregunta). Una persona sin caídas pero con miedo a caerse tiene riesgo de caídas `medio`.

**Se toca:**
1. Ontología: propiedad de datos en Protégé y slot en `Persona`:
   ```clips
   (slot miedo_caer (type SYMBOL) (allowed-symbols no si) (default no) (create-accessor read-write))
   ```
2. Pregunta: `(bind ?miedo (pregunta-opciones "Tiene miedo a caerse?" si no))` y `(miedo_caer ?miedo)` en el `make-instance`.
3. Abstracción: añadir `(eq ?m si)` a la condición de `riesgo-caidas-medio` y `(miedo_caer no)` a `riesgo-caidas-bajo`. **Las dos**: si no, una persona podría acabar sin ningún valor de riesgo o con dos reglas compitiendo.

**Nada más.** Resultado comprobado con 70 años, sin caídas y con miedo `si`: `riesgo_caidas medio` → `estabilidad inestable`, equilibrio con peso 3, reparto 30/40/30 y ejercicios de pie solo con apoyo. Ninguna regla de asociación ni de refinamiento se ha tocado: es el "embudo" de B.1.

### B.3.6 Un rasgo abstracto nuevo

Ejemplo: **apoyo social** (`vive_solo` → `apoyo_social bajo` → preferir actividades en grupo, H23).

**Se toca:**
1. Ontología + pregunta: `Persona.vive_solo` (como en B.3.5).
2. `main.clp`: slot `apoyo_social` en `deftemplate perfil`, con `desconocido` por defecto. **No va en Protégé:** el perfil no es ontología (si lo pusierais como clase, sería el error de duplicar la persona).
3. Reglas de abstracción que lo rellenan: una por cada valor, con la guarda `desconocido`.
4. Las reglas que lo usan: por ejemplo, ampliar la condición de REF12.
5. `SALIDA::imprimir-perfil`, para mostrarlo.

La diferencia con B.3.5 es que aquí el rasgo es nuevo, así que **sí** hay que tocar las reglas que lo usan.

### B.3.7 Un motivo de derivación nuevo (✔ comprobado)

Ver el ejercicio E3: **la regla nueva y `AH0-programa`**. Si solo se añade la regla, el resultado depende del orden de disparo: con `(set-strategy breadth)` sale un programa en lugar de una derivación (comprobado).

### B.3.8 Un objetivo nuevo (✔ comprobado)

Ejemplo: **coordinación**. Es el cambio más engañoso.

Si solo se añade la instancia (`obj_coordinacion`, que beneficia a la osteoporosis) y un ejercicio que la trabaja:
- la coordinación **sí** sale como objetivo prioritario con peso 3 (AH7-8 es genérica);
- **pero el ejercicio no aparece nunca en las sesiones** (comprobado con el JP2). La parte principal solo tiene tres bloques (equilibrio, fuerza, resistencia) y en un bloque solo entran ejercicios que trabajan su objetivo.

Para que funcione de verdad hay dos opciones:
- **(a)** Los ejercicios de coordinación también trabajan un objetivo de bloque (p. ej. `trabaja_objetivo [obj_coordinacion] [obj_equilibrio]`). Solo se tocan instancias y entran en el bloque de equilibrio con más puntos.
- **(b)** Un cuarto bloque. Se toca:
  - `AH14-orden-*`: un `bloque-principal` más en las dos reglas;
  - `porcentaje-bloque`: el % de cada reparto, que tiene que seguir sumando 100;
  - `SALIDA::imprimir-solucion`: el `(loop-for-count (?k 1 3) ...)` tiene un 3 fijo.

  `REF14-siguiente-bloque` y `pasar-a-estiramiento` no cambian, porque van al bloque `orden + 1` y paran cuando no hay más.

Además, las reglas buscan los objetivos por `nombre` (AH6, AH7, AH10, AH14, AH15): por eso esos cuatro nombres no se pueden cambiar.

### B.3.9 Una contraindicación que depende de la gravedad

Ejemplo: "la sentadilla con peso está contraindicada con artrosis **solo si es moderada o grave**".

Ahora `contraindicado_para` relaciona un ejercicio con una enfermedad, y la relación no puede llevar un valor. Es el mismo problema que resolvió `Padecimiento`, y se resuelve igual: **reificar la relación**.
- **Ontología:** una clase `Contraindicacion` con `ejercicio` (Ejercicio), `enfermedad` (Enfermedad) y `gravedad_minima` (0-3).
- **Instancias:** las contraindicaciones pasan a ser instancias de esa clase.
- **REF1:**
  ```clips
  (defrule FILTRADO::REF1-contraindicado
     (object (is-a Padecimiento) (enfermedad ?enf) (gravedad ?g))
     (object (is-a Contraindicacion) (ejercicio ?e) (enfermedad ?enf) (gravedad_minima ?gm&:(>= ?g ?gm)))
     ?c <- (candidato (ejercicio ?e) (valido si))
     =>
     (modify ?c (valido no) (motivo_descarte ...)))
  ```

Una alternativa más barata: dos relaciones, `contraindicado_para` (siempre) y `contraindicado_si_grave` (solo con gravedad ≥ 2), y una REF1 para cada una. Es más simple, pero solo admite un umbral fijo.

### B.3.10 Cambiar un umbral o un valor del experto

Cada valor está en **un solo sitio**, así que el cambio es de una línea:

| Si cambia… | Se toca |
|---|---|
| Las franjas de edad | Las tres reglas `franja-edad-*` |
| Los cortes de Borg | Las cuatro `tolerancia-esfuerzo-*` |
| Días y minutos por nivel | `parametros-*` (y `dias-maximos` para el máximo) |
| El reparto de los bloques | `porcentaje-bloque` |
| El techo de Borg de una enfermedad | Su instancia (`borg_maximo`): ninguna regla |
| El techo por edad | `AH11-techo-borg-edad` |
| Las semanas de revisión | `semanas-revision` |

Las reglas que vienen detrás no cambian: leen el rasgo, no el umbral.

### B.3.11 Preguntas trampa sobre subclases

**"¿Haríais subclases de `Ejercicio` por objetivo (`EjercicioFuerza`, `EjercicioEquilibrio`…)?"**
No. Un ejercicio trabaja varios objetivos (sentarse y levantarse trabaja el equilibrio y la fuerza), así que las subclases no serían disjuntas y no tendrían ningún slot propio. Por eso `trabaja_objetivo` es una relación multivalor. Con las fases pasa lo mismo: la respiración diafragmática sirve para el calentamiento y para los estiramientos (`fases_posibles`).

**"¿Y `PersonaFragil` o `PersonaSedentaria`?"**
No. La fragilidad es una **conclusión** del razonamiento sobre una persona concreta (va en el `perfil`), no un tipo de persona del dominio. Sería el error típico de duplicar la persona abstracta y la concreta.

**"¿Cuándo sí haríais una subclase?"**
Cuando tenga algo propio que use una regla. Ejemplo real: `Actividad` tiene `en_grupo` y REF12 lo usa. Ejemplo hipotético: `EjercicioConCarga` con `kg_iniciales`, si una regla calculara la carga según el nivel. Y al revés: quitamos las subclases de `Enfermedad` porque no tenían nada propio (D1).

## B.4 Resumen rápido: "si me piden X, toco Y"

| Cambio | Ontología | Pregunta | Perfil | Reglas | Salida |
|---|---|---|---|---|---|
| Enfermedad del mismo grupo | instancia | — (automática) | — | — | — |
| Enfermedad de un grupo nuevo | `allowed-symbols` + instancia | — | `allowed-symbols` | decidir en AH0, impacto, AH5, AH14 | — |
| Ejercicio o actividad | instancia | — | — | — | — |
| Material | `allowed-symbols` × 2 + instancias | lista de la pregunta | — | — | — |
| Dato que afina un rasgo existente | slot de `Persona` | sí | — | solo abstracción | — |
| Rasgo abstracto nuevo | slot de `Persona` (si hay dato nuevo) | si hay dato nuevo | slot nuevo | abstracción + las que lo usan | imprimir el perfil |
| Motivo de derivación | (quizá un slot) | (quizá) | — | regla AH0 nueva **+ `AH0-programa`** | — |
| Objetivo nuevo | instancia | — | — | AH14 + `porcentaje-bloque` (o instancias que también trabajen un bloque) | bucle de bloques |
| Contraindicación por gravedad | clase reificada | — | — | REF1 | — |
| Umbral del experto | (si está en una instancia) | — | — | una regla o una función | — |

Y siempre: **los mismos nombres en Protégé y en CLIPS**, ejecutar las pruebas y añadir una entrada al registro de decisiones.
