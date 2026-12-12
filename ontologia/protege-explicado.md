# Protégé y ontologías, explicado con nuestra práctica

> **Aviso (2026-12-12):** este documento describe la **v1**. La v2 cambia la ontología y las reglas (subclase `Actividad`, material, Borg 6-20, derivación, días ligeros, bloques de la parte principal...). Los cambios están en `informe/registro-decisiones.md` (D2-D11) y el `.rdf` actual se genera desde los `.clp`.

Este documento explica qué es una ontología, cómo funciona Protégé y qué significa cada cosa que hemos creado en [ontologia_practica2.rdf](ontologia_practica2.rdf). Todo se explica con ejemplos de la práctica: el sistema que genera programas de ejercicio para personas de 65 años o más.

Los pasos concretos para construir la ontología están en [README.md](README.md). Aquí está el *por qué* de cada paso.

---

## 1. Qué es una ontología y para qué la queremos

Una **ontología** describe de forma explícita y formal los conceptos de un dominio, sus características y cómo se relacionan entre sí. Es el vocabulario común con el que razona el sistema.

En un sistema basado en el conocimiento (SBC) el conocimiento se reparte en dos partes:

| Parte | Qué contiene | Dónde está en la práctica |
|---|---|---|
| **Conocimiento del dominio** (qué cosas existen) | Conceptos, atributos, relaciones y los hechos fijos del mundo: qué enfermedades hay, qué ejercicios hay, qué objetivo trabaja cada ejercicio... | Ontología en Protégé → [clips/ontologia.clp](../clips/ontologia.clp) + [clips/instancias.clp](../clips/instancias.clp) |
| **Conocimiento de resolución** (cómo se razona) | Heurísticas del experto: "si tiene osteoporosis, no hagas ejercicios de impacto alto", "si es sedentario, nivel inicial"... | Reglas en [clips/reglas.clp](../clips/reglas.clp) |

La ontología no razona por sí sola: es el **esqueleto** sobre el que se escriben las reglas. Si está bien diseñada, las reglas son cortas y genéricas. Por ejemplo, la regla `REF1-contraindicado` no menciona ninguna enfermedad concreta: le basta con mirar la relación `contraindicado_para` de cada ejercicio. Para añadir una enfermedad nueva no hay que tocar ninguna regla, solo la ontología.

---

## 2. Qué es Protégé

**Protégé** es un editor de ontologías gratuito de la Universidad de Stanford. Trabaja con **OWL 2** (*Web Ontology Language*), el estándar del W3C para ontologías. Guarda los ficheros en varios formatos; nosotros usamos **RDF/XML**, que es el que lee owl2clips.

Protégé no ejecuta nuestro sistema. Sirve para:

1. **Diseñar** la ontología de forma visual: clases, propiedades e instancias.
2. **Comprobar** que es coherente, con un razonador (HermiT).
3. **Documentarla**: comentarios, grafo (OntoGraf) y documentación HTML (OWLDoc, ya generada en [owlDoc/](owlDoc/index.html)).
4. **Exportarla** a CLIPS, directamente o con owl2clips más retoques a mano.

### Las pestañas que importan

| Pestaña | Para qué |
|---|---|
| **Active ontology** | IRI de la ontología (su "nombre global") y comentario general |
| **Entities** | Vista general con sub-pestañas: Classes, Object properties, Data properties, Individuals, Annotation properties |
| **Classes** | Jerarquía de clases (árbol a la izquierda, descripción a la derecha) |
| **Object properties** | Relaciones entre individuos |
| **Data properties** | Atributos con valores simples (números, texto) |
| **Individuals by class** | Las instancias: los ejercicios, enfermedades y objetivos concretos |
| **DL Query** | Preguntas a la ontología (necesita el razonador encendido). Muy útil para comprobar las preguntas de competencia |
| **OntoGraf** | Grafo de clases y relaciones (para el informe) |

En el panel de la derecha de cada entidad hay dos zonas: **Annotations** (comentarios para personas) y **Description** (axiomas lógicos: superclases, dominio, rango, tipos...).

---

## 3. Los elementos de una ontología OWL

### 3.1 Clases

