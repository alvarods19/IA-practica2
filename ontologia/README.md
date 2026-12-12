# Ontología v1: cómo crearla en Protégé 5

> **Aviso (2026-12-12):** este documento describe la **v1**. La v2 cambia la ontología y las reglas (subclase `Actividad`, material, Borg 6-20, derivación, días ligeros, bloques de la parte principal...). Los cambios están en `informe/registro-decisiones.md` (D2-D11) y el `.rdf` actual se genera desde los `.clp`.

Esta guía construye en Protégé 5.6 (OWL) la misma ontología que está traducida a CLIPS en [clips/ontologia.clp](../clips/ontologia.clp) y [clips/instancias.clp](../clips/instancias.clp). Los nombres de clases y propiedades tienen que coincidir **exactamente**, porque las reglas los usan.

Es la v1 del prototipo: lo justo para que el sistema funcione de punta a punta. Al final hay una lista de lo que queda para la v2.

---

## Paso 0. Crear el proyecto

1. `File → New`.
2. En **Active ontology**, pon como IRI `http://www.semanticweb.org/ia/ejercicio-mayores`.
3. `File → Save as…` → formato **RDF/XML** → `ontologia/ontologia.owl`. Si usáis owl2clips, este es el formato que lee con `-f xml`.

Regla general: no uséis acentos, eñes ni espacios en los nombres de clases, propiedades e individuos. Tampoco pongáis comillas dobles en los comentarios, porque owl2clips las copia sin escapar y rompen el `.clp`.

---

## Paso 1. Clases (pestaña *Entities → Classes*)

Cread esta jerarquía debajo de `owl:Thing`: botón *Add subclass*, o *Add sibling* para los hermanos.

```
owl:Thing
├── Persona
├── Enfermedad
│   ├── Cardiorrespiratoria
│   ├── Metabolica
│   └── Osteoarticular
├── Padecimiento
├── Objetivo
├── Ejercicio
├── Programa
├── Sesion
└── EjercicioPrescrito
```

Para cada clase, en *Annotations*, añadid un `rdfs:comment` con su descripción. Así la documentación de la ontología se genera sola, y la rúbrica pide que todas las clases estén documentadas.

| Clase | Comentario |
|---|---|
| Persona | Persona de 65 o más años que pide el programa |
| Enfermedad | Enfermedad crónica que condiciona el ejercicio |
| Cardiorrespiratoria / Metabolica / Osteoarticular | Grupo patológico (sirve para razonar por grupo) |
| Padecimiento | Una enfermedad concreta que tiene una persona, con su gravedad |
| Objetivo | Capacidad física que trabaja un ejercicio |
| Ejercicio | Ejercicio del catálogo, con sus propiedades intrínsecas |
| Programa | Programa semanal generado para una persona |
| Sesion | Sesión de un día de la semana |
| EjercicioPrescrito | Un ejercicio del catálogo con los parámetros para esta persona |

Opcional pero recomendable: seleccionad las tres subclases de Enfermedad y marcadlas como disjuntas (*Disjoint With*).

---

## Paso 2. Propiedades de objeto, es decir, relaciones (pestaña *Object Properties*)

Para cada propiedad hay que rellenar **Domain** y **Range** en el panel *Description*. Sin dominio, owl2clips no la exporta. Marcad **Functional** cuando la propiedad tenga un solo valor.

| Propiedad | Domain | Range | Functional | En CLIPS |
|---|---|---|---|---|
| `padece` | Persona | Padecimiento | no | multislot INSTANCE |
| `enfermedad` | Padecimiento | Enfermedad | sí | slot INSTANCE |
| `beneficia_a` | Objetivo | Enfermedad | no | multislot INSTANCE |
| `trabaja_objetivo` | Ejercicio | Objetivo | no | multislot INSTANCE |
| `indicado_para` | Ejercicio | Enfermedad | no | multislot INSTANCE |
| `contraindicado_para` | Ejercicio | Enfermedad | no | multislot INSTANCE |
| `para` | Programa | Persona | sí | slot INSTANCE |
| `sesiones` | Programa | Sesion | no | multislot INSTANCE |
| `ejercicios` | Sesion | EjercicioPrescrito | no | multislot INSTANCE |
| `ejercicio` | EjercicioPrescrito | Ejercicio | sí | slot INSTANCE |

