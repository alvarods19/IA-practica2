# Práctica 2 de IA: sistema basado en el conocimiento (SBC)

Práctica de grupo (3 personas) de la asignatura de Inteligencia Artificial (UPC, curso 2026/27, 1Q). El informe final se escribe **en castellano** y en `.docx` (petición del grupo, D13); los comentarios del código y los `.md` también están en castellano.

## De qué va

Un sistema experto que, a partir de los datos de una persona de **65 años o más** (edad, peso, altura, nivel de actividad, esfuerzo percibido en la escala de Borg, caídas, movilidad y enfermedades crónicas con su gravedad), genera un **programa semanal de ejercicio** de **3 a 7 sesiones de 30 a 90 minutos**. Cada sesión tiene calentamiento, parte principal y estiramientos, y cada ejercicio lleva series, repeticiones o minutos.

El conocimiento experto se ha obtenido **entrevistando a un LLM** que hace de fisioterapeuta (NotebookLM con 5 documentos de referencia, contrastado con un segundo LLM). Las reglas tienen códigos (`AH0`…`AH15` en la asociación, `REF1`…`REF14` en el refinamiento) y citan la heurística del experto de la que salen (`H1`…`H61`). La versión actual del código es la **v2**.

Se sigue la metodología de ingeniería del conocimiento: **identificación → conceptualización → formalización → implementación → pruebas**. Cada fase es una sección del informe.

## Herramientas

- **Protégé 5 (OWL)**: diseño y documentación de la ontología, en formato RDF/XML.
- **CLIPS (COOL)**: motor de reglas. La ontología se traduce a `defclass` y `definstances`. Puede hacerse con owl2clips, pero su salida hay que corregirla a mano.
- CLIPS 6.30 está instalado en `/usr/bin/clips`: `sh pruebas/ejecutar.sh` ejecuta todos los casos. LibreOffice Writer está incompleto en esta máquina (no convierte `.docx` a PDF).

## Estructura del repositorio

| Carpeta | Contenido |
|---|---|
| `plan/plan-practica-SBC.md` | Plan completo: fechas, prompt del experto, preguntas de la entrevista, roles, estructura del informe y checklist de la rúbrica. **Léelo si necesitas contexto de planificación.** |
| `ontologia/` | `ontologia_practica2.rdf` (la ontología de Protégé), `README.md` (cómo construirla paso a paso), `protege-explicado.md` (conceptos de OWL/Protégé aplicados a la práctica) y `owlDoc/` (documentación HTML generada) |
| `clips/` | `main.clp` (módulo MAIN y `deftemplate` intermedios), `ontologia.clp` (clases), `instancias.clp` (enfermedades, objetivos y catálogo de ejercicios), `reglas.clp` (funciones y módulos), `run.clp` (carga y ejecuta) |
| `pruebas/` | `casoN.txt` (respuestas de entrada, una por línea), `salidaN.txt` (salida original del programa), `ejecutar.sh` (ejecuta todos los casos), `caso8a-c` (variantes de derivación con un solo motivo) y `v1/` (casos y salidas del prototipo v1) |
| `experto/` | `Entrevista_experto_sintesis_conocimiento.md`: síntesis de la entrevista por bloques, con las heurísticas `H1`…`H61` que citan las reglas |
| `informe/` | `informe-practica2.docx` (documento final; los huecos van como `[COMPLETAR: ...]`), `generador/` (script Node que lo genera, D13), `figuras/` (diagrama de la ontología) y `registro-decisiones.md` (registro de decisiones y avances para redactar el informe; añadir una entrada por decisión) |

Ejecución (desde `clips/`): `(batch "run.clp")` en CLIPS, o `cat run.clp ../pruebas/caso1.txt | clips`. Orden de carga: `main → ontologia → instancias → reglas`.

## Arquitectura

Método de resolución: **clasificación heurística**, con montaje constructivo de las sesiones al final. Hay un módulo CLIPS por fase, encadenados con `focus` desde `MAIN::inicio`:

