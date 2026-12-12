# CLIPS explicado con nuestra práctica

> **Aviso (2026-12-12):** este documento describe la **v1**. La v2 cambia la ontología y las reglas (subclase `Actividad`, material, Borg 6-20, derivación, días ligeros, bloques de la parte principal...). Los cambios están en `informe/registro-decisiones.md` (D2-D11) y el `.rdf` actual se genera desde los `.clp`.

Este documento explica cómo ejecutar y probar el sistema en CLIPS y cómo funciona por dentro, con el caso 1 como ejemplo. La explicación detallada de cada fichero, función y regla está en [codigo-explicado.md](codigo-explicado.md).

---

## 1. Cómo ejecutarlo

Antes hay que instalar CLIPS:
- **Linux**: `sudo apt install clips`. Si la versión es muy antigua, compilad la 6.4.x desde SourceForge (las salidas guardadas en `pruebas/` se generaron con *CLIPS 6.4.2*).
- **Windows/Mac**: CLIPSIDE (la interfaz gráfica).

Hay dos maneras de lanzarlo, siempre **desde la carpeta `clips/`**, porque [run.clp](run.clp) carga los ficheros con rutas relativas:

**a) Interactiva**: se responde a las preguntas a mano.
```
cd clips
clips
CLIPS> (batch "run.clp")
```

**b) Con un caso de prueba**: las respuestas se leen de un fichero.
```
cd clips
cat run.clp ../pruebas/caso1.txt | clips
```

Si sale `[ARGACCES2] Function batch was unable to open file run.clp`, es que CLIPS se ha abierto en otra carpeta. Hay que salir con `(exit)`, hacer `cd` a `clips/` y volver a abrirlo. En CLIPSIDE (6.4) se puede cambiar de carpeta sin salir con `(chdir "/ruta/al/repo/clips")` o desde el menú de directorio del IDE. Dar la ruta completa a `batch` no basta, porque `run.clp` carga el resto de ficheros con rutas relativas.

[run.clp](run.clp) hace `(clear)`, carga los ficheros en el orden `main → ontologia → instancias → reglas` y después hace `(reset)` y `(run)`. El `(reset)` crea las instancias de `definstances` (enfermedades, objetivos y ejercicios) y el `(run)` dispara `MAIN::inicio`.

---

## 2. Cómo probarlo

### Formato de un caso (`casoN.txt`)

Hay una respuesta por línea, en el orden en que se hacen las preguntas. Por ejemplo, [caso1.txt](../pruebas/caso1.txt):

```
70          edad
160         altura (cm)
78          peso (kg)
sedentario  nivel de actividad (sedentario | moderado | activo)
5           Borg al caminar 10 min (0-10)
0           caídas en 12 meses
si          ¿mueve los brazos?      → tren_superior
si          ¿se pone de pie?        → tren_inferior
1           enfermedad nº 1 (Hipertensión)
1             └ su gravedad (0-3)
3           enfermedad nº 3 (Diabetes)
1             └ su gravedad
0           0 = no tiene más enfermedades
(exit)
```

Detalles útiles:
- Si una respuesta no es válida, el programa la vuelve a pedir y lee la línea siguiente. Por eso un caso con una línea de más o de menos se "desplaza".
- Si la entrada se acaba antes de tiempo, `leer` detecta `EOF`, imprime *"Fin de la entrada."* y sale.
- La lista numerada de enfermedades sigue el orden de [instancias.clp](instancias.clp): 1 hipertensión, 2 EPOC, 3 diabetes, 4 colesterol, 5 osteoporosis, 6 artrosis, 7 lumbalgia. **Si se añaden enfermedades o se cambia su orden, los casos existentes dejan de ser correctos.**

### Generar y comparar salidas

```bash
cd clips
cat run.clp ../pruebas/caso5.txt | clips > ../pruebas/salida5.txt          # caso nuevo
cat run.clp ../pruebas/caso1.txt | clips | diff - ../pruebas/salida1.txt   # regresión
```

El `diff` sirve como test de regresión: después de cambiar reglas o instancias, se ve exactamente qué ha cambiado en cada programa.

### Depurar

En vez de usar `batch`, se cargan los ficheros a mano y se activan las trazas antes de `(run)`:

```
(load "main.clp") (load "ontologia.clp") (load "instancias.clp") (load "reglas.clp")
(reset)
(watch rules)      ; muestra cada regla que se dispara (p. ej. ABSTRACCION::imc-obesidad)
(watch facts)      ; muestra cada assert/modify de perfil, solucion, candidato...
(run)
(facts)            ; al terminar: perfil, solucion, objetivo-prioritario, candidato...
(instances)        ; Persona, Padecimiento, Programa, Sesion, EjercicioPrescrito
```

`(matches NOMBRE-REGLA)` dice por qué una regla **no** se ha disparado.

### Casos actuales

| Caso | Perfil | Qué prueba |
|---|---|---|
| 1 | 70 años, obesidad, sedentario, HTA + diabetes leves | nivel inicial, prioridad a resistencia |
| 2 | 82 años, delgada, 1 caída, osteoporosis grave | riesgo de caídas, impacto nulo, apoyo estable |
| 3 | 67 años, activo, Borg 2, sano | nivel alto y objetivos generales (AH10) |
| 4 | 88 años, sedentario, no puede ponerse de pie | todo sentado (REF3) |

