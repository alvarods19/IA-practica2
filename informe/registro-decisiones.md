# Registro de decisiones y avances

Aquí anotamos las decisiones de diseño y los avances a medida que los hacemos, para después explicarlos bien en el informe. Cada entrada dice qué fase de la metodología toca, por qué se decidió y qué hay que contar en el informe.

**Estados:** `aplicado` (ya está hecho) · `abierto` (lo hemos visto pero aún no hemos decidido o no lo hemos cambiado) · `descartado`.

| # | Fecha | Tema | Fase | Estado |
|---|---|---|---|---|
| D1 | 2026-12-08 | Subclases de `Enfermedad` → atributo `grupo_patologico` | Conceptualización / formalización | aplicado |
| D2 | 2026-12-08 | `tolerancia_impacto` y `necesita_apoyo` en el perfil abstracto | Conceptualización (abstracción) | abierto |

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
- [ ] Abrir el `.rdf` en Protégé, comprobar que el razonador no da errores y volver a generar `ontologia/owlDoc/`, que todavía muestra las subclases.
- [ ] Actualizar `ontologia/README.md` y `ontologia/protege-explicado.md`. Todavía explican las subclases y la disjunción como si fueran el diseño actual.
- [ ] Ejecutar en CLIPS todos los casos de `pruebas/` y comprobar que la salida no cambia. Debería salir igual, porque la lógica es la misma, pero no lo hemos podido ejecutar.

**Para el informe.** En la conceptualización hay que explicar por qué el grupo patológico es un atributo y no una jerarquía: los grupos no tienen propiedades propias, y la ontología describe el dominio, no cómo lo vamos a programar. Se puede añadir que lo planteamos primero como jerarquía y que lo corregimos al revisar el diseño. Esto muestra que hemos razonado la ontología.

---

## D2. `tolerancia_impacto` y `necesita_apoyo`: ¿abstraemos o ya estamos resolviendo?

- **Fecha:** 2026-12-08
- **Fase:** conceptualización (abstracción de datos)
- **Estado:** abierto. De momento se queda como está.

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

**Para el informe.** Si lo dejamos tal cual, al presentar el perfil abstracto hay que justificar estos dos atributos como características de la persona (qué tolera y qué necesita) y citar las heurísticas del experto de las que salen. También hay que dejar claro que el descarte de ejercicios se hace en el refinamiento, no en la abstracción.