Pon un `rdfs:comment` en cada propiedad, como en las clases.

---

## Paso 3. Propiedades de datos, es decir, atributos (pestaña *Data Properties*)

Igual que antes: Domain, Range, Functional y comentario.

**Cuidado con el dominio compartido.** Si añadís dos dominios por separado, OWL los interpreta como intersección. Para `nombre`, poned **un solo dominio** con la expresión de clase `Enfermedad or Objetivo or Ejercicio`.

**Enumerados.** En el Range, usad *Data range expression* con la lista de valores, por ejemplo `{"sedentario" , "moderado" , "activo"}`. owl2clips no entiende los enumerados y los convierte en `SYMBOL`; después hay que añadir a mano el `allowed-symbols` en el `.clp`.

| Propiedad | Domain | Range | Func. | Valores / notas |
|---|---|---|---|---|
| `nombre` | Enfermedad **or** Objetivo **or** Ejercicio | xsd:string | sí | |
| `edad` | Persona | xsd:integer | sí | 65–120 |
| `altura_cm` | Persona | xsd:integer | sí | cm |
| `peso_kg` | Persona | xsd:double | sí | kg |
| `zonas_moviles` | Persona | enumerado | **no** | `tren_superior`, `tren_inferior` (las dos = movilidad completa, ninguna = muy poca) |
| `nivel_de_forma` | Persona | enumerado | sí | `sedentario`, `moderado`, `activo` |
| `nivel_borg` | Persona | xsd:integer | sí | Borg CR-10 (0–10) al caminar 10 min a paso normal |
| `num_caidas` | Persona | xsd:integer | sí | caídas en los últimos 12 meses |
| `gravedad` | Padecimiento | xsd:integer | sí | 0 controlada, 1 leve, 2 moderada, 3 grave |
| `descripcion` | Ejercicio | xsd:string | sí | |
| `fases_posibles` | Ejercicio | enumerado | **no** | `calentamiento`, `principal`, `estiramiento` |
| `intensidad` | Ejercicio | xsd:integer | sí | 0 baja, 1 media, 2 alta |
| `duracion_base` | Ejercicio | xsd:integer | sí | minutos de un bloque |
| `repeticiones_base` | Ejercicio | xsd:integer | sí | 0 = se hace por tiempo |
| `zonas_requeridas` | Ejercicio | enumerado | **no** | `tren_superior`, `tren_inferior`; vacío = vale con muy poca movilidad |
| `posicion` | Ejercicio | enumerado | sí | `sentado`, `apoyo_estable`, `de_pie` |
| `impacto` | Ejercicio | enumerado | sí | `nulo`, `bajo`, `alto` |
| `nivel` | Programa | enumerado | sí | `inicial`, `mejora`, `mantenimiento` |
| `dias_por_semana` | Programa | xsd:integer | sí | 3–7 |
| `duracion_sesion` | Programa | xsd:integer | sí | 30–90 min |
| `intensidad_maxima` | Programa | xsd:integer | sí | 0–2 |
| `dia_semana` | Sesion | xsd:integer | sí | 0 lunes … 6 domingo |
| `duracion_total` | Sesion | xsd:integer | sí | min |
| `fase` | EjercicioPrescrito | enumerado | sí | `calentamiento`, `principal`, `estiramiento` |
| `duracion` | EjercicioPrescrito | xsd:integer | sí | min |
| `series` | EjercicioPrescrito | xsd:integer | sí | 0 si es por tiempo |
| `repeticiones` | EjercicioPrescrito | xsd:integer | sí | |

¿Por qué `duracion_base` y `duracion`, y no una sola `duracion`? En OWL una propiedad tiene un único rango y un único dominio, igual que en frames. Separarlas evita dominios compartidos y deja claro qué es del catálogo y qué es de la prescripción.

---

## Paso 4. Individuos (pestaña *Individuals*)

