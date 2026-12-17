PRÁCTICA 2 DE IA: SISTEMA BASADO EN EL CONOCIMIENTO
Programas de ejercicio para personas mayores (65 años o más)
=====================================================================

El sistema pregunta los datos de una persona mayor y genera un programa
semanal de ejercicio (de 3 a 7 sesiones de 30 a 90 minutos). Si los datos
lo desaconsejan, la deriva al médico.


1. CONTENIDO
------------

  clips/
    run.clp           Carga los ficheros en orden y ejecuta el sistema.
    main.clp          Módulo MAIN y deftemplate de los hechos intermedios.
    ontologia.clp     Clases de la ontología (defclass).
    instancias.clp    Instancias: enfermedades, objetivos y catálogo de
                      ejercicios (definstances).
    reglas.clp        Funciones y módulos de reglas: PREGUNTAS, ABSTRACCION,
                      ASOCIACION, FILTRADO, PUNTUACION, MONTAJE y SALIDA.

  ontologia/
    ontologia_practica2.rdf   Ontología de Protégé (OWL, formato RDF/XML).

  pruebas/
    casoN.txt         Respuestas de entrada de cada juego de prueba, una por
                      línea.
    salidaN.txt       Salida original de CLIPS para cada caso.
    ejecutar.sh       Ejecuta todos los casos y regenera las salidas.


2. REQUISITOS
-------------

CLIPS 6.30 o posterior: en Linux, el ejecutable "clips"
(sudo apt install clips); en Windows o Mac, CLIPSIDE. Las salidas de
pruebas/ se generaron con CLIPS 6.30.

Para ver la ontología hace falta Protégé 5 (File > Open >
ontologia/ontologia_practica2.rdf).


3. EJECUCIÓN INTERACTIVA
------------------------

Hay que lanzar CLIPS desde la carpeta clips/, porque run.clp carga el resto
de ficheros con rutas relativas:

    cd clips
    clips
    CLIPS> (batch "run.clp")

En CLIPSIDE, primero hay que cambiar a la carpeta clips/ (menú de directorio,
o (chdir "ruta/a/clips") en la versión 6.4) y después ejecutar
(batch "run.clp").

Si aparece "Function batch was unable to open file run.clp", es que CLIPS se
ha abierto en otra carpeta: salid con (exit), id a clips/ y volved a abrirlo.

El sistema pide, por este orden:
  - edad (65-120), altura en cm y peso en kg;
  - nivel de actividad actual: sedentario, moderado o activo;
  - esfuerzo que nota al caminar 10 minutos (escala de Borg, de 6 a 20);
  - número de caídas en los últimos 12 meses;
  - si puede mover los brazos y si puede ponerse de pie (si / no);
  - si ha tenido dolor en el pecho, mareos o pérdidas de conocimiento al
    hacer esfuerzo (si / no);
  - material disponible: se escribe el número de cada opción, de una en una,
    y 0 para terminar;
  - enfermedades: igual que el material. Para cada una se pregunta la
    gravedad (0 controlada, 1 leve, 2 moderada, 3 grave o no controlada).

Al final se imprime el perfil deducido, el programa semanal (cada sesión con
calentamiento, parte principal y estiramientos, y cada ejercicio con su
duración, series y repeticiones) y la justificación de cada decisión. Si
procede, se imprime la derivación al médico con sus motivos.

Para volver a ejecutarlo en la misma sesión de CLIPS, basta con repetir
(batch "run.clp"), que empieza con (clear).


4. EJECUCIÓN DE LOS JUEGOS DE PRUEBA
------------------------------------

Un caso concreto (las respuestas se leen del fichero), desde clips/:

    cd clips
    cat run.clp ../pruebas/caso1.txt | clips

Todos los casos a la vez (sobrescribe las salidaN.txt), desde la carpeta
principal:

    sh pruebas/ejecutar.sh

En Windows se puede abrir casoN.txt e ir escribiendo sus respuestas en la
ejecución interactiva. La última línea, (exit), cierra CLIPS.

Casos incluidos (detalle y valoración en el informe, sección de pruebas):

  caso1   Mujer de 70, obesidad, hipertensión y diabetes leves, sedentaria
  caso2   Mujer de 82, osteoporosis moderada, 1 caída
  caso3   Hombre de 67, activo y sano, con pesas y bicicleta
  caso4   Mujer de 88 que no se pone de pie, hipertensión
  caso5   Hombre de 76, cardiopatía y artrosis, activo, con piscina
  caso6   Mujer de 68, obesidad, diabetes y colesterol
  caso7   Mujer de 80, osteoporosis grave, lumbalgia, 2 caídas
  caso8   Hombre de 79, cardiopatía grave, síntomas, Borg 18 (derivación)
  caso8a-c  Variantes del caso 8 con un solo motivo de derivación cada una
