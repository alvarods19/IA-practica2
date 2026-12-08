# Práctica 2 de IA: sistema basado en el conocimiento (SBC)

Práctica de grupo (3 personas) de la asignatura de Inteligencia Artificial (UPC, curso 2026/27, 1Q). Toda la documentación y el código se escriben **en catalán**.

## De qué va

Un sistema experto que, a partir de los datos de una persona de **65 años o más** (edad, peso, altura, nivel de actividad, esfuerzo percibido en la escala de Borg, caídas, movilidad y enfermedades crónicas con su gravedad), genera un **programa semanal de ejercicio** de **3 a 7 sesiones de 30 a 90 minutos**. Cada sesión tiene calentamiento, parte principal y estiramientos, y cada ejercicio lleva series, repeticiones o minutos.

El conocimiento experto se ha obtenido **entrevistando a un LLM** que hace de fisioterapeuta (NotebookLM con 5 documentos de referencia, contrastado con un segundo LLM). Las heurísticas que salen de esa entrevista se citan en las reglas con códigos (`AH1`…, `REF1`…).

Se sigue la metodología de ingeniería del conocimiento: **identificación → conceptualización → formalización → implementación → pruebas**. Cada fase es una sección del informe.

## Herramientas

- **Protégé 5 (OWL)**: diseño y documentación de la ontología, en formato RDF/XML.
- **CLIPS (COOL)**: motor de reglas. La ontología se traduce a `defclass` y `definstances`. Puede hacerse con owl2clips, pero su salida hay que corregirla a mano.
- CLIPS **no está instalado** en esta máquina (`clips: not found`), así que aquí no se puede ejecutar el sistema.

## Estructura del repositorio

| Carpeta | Contenido |
|---|---|
| `plan/plan-practica-SBC.md` | Plan completo: fechas, prompt del experto, preguntas de la entrevista, roles, estructura del informe y checklist de la rúbrica. **Léelo si necesitas contexto de planificación.** |
| `ontologia/` | `ontologia_practica2.rdf` (la ontología de Protégé), `README.md` (cómo construirla paso a paso), `protege-explicado.md` (conceptos de OWL/Protégé aplicados a la práctica) y `owlDoc/` (documentación HTML generada) |
| `clips/` | `main.clp` (módulo MAIN y `deftemplate` intermedios), `ontologia.clp` (clases), `instancias.clp` (enfermedades, objetivos y catálogo de ejercicios), `reglas.clp` (funciones y módulos), `run.clp` (carga y ejecuta) |
| `pruebas/` | `casoN.txt` (respuestas de entrada, una por línea) y `salidaN.txt` (salida original del programa) |
| `experto/` | Registro de la entrevista con los LLM (`registro.md`) |
| `informe/` | Documento final y `registro-decisiones.md` (registro de decisiones y avances para redactar el informe; añadir una entrada por decisión) |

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

Ontología (clases): `Persona`, `Enfermedad` (sin subclases: el grupo es el atributo funcional `grupo_patologico` = `cardiorrespiratorio` | `metabolico` | `osteoarticular`; solo se crean subclases si tienen propiedades propias), `Padecimiento` (relación Persona–Enfermedad con su gravedad), `Objetivo`, `Ejercicio` (catálogo), `Programa`, `Sesion`, `EjercicioPrescrito`. Las relaciones clave son `beneficia_a`, `trabaja_objetivo`, `indicado_para` y `contraindicado_para`.

- **Conocimiento del dominio**: está en la ontología y sus instancias.
- **Heurísticas**: están en las reglas.
- **Conclusiones intermedias**: son `deftemplate` (`perfil`, `solucion`, `objetivo-prioritario`, `candidato`…), no clases de la ontología.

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
- Pruebas: la rúbrica pide 6 o más casos variados, incluidos casos no usados durante el desarrollo, cada uno con su salida original y una explicación.
- El uso de IA hay que declararlo en el informe.