Una **clase** es un concepto: un conjunto de cosas con características comunes. `Ejercicio`, `Enfermedad` o `Persona` son clases.

- Todas cuelgan de `owl:Thing`, la clase raíz ("cualquier cosa").
- Se organizan en una **jerarquía** con `subClassOf`: si `Metabolica` es subclase de `Enfermedad`, toda enfermedad metabólica es una enfermedad. Es la relación "es-un" (*is-a*).
- Las subclases **heredan** todo lo de la superclase. `diabetes` es de tipo `Metabolica`, así que también es una `Enfermedad` y tiene `nombre`.
- **Disjunción** (*Disjoint With*): declara que ningún individuo puede pertenecer a la vez a dos clases. Hemos marcado `Cardiorrespiratoria`, `Metabolica` y `Osteoarticular` como disjuntas. Si alguien declarase `diabetes` como Metabolica *y* Osteoarticular, el razonador lo marcaría como error.

En Protégé: pestaña *Classes*, botones *Add subclass* / *Add sibling class*, y en *Description → Disjoint With* para las disjunciones.

**Nuestra jerarquía:**

```
owl:Thing
├── Persona               persona mayor que pide el programa
├── Enfermedad            enfermedad crónica
│   ├── Cardiorrespiratoria   (hipertensión, EPOC)
│   ├── Metabolica            (diabetes, colesterol)
│   └── Osteoarticular        (osteoporosis, artrosis, lumbalgia)
├── Padecimiento          una enfermedad concreta de una persona, con su gravedad
├── Objetivo              capacidad física: resistencia, fuerza, equilibrio, flexibilidad
├── Ejercicio             ejercicio del catálogo
├── Programa              programa semanal generado (salida)
├── Sesion                sesión de un día (salida)
└── EjercicioPrescrito    ejercicio con series/reps/minutos para esta persona (salida)
```

¿Por qué subclases de `Enfermedad`? Porque el experto razona **por grupo patológico** ("con una enfermedad cardiorrespiratoria, controla la intensidad"). Con la jerarquía, una regla puede preguntar "¿esta enfermedad es Cardiorrespiratoria?" sin enumerar todas las enfermedades del grupo. Lo hace `ABSTRACCION::grupo-cardiorrespiratorio`:

```clips
(defrule ABSTRACCION::grupo-cardiorrespiratorio
   (object (is-a Padecimiento) (enfermedad ?e))
   (object (is-a Cardiorrespiratoria) (name ?e))     ; <- usa la jerarquía
   ...
```

### 3.2 Individuos (instancias)

Un **individuo** es un elemento concreto de una clase: `diabetes` es un individuo de `Metabolica` y `ej_sentarse_levantarse` es un individuo de `Ejercicio`.

En Protégé: pestaña *Individuals*, botón *Add individual*. En *Description → Types* se elige su clase y en *Property assertions* se le dan valores.

En la práctica hay **dos tipos de clase**, y conviene entender la diferencia:

| Clases de **conocimiento** | Clases de **caso / solución** |
|---|---|
| `Enfermedad` (y subclases), `Objetivo`, `Ejercicio` | `Persona`, `Padecimiento`, `Programa`, `Sesion`, `EjercicioPrescrito` |
| Tienen instancias **fijas**, creadas en Protégé: 7 enfermedades, 4 objetivos y 28 ejercicios | Sus instancias se crean **al ejecutar** el sistema |
| Son lo que el sistema *sabe* | Son los datos del usuario (`Persona`, `Padecimiento`, creadas en el módulo `PREGUNTAS`) y la respuesta que se genera (`Programa`, `Sesion`, `EjercicioPrescrito`) |

Las clases de caso se definen igualmente en la ontología, aunque en Protégé no tengan instancias, porque las reglas necesitan sus slots.

### 3.3 Propiedades de objeto (relaciones)

Una **propiedad de objeto** (*Object property*) relaciona un individuo con **otro individuo**. Es lo que convierte la ontología en una red y no en una simple lista de tablas. La rúbrica valora mucho las relaciones entre clases.

Cada propiedad tiene:

- **Domain**: la clase de los individuos que *tienen* la propiedad (el sujeto).
- **Range**: la clase de los individuos a los que *apunta* (el objeto).
- **Características** (*Characteristics*, casillas en Protégé):
  - **Functional**: como mucho un valor. En CLIPS se convierte en `slot`; si no es funcional, en `multislot`.
  - **Inverse functional**, **Transitive**, **Symmetric**, **Asymmetric**, **Reflexive**, **Irreflexive**: existen, pero no las usamos.
- **Inverse Of**: la propiedad inversa. Por ejemplo, `es_trabajado_por` sería la inversa de `trabaja_objetivo`. No la hemos definido porque CLIPS no mantiene inversas automáticamente.

**Nuestras relaciones**, que se leen como una frase "Domain → propiedad → Range":

| Frase | Propiedad | Func. | Para qué la usan las reglas |
|---|---|---|---|
| Persona **padece** Padecimiento | `padece` | no | Saber qué enfermedades tiene la persona |
| Padecimiento **enfermedad** Enfermedad | `enfermedad` | sí | Llegar desde el padecimiento a la enfermedad del catálogo |
| Objetivo **beneficia_a** Enfermedad | `beneficia_a` | no | Priorizar objetivos según las enfermedades (`AH7-AH8-enfermedades`) |
| Ejercicio **trabaja_objetivo** Objetivo | `trabaja_objetivo` | no | Elegir ejercicios que cubran los objetivos prioritarios |
| Ejercicio **indicado_para** Enfermedad | `indicado_para` | no | Preferir ejercicios recomendados para su enfermedad |
| Ejercicio **contraindicado_para** Enfermedad | `contraindicado_para` | no | Descartar ejercicios (`REF1-contraindicado`) |
| Programa **para** Persona | `para` | sí | A quién va dirigido el programa |
| Programa **sesiones** Sesion | `sesiones` | no | Estructura de la salida |
| Sesion **ejercicios** EjercicioPrescrito | `ejercicios` | no | Estructura de la salida |
| EjercicioPrescrito **ejercicio** Ejercicio | `ejercicio` | sí | Qué ejercicio del catálogo se prescribe |

Visto como grafo:

```
                     beneficia_a
          Objetivo ───────────────────────────┐
             ▲                                ▼
 trabaja_    │        indicado_para       Enfermedad ◄── enfermedad ── Padecimiento
 objetivo    │     contraindicado_para        ▲                             ▲
             │    ────────────────────────────┘                             │ padece
          Ejercicio                                                      Persona
             ▲                                                              ▲
             │ ejercicio                                                    │ para
   EjercicioPrescrito ◄── ejercicios ── Sesion ◄── sesiones ── Programa ────┘
```

La mitad de arriba es el **conocimiento**; la de abajo, la **solución** que se construye.

### 3.4 Propiedades de datos (atributos)

Una **propiedad de datos** (*Data property*) relaciona un individuo con un **valor literal**: un número, un texto, un booleano... Son los "atributos" o "slots simples" de las clases.

- **Domain**: igual que antes, la clase que tiene el atributo.
- **Range**: un **tipo de dato** XSD: `xsd:integer`, `xsd:double`, `xsd:string`, `xsd:boolean`...
- **Functional**: un solo valor (casi siempre la marcamos).
- **Enumerados**: OWL no tiene "tipo enumerado" como tal. Se expresa como un rango con la lista cerrada de valores permitidos (*Data range expression* `{"sedentario" , "moderado" , "activo"}`, que en el RDF aparece como `owl:oneOf`). En CLIPS se convierte en `(type SYMBOL) (allowed-symbols ...)`.

Ejemplos nuestros:

| Propiedad | Domain | Range | Notas |
|---|---|---|---|
| `edad` | Persona | xsd:integer | funcional |
| `peso_kg` | Persona | xsd:double | funcional |
| `nivel_de_forma` | Persona | enumerado `sedentario / moderado / activo` | funcional |
| `zonas_moviles` | Persona | enumerado `tren_superior / tren_inferior` | **no** funcional: puede tener 0, 1 o 2 valores |
| `gravedad` | Padecimiento | xsd:integer (0–3) | en Padecimiento, no en Enfermedad (ver 4.2) |
| `intensidad` | Ejercicio | xsd:integer (0–2) | comparada con `intensidad_maxima` del Programa (`REF2`) |
| `impacto` | Ejercicio | enumerado `nulo / bajo / alto` | filtrado por tolerancia al impacto (`REF3`) |
| `fases_posibles` | Ejercicio | enumerado `calentamiento / principal / estiramiento` | no funcional: un ejercicio puede valer para varias fases |