La rúbrica pide **6 o más**, algunos de ellos no usados durante el desarrollo. Faltan al menos 2. Ideas: el nivel *mejora* (con AH5 por sobrepeso), EPOC o artrosis moderada, y alguna persona "frontera" (75 u 85 años justos, Borg 4 o 7).

---

## 3. Cómo funciona

### Ficheros

| Fichero | Qué contiene |
|---|---|
| [main.clp](main.clp) | Módulo `MAIN` (exporta todo), los `deftemplate` intermedios y la regla `inicio` |
| [ontologia.clp](ontologia.clp) | Las clases COOL traducidas de Protégé |
| [instancias.clp](instancias.clp) | Enfermedades, los 4 objetivos y el catálogo de ejercicios |
| [reglas.clp](reglas.clp) | Funciones auxiliares y los 7 módulos de reglas |

### Control

`MAIN::inicio` hace `(focus PREGUNTAS ABSTRACCION ASOCIACION FILTRADO PUNTUACION MONTAJE SALIDA)`. Esto apila los módulos y CLIPS ejecuta cada uno hasta que su agenda queda vacía. Después pasa al siguiente. Es la cadena de la clasificación heurística:

```
PREGUNTAS → ABSTRACCION → ASOCIACION → FILTRADO → PUNTUACION → MONTAJE → SALIDA
```

### Las fases, siguiendo el caso 1

**1. PREGUNTAS**: crea la instancia `[persona]` y un `Padecimiento` por enfermedad, con su gravedad.

**2. ABSTRACCION**: convierte los datos concretos en el `deftemplate perfil`. Cada atributo empieza en `desconocido` y lo rellena una regla. Las reglas que dependen de otros atributos esperan con `~desconocido`.
- 70 años → `franja_edad joven`
- 78 / 1,60² = 30,5 → `imc obesidad`
- Borg 5 → `tolerancia_esfuerzo media`
- sedentario (0) + media (1) + 2 zonas (2) = 3 → `capacidad_funcional baja` (función `banda-capacidad`)
- 2 enfermedades → `riesgo_clinico medio`

**3. ASOCIACION**: pasa del perfil a la `solucion` abstracta.
- **AH1-AH3** fijan el nivel. Con capacidad baja, AH1 da *inicial*.
- Una tabla fija los parámetros de cada nivel: inicial = 3 días, 35 min, intensidad 0.
- **AH4/AH5** solo pueden *reducir* la duración (usan `min`), así el resultado no depende del orden en que se disparen. El multislot `ajustes` evita que se apliquen dos veces.
- **AH6-AH10** crean los `objetivo-prioritario` con un peso (3 alta, 2 general, 1 secundaria). AH7-8 usa la relación `beneficia_a` de la ontología: hipertensión y diabetes dan *resistencia* con peso 3. AH10 tiene `salience -10` porque es la regla por defecto y solo debe dispararse si ninguna otra ha dado prioridad alta.

**4. FILTRADO**: crea un `candidato` por cada ejercicio y marca como `valido no` (guardando el motivo) los que no son aptos:
- REF1: está contraindicado para alguna enfermedad de la persona.
- REF2: su intensidad supera la máxima.
- REF3: movilidad, impacto o posición incompatibles.

En el caso 1 se descartan casi todos por REF2, y el press de hombros por REF1 (hipertensión).

**5. PUNTUACION**: suma puntos a los candidatos válidos.
- REF4: + el peso de cada objetivo prioritario que trabaja el ejercicio.
- REF5: +2 por cada enfermedad de la persona para la que está indicado.
- REF6: +1 si su intensidad es la máxima permitida.

`motivos` guarda qué reglas ya han sumado. Evita sumar dos veces y luego sirve para explicar la puntuación en la salida.

**6. MONTAJE**: es la parte constructiva.
- `crear-programa` crea el `Programa` y un `dia-pendiente` por cada día (3 días → lunes, miércoles y viernes).
- `iniciar-sesion` crea la `Sesion` del primer día pendiente y un hecho `montaje` que guarda el estado: fase, minutos acumulados y ejercicios usados.
- `REF7-9-anadir-ejercicio` elige **el mejor candidato que cabe** en la fase. Lo hace sin bucles: el `(not (and ... (mejor-que ...)))` exige que no exista otro candidato mejor. Para que haya variedad entre sesiones, la puntuación efectiva es `puntuacion − 2·veces_usado`.
- `avanzar-fase` pasa de calentamiento (≈15 %) a principal (hasta ≈85 %) y a estiramiento.
- `REF10-cerrar-sesion` cierra la sesión, guarda su duración total y retira el `montaje`. Así `iniciar-sesion` puede empezar el día siguiente.

**7. SALIDA**: imprime el perfil, la solución, los ejercicios descartados y las sesiones en orden de día. Cada ejercicio lleva su justificación, por ejemplo `[puntuacion 8: REF4_obj_resistencia REF5_hipertension ...]`. Si una sesión se desvía más de ±5 min o le falta alguna fase, imprime un AVISO.

### Encaje con la rúbrica

- **Ontología**: las clases son objetos COOL. **Conclusiones intermedias**: son `deftemplate`.
- No hay variables globales.
- El control se hace con módulos y `focus`. Solo hay un `salience`, en AH10, y está justificado.
- Las funciones (`deffunction`) solo calculan valores o hacen entrada/salida. Las decisiones las toman las reglas.
