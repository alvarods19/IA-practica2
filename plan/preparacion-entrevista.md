# Preparación de la entrevista con el profesor

Para el grupo, antes de la entrega presencial (16-18 de diciembre). Está basado en el código de la v2 tal como se entregó y se ha comprobado ejecutándolo con CLIPS 6.30 el 17 de diciembre: los 11 casos de `pruebas/` dan exactamente las salidas guardadas.

Las reglas de clasificación (cómo escribirlas a mano) y el efecto de cada tipo de cambio están en un segundo documento: [reglas-y-cambios.md](reglas-y-cambios.md).

Contenido:
1. [Lista de comprobación antes de entrar](#1-lista-de-comprobación-antes-de-entrar)
2. [Presentación inicial (3-4 min)](#2-presentación-inicial-3-4-min)
3. [Demostración interactiva](#3-demostración-interactiva)
4. [Preguntas probables y respuestas](#4-preguntas-probables-y-respuestas)
5. [Puntos débiles: dónde nos pueden pillar](#5-puntos-débiles-dónde-nos-pueden-pillar)
6. [Chuleta de cifras y nombres](#6-chuleta-de-cifras-y-nombres)

---

## 1. Lista de comprobación antes de entrar

- [ ] **Portátil con CLIPS** (lo pide el profesor). Probad `(batch "run.clp")` en ese portátil la noche antes, no en otro.
- [ ] Repositorio actualizado en el portátil (rama de la entrega) y terminal abierta en `clips/`.
- [ ] Terminal grande y con mucho historial: la salida de un programa ocupa unas 200 líneas. Bajad un poco la fuente.
- [ ] Abiertos de antemano, cada uno en su ventana:
  - el informe (`informe/informe-practica2.docx`);
  - el diagrama de la ontología (`informe/figuras/ontologia.png`);
  - `clips/reglas.clp` en el editor, para enseñar reglas;
  - **Protégé** con `ontologia/ontologia_practica2.rdf` (está en `~/protege`). **Ojo:** el registro (D1, D11) dice que todavía no se ha abierto en Protégé ni se ha pasado el razonador. Hacedlo antes de la entrevista: si el profesor lo pide y da un error, queda fatal.
- [ ] Las respuestas de las demos (sección 3) impresas o en un papel.
- [ ] Cada uno sabe explicar **todo** el sistema a alto nivel, aunque haya hecho solo una parte. El profesor puede preguntar a cualquiera.
- [ ] Repasad el registro de decisiones (`informe/registro-decisiones.md`, D1-D13): casi todas las preguntas de diseño se contestan con una de esas entradas.

Si algo falla con el modo interactivo, hay un plan B y un plan C:
- **Plan B:** `cat run.clp ../pruebas/caso2.txt | clips | less` (desde `clips/`).
- **Plan C:** enseñar `pruebas/salidaN.txt`, que es la salida original de cada juego de prueba.

---

## 2. Presentación inicial (3-4 min)

Si el profesor deja empezar, un guion corto, repartido entre los tres:

1. **Problema y experto (A, 1 min).** Sistema experto que genera un programa semanal de ejercicio (3-7 días, 30-90 min) para personas de 65 años o más, o las deriva al médico. El conocimiento sale de entrevistar a un LLM que hace de fisioterapeuta (NotebookLM con los 5 documentos, contrastado con un segundo LLM): 61 heurísticas (H1-H61) que las reglas citan.
2. **Ontología (B, 1 min).** Enseñar el diagrama. Clases del dominio: `Persona`, `Enfermedad`, `Padecimiento`, `Objetivo`, `Ejercicio` con su subclase `Actividad`, y las de salida `Programa`, `Sesion` y `EjercicioPrescrito`. Lo que da valor son las relaciones `beneficia_a`, `trabaja_objetivo`, `indicado_para` y `contraindicado_para`.
3. **Método y CLIPS (C, 1-2 min).** Clasificación heurística con montaje constructivo al final. Un módulo por fase, encadenados con `focus`:

```
PREGUNTAS → ABSTRACCION → ASOCIACION → FILTRADO → PUNTUACION → MONTAJE → SALIDA
 datos       perfil        solucion      descarta    ordena       construye    imprime
 concretos   abstracto     abstracta     no aptos    candidatos   sesiones     y justifica
            (abstracción) (asociación)  └──────────── refinamiento ──────────┘
```

Y pasar a la demo.

---

## 3. Demostración interactiva

Arranque, desde la carpeta `clips/`:

```
clips
CLIPS> (batch "run.clp")
```

Para repetir con otra persona, basta con volver a escribir `(batch "run.clp")`, que empieza con `(clear)`.

Orden de las preguntas (para no dudar al teclear): edad → altura (cm) → peso (kg) → nivel de actividad → Borg al caminar 10 min → caídas en 12 meses → ¿mueve los brazos? → ¿se pone de pie? → ¿síntomas de alarma? → material (números de uno en uno, 0 para acabar) → enfermedades (número, después su gravedad 0-3; 0 para acabar).

### Demo 1: el caso "típico con riesgo" (es el JP2)

Mujer de 82 años con osteoporosis moderada y una caída. Es el caso que mejor enseña el filtrado.

| Pregunta | Respuesta |
|---|---|
| Edad / altura / peso | `82` / `155` / `52` |
| Actividad / Borg | `moderado` / `14` |
| Caídas | `1` |
| Brazos / de pie / alarma | `si` / `si` / `no` |
| Material | `2` (banda elástica), `0` |
| Enfermedades | `6` (osteoporosis), gravedad `2`, `0` |

Qué señalar en la salida:
- **Perfil:** `riesgo_caidas medio` (1 caída), `estabilidad inestable`, `tolerancia_impacto nula` (osteoporosis moderada). El perfil solo describe a la persona: todavía no ha descartado nada.
- **Solución abstracta:** nivel `mejora`, 4 días de 45 min, Borg 12-13 (techo 13 por tener 75 años o más). Equilibrio con peso 3 por AH6 (caídas) y por AH7-8 (la osteoporosis), y reparto 30/40/30 porque tiene más de 75 años y riesgo de caídas (H43).
- **Ejercicios descartados, cada uno con su motivo:** el golf y la sentadilla con peso por estar contraindicados (REF1), el paseo y el baile por el impacto (REF3), el tai chi por ser de pie sin apoyo (REF3), el aquagym por la piscina (REF11). Es la mejor parte para enseñar que la ontología se usa de verdad.
- **Sesiones:** el equilibrio siempre va primero (H17, H42); los ejercicios de pie son "con apoyo"; cada ejercicio lleva entre corchetes la puntuación y qué reglas la dan.
- **Avisos:** el de la osteoporosis sale de la propia instancia (`Enfermedad.aviso`), y "haga los ejercicios junto a una silla" sale de `estabilidad inestable`.

### Demo 2: 7 días (no es ningún juego de prueba)

Hombre de 70 años, activo, con obesidad y diabetes leve. Enseña que el sistema llega a 7 días y que el número de días depende del perfil.

| Pregunta | Respuesta |
|---|---|
| Edad / altura / peso | `70` / `170` / `90` (IMC 31) |
| Actividad / Borg | `activo` / `10` |
| Caídas | `0` |
| Brazos / de pie / alarma | `si` / `si` / `no` |
| Material | `1` (pesas), `2` (banda), `0` |
| Enfermedades | `4` (diabetes), gravedad `1`, `0` |

Resultado comprobado: nivel `mantenimiento`, **7 días = 5 completas de 60 min + 2 ligeras de 30 min** (jueves y domingo), Borg 12-14, intensidad máxima 2, reparto 15/25/60 (65-74 años sin riesgo). Los dos días ligeros salen de AH5: +1 por enfermedad metabólica y +1 por obesidad (H37). El día ligero es calentamiento + paseo de 20 min + estiramientos (REF13). El aviso de la diabetes (glucosa antes de la sesión) sale de la ontología.

### Demo 3: la misma persona, derivada

Repetid la demo 2 cambiando **una sola respuesta**: síntomas de alarma = `si`. Ahora no hay programa: "NO SE GENERA PROGRAMA: CONSULTE A SU MEDICO", con el motivo H1. Sirve para enseñar que la seguridad es lo primero que decide la asociación (AH0) y que es la otra salida posible del sistema.

### Variaciones que el profesor puede pedir (comprobadas)

Sobre la persona de la demo 2:

| Si cambia… | Qué pasa | Por qué |
|---|---|---|
| 2 caídas | Sigue con 7 días y en mantenimiento, pero: equilibrio con peso 3, `estabilidad inestable`, variedad baja, reparto 30/40/30 y aviso de grupo con monitor | AH6, AH12, AH15; `riesgo_caidas alto` solo la hace pre-frágil (1 de 4 criterios), así que no baja de nivel |
| Diabetes con gravedad 3 | Deriva (H2) | Enfermedad metabólica no controlada |
| Osteoporosis con gravedad 3 en vez de diabetes | **No** deriva: programa inicial adaptado, sin impacto e intensidad 0 | Una enfermedad osteoarticular grave limita el ejercicio, pero no lo impide (D4). **Ojo:** este caso da un día ligero incompleto (ver sección 5) |
| Borg 18 | Deriva (H20) | Caminar 10 min le cuesta un esfuerzo casi máximo (menos de 3 METs) |
| No puede ponerse de pie | Programa todo sentado | Es el JP4 |

### Si pide ver el razonamiento por dentro

Todo comprobado en CLIPS 6.30:

- **Traza de reglas:** `(watch rules)` y después `(batch "run.clp")`. El `watch` no se borra con el `(clear)`. En el JP2 se disparan 207 reglas y se ve el orden de las fases: primero las de abstracción, después las AH y después las REF.
- **El programa generado (es un objeto):** `(send [programa] print)`. También `(instances)`.
- **Hechos intermedios** (`perfil`, `solucion`, `candidato`…): `(facts)`.
- **Una regla concreta:** `(ppdefrule ASOCIACION::AH11-techo-borg-enfermedad)`.

---

## 4. Preguntas probables y respuestas

Ordenadas por fases, como el informe. Entre corchetes, dónde está la respuesta completa.

### Metodología

**¿Por qué clasificación heurística?**
Porque lo esencial del problema es reconocer a qué tipo de persona tenemos delante y asignarle un tipo de solución que ya está previsto de antemano (derivar o programa de nivel inicial, de mejora o de mantenimiento, con sus parámetros). Así razona el experto: primero caracteriza a la persona (edad, riesgo, capacidad…) y después aplica pautas por tipo. Las tres fases se ven en el código:
- abstracción: datos → `perfil`;
- asociación heurística: `perfil` → `solucion` (nivel, días, minutos, Borg, objetivos, estructura de la parte principal);
- refinamiento: `solucion` → ejercicios concretos (FILTRADO, PUNTUACION, MONTAJE).

**Entonces, ¿por qué decís que también hay resolución constructiva?**
Porque la sesión concreta no se elige de una lista: se construye combinando ejercicios con restricciones de tiempo, de estructura (calentamiento → bloques → estiramientos), de orden y de variedad. Es una construcción voraz, ejercicio a ejercicio, sin vuelta atrás. No hace falta vuelta atrás porque el filtrado ya ha quitado todo lo que no es seguro, así que cualquier combinación de lo que queda es válida; solo optimizamos la puntuación de forma local.

**¿Dónde empieza y acaba cada fase? ¿No resolvéis el problema en la abstracción?**
No. La abstracción solo describe a la persona. El ejemplo que tenemos es D2: el atributo antiguo `necesita_apoyo = sentado` ya era una decisión sobre la solución, y lo cambiamos por `estabilidad` (`estable` / `inestable` / `no_se_sostiene`). La traducción a "solo ejercicios sentado" la hace el refinamiento (`REF3-solo-sentado`). [D2]

**¿Y en el refinamiento usáis datos concretos?**
Sí, y el profesor lo permite: REF3 y REF11 usan `Persona.zonas_moviles` y `material_disponible`, y REF1 usa los `Padecimiento`, todo junto con el `perfil` y la `solucion`.

### Conocimiento y experto (LLM)

**¿Cómo obtuvisteis el conocimiento?**
Entrevistando a un LLM con el papel de fisioterapeuta especializado en mayores (prompt en `plan/plan-practica-SBC.md` §2.1 y en el anexo del informe), con los 5 documentos cargados en NotebookLM, por rondas: visión general, la persona, objetivos y enfermedades, la sesión, casos concretos. Contrastamos las respuestas con un segundo LLM. La síntesis está en `experto/Entrevista_experto_sintesis_conocimiento.md`.

**¿Cómo sabéis que el LLM no se inventa cosas?**
- El prompt le obliga a decir si un dato sale de un documento (cita "Dx p.N") o es criterio suyo ("CE").
- Hojeamos los documentos para comprobar las citas.
- Contrastamos con el segundo LLM.
- Cada regla cita la heurística de la que sale, así que hay trazabilidad regla → heurística → documento.

**El experto dio mucho más (PAR-Q, frecuencia cardiaca, pruebas funcionales…). ¿Por qué no está?**
Por el error típico de hacer demasiadas preguntas. Nos quedamos con lo que cambia el resultado y lo resumimos:
- el PAR-Q se queda en una pregunta de síntomas de alarma más la gravedad de cada enfermedad;
- la frecuencia cardiaca se sustituye por el Borg, que el experto acepta como método único en mayores (H31);
- las pruebas funcionales se sustituyen por el nivel de actividad, el Borg y la movilidad.

Está explicado en D3 y en las limitaciones del informe. [D3]

**¿Cada pregunta al usuario la usa alguna regla?** (Probable, por el error típico.)

| Pregunta | La usan |
|---|---|
| Edad | `franja_edad` → días máximos, techo de Borg (AH11), reparto (AH15), revisión |
| Altura y peso | `imc` → objetivos (AH7, AH8), días ligeros (AH5), impacto, fragilidad |
| Nivel de actividad | `capacidad_funcional` → nivel (AH1-AH3); fragilidad |
| Borg | `tolerancia_esfuerzo` → capacidad, AH4, derivación (H20) |
| Caídas | `riesgo_caidas` → equilibrio (AH6), estabilidad, variedad, REF12 |
| Brazos / de pie | `zonas_moviles` → REF3 (movilidad), estabilidad, capacidad |
| Síntomas de alarma | AH0 (derivar, H1) |
| Material | REF11 |
| Enfermedades y gravedad | riesgo clínico, grupos, AH0, AH7-8, techo de Borg, REF1, REF5, avisos |

**¿Por qué no preguntáis el sexo?**
Ninguna heurística que hayamos implementado lo usa. Preguntarlo solo para mostrarlo sería el error típico.

### Ontología

**¿Por qué `Enfermedad` no tiene subclases (cardiorrespiratoria, etc.)?**
Las teníamos y las quitamos (D1). No tenían ninguna propiedad propia: solo servían para que las reglas preguntaran `is-a`, es decir, eran una estructura para facilitar la programación. Ahora el grupo es un atributo funcional, `grupo_patologico`, y no se pierde nada, porque al ser funcional cada enfermedad tiene un único grupo (lo que antes daba la disjunción). [D1]

**¿Y por qué `Actividad` sí es subclase?**
Porque tiene una propiedad propia, `en_grupo`, que usa una regla: REF12 da +2 a las actividades en grupo si la persona es frágil o tiene riesgo de caídas alto (H17, H23: supervisión y compañía). Es justo el criterio del profesor. [D8]

**¿Por qué existe `Padecimiento`?**
Porque la gravedad no es de la enfermedad ni de la persona, sino de la relación entre las dos: la misma enfermedad puede estar controlada en una persona y ser grave en otra. Una propiedad de objeto de OWL no puede llevar atributos, así que la relación se reifica en una clase.

**¿Por qué `Ejercicio` y `EjercicioPrescrito`?**
`Ejercicio` es el catálogo y solo tiene lo intrínseco (intensidad, impacto, posición, material, objetivos…). Lo que depende de la persona (fase en la que se usa, minutos, series) va en `EjercicioPrescrito`, que apunta al ejercicio. Así un mismo ejercicio del catálogo se puede prescribir distinto a cada persona.

**¿Por qué el perfil es un `deftemplate` y no una clase?**
Para no duplicar la persona (persona abstracta y persona concreta), que es un error típico. El perfil es una conclusión intermedia del razonamiento sobre una persona concreta, no un concepto del dominio. Lo mismo pasa con `solucion`, `candidato` o `bloque-principal`.

**¿Por qué los objetivos son instancias y no un enumerado?**
Porque tienen una relación: `beneficia_a` (Objetivo → Enfermedad). La regla AH7-8 la recorre: si la persona padece una enfermedad, los objetivos que la benefician pasan a tener prioridad alta. Con un enumerado no se podría.

**¿Dónde está el conocimiento del dominio y dónde las heurísticas?**
- Dominio, en la ontología: qué ejercicio trabaja qué objetivo, para qué enfermedades está indicado o contraindicado, el techo de Borg y el aviso de cada enfermedad.
- Heurísticas, en las reglas.

Buen ejemplo: `AH11-techo-borg-enfermedad` es genérica (aplica el `borg_maximo` de cualquier enfermedad). Para añadir una enfermedad nueva basta con una instancia, sin tocar ninguna regla.

**¿Cómo pasasteis de Protégé a CLIPS?**
Contadlo tal como fue:
- primero la ontología en Protégé, exportada con owl2clips y corregida a mano (owl2clips lo genera todo como `multislot` y no pone `allowed-symbols` ni rangos);
- en la v2 los cambios se hicieron en los `.clp`, y el `.rdf` se regeneró con un script a partir de `ontologia.clp` e `instancias.clp`, para que los nombres coincidieran exactamente (D11).

[D11, `ontologia/README.md`]

### Implementación en CLIPS

**¿Cómo controláis el flujo?**
`MAIN::inicio` hace `(focus PREGUNTAS ABSTRACCION ASOCIACION FILTRADO PUNTUACION MONTAJE SALIDA)`. Cada módulo se ejecuta hasta que su agenda se vacía y entonces pasa al siguiente de la pila. MAIN exporta las plantillas y las funciones, y cada módulo importa MAIN.

**¿Usáis `salience`?**
Una sola vez, y justificada: `AH10-objetivos-generales` (salience −10) es una regla por defecto. Si ninguna otra regla ha dado prioridad alta a ningún objetivo (una persona sana), se dan objetivos generales. Tiene que esperar a que se hayan disparado todas las demás reglas de objetivos; si no, se dispararía antes que ellas.
Alternativa si preguntan: ponerla en un submódulo propio después de ASOCIACION.

**¿Cómo evitáis que las reglas se disparen en bucle al hacer `modify`?**
Con guardas en la parte izquierda:
- los atributos empiezan en `desconocido` y cada regla solo se dispara si su atributo sigue `desconocido`;
- en `solucion.ajustes` y `candidato.motivos` se anota qué regla ya se ha aplicado, y la regla comprueba que no esté (`not member$`).

**¿El resultado depende del orden en que se disparan las reglas?**
No, a propósito:
- los ajustes de duración y de Borg (AH4, AH11) solo pueden bajar los valores (`min`), así que gana el más restrictivo sea cual sea el orden;
- las tres reglas de derivación se acumulan y `AH0-programa` solo se cumple si no hay ningún motivo.

**¿Cómo elige el montaje el mejor ejercicio?** (Importante: enseña que se aprovecha el formalismo de reglas.)
La regla `MONTAJE::REF7-9-anadir-ejercicio` empareja un candidato válido y elegible y exige que **no exista** otro candidato elegible mejor (un `not` con `and` en la parte izquierda). El máximo se calcula por emparejamiento, no con un bucle. Cada disparo:
- añade un `EjercicioPrescrito` a la sesión;
- modifica el hecho `montaje` (minutos acumulados, ejercicios usados).

Esa modificación reactiva las reglas. Cuando ya no cabe nada, otras reglas pasan de fase o de bloque (`REF14-*`, `pasar-a-estiramiento`) o cierran la sesión (`REF10`). Es una máquina de estados dirigida por reglas. "Mejor" quiere decir más puntuación, menos una penalización por cada vez que el ejercicio ya se ha usado en la semana (1 con variedad baja, 3 con variedad alta, H46).

**Tenéis 31 funciones. ¿No es eso "algoritmos en la parte derecha"?**
Las funciones no deciden el flujo: lo deciden las reglas. Son de tres tipos:
- entrada y salida (leer, validar, imprimir);
- tablas del experto convertidas en cálculos (`dias-maximos`, `intensidad-de-borg`, `banda-capacidad`, `porcentaje-bloque`…);
- predicados del montaje (`elegible`, `cabe`, `mejor-que`), que se llaman desde la parte izquierda.

Cada decisión sigue siendo una regla con nombre que aparece en la justificación de la salida. Ver la sección 5 para los dos casos más discutibles.

**¿Por qué `deftemplate` para lo intermedio y objetos para lo demás?**
Objetos (COOL) para la ontología y para la salida (`Programa`, `Sesion`, `EjercicioPrescrito`), porque son conceptos del dominio con relaciones entre instancias. `deftemplate` para las conclusiones intermedias del razonamiento, que no son dominio. No hay hechos sueltos sin plantilla ni `defglobal` (comprobado: 0 en todos los ficheros).

**¿Qué pasa si el usuario escribe algo no válido?**
Se vuelve a preguntar: `pregunta-numerica` comprueba el tipo y el rango y `pregunta-opciones` comprueba la lista (comprobado con letras, edad 64, Borg 25, "quiza" y una opción de material inexistente).

### Juegos de prueba

**¿Cómo los elegisteis?**
- JP1-JP4 son los casos de desarrollo de la v1, adaptados a la v2.
- JP5-JP8 son nuevos, no se usaron para desarrollar, y salen de los casos y las combinaciones de multimorbilidad del experto.

Cubren:
- los tres niveles;
- 3, 4, 5 y 6 días (y 7 en la demo 2);
- todo sentado y de pie con apoyo;
- los tres grupos patológicos, multimorbilidad y fragilidad;
- la derivación, con sus tres variantes de un solo motivo (8a-c).

[D11]

**¿Os sirvieron para algo, además de para el informe?**
Sí. Al revisar el JP3 (hombre de 67 años, activo y sano) salía la gimnasia en silla como actividad principal. Lo corregimos con REF15, que sale de H20. Es un ejemplo del ciclo prueba → corrección del desarrollo incremental. [D12]

**¿Por qué no derivamos a la persona que no se puede poner de pie (JP4)?**
El experto la derivaría (H20), pero el enunciado pide tener en cuenta las limitaciones de movilidad, así que le damos un programa todo sentado. Es una decisión de diseño consciente, explicada en la valoración del JP4. [D4]

**¿Cómo se ve el desarrollo incremental?**
v1 (prototipo, salidas en `pruebas/v1/`) → v2. Cada cambio está en el registro de decisiones: Borg 6-20, días ligeros, bloques ordenados, `Actividad`, catálogo de 28 a 47 ejercicios, derivación…

---

## 5. Puntos débiles: dónde nos pueden pillar

Mejor saberlos y reconocerlos que improvisar. Para cada uno, qué contestar.

**1. Nunca salen sesiones de 90 minutos.**
El máximo es 60 (con 1-2 min de margen). El experto solo pasa de 60 min con un objetivo de volumen que el sistema no pregunta (H39). Cubrimos el rango de 3 a 7 días y de 30 a 60 min. [D6]

**2. Una persona que no puede mover ni los brazos ni las piernas recibe sesiones de 15 min.**
Comprobado: 80 años, brazos = `no`, de pie = `no`. Las sesiones salen con "AVISO: la sesion dura 15 min y deberia durar 40 +-5". Casi todo el catálogo exige mover alguna parte del cuerpo (REF3 descarta 30 ejercicios). El sistema avisa, pero no se inventa ejercicios.
Respuesta: es un caso fuera del alcance (el experto lo derivaría, H20). La mejora sería una regla AH0 que derive cuando no hay ninguna zona móvil. **No lo enseñéis vosotros; si sale, explicadlo así.**

**3. Un día ligero se puede quedar sin parte principal.**
Comprobado: persona capaz y estable (activa, Borg 10) con osteoporosis grave, obesidad y sin piscina. El sábado ligero sale con 23 min y "AVISO: falta alguna fase". Todas las actividades de intensidad 0 quedan descartadas:
- el paseo, por el impacto (tolerancia nula);
- el aquagym, porque no tiene piscina;
- la gimnasia en silla, por REF15, porque es capaz y estable.

Respuesta: se combinan tres filtros y el catálogo no tiene ninguna actividad sin impacto, sentado, que no sea adaptada. Se arreglaría con más actividades en el catálogo (p. ej. bicicleta estática suave como actividad) o haciendo que REF15 no se aplique cuando la tolerancia al impacto es nula. Es justo lo que avisa el profesor: con pocas instancias el sistema no puede hacerlo bien. Lo bueno es que el propio sistema detecta y avisa de la sesión incompleta (comprobaciones de REF10).

**4. Algunas funciones hacen más de lo que deberían.**
- `priorizar` hace `assert` y `modify` dentro de una función (la llaman las reglas de objetivos).
- `max-gravedad` y `num-padecimientos` recorren instancias dentro de un `test`, en lugar de emparejar los `Padecimiento` con patrones.

Respuesta: son agregaciones (máximo, recuento) que en CLIPS con patrones puros quedan poco legibles. Se podría hacer así: `(object (is-a Padecimiento) (gravedad ?g))` con `(not (object (is-a Padecimiento) (gravedad ?g2&:(> ?g2 ?g))))` para el máximo. Funcionan porque los `Padecimiento` se crean en PREGUNTAS, antes de la abstracción.

**5. Ejercicios con "puntuacion 0".**
En el JP2 el bloque de resistencia se llena con ejercicios de puntuación 0. Es correcto: la resistencia no es prioritaria para esa persona, pero toda sesión completa tiene los tres bloques (H42, H43), así que el bloque se llena con lo que es seguro. La salida lo dice ("sin bonificacion, completa el bloque").

**6. Las sesiones de una semana se parecen.**
Con variedad baja (fase inicial, 85 años o más, frágil o riesgo alto) es a propósito: el experto prefiere repetir la misma sesión las primeras semanas (H46). Aun así rotan los ejercicios igual de buenos. Con variedad alta cambian mucho más. [D9]

**7. La ontología no se ha validado con el razonador de Protégé.**
El `.rdf` es XML bien formado (comprobado), pero está pendiente en D1 y D11. **Hacedlo antes de la entrevista** (ver la sección 1).

**8. El programa no progresa.**
El sistema evalúa a la persona una sola vez. Lo cubrimos con la fecha de revisión (4-12 semanas según el perfil, H26, H60): se vuelve a pasar el sistema y, si ha mejorado, sale un nivel superior.

**9. `clips/codigo-explicado.md` y `clips/clips-explicado.md` describen la v1.**
Tienen un aviso al principio. Si el profesor mira el repositorio, la documentación buena es el informe.

---

## 6. Chuleta de cifras y nombres

| Qué | Valor |
|---|---|
| Heurísticas del experto | 61 (H1-H61) |
| Reglas | 89: PREGUNTAS 2, ABSTRACCION 27, ASOCIACION 32, FILTRADO 10, PUNTUACION 4, MONTAJE 8, SALIDA 5, MAIN 1 |
| Funciones / plantillas | 31 `deffunction` / 9 `deftemplate` |
| Ontología | 9 clases, 48 propiedades, 59 individuos |
| Catálogo | 39 ejercicios + 8 actividades; 8 enfermedades; 4 objetivos |
| Juegos de prueba | JP1-JP8 (4 de desarrollo + 4 nuevos) + variantes 8a-c |
| Niveles (H36) | inicial 3 × 40 min, Borg 10-12 · mejora 4 × 45, Borg 12-13 · mantenimiento 5 × 60, Borg 12-14 |
| Ajustes | 85+ → máx. 45 min y 4 días · frágil o tolerancia baja → 30 min · 75+ → techo Borg 13 · techo por enfermedad (hipertensión 13, cardiopatía 13, EPOC 14) |
| Días ligeros (H37) | +1 metabólica, +1 obesidad; 30 min; los días 6 y 7 solo pueden ser ligeros |
| Orden de la parte principal (H42) | equilibrio → fuerza → resistencia; con enfermedad cardiorrespiratoria, equilibrio → resistencia → fuerza |
| Reparto (H43) | 15/25/60 (65-74 años sin riesgo) · 30/40/30 (el resto) |
| Derivación | H1 síntomas de alarma · H2 cardiorrespiratoria o metabólica con gravedad 3 · H20 Borg ≥ 18 |
| Borg → tolerancia | ≤ 11 alta · 12-14 media · 15-17 baja · ≥ 18 muy baja |
| Techo de Borg → intensidad (H28) | ≤ 12 → 0 · 13 → 1 · ≥ 14 → 2 |

Códigos de reglas que conviene saber de memoria:
- **AH0** derivación;
- **AH1-3** nivel;
- **AH4** ajustes;
- **AH5** días ligeros;
- **AH6-10** objetivos;
- **AH11** Borg;
- **AH12** variedad;
- **AH13** revisión;
- **AH14-15** orden y reparto de los bloques;
- **REF1** contraindicado;
- **REF2** intensidad;
- **REF3** movilidad, impacto y posición;
- **REF4-6** puntuación;
- **REF7-9** elegir y añadir ejercicio;
- **REF10** cerrar la sesión y comprobar;
- **REF11** material;
- **REF12** actividades en grupo;
- **REF13** día ligero;
- **REF14** bloques;
- **REF15** sin actividades adaptadas para personas capaces.