La lista completa está en el paso 3 del [README](README.md).

**¿Cuándo uso propiedad de objeto y cuándo de datos?** Pregúntate si el valor es *algo con identidad propia y sus propias características* (→ individuo, propiedad de objeto) o *solo un valor* (→ propiedad de datos). Por eso `Objetivo` es una clase con instancias y no un enumerado: cada objetivo tiene su propia relación `beneficia_a`, y un simple símbolo no podría tenerla.

### 3.5 Anotaciones

Las **anotaciones** son metadatos para personas; el razonador las ignora. La más importante es `rdfs:comment`: la descripción de la clase o propiedad. Las hemos puesto en todas las clases y propiedades porque:

- la rúbrica pide que todo esté documentado;
- OWLDoc genera la documentación HTML a partir de ellas;
- owl2clips las copia como comentario en el `defclass`.

Hay otras, como `rdfs:label` (nombre legible, también en varios idiomas) o `owl:versionInfo`.

### 3.6 Expresiones de clase y restricciones

OWL permite definir clases con fórmulas lógicas, en el panel *Description* (*SubClass Of* / *Equivalent To*), con la sintaxis Manchester:

| Expresión | Significado |
|---|---|
| `A and B` | intersección |
| `A or B` | unión |
| `not A` | complemento |
| `prop some C` | tiene al menos un valor de `prop` en `C` |
| `prop only C` | todos sus valores de `prop` están en `C` |
| `prop value ind` | tiene ese valor concreto |
| `prop min 2 C`, `max`, `exactly` | cardinalidades |

Solo usamos una: el dominio de `nombre` es `Enfermedad or Objetivo or Ejercicio`. Si se ponen tres dominios por separado, OWL los interpreta como **intersección** (una cosa que fuese a la vez enfermedad, objetivo y ejercicio), que no es lo que queremos.

Con estas expresiones se podrían definir **clases definidas** que el razonador rellena solo. Por ejemplo:

```
EjercicioSeguroOsteoporosis  ≡  Ejercicio and (impacto value "nulo")
```

No lo hacemos porque CLIPS no entiende estas definiciones: ese razonamiento lo hacen las reglas. Pero se puede mencionar en el informe como alternativa.

### 3.7 El razonador

`Reasoner → HermiT → Start reasoner` hace dos cosas:

1. **Comprueba la consistencia**: busca contradicciones. Por ejemplo, un individuo en dos clases disjuntas, o dos valores distintos en una propiedad de datos funcional. Las clases incoherentes aparecen en rojo.
2. **Infiere** conocimiento implícito: clases de los individuos, jerarquía calculada... Lo inferido aparece con fondo amarillo.

Con el razonador encendido funciona la pestaña **DL Query**, que sirve para comprobar las **preguntas de competencia** del plan directamente en Protégé. Por ejemplo:

```
Ejercicio and contraindicado_para value osteoporosis
Ejercicio and trabaja_objetivo value obj_equilibrio and impacto value "nulo"
Objetivo and beneficia_a value diabetes
Enfermedad and Osteoarticular
```

Es una buena forma de demostrar en el informe que la ontología responde a esas preguntas.

---

## 4. Cosas de OWL que sorprenden (y que conviene saber)

### 4.1 Domain y Range **no son validaciones**

En CLIPS, si pones un valor de tipo incorrecto en un slot, da error. En OWL **no**: domain y range sirven para **inferir**. Si dijéramos `ej_step padece algo`, el razonador no protestaría. Deduciría que `ej_step` también es una `Persona`. Solo hay error si esa deducción choca con una disjunción.

Consecuencia: el razonador no detecta todos los errores de modelado. Hay que revisar a mano que cada valor está en la propiedad correcta.

### 4.2 Mundo abierto vs mundo cerrado