```
PREGUNTAS → ABSTRACCION → ASOCIACION → FILTRADO → PUNTUACION → MONTAJE → SALIDA
 datos       perfil        nivel,        descarta    ordena       crea         imprime
 (Persona,   abstracto     parámetros y  ejercicios  candidatos   Programa,    programa y
 Padeci-     (riesgos,     objetivos     no aptos               Sesion,      justificación
 miento)     franja edad…) prioritarios                          Ejerc.Prescrito
```

Ontología (clases): `Persona`, `Enfermedad` (sin subclases: el grupo es el atributo funcional `grupo_patologico` = `cardiorrespiratorio` | `metabolico` | `osteoarticular`; solo se crean subclases si tienen propiedades propias), `Padecimiento` (relación Persona–Enfermedad con su gravedad), `Objetivo`, `Ejercicio` (catálogo) y su subclase `Actividad` (deportes y actividades; propiedad propia `en_grupo`), `Programa`, `Sesion`, `EjercicioPrescrito`. Las relaciones clave son `beneficia_a`, `trabaja_objetivo`, `indicado_para` y `contraindicado_para`.

- **Conocimiento del dominio**: está en la ontología y sus instancias.
- **Heurísticas**: están en las reglas.
- **Conclusiones intermedias**: son `deftemplate` (`perfil`, `solucion`, `objetivo-prioritario`, `bloque-principal`, `candidato`…), no clases de la ontología.
- **Salidas posibles**: un programa (sesiones completas + días ligeros) o una derivación al médico (`solucion.opcion`).
- **`ontologia/ontologia_practica2.rdf`** se ha generado desde `ontologia.clp` e `instancias.clp` (D11). Si se cambia la ontología, hay que cambiar los dos lados.

## Convenciones y restricciones

- **Los nombres de clases, propiedades e instancias deben coincidir exactamente** entre Protégé y CLIPS, porque las reglas los usan. Un cambio en un lado se replica en el otro.
- En los identificadores no se usan acentos, eñes ni espacios. Tampoco comillas dobles en los comentarios de Protégé, porque rompen el `.clp`. Los textos y comentarios dentro de los `.clp` también van sin acentos.
- Las reglas buscan los objetivos por su `nombre` (`resistencia`, `fortalecimiento_muscular`, `equilibrio`, `flexibilidad`), así que esos nombres no se cambian.
- Requisitos de la rúbrica para el código:
  - `deftemplate` para los hechos intermedios y objetos para la ontología;
  - **sin variables globales** y sin hechos *unordered* sueltos;
  - el trabajo lo hacen cadenas de reglas, no algoritmos en la parte derecha;
  - control con módulos y `focus`, y `salience` solo cuando esté justificado;
  - el código va comentado.
- Pruebas: la rúbrica pide 6 o más casos variados, incluidos casos no usados durante el desarrollo, cada uno con su salida original y una explicación (detalle en *Indicaciones del profesor → Juegos de prueba*).
- El uso de IA hay que declararlo en el informe.

## Registro de decisiones (obligatorio)

Después de cada cambio relevante en el código o la ontología, o de cada decisión de diseño, **actualiza `informe/registro-decisiones.md`** en la misma tarea, sin esperar a que te lo pidan.

- **Qué cuenta como relevante:**
  - cambios en la ontología (clases, propiedades, instancias importantes);
  - reglas o módulos nuevos, quitados o con otra lógica;
  - cambios en las preguntas al usuario o en el perfil abstracto;
  - nuevos juegos de prueba y sus resultados;
  - decisiones tomadas o dejadas abiertas, incluso sin tocar código.
- **Qué no cuenta:** erratas, comentarios, formato o renombres internos sin efecto en el diseño.
- **Decisión nueva:** añade una entrada `Dn` (número siguiente) con el formato de las que ya hay: fecha, fase, estado, contexto, decisión, alternativas, cambios hechos, pendiente y *Para el informe*. Añádela también a la tabla resumen del principio.
- **Algo que ya tiene entrada** (p. ej. se cierra un pendiente o una decisión `abierto` pasa a `aplicado`): actualiza esa entrada y su fila de la tabla. No crees una entrada nueva.
- **Fase:** usa las secciones del informe según *Indicaciones del profesor*. La ontología va en formalización, no en conceptualización.
- **Al acabar,** di en la respuesta qué entrada has añadido o cambiado.