Solo tienen instancias las clases de **conocimiento**: Enfermedad (sus subclases), Objetivo y Ejercicio. Persona, Padecimiento, Programa, Sesion y EjercicioPrescrito se crean al ejecutar el programa, a partir de las respuestas del usuario.

Para cada individuo, en *Description → Types* elegid su clase, y en *Property assertions* sus valores. Las instancias de la v1 están en [clips/instancias.clp](../clips/instancias.clp). En Protégé basta con empezar por estas:

- **Enfermedades**: `hipertension`, `epoc` (Cardiorrespiratoria); `diabetes`, `colesterol` (Metabolica); `osteoporosis`, `artrosis`, `lumbalgia` (Osteoarticular). Cada una con su `nombre`.
- **Objetivos**: `obj_resistencia`, `obj_fortalecimiento`, `obj_equilibrio`, `obj_flexibilidad`. El `nombre` tiene que ser exactamente `resistencia`, `fortalecimiento_muscular`, `equilibrio` o `flexibilidad`, porque las reglas buscan los objetivos por su nombre. Añadid también sus `beneficia_a`.
- **Ejercicios**: 2 o 3 por fase para empezar, por ejemplo `ej_movilidad_sentado`, `ej_sentarse_levantarse` y `ej_est_isquios`.

Cuando tengáis que meter muchos ejercicios (v2), tenéis instalado el plugin **Cellfie** (*Tools → Create axioms from Excel workbook*). Sirve para cargar individuos desde una hoja de cálculo con una fila por ejercicio, y es mucho más rápido que hacerlo a mano.

---

## Paso 5. Comprobar y documentar

- `Reasoner → HermiT → Start reasoner`: comprueba que la ontología es consistente. Si alguna clase sale en rojo, hay un error de dominio o rango.
- Pestaña **OntoGraf**: genera el grafo de clases y relaciones para el informe.
- `Tools → Generate OWLDoc` (plugin owldoc): genera la documentación HTML de clases y propiedades a partir de los `rdfs:comment`.

---

## Paso 6. Pasar la ontología a CLIPS

Mirad primero qué procedimiento se explica en la presentación de Protégé del laboratorio. Si es **owl2clips** (github.com/bejar/owl2clips):

```bash
pip install rdflib
python owl2clips.py -i ontologia/ontologia.owl -f xml -o clips/ontologia-generada.clp
```

He leído el código de owl2clips, pero **no lo he ejecutado**. Según lo que hace el código, conviene revisar la salida a mano:

1. Genera **todos** los slots como `multislot`. Los marcados como Functional hay que cambiarlos a `slot`, porque las reglas los usan como valores simples.
2. No exporta los enumerados ni los rangos. Hay que añadir `allowed-symbols` y `range`.
3. Escribe todos los valores de los individuos entre comillas (`(edad "30")`), incluso los numéricos y los símbolos, y de las propiedades con varios valores solo copia el primero.
4. Parece que falla con jerarquías de clases (la llamada recursiva que genera las subclases no pasa todos sus argumentos). Si os da un `TypeError`, es eso.

Por todo esto, el flujo recomendado para el prototipo es este:

- **Protégé** es el diseño y la documentación: clases, propiedades, comentarios, grafo y algunas instancias de ejemplo.
- **[clips/ontologia.clp](../clips/ontologia.clp)** es la traducción a CLIPS, con los mismos nombres y mantenida a mano (o generada con owl2clips y corregida).
- Si cambiáis algo en Protégé, cambiadlo también en el `.clp`, y al revés.

En el informe podéis explicar este proceso: es un paso de formalización a implementación con decisiones justificadas.

---

## Pendiente para la v2

- `zona_corporal` en Ejercicio (`tren_superior`, `tren_inferior`, `core`): AH6 pide fuerza **de piernas**.
- Clase `Material` (con `material_disponible` en Persona y `requiere_material` en Ejercicio).
- `usa_ayuda_tecnica` en Persona (ninguna, bastón, andador) para afinar `riesgo_caidas`.
- Clase `Actividad` (caminar, natación, bici) como hermana de Ejercicio bajo una superclase `ActividadFisica`.
- `numero_semanas` en Programa, con una regla que lo calcule.
- Muchos más ejercicios: el catálogo actual tiene 28.