- **OWL usa mundo abierto**: lo que no está escrito es *desconocido*, no falso. Que `ej_taichi` no tenga `contraindicado_para` no significa que no esté contraindicado para nada; simplemente no se sabe.
- **CLIPS usa mundo cerrado**: lo que no está en la base de hechos es falso. Nuestras reglas tratan un ejercicio sin contraindicaciones como apto.

Por eso la responsabilidad está en el catálogo: **toda contraindicación conocida tiene que estar puesta**, porque el sistema da por buena cualquier ausencia.

### 4.3 No hay suposición de nombres únicos

OWL no asume que dos individuos con nombre distinto sean cosas distintas. Si una propiedad de objeto funcional tiene dos valores, no hay error: el razonador deduce que ambos son el mismo individuo. Para nuestra práctica no importa, pero explica por qué el razonador a veces no se queja donde esperaríamos.

### 4.4 Una propiedad, un dominio y un rango

Una propiedad tiene un único significado en toda la ontología. Por eso tenemos `duracion_base` (del Ejercicio, en el catálogo) y `duracion` (del EjercicioPrescrito, adaptada a la persona) en vez de una sola `duracion`. Además deja claro qué es intrínseco del ejercicio y qué depende de la persona.

---

## 5. De Protégé a CLIPS

CLIPS tiene su propio sistema de objetos (**COOL**), con clases tipo *frames*. La correspondencia es casi directa:

| Protégé / OWL | CLIPS (COOL) |
|---|---|
| Clase | `(defclass Nombre (is-a Superclase) ...)` |
| `owl:Thing` | `USER` |
| `subClassOf` | `(is-a Superclase)` |
| Propiedad de datos funcional | `(slot nombre (type INTEGER/FLOAT/STRING/SYMBOL))` |
| Propiedad de datos no funcional | `(multislot ...)` |
| Propiedad de objeto | `slot` / `multislot` con `(type INSTANCE)` |
| Enumerado (`oneOf`) | `(type SYMBOL) (allowed-symbols ...)` |
| Rango numérico (anotado en el comentario) | `(range min max)` |
| Domain | La clase en cuyo `defclass` se pone el slot |
| Individuo | `([nombre] of Clase (slot valor) ...)` dentro de `definstances` |
| `rdfs:comment` | Cadena de documentación del `defclass` |
| Disjunción, restricciones `some`/`only`... | No tienen equivalente: se pierden |

El mismo ejercicio en los tres "idiomas":

**En Protégé** (individuo `ej_sentarse_levantarse`):
- Types: `Ejercicio`
- Object property assertions: `trabaja_objetivo obj_fortalecimiento`, `trabaja_objetivo obj_equilibrio`, `indicado_para osteoporosis`, `indicado_para diabetes`
- Data property assertions: `nombre "Sentarse y levantarse de la silla"`, `intensidad 0`, `duracion_base 6`, `repeticiones_base 10`, `zonas_requeridas "tren_inferior"`, `posicion "apoyo_estable"`, `impacto "nulo"`, `fases_posibles "principal"`

**En el fichero RDF/XML** que guarda Protégé:

```xml
<owl:NamedIndividual rdf:about="http://www.semanticweb.org/ia/practica#ej_sentarse_levantarse">
    <rdf:type rdf:resource="...#Ejercicio"/>
    <nombre>Sentarse y levantarse de la silla</nombre>
    <intensidad rdf:datatype="...XMLSchema#integer">0</intensidad>
    <impacto>nulo</impacto>
    <trabaja_objetivo rdf:resource="...#obj_fortalecimiento"/>
    <indicado_para rdf:resource="...#osteoporosis"/>
    ...
</owl:NamedIndividual>
```

**En CLIPS** ([clips/instancias.clp](../clips/instancias.clp)):

```clips
([ej_sentarse_levantarse] of Ejercicio
   (nombre "Sentarse y levantarse de la silla")
   (fases_posibles principal) (intensidad 0) (duracion_base 6) (repeticiones_base 10)
   (zonas_requeridas tren_inferior) (posicion apoyo_estable) (impacto nulo)
   (trabaja_objetivo [obj_fortalecimiento] [obj_equilibrio])
   (indicado_para [osteoporosis] [diabetes]))
```