## Indicaciones del profesor

Apuntes de clase sobre la práctica. Si chocan con el plan (`plan/plan-practica-SBC.md`), mandan estas indicaciones. Antes de proponer un cambio de diseño, comprobad que no cae en ninguno de los errores típicos.

### Errores típicos (diseño)

- **Hacer demasiadas preguntas** al usuario. Preguntad solo los datos que alguna regla usa de verdad.
- **Duplicar clases** de la ontología para el problema abstracto y el concreto (p. ej. "persona abstracta" y "persona concreta"). Todo va en la misma clase. Aquí el perfil abstracto es un `deftemplate` (`perfil`), no una clase.
- **Empezar a resolver el problema en la fase de abstracción.** La abstracción describe a la persona; decidir qué ejercicios encajan es trabajo del refinamiento.
- **Sí se permite:** en el **refinamiento**, usar a la vez slots del problema concreto (`Persona`, `Padecimiento`) y del abstracto (`perfil`, `solucion`).
- **Poner clases "porque sí"** en la ontología. Una subclase solo se justifica si tiene slots u otra cosa propia que no tenga la superclase.
- **Dividir una clase porque ayuda a la fase de abstracción** es un error. La ontología describe el dominio: **no es una estructura para facilitar la programación**. (Por eso `Enfermedad` no tiene subclases: ver `informe/registro-decisiones.md`, D1.)

### Informe: qué va en cada sección

El nivel de detalle va subiendo de una sección a la siguiente.

- **Identificación.**
- **Conceptualización (alto nivel).** Aquí **no** se habla de la ontología: ni clases, ni atributos, ni código.
  - Conceptos importantes del dominio.
  - Problemas y subproblemas.
  - Qué información se pide al usuario.
  - Metodología de resolución a alto nivel ("lo resolveremos así…"): clasificación heurística + refinamiento.
  - Resultado: se mostrará por pantalla un listado de ejercicios.
  - Resolución informal: detallar más la metodología (preguntas del test, cómo se resuelve).
- **Formalización (nivel medio).**
  - La ontología: **diagrama** y descripción detallada de clases, atributos y relaciones. Los atributos obvios (edad, nombre…) no hace falta explicarlos.
  - Razonamiento: qué metodología se usa y por qué. Explicar la clasificación heurística y detallar el refinamiento. Hablar de la abstracción y de la resolución.
- **Implementación (máximo detalle).**
  - CLIPS y el código: explicar los módulos (clasificación, salida, etc.).
  - Cómo se hace el refinamiento: qué algoritmos se usan, por qué y qué resultados dan.
  - Funciones y reglas principales. Si hay reglas parecidas, no hace falta explicarlas todas una a una.
  - Si hay varios ficheros, explicar cada uno.
  - Cómo se ejecuta (tipo README).

### Juegos de prueba

- **6 juegos de prueba**, numerados `JP1`, `JP2`…
- Para cada uno: el **arquetipo de usuario**, la **traza (log) de la ejecución** y una **valoración** que razone que el resultado es adecuado.
- Si un resultado no es adecuado, revisad primero el **número de instancias**: con pocas instancias (sobre todo ejercicios) el sistema no puede hacerlo bien. Para generar instancias se puede usar un script o un LLM.

### Entrevista (defensa)

- Alguien del grupo tiene que llevar un portátil con **CLIPS instalado**.
- Se ejecuta la práctica en modo interactivo y se prueban un par de casos: hay que tener **preparada una ejecución interactiva**.

### Longitud

- Dos partes: **documentación** (unas 30 páginas) y **juegos de prueba**.
- En total, lo normal es entre **40 y 60 páginas**.