Fíjate en que las relaciones apuntan a **nombres de instancia** entre corchetes (`[osteoporosis]`). Así las reglas pueden "navegar" de un objeto a otro.

Lo que owl2clips no hace bien, y hay que corregir a mano, está en el paso 6 del [README](README.md): todo lo genera como `multislot`, pierde los enumerados y pone comillas a los números.

---

## 6. Cómo encaja la ontología en la práctica

### 6.1 Decisiones de diseño (para justificar en el informe)

1. **`Padecimiento` como relación reificada.** "Una persona tiene una enfermedad con cierta gravedad" es una relación con un atributo propio, la gravedad. Una propiedad OWL no puede tener atributos, así que la relación se convierte en clase: `Persona —padece→ Padecimiento —enfermedad→ Enfermedad`, y `gravedad` va en `Padecimiento`. La gravedad no puede ir en `Enfermedad`, porque `diabetes` es un único individuo compartido por todas las personas, y cada una tiene su propia gravedad.

2. **Catálogo separado de la prescripción.** `Ejercicio` guarda lo que es propio del ejercicio, igual para todo el mundo: intensidad, impacto, posición. `EjercicioPrescrito` guarda lo que depende de la persona: series, repeticiones, minutos y fase. Es el mismo patrón que `Padecimiento`.

3. **Objetivos como instancias, no como enumerado.** Así pueden tener relaciones propias (`beneficia_a`) y ser el "puente" entre enfermedades y ejercicios: *enfermedad → objetivo que le beneficia → ejercicios que trabajan ese objetivo*.

4. **Jerarquía de enfermedades** para razonar por grupo patológico (sección 3.1).

5. **Conclusiones intermedias fuera de la ontología.** El perfil abstracto (franja de edad, riesgo de caídas, tolerancia al impacto...), los objetivos prioritarios y los candidatos son `deftemplate` en [clips/main.clp](../clips/main.clp), no clases de la ontología. Son estado interno del razonamiento, no conceptos del dominio.

### 6.2 Qué parte de la ontología usa cada fase del razonamiento

El sistema sigue el método de **clasificación heurística** (abstracción → asociación heurística → refinamiento). Cada módulo de CLIPS usa una parte de la ontología:

| Módulo | Fase | Qué lee de la ontología | Qué produce |
|---|---|---|---|
| `PREGUNTAS` | Obtener datos | Catálogo de `Enfermedad` (para preguntar) | Instancias de `Persona` y `Padecimiento` |
| `ABSTRACCION` | Abstracción | Atributos de `Persona`, `Padecimiento.gravedad`, **jerarquía de `Enfermedad`** | Hecho `perfil` (riesgos, franja de edad, grupos patológicos...) |
| `ASOCIACION` | Asociación heurística | **`Objetivo.beneficia_a`** + perfil | Nivel, parámetros del programa, objetivos prioritarios |
| `FILTRADO` | Refinamiento (descartar) | **`contraindicado_para`**, `intensidad`, `impacto`, `posicion`, `zonas_requeridas` | Candidatos válidos / descartados con motivo |
| `PUNTUACION` | Refinamiento (ordenar) | **`trabaja_objetivo`**, **`indicado_para`** + objetivos prioritarios | Puntuación de cada candidato |
| `MONTAJE` | Refinamiento (construir) | `fases_posibles`, `duracion_base`, `repeticiones_base` | Instancias de `Programa`, `Sesion` y `EjercicioPrescrito` |
| `SALIDA` | Presentar | `Programa → sesiones → ejercicios → ejercicio` | El programa impreso |

Dos ejemplos de cómo una regla "recorre" la ontología:

```clips
;; ASOCIACION: si la persona padece ?e y un objetivo beneficia a ?e, se prioriza ese objetivo
(defrule ASOCIACION::AH7-AH8-enfermedades
   (object (is-a Padecimiento) (enfermedad ?e))
   (object (is-a Objetivo) (name ?o) (beneficia_a $? ?e $?))
   => (priorizar ?o 3 ...))

;; FILTRADO: si la persona padece ?enf y el ejercicio está contraindicado para ?enf, se descarta
(defrule FILTRADO::REF1-contraindicado
   (object (is-a Padecimiento) (enfermedad ?enf))
   (object (is-a Ejercicio) (name ?e) (contraindicado_para $? ?enf $?))
   ?c <- (candidato (ejercicio ?e) (valido si))
   => (modify ?c (valido no) ...))
```

En las dos, la regla une dos objetos a través de la misma variable (`?e`, `?enf`): es exactamente seguir una flecha del grafo de la sección 3.3. Esto solo funciona porque la ontología tiene relaciones; con atributos sueltos habría que escribir una regla por cada enfermedad.

### 6.3 Las preguntas de competencia, respondidas por la ontología

| Pregunta | Cómo se responde |
|---|---|
| ¿Qué ejercicios están contraindicados para la osteoporosis? | `Ejercicio.contraindicado_para = osteoporosis` |
| ¿Qué ejercicios trabajan el equilibrio sin impacto? | `trabaja_objetivo = obj_equilibrio` y `impacto = nulo` |
| ¿Qué objetivos convienen a un diabético? | `Objetivo.beneficia_a = diabetes` |
| ¿Qué ejercicios puede hacer alguien que solo mueve los brazos? | `zonas_requeridas ⊆ {tren_superior}` y `posicion = sentado` |
| ¿Cuántos días y minutos tiene el nivel inicial? | No está en la ontología: es una **heurística**, y vive en las reglas (`parametros-inicial`) |

La última fila es interesante para el informe: muestra dónde está la frontera entre ontología (qué existe) y reglas (cómo se decide).

---

## 7. Flujo de trabajo recomendado

1. Diseñar o cambiar en **Protégé** (clases, propiedades, comentarios, instancias).
2. Pasar el **razonador** (HermiT) y corregir lo que salga en rojo.
3. Guardar en **RDF/XML**.
4. Actualizar [clips/ontologia.clp](../clips/ontologia.clp) e [clips/instancias.clp](../clips/instancias.clp), con owl2clips más correcciones o a mano. **Los nombres tienen que coincidir exactamente.**
5. Ejecutar los casos de [pruebas/](../pruebas/) para comprobar que nada se ha roto.
6. Regenerar **OntoGraf** y **OWLDoc** para el informe cuando la ontología esté cerrada.

Errores típicos:

- Olvidar el **Domain** de una propiedad: owl2clips no la exporta.
- Poner varios dominios por separado (intersección) en vez de una unión `A or B`.
- Usar acentos, eñes o espacios en los nombres de entidades, o comillas dobles en los comentarios: rompen el `.clp`.
- Cambiar un nombre en Protégé y no en CLIPS, o al revés.
- No marcar **Functional**: en CLIPS saldrá como `multislot` y las reglas que esperan un valor simple fallarán.

---

## 8. Glosario rápido

| Término | Significado |
|---|---|
| **Ontología** | Descripción formal de los conceptos de un dominio y sus relaciones |
| **OWL** | Lenguaje estándar para escribir ontologías (*Web Ontology Language*) |
| **RDF/XML** | Formato de fichero en el que guardamos la ontología |
| **IRI** | Identificador global de cada entidad (`http://www.semanticweb.org/ia/practica#Ejercicio`) |
| **Clase** | Concepto, conjunto de individuos (≈ `defclass`) |
| **Individuo** | Elemento concreto de una clase (≈ instancia de `definstances`) |
| **Propiedad de objeto** | Relación entre dos individuos (≈ slot `INSTANCE`) |
| **Propiedad de datos** | Atributo con valor literal (≈ slot `INTEGER`, `STRING`, `SYMBOL`...) |
| **Domain / Range** | Clase que tiene la propiedad / tipo de sus valores |
| **Functional** | Como mucho un valor (≈ `slot` en vez de `multislot`) |
| **Disjoint** | Clases sin individuos en común |
| **Anotación** | Metadato para personas (`rdfs:comment`) |
| **Razonador** | Programa que comprueba la consistencia e infiere conocimiento (HermiT) |
| **Reificación** | Convertir una relación en clase para darle atributos (`Padecimiento`) |
| **Mundo abierto / cerrado** | Lo no dicho es desconocido (OWL) / falso (CLIPS) |
| **Pregunta de competencia** | Pregunta que la ontología debe poder responder; sirve para delimitar su alcance |
