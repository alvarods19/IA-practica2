;;; ===========================================================================
;;; reglas.clp - Funciones y modulos del sistema  [v2]
;;;
;;; Metodo: clasificacion heuristica + montaje constructivo de sesiones
;;;   PREGUNTAS    -> datos concretos de la persona (instancia de Persona)
;;;   ABSTRACCION  -> perfil abstracto (deftemplate perfil)
;;;   ASOCIACION   -> solucion abstracta (solucion, objetivo-prioritario,
;;;                   bloque-principal); decide si hay programa o se deriva
;;;   FILTRADO     -> REF1-REF3, REF11, REF15: descarta ejercicios no aptos
;;;   PUNTUACION   -> REF4-REF6, REF12: puntua los candidatos
;;;   MONTAJE      -> REF7-REF10, REF13, REF14: construye Programa, Sesion y
;;;                   EjercicioPrescrito
;;;   SALIDA       -> imprime el programa (o la derivacion) y su justificacion
;;;
;;; Codigos: AHn = asociacion heuristica, REFn = refinamiento. Entre
;;; parentesis, la heuristica de la entrevista con el experto (Hn) de la que
;;; sale cada regla (ver experto/).
;;; ===========================================================================

;;; ===========================================================================
;;; FUNCIONES (en MAIN, visibles desde todos los modulos)
;;; ===========================================================================

;;; --- Entrada --------------------------------------------------------------

(deffunction MAIN::leer ()
   (bind ?r (read))
   (if (eq ?r EOF) then
      (printout t crlf "Fin de la entrada." crlf)
      (exit))
   ?r)

(deffunction MAIN::pregunta-numerica (?texto ?min ?max)
   (printout t ?texto " [" ?min "-" ?max "]: ")
   (bind ?r (leer))
   (while (or (not (numberp ?r)) (< ?r ?min) (> ?r ?max)) do
      (printout t "   Valor no valido. " ?texto " [" ?min "-" ?max "]: ")
      (bind ?r (leer)))
   ?r)

(deffunction MAIN::pregunta-opciones (?texto $?opciones)
   (printout t ?texto " (" (implode$ ?opciones) "): ")
   (bind ?r (leer))
   (while (not (member$ ?r ?opciones)) do
      (printout t "   Respuesta no valida. " ?texto " (" (implode$ ?opciones) "): ")
      (bind ?r (leer)))
   ?r)

(deffunction MAIN::pregunta-si-no (?texto)
   (eq (pregunta-opciones ?texto si no) si))

;;; Muestra una lista numerada y devuelve las opciones elegidas (0 para terminar)
(deffunction MAIN::pregunta-lista (?texto $?opciones)
   (printout t crlf "--- " ?texto " ---" crlf)
   (loop-for-count (?i 1 (length$ ?opciones)) do
      (printout t "  " ?i ". " (nth$ ?i ?opciones) crlf))
   (printout t "Escriba el numero de cada uno que tenga, de uno en uno, y 0 para terminar." crlf)
   (bind ?elegidas (create$))
   (bind ?n (integer (pregunta-numerica "Opcion" 0 (length$ ?opciones))))
   (while (<> ?n 0) do
      (if (not (member$ (nth$ ?n ?opciones) ?elegidas)) then
         (bind ?elegidas (create$ ?elegidas (nth$ ?n ?opciones))))
      (bind ?n (integer (pregunta-numerica "Opcion" 0 (length$ ?opciones)))))
   ?elegidas)

;;; Muestra las enfermedades de la ontologia, pregunta cuales tiene la persona
;;; y su gravedad, y crea una instancia de Padecimiento por cada una.
(deffunction MAIN::pregunta-enfermedades (?persona)
   (bind ?enfs (find-all-instances ((?e Enfermedad)) TRUE))
   (printout t crlf "--- Enfermedades ---" crlf)
   (loop-for-count (?i 1 (length$ ?enfs)) do
      (printout t "  " ?i ". " (send (nth$ ?i ?enfs) get-nombre) crlf))
   (printout t "Escriba el numero de cada enfermedad que tenga, de una en una, y 0 para terminar." crlf)
   (bind ?elegidas (create$))
   (bind ?n (integer (pregunta-numerica "Enfermedad" 0 (length$ ?enfs))))
   (while (<> ?n 0) do
      (bind ?e (instance-name (nth$ ?n ?enfs)))
      (if (not (member$ ?e ?elegidas)) then
         (bind ?elegidas (create$ ?elegidas ?e))
         (bind ?g (integer (pregunta-numerica
            (str-cat "   Gravedad de " (send ?e get-nombre)
                     " (0 controlada, 1 leve, 2 moderada, 3 grave o no controlada)") 0 3)))
         (bind ?p (make-instance of Padecimiento (enfermedad ?e) (gravedad ?g)))
         (slot-insert$ ?persona padece (+ 1 (length$ (send ?persona get-padece))) ?p))
      (bind ?n (integer (pregunta-numerica "Enfermedad" 0 (length$ ?enfs))))))

;;; --- Abstraccion ----------------------------------------------------------

(deffunction MAIN::calcula-imc (?peso_kg ?altura_cm)
   (bind ?m (/ ?altura_cm 100.0))
   (/ ?peso_kg (* ?m ?m)))

;;; Gravedad maxima de las enfermedades de la persona (-1 si no tiene)
(deffunction MAIN::max-gravedad ()
   (bind ?max -1)
   (do-for-all-instances ((?p Padecimiento)) TRUE
      (bind ?max (max ?max ?p:gravedad)))
   ?max)

;;; Gravedad maxima de las enfermedades de un grupo patologico, p. ej. osteoarticular (-1 si ninguna)
(deffunction MAIN::max-gravedad-grupo (?grupo)
   (bind ?max -1)
   (do-for-all-instances ((?p Padecimiento))
      (eq (send ?p:enfermedad get-grupo_patologico) ?grupo)
      (bind ?max (max ?max ?p:gravedad)))
   ?max)

(deffunction MAIN::num-padecimientos ()
   (length$ (find-all-instances ((?p Padecimiento)) TRUE)))

;;; capacidad_funcional: suma de forma (0-2), tolerancia (0-2) y zonas moviles (0-2).
;;; Una persona sedentaria no pasa de 'baja' (H24: sedentario -> fase inicial).
(deffunction MAIN::banda-capacidad (?forma ?tolerancia $?zonas)
   (bind ?pts (+ (switch ?forma (case sedentario then 0) (case moderado then 1) (default 2))
                 (switch ?tolerancia (case media then 1) (case alta then 2) (default 0))
                 (length$ ?zonas)))
   (if (<= ?pts 1) then muy_baja
    else (if (or (<= ?pts 3) (eq ?forma sedentario)) then baja
    else (if (<= ?pts 5) then media
    else alta))))

;;; perfil_fragilidad: criterios cumplidos de 4 (inspirado en Fried, H13)
(deffunction MAIN::banda-fragilidad (?franja ?imc ?forma ?riesgo)
   (bind ?n (+ (if (eq ?franja muy_avanzada) then 1 else 0)
               (if (eq ?imc delgado) then 1 else 0)
               (if (eq ?forma sedentario) then 1 else 0)
               (if (eq ?riesgo alto) then 1 else 0)))
   (if (= ?n 0) then no_fragil
    else (if (<= ?n 2) then pre_fragil
    else fragil)))

;;; --- Asociacion -----------------------------------------------------------

;;; Maximo de dias con sesion a la semana (H37, H38)
(deffunction MAIN::dias-maximos (?nivel ?franja ?fragilidad)
   (if (eq ?franja muy_avanzada) then 4
    else (if (or (eq ?nivel inicial) (eq ?fragilidad fragil)) then 5
    else 7)))

;;; Dias ligeros que piden el perfil metabolico (H37): +1 por enfermedad
;;; metabolica, +1 por obesidad
(deffunction MAIN::ligeros-metabolicos (?grupos ?imc)
   (+ (if (member$ metabolico ?grupos) then 1 else 0)
      (if (eq ?imc obesidad) then 1 else 0)))

;;; Intensidad maxima de los ejercicios segun el techo de Borg (H28)
(deffunction MAIN::intensidad-de-borg (?borg_max)
   (if (<= ?borg_max 12) then 0
    else (if (= ?borg_max 13) then 1 else 2)))

;;; Semanas hasta la revision del programa (H26, H60)
(deffunction MAIN::semanas-revision (?nivel ?franja ?fragilidad)
   (if (neq ?nivel inicial) then 12
    else (if (or (eq ?franja muy_avanzada) (eq ?fragilidad fragil)) then 8
    else (if (eq ?franja avanzada) then 6 else 4))))

;;; Porcentaje de la parte principal para cada objetivo (H43).
;;; general: 65-74 sin fragilidad ni riesgo; autonomia: el resto (H34)
(deffunction MAIN::porcentaje-bloque (?reparto ?objetivo)
   (switch ?objetivo
      (case "equilibrio" then (if (eq ?reparto general) then 15 else 30))
      (case "fortalecimiento_muscular" then (if (eq ?reparto general) then 25 else 40))
      (default (if (eq ?reparto general) then 60 else 30))))

;;; Anade un objetivo prioritario o sube su peso si ya estaba.
(deffunction MAIN::priorizar (?objetivo ?peso ?motivo)
   (bind ?f (find-fact ((?o objetivo-prioritario)) (eq ?o:objetivo ?objetivo)))
   (if (= (length$ ?f) 0)
      then (assert (objetivo-prioritario (objetivo ?objetivo) (peso ?peso) (motivos ?motivo)))
      else (bind ?f (nth$ 1 ?f))
           (modify ?f (peso (max ?peso (fact-slot-value ?f peso)))
                      (motivos (fact-slot-value ?f motivos) ?motivo))))

;;; --- Montaje --------------------------------------------------------------

;;; Dias de las sesiones completas: dias alternos siempre que se pueda (H44, H45)
(deffunction MAIN::dias-de-la-semana (?n)
   (switch ?n
      (case 3 then (create$ 0 2 4))
      (case 4 then (create$ 0 1 3 5))
      (case 5 then (create$ 0 1 2 4 5))
      (case 6 then (create$ 0 1 2 3 4 5))
      (default (create$ 0 1 2 3 4 5 6))))

;;; Dias ligeros: los primeros libres en este orden de preferencia (H45:
;;; primero el sabado, despues los dias entre sesiones completas)
(deffunction MAIN::dias-ligeros (?completos ?n)
   (bind ?res (create$))
   (progn$ (?d (create$ 5 1 3 6 2 0 4))
      (if (and (< (length$ ?res) ?n) (not (member$ ?d ?completos))) then
         (bind ?res (create$ ?res ?d))))
   ?res)

(deffunction MAIN::nombre-dia (?d)
   (nth$ (+ ?d 1) (create$ Lunes Martes Miercoles Jueves Viernes Sabado Domingo)))

;;; Minutos acumulados de la sesion que hay que alcanzar al final de cada fase:
;;; calentamiento ~15% (min. 5), principal hasta el 85% (dejando 5 para estirar)
(deffunction MAIN::limite-fase (?fase ?duracion)
   (switch ?fase
      (case calentamiento then (max 5 (round (* 0.15 ?duracion))))
      (case principal then (min (round (* 0.85 ?duracion)) (- ?duracion 5)))
      (default ?duracion)))

;;; Limite del siguiente bloque de la parte principal: el del bloque anterior
;;; mas su porcentaje de los minutos de la parte principal (H43). Se calcula
;;; sobre limites, no sobre minutos reales, para que los excesos no se acumulen.
(deffunction MAIN::limite-bloque (?limite_anterior ?duracion ?porcentaje)
   (+ ?limite_anterior
      (round (* (- (limite-fase principal ?duracion) (limite-fase calentamiento ?duracion))
                (/ ?porcentaje 100.0)))))

(deffunction MAIN::series-por-nivel (?nivel ?repeticiones)
   (if (= ?repeticiones 0) then 0
    else (switch ?nivel (case inicial then 1) (case mejora then 2) (default 3))))

;;; Minutos con los que entra un ejercicio. Los ejercicios por tiempo se
;;; acortan a lo que queda del bloque, con un minimo de 5 (H6, H40: el
;;; aerobico se puede fraccionar en bloques de 5 min). Las actividades y los
;;; ejercicios por repeticiones mantienen su duracion.
(deffunction MAIN::duracion-efectiva (?e ?total ?limite)
   (bind ?base (send ?e get-duracion_base))
   (if (or (> (send ?e get-repeticiones_base) 0) (eq (class ?e) Actividad) (<= ?base 5))
      then ?base
      else (max 5 (min ?base (- ?limite ?total)))))

;;; Un ejercicio cabe si la fase aun no ha llegado a su limite (o esta vacia)
;;; y no se pasa del limite en mas de 3 min (asi la sesion queda dentro del
;;; margen de +-5 min de REF10).
(deffunction MAIN::cabe (?n_fase ?total ?limite ?duracion)
   (and (or (= ?n_fase 0) (< ?total ?limite))
        (<= (+ ?total ?duracion) (+ ?limite 3))))

;;; REF13: en un dia ligero solo hay ejercicios de intensidad 0, y la parte
;;; principal es una actividad (paseo, aquagym, gimnasia en grupo...) (H38)
(deffunction MAIN::admisible-ligera (?e ?fase)
   (and (= (send ?e get-intensidad) 0)
        (or (neq ?fase principal) (eq (class ?e) Actividad))))

;;; Si un candidato se puede anadir ahora a la sesion en curso:
;;; es de la fase, no esta ya en la sesion, trabaja el objetivo del bloque,
;;; vale para el tipo de sesion y cabe en el tiempo.
(deffunction MAIN::elegible (?e ?usados ?tipo ?fase ?bloque ?n_fase ?total ?limite)
   (and (member$ ?fase (send ?e get-fases_posibles))
        (not (member$ ?e ?usados))
        (or (eq ?bloque nil) (member$ ?bloque (send ?e get-trabaja_objetivo)))
        (or (eq ?tipo completa) (admisible-ligera ?e ?fase))
        (cabe ?n_fase ?total ?limite (duracion-efectiva ?e ?total ?limite))))

;;; Criterio de REF7: elegir el mejor candidato.
;;; Puntuacion efectiva = puntuacion - k * veces_usado. k depende de la
;;; variedad (H46): baja -> 1 (solo rota entre ejercicios casi igual de
;;; buenos), alta -> 3 (rota mucho).
;;; Empates: el menos usado y, al final, el nombre (para que sea determinista).
(deffunction MAIN::mejor-que (?variedad ?v1 ?p1 ?e1 ?v2 ?p2 ?e2)
   (bind ?k (if (eq ?variedad alta) then 3 else 1))
   (bind ?ef1 (- ?p1 (* ?k ?v1)))
   (bind ?ef2 (- ?p2 (* ?k ?v2)))
   (or (> ?ef1 ?ef2)
       (and (= ?ef1 ?ef2) (< ?v1 ?v2))
       (and (= ?ef1 ?ef2) (= ?v1 ?v2) (< (str-compare (str-cat ?e1) (str-cat ?e2)) 0))))

;;; --- Salida ---------------------------------------------------------------

(deffunction MAIN::imprimir-ejercicio (?pe)
   (bind ?e (send ?pe get-ejercicio))
   (printout t "    - " (send ?e get-nombre) " (" (send ?pe get-duracion) " min")
   (if (> (send ?pe get-series) 0) then
      (printout t ", " (send ?pe get-series) " x " (send ?pe get-repeticiones) " rep"))
   (if (eq (class ?e) Actividad) then
      (printout t ", actividad")
      (if (eq (send ?e get-en_grupo) si) then (printout t " en grupo")))
   (printout t ")" crlf "        " (send ?e get-descripcion) crlf)
   (bind ?c (find-fact ((?c candidato)) (eq ?c:ejercicio ?e)))
   (if (> (length$ ?c) 0) then
      (bind ?c (nth$ 1 ?c))
      (bind ?m (fact-slot-value ?c motivos))
      (if (> (length$ ?m) 0)
         then (printout t "        [puntuacion " (fact-slot-value ?c puntuacion) ": " (implode$ ?m) "]" crlf)
         else (printout t "        [puntuacion 0: sin bonificacion, completa el bloque]" crlf))))

(deffunction MAIN::fases-presentes (?ejercicios)
   (bind ?fases (create$))
   (progn$ (?pe ?ejercicios)
      (bind ?f (send ?pe get-fase))
      (if (not (member$ ?f ?fases)) then (bind ?fases (create$ ?fases ?f))))
   ?fases)


;;; ===========================================================================
;;; MODULO PREGUNTAS: obtiene los datos concretos de la persona
;;; Solo se pregunta lo que alguna regla usa.
;;; ===========================================================================
(defmodule PREGUNTAS (import MAIN ?ALL) (export ?ALL))

(defrule PREGUNTAS::datos-persona
   "Crea la instancia de Persona con sus datos basicos"
   (not (object (is-a Persona)))
   =>
   (printout t "--- Datos personales ---" crlf)
   (bind ?edad (integer (pregunta-numerica "Edad (anos)" 65 120)))
   (bind ?altura (integer (pregunta-numerica "Altura (cm)" 100 220)))
   (bind ?peso (float (pregunta-numerica "Peso (kg)" 30 250)))
   (printout t crlf "--- Forma fisica ---" crlf)
   (bind ?forma (pregunta-opciones "Nivel de actividad fisica actual" sedentario moderado activo))
   (bind ?borg (integer (pregunta-numerica
      "Esfuerzo que nota al caminar 10 min a paso normal (Borg: 6 ninguno, 20 maximo)" 6 20)))
   (printout t crlf "--- Caidas y movilidad ---" crlf)
   (bind ?caidas (integer (pregunta-numerica "Caidas en los ultimos 12 meses" 0 50)))
   (bind ?zonas (create$))
   (if (pregunta-si-no "Puede mover los brazos con normalidad?") then
      (bind ?zonas (create$ ?zonas tren_superior)))
   (if (pregunta-si-no "Puede ponerse de pie y dar unos pasos, aunque sea con ayuda?") then
      (bind ?zonas (create$ ?zonas tren_inferior)))
   (printout t crlf "--- Seguridad ---" crlf)
   (bind ?alarma (pregunta-opciones
      "Ha tenido dolor en el pecho, mareos o perdidas de conocimiento al hacer esfuerzo?" si no))
   (bind ?material (pregunta-lista "Material e instalaciones que tiene (ademas de una silla)"
      pesas banda_elastica bicicleta_estatica piscina))
   (make-instance [persona] of Persona
      (edad ?edad) (altura_cm ?altura) (peso_kg ?peso)
      (nivel_de_forma ?forma) (nivel_borg ?borg)
      (num_caidas ?caidas) (zonas_moviles ?zonas)
      (sintomas_alarma ?alarma) (material_disponible ?material)))

(defrule PREGUNTAS::enfermedades
   "Pregunta las enfermedades y su gravedad (crea los Padecimiento)"
   (object (is-a Persona) (name ?p))
   (not (pregunta-hecha (tema enfermedades)))
   =>
   (pregunta-enfermedades ?p)
   (assert (pregunta-hecha (tema enfermedades))))


;;; ===========================================================================
;;; MODULO ABSTRACCION: datos concretos -> perfil abstracto
;;; Cada regla rellena un atributo que sigue 'desconocido'. Las que dependen
;;; de otros atributos abstractos esperan a que esten calculados (~desconocido).
;;; ===========================================================================
(defmodule ABSTRACCION (import MAIN ?ALL) (export ?ALL))

(defrule ABSTRACCION::crear-perfil
   (not (perfil))
   =>
   (assert (perfil)))

;;; --- franja_edad (edad): tramos del experto 65-74 / 75-84 / 85+ ---------
(defrule ABSTRACCION::franja-edad-joven
   (object (is-a Persona) (edad ?e&:(< ?e 75)))
   ?p <- (perfil (franja_edad desconocido))
   =>
   (modify ?p (franja_edad joven)))

(defrule ABSTRACCION::franja-edad-avanzada
   (object (is-a Persona) (edad ?e&:(>= ?e 75)&:(< ?e 85)))
   ?p <- (perfil (franja_edad desconocido))
   =>
   (modify ?p (franja_edad avanzada)))

(defrule ABSTRACCION::franja-edad-muy-avanzada
   (object (is-a Persona) (edad ?e&:(>= ?e 85)))
   ?p <- (perfil (franja_edad desconocido))
   =>
   (modify ?p (franja_edad muy_avanzada)))

;;; --- tolerancia_esfuerzo (nivel_borg, escala 6-20) ------------------------
;;; Cuanto mas le cuesta un esfuerzo estandar (caminar 10 min), menos tolera.
;;; Borg 18 o mas caminando a paso normal = capacidad por debajo de 3 METs (H11).
(defrule ABSTRACCION::tolerancia-esfuerzo-muy-baja
   (object (is-a Persona) (nivel_borg ?b&:(>= ?b 18)))
   ?p <- (perfil (tolerancia_esfuerzo desconocido))
   =>
   (modify ?p (tolerancia_esfuerzo muy_baja)))

(defrule ABSTRACCION::tolerancia-esfuerzo-baja
   (object (is-a Persona) (nivel_borg ?b&:(>= ?b 15)&:(<= ?b 17)))
   ?p <- (perfil (tolerancia_esfuerzo desconocido))
   =>
   (modify ?p (tolerancia_esfuerzo baja)))

(defrule ABSTRACCION::tolerancia-esfuerzo-media
   (object (is-a Persona) (nivel_borg ?b&:(>= ?b 12)&:(<= ?b 14)))
   ?p <- (perfil (tolerancia_esfuerzo desconocido))
   =>
   (modify ?p (tolerancia_esfuerzo media)))

(defrule ABSTRACCION::tolerancia-esfuerzo-alta
   (object (is-a Persona) (nivel_borg ?b&:(<= ?b 11)))
   ?p <- (perfil (tolerancia_esfuerzo desconocido))
   =>
   (modify ?p (tolerancia_esfuerzo alta)))

;;; --- imc (peso, altura) ---------------------------------------------------
(defrule ABSTRACCION::imc-delgado
   (object (is-a Persona) (peso_kg ?w) (altura_cm ?h))
   (test (< (calcula-imc ?w ?h) 18.5))
   ?p <- (perfil (imc desconocido))
   =>
   (modify ?p (imc delgado)))

(defrule ABSTRACCION::imc-saludable
   (object (is-a Persona) (peso_kg ?w) (altura_cm ?h))
   (test (and (>= (calcula-imc ?w ?h) 18.5) (< (calcula-imc ?w ?h) 25)))
   ?p <- (perfil (imc desconocido))
   =>
   (modify ?p (imc saludable)))

(defrule ABSTRACCION::imc-sobrepeso
   (object (is-a Persona) (peso_kg ?w) (altura_cm ?h))
   (test (and (>= (calcula-imc ?w ?h) 25) (< (calcula-imc ?w ?h) 30)))
   ?p <- (perfil (imc desconocido))
   =>
   (modify ?p (imc sobrepeso)))

(defrule ABSTRACCION::imc-obesidad
   (object (is-a Persona) (peso_kg ?w) (altura_cm ?h))
   (test (>= (calcula-imc ?w ?h) 30))
   ?p <- (perfil (imc desconocido))
   =>
   (modify ?p (imc obesidad)))

;;; --- riesgo_caidas (num_caidas, franja_edad, movilidad): H15, H16 -------
(defrule ABSTRACCION::riesgo-caidas-alto
   "2 o mas caidas, o 1 caida con edad muy avanzada (2 criterios moderados)"
   (object (is-a Persona) (num_caidas ?c))
   ?p <- (perfil (franja_edad ?f&~desconocido) (riesgo_caidas desconocido))
   (test (or (>= ?c 2) (and (= ?c 1) (eq ?f muy_avanzada))))
   =>
   (modify ?p (riesgo_caidas alto)))

(defrule ABSTRACCION::riesgo-caidas-medio
   "1 caida, o 85 anos o mas, o no puede usar las piernas (y no es alto)"
   (object (is-a Persona) (num_caidas ?c) (zonas_moviles $?z))
   ?p <- (perfil (franja_edad ?f&~desconocido) (riesgo_caidas desconocido))
   (test (not (or (>= ?c 2) (and (= ?c 1) (eq ?f muy_avanzada)))))
   (test (or (= ?c 1) (eq ?f muy_avanzada) (not (member$ tren_inferior ?z))))
   =>
   (modify ?p (riesgo_caidas medio)))

(defrule ABSTRACCION::riesgo-caidas-bajo
   (object (is-a Persona) (num_caidas 0) (zonas_moviles $? tren_inferior $?))
   ?p <- (perfil (franja_edad ?f&~desconocido&~muy_avanzada) (riesgo_caidas desconocido))
   =>
   (modify ?p (riesgo_caidas bajo)))

;;; --- capacidad_funcional (nivel_de_forma, movilidad, tolerancia_esfuerzo) -
(defrule ABSTRACCION::capacidad-funcional
   (object (is-a Persona) (nivel_de_forma ?fo) (zonas_moviles $?z))
   ?p <- (perfil (tolerancia_esfuerzo ?t&~desconocido) (capacidad_funcional desconocido))
   =>
   (modify ?p (capacidad_funcional (banda-capacidad ?fo ?t ?z))))

;;; --- riesgo_clinico (padece, gravedad) ------------------------------------
(defrule ABSTRACCION::riesgo-clinico-alto
   "Alguna enfermedad grave o 3 o mas enfermedades"
   ?p <- (perfil (riesgo_clinico desconocido))
   (test (or (= (max-gravedad) 3) (>= (num-padecimientos) 3)))
   =>
   (modify ?p (riesgo_clinico alto)))

(defrule ABSTRACCION::riesgo-clinico-medio
   "Alguna enfermedad moderada o 2 enfermedades"
   ?p <- (perfil (riesgo_clinico desconocido))
   (test (and (< (max-gravedad) 3) (< (num-padecimientos) 3)))
   (test (or (= (max-gravedad) 2) (= (num-padecimientos) 2)))
   =>
   (modify ?p (riesgo_clinico medio)))

(defrule ABSTRACCION::riesgo-clinico-bajo
   ?p <- (perfil (riesgo_clinico desconocido))
   (test (and (<= (max-gravedad) 1) (<= (num-padecimientos) 1)))
   =>
   (modify ?p (riesgo_clinico bajo)))

;;; --- grupos_patologicos (padece): grupo_patologico de cada Enfermedad -----
(defrule ABSTRACCION::grupo-patologico
   "Anade al perfil el grupo patologico de cada enfermedad que padece"
   (object (is-a Padecimiento) (enfermedad ?e))
   (object (is-a Enfermedad) (name ?e) (grupo_patologico ?gr))
   ?p <- (perfil (grupos_patologicos $?g&:(not (member$ ?gr ?g))))
   =>
   (modify ?p (grupos_patologicos ?g ?gr)))

;;; --- tolerancia_impacto (padece osteoarticular, imc, franja_edad) ---------
(defrule ABSTRACCION::tolerancia-impacto-nula
   "Problema osteoarticular moderado o grave, o edad muy avanzada"
   ?p <- (perfil (franja_edad ?f&~desconocido) (imc ~desconocido) (tolerancia_impacto desconocido))
   (test (or (>= (max-gravedad-grupo osteoarticular) 2) (eq ?f muy_avanzada)))
   =>
   (modify ?p (tolerancia_impacto nula)))

(defrule ABSTRACCION::tolerancia-impacto-baja
   "Algun problema osteoarticular, sobrepeso/obesidad o edad avanzada"
   ?p <- (perfil (franja_edad ?f&~desconocido) (imc ?i&~desconocido) (tolerancia_impacto desconocido))
   (test (not (or (>= (max-gravedad-grupo osteoarticular) 2) (eq ?f muy_avanzada))))
   (test (or (>= (max-gravedad-grupo osteoarticular) 0)
             (member$ ?i (create$ sobrepeso obesidad))
             (eq ?f avanzada)))
   =>
   (modify ?p (tolerancia_impacto baja)))

(defrule ABSTRACCION::tolerancia-impacto-normal
   ?p <- (perfil (franja_edad joven) (imc delgado|saludable) (tolerancia_impacto desconocido))
   (test (< (max-gravedad-grupo osteoarticular) 0))
   =>
   (modify ?p (tolerancia_impacto normal)))

;;; --- perfil_fragilidad (franja_edad, imc, nivel_de_forma, riesgo_caidas) ---
(defrule ABSTRACCION::perfil-fragilidad
   (object (is-a Persona) (nivel_de_forma ?fo))
   ?p <- (perfil (franja_edad ?f&~desconocido) (imc ?i&~desconocido)
                 (riesgo_caidas ?r&~desconocido) (perfil_fragilidad desconocido))
   =>
   (modify ?p (perfil_fragilidad (banda-fragilidad ?f ?i ?fo ?r))))

;;; --- estabilidad (movilidad, riesgo_caidas) -------------------------------
;;; Describe si la persona se sostiene de pie con seguridad (D2).
(defrule ABSTRACCION::estabilidad-no-se-sostiene
   "No puede ponerse de pie"
   (object (is-a Persona) (zonas_moviles $?z&:(not (member$ tren_inferior ?z))))
   ?p <- (perfil (estabilidad desconocido))
   =>
   (modify ?p (estabilidad no_se_sostiene)))

(defrule ABSTRACCION::estabilidad-inestable
   "Se pone de pie, pero con riesgo de caidas medio o alto (H17)"
   (object (is-a Persona) (zonas_moviles $? tren_inferior $?))
   ?p <- (perfil (riesgo_caidas alto|medio) (estabilidad desconocido))
   =>
   (modify ?p (estabilidad inestable)))

(defrule ABSTRACCION::estabilidad-estable
   (object (is-a Persona) (zonas_moviles $? tren_inferior $?))
   ?p <- (perfil (riesgo_caidas bajo) (estabilidad desconocido))
   =>
   (modify ?p (estabilidad estable)))


;;; ===========================================================================
;;; MODULO ASOCIACION: perfil abstracto -> solucion abstracta
;;; ===========================================================================
(defmodule ASOCIACION (import MAIN ?ALL) (export ?ALL))

(defrule ASOCIACION::crear-solucion
   (not (solucion))
   =>
   (assert (solucion)))

;;; --- 0) Seguridad: programa o derivar al medico --------------------------
;;; Las tres reglas de derivacion pueden dispararse a la vez: se guardan todos
;;; los motivos. AH0-programa solo se cumple si no hay ninguno, asi que el
;;; resultado no depende del orden.
(defrule ASOCIACION::AH0-sintomas-alarma
   "H1: dolor en el pecho, mareo o perdida de conocimiento con el esfuerzo -> derivar"
   (object (is-a Persona) (sintomas_alarma si))
   ?s <- (solucion (opcion desconocido|derivar) (motivos_derivacion $?m))
   (test (not (member$ "H1 sintomas de alarma con el esfuerzo" ?m)))
   =>
   (modify ?s (opcion derivar) (motivos_derivacion ?m "H1 sintomas de alarma con el esfuerzo")))

(defrule ASOCIACION::AH0-enfermedad-no-controlada
   "H2: enfermedad cardiorrespiratoria o metabolica grave o no controlada -> derivar"
   (object (is-a Padecimiento) (enfermedad ?e) (gravedad 3))
   (object (is-a Enfermedad) (name ?e) (nombre ?n) (grupo_patologico cardiorrespiratorio|metabolico))
   ?s <- (solucion (opcion desconocido|derivar) (motivos_derivacion $?m))
   (test (not (member$ (str-cat "H2 enfermedad grave o no controlada: " ?n) ?m)))
   =>
   (modify ?s (opcion derivar)
              (motivos_derivacion ?m (str-cat "H2 enfermedad grave o no controlada: " ?n))))

(defrule ASOCIACION::AH0-capacidad-muy-baja
   "H11, H20: caminar 10 min le supone un esfuerzo casi maximo (< 3 METs) -> derivar"
   (perfil (tolerancia_esfuerzo muy_baja))
   ?s <- (solucion (opcion desconocido|derivar) (motivos_derivacion $?m))
   (test (not (member$ "H20 capacidad muy baja: caminar 10 min le cuesta un esfuerzo casi maximo" ?m)))
   =>
   (modify ?s (opcion derivar)
              (motivos_derivacion ?m "H20 capacidad muy baja: caminar 10 min le cuesta un esfuerzo casi maximo")))

(defrule ASOCIACION::AH0-programa
   "Ningun motivo de derivacion -> se genera un programa"
   ?s <- (solucion (opcion desconocido))
   (object (is-a Persona) (sintomas_alarma no))
   (perfil (tolerancia_esfuerzo ~muy_baja&~desconocido))
   (not (and (object (is-a Padecimiento) (enfermedad ?e) (gravedad 3))
             (object (is-a Enfermedad) (name ?e) (grupo_patologico cardiorrespiratorio|metabolico))))
   =>
   (modify ?s (opcion programa)))

;;; --- A) nivel_programa (AH1-AH3, mutuamente excluyentes; H24, H25) -------
(defrule ASOCIACION::AH1-nivel-inicial
   "Capacidad baja, riesgo clinico alto o fragil -> fase inicial"
   (perfil (capacidad_funcional ?c) (riesgo_clinico ?r) (perfil_fragilidad ?f))
   (test (or (eq ?c muy_baja) (eq ?c baja) (eq ?r alto) (eq ?f fragil)))
   ?s <- (solucion (opcion programa) (nivel desconocido))
   =>
   (modify ?s (nivel inicial)))

(defrule ASOCIACION::AH2-nivel-mejora
   (perfil (capacidad_funcional ?c) (riesgo_clinico ?r) (perfil_fragilidad ?f&~fragil))
   (test (or (and (eq ?c media) (neq ?r alto))
             (and (eq ?c alta) (eq ?r medio))))
   ?s <- (solucion (opcion programa) (nivel desconocido))
   =>
   (modify ?s (nivel mejora)))

(defrule ASOCIACION::AH3-nivel-mantenimiento
   (perfil (capacidad_funcional alta) (riesgo_clinico bajo) (perfil_fragilidad ~fragil))
   ?s <- (solucion (opcion programa) (nivel desconocido))
   =>
   (modify ?s (nivel mantenimiento)))

;;; --- B) parametros segun el nivel (H36, H29) -----------------------------
;;; Sesiones completas, minutos y rango de Borg de partida. El numero de
;;; sesiones no pasa del maximo de dias (H37, H38).
(defrule ASOCIACION::parametros-inicial
   (perfil (franja_edad ?f) (perfil_fragilidad ?fr))
   ?s <- (solucion (nivel inicial) (sesiones_completas 0))
   =>
   (modify ?s (sesiones_completas (min 3 (dias-maximos inicial ?f ?fr)))
              (duracion_sesion 40) (borg_min 10) (borg_max 12)))

(defrule ASOCIACION::parametros-mejora
   (perfil (franja_edad ?f) (perfil_fragilidad ?fr))
   ?s <- (solucion (nivel mejora) (sesiones_completas 0))
   =>
   (modify ?s (sesiones_completas (min 4 (dias-maximos mejora ?f ?fr)))
              (duracion_sesion 45) (borg_min 12) (borg_max 13)))

(defrule ASOCIACION::parametros-mantenimiento
   (perfil (franja_edad ?f) (perfil_fragilidad ?fr))
   ?s <- (solucion (nivel mantenimiento) (sesiones_completas 0))
   =>
   (modify ?s (sesiones_completas (min 5 (dias-maximos mantenimiento ?f ?fr)))
              (duracion_sesion 60) (borg_min 12) (borg_max 14)))

;;; --- AH4: ajustes de duracion e intensidad --------------------------------
;;; Solo pueden bajar los valores (min), asi el resultado no depende del orden.
(defrule ASOCIACION::AH4-edad-muy-avanzada
   "H37: con 85 anos o mas, sesiones de 45 min como maximo"
   (perfil (franja_edad muy_avanzada))
   ?s <- (solucion (sesiones_completas ~0) (duracion_sesion ?dur)
                   (ajustes $?a&:(not (member$ AH4-edad ?a))))
   =>
   (modify ?s (duracion_sesion (min ?dur 45)) (ajustes ?a AH4-edad)))

(defrule ASOCIACION::AH4-fragilidad-o-tolerancia
   "H36 (opcion adaptada), H29: fragil o tolerancia baja -> sesiones de 30 min y Borg 11-12 como maximo"
   (perfil (perfil_fragilidad ?fr) (tolerancia_esfuerzo ?t))
   (test (or (eq ?fr fragil) (eq ?t baja)))
   ?s <- (solucion (sesiones_completas ~0) (duracion_sesion ?dur) (borg_max ?b)
                   (ajustes $?a&:(not (member$ AH4-fragil ?a))))
   =>
   (modify ?s (duracion_sesion (min ?dur 30))
              (borg_max (min ?b (if (eq ?fr fragil) then 11 else 12)))
              (ajustes ?a AH4-fragil)))

;;; --- AH5: dias ligeros (H37, H38) -----------------------------------------
;;; Diabetes, colesterol u obesidad: +1 o +2 dias ligeros, sin pasar del
;;; maximo de dias. Los dias 6 y 7 solo pueden ser ligeros.
(defrule ASOCIACION::AH5-dias-ligeros
   (perfil (grupos_patologicos $?g) (imc ?imc) (franja_edad ?f) (perfil_fragilidad ?fr))
   ?s <- (solucion (nivel ?n) (sesiones_completas ?c&~0) (sesiones_ligeras ?l))
   (test (< ?l (min (ligeros-metabolicos ?g ?imc) (- (dias-maximos ?n ?f ?fr) ?c))))
   =>
   (modify ?s (sesiones_ligeras (min (ligeros-metabolicos ?g ?imc) (- (dias-maximos ?n ?f ?fr) ?c)))))

;;; --- C) objetivos prioritarios -------------------------------------------
;;; Los objetivos se buscan por su nombre, no por el nombre de la instancia.
(defrule ASOCIACION::AH6-equilibrio
   "H17: riesgo de caidas medio o alto -> equilibrio con prioridad alta"
   (perfil (riesgo_caidas alto|medio))
   (object (is-a Objetivo) (nombre "equilibrio") (name ?o))
   =>
   (priorizar ?o 3 AH6))

(defrule ASOCIACION::AH6-fuerza-piernas
   "H33: con riesgo de caidas, fuerza de piernas si la movilidad lo permite (secundaria)"
   (perfil (riesgo_caidas alto|medio))
   (object (is-a Persona) (zonas_moviles $? tren_inferior $?))
   (object (is-a Objetivo) (nombre "fortalecimiento_muscular") (name ?o))
   =>
   (priorizar ?o 1 AH6))

(defrule ASOCIACION::AH7-AH8-enfermedades
   "H33: prioridad alta a los objetivos que benefician a sus enfermedades (Objetivo.beneficia_a)"
   (object (is-a Padecimiento) (enfermedad ?e))
   (object (is-a Objetivo) (name ?o) (beneficia_a $? ?e $?))
   =>
   (priorizar ?o 3 (sym-cat AH7-8_ (instance-name-to-symbol ?e))))

(defrule ASOCIACION::AH7-sobrepeso
   "H33: sobrepeso u obesidad -> resistencia (gasto energetico)"
   (perfil (imc sobrepeso|obesidad))
   (object (is-a Objetivo) (nombre "resistencia") (name ?o))
   =>
   (priorizar ?o 3 AH7))

(defrule ASOCIACION::AH8-delgadez
   "H33: delgadez -> fuerza (masa muscular) y flexibilidad"
   (perfil (imc delgado))
   (object (is-a Objetivo) (nombre "fortalecimiento_muscular"|"flexibilidad") (name ?o))
   =>
   (priorizar ?o 3 AH8))

(defrule ASOCIACION::AH9-flexibilidad-minima
   "H58: la flexibilidad se trabaja siempre (estiramientos)"
   (object (is-a Objetivo) (nombre "flexibilidad") (name ?o))
   =>
   (priorizar ?o 1 AH9))

;;; AH10: si ninguna regla ha dado prioridad alta a nada (persona sana y sin
;;; riesgos), objetivos generales.
;;; Salience -10: es una regla por defecto y tiene que esperar a las demas.
(defrule ASOCIACION::AH10-objetivos-generales
   (declare (salience -10))
   (not (objetivo-prioritario (peso 3)))
   (object (is-a Objetivo) (nombre "resistencia"|"fortalecimiento_muscular") (name ?o))
   =>
   (priorizar ?o 2 AH10))

;;; --- D) intensidad: rango de Borg (H28, H29, H55) -------------------------
;;; Cada regla solo baja el techo, asi gana el mas bajo sea cual sea el orden.
(defrule ASOCIACION::AH11-techo-borg-edad
   "H29: con 75 anos o mas, techo de Borg 13"
   (perfil (franja_edad avanzada|muy_avanzada))
   ?s <- (solucion (borg_max ?b&:(> ?b 13)))
   =>
   (modify ?s (borg_max 13)))

(defrule ASOCIACION::AH11-techo-borg-enfermedad
   "H29, H55: si una enfermedad tiene techo de Borg propio (Enfermedad.borg_maximo), manda el mas bajo"
   (object (is-a Padecimiento) (enfermedad ?e))
   (object (is-a Enfermedad) (name ?e) (borg_maximo ?t))
   ?s <- (solucion (borg_max ?b&:(> ?b ?t)))
   =>
   (modify ?s (borg_max ?t)))

(defrule ASOCIACION::AH11-suelo-borg
   "H55: si el suelo queda por encima del techo, gana el techo"
   ?s <- (solucion (borg_min ?mn) (borg_max ?mx&:(> ?mx 0)&:(> ?mn ?mx)))
   =>
   (modify ?s (borg_min ?mx)))

(defrule ASOCIACION::AH11-intensidad
   "H28: el techo de Borg fija la intensidad maxima de los ejercicios"
   ?s <- (solucion (borg_max ?mx&:(> ?mx 0))
                   (intensidad_maxima ?i&:(<> ?i (intensidad-de-borg ?mx))))
   =>
   (modify ?s (intensidad_maxima (intensidad-de-borg ?mx))))

;;; --- E) variedad y revision ------------------------------------------------
(defrule ASOCIACION::AH12-variedad-baja
   "H46: fase inicial, 85 anos o mas, fragil o riesgo de caidas alto -> sesiones parecidas"
   (perfil (franja_edad ?f) (perfil_fragilidad ?fr) (riesgo_caidas ?r))
   ?s <- (solucion (nivel ?n&~desconocido) (variedad desconocido))
   (test (or (eq ?n inicial) (eq ?f muy_avanzada) (eq ?fr fragil) (eq ?r alto)))
   =>
   (modify ?s (variedad baja)))

(defrule ASOCIACION::AH12-variedad-alta
   (perfil (franja_edad ?f) (perfil_fragilidad ?fr) (riesgo_caidas ?r))
   ?s <- (solucion (nivel ?n&~desconocido) (variedad desconocido))
   (test (not (or (eq ?n inicial) (eq ?f muy_avanzada) (eq ?fr fragil) (eq ?r alto))))
   =>
   (modify ?s (variedad alta)))

(defrule ASOCIACION::AH13-revision
   "H26, H60: fecha de revision del programa"
   (perfil (franja_edad ?f) (perfil_fragilidad ?fr))
   ?s <- (solucion (nivel ?n&~desconocido) (semanas_revision 0))
   =>
   (modify ?s (semanas_revision (semanas-revision ?n ?f ?fr))))

;;; --- F) estructura de la parte principal (H42, H43) -----------------------
(defrule ASOCIACION::AH14-orden-general
   "H42: parte principal equilibrio -> fuerza -> resistencia"
   (solucion (opcion programa))
   (perfil (grupos_patologicos $?g&:(not (member$ cardiorrespiratorio ?g))))
   (object (is-a Objetivo) (nombre "equilibrio") (name ?oe))
   (object (is-a Objetivo) (nombre "fortalecimiento_muscular") (name ?of))
   (object (is-a Objetivo) (nombre "resistencia") (name ?or))
   (not (bloque-principal))
   =>
   (assert (bloque-principal (orden 1) (objetivo ?oe))
           (bloque-principal (orden 2) (objetivo ?of))
           (bloque-principal (orden 3) (objetivo ?or))))

(defrule ASOCIACION::AH14-orden-cardiorrespiratorio
   "H42: con enfermedad cardiorrespiratoria, el aerobico va antes que la fuerza"
   (solucion (opcion programa))
   (perfil (grupos_patologicos $? cardiorrespiratorio $?))
   (object (is-a Objetivo) (nombre "equilibrio") (name ?oe))
   (object (is-a Objetivo) (nombre "fortalecimiento_muscular") (name ?of))
   (object (is-a Objetivo) (nombre "resistencia") (name ?or))
   (not (bloque-principal))
   =>
   (assert (bloque-principal (orden 1) (objetivo ?oe))
           (bloque-principal (orden 2) (objetivo ?or))
           (bloque-principal (orden 3) (objetivo ?of))))

(defrule ASOCIACION::AH15-reparto-general
   "H43: 65-74 anos sin fragilidad ni riesgo de caidas -> 15% equilibrio, 25% fuerza, 60% resistencia"
   (perfil (franja_edad joven) (perfil_fragilidad ~fragil) (riesgo_caidas bajo))
   ?b <- (bloque-principal (objetivo ?o) (porcentaje 0))
   (object (is-a Objetivo) (name ?o) (nombre ?n))
   =>
   (modify ?b (porcentaje (porcentaje-bloque general ?n))))

(defrule ASOCIACION::AH15-reparto-autonomia
   "H43, H34: 75 anos o mas, fragil o con riesgo de caidas -> 30% equilibrio, 40% fuerza, 30% resistencia"
   (perfil (franja_edad ?f) (perfil_fragilidad ?fr) (riesgo_caidas ?r))
   (test (or (neq ?f joven) (eq ?fr fragil) (neq ?r bajo)))
   ?b <- (bloque-principal (objetivo ?o) (porcentaje 0))
   (object (is-a Objetivo) (name ?o) (nombre ?n))
   =>
   (modify ?b (porcentaje (porcentaje-bloque autonomia ?n))))


;;; ===========================================================================
;;; MODULO FILTRADO: REF1-REF3, REF11 y REF15, descarta los ejercicios no aptos
;;; Los descartados se quedan marcados (valido no) con el motivo, para
;;; poder explicarlos en la salida. Solo se hace si hay programa.
;;; ===========================================================================
(defmodule FILTRADO (import MAIN ?ALL) (export ?ALL))

(defrule FILTRADO::crear-candidato
   (solucion (opcion programa))
   (object (is-a Ejercicio) (name ?e))
   (not (candidato (ejercicio ?e)))
   =>
   (assert (candidato (ejercicio ?e))))

(defrule FILTRADO::REF1-contraindicado
   "H47: el ejercicio esta contraindicado para una de sus enfermedades"
   (object (is-a Padecimiento) (enfermedad ?enf))
   (object (is-a Ejercicio) (name ?e) (contraindicado_para $? ?enf $?))
   ?c <- (candidato (ejercicio ?e) (valido si))
   =>
   (modify ?c (valido no)
              (motivo_descarte (str-cat "REF1 contraindicado para " (send ?enf get-nombre)))))

(defrule FILTRADO::REF2-intensidad
   "H28, H29: intensidad por encima de la que permite su techo de Borg"
   (solucion (intensidad_maxima ?max))
   (object (is-a Ejercicio) (name ?e) (intensidad ?i&:(> ?i ?max)))
   ?c <- (candidato (ejercicio ?e) (valido si))
   =>
   (modify ?c (valido no)
              (motivo_descarte (str-cat "REF2 intensidad " ?i " > maxima " ?max))))

(defrule FILTRADO::REF3-movilidad
   (object (is-a Persona) (zonas_moviles $?zp))
   (object (is-a Ejercicio) (name ?e) (zonas_requeridas $?ze))
   (test (not (subsetp ?ze ?zp)))
   ?c <- (candidato (ejercicio ?e) (valido si))
   =>
   (modify ?c (valido no)
              (motivo_descarte (str-cat "REF3 requiere mover: " (implode$ ?ze)))))

(defrule FILTRADO::REF3-impacto-nulo
   "H47 (marca I): sin ningun impacto"
   (perfil (tolerancia_impacto nula))
   (object (is-a Ejercicio) (name ?e) (impacto ?i&~nulo))
   ?c <- (candidato (ejercicio ?e) (valido si))
   =>
   (modify ?c (valido no) (motivo_descarte (str-cat "REF3 impacto " ?i " (tolerancia nula)"))))

(defrule FILTRADO::REF3-impacto-bajo
   (perfil (tolerancia_impacto baja))
   (object (is-a Ejercicio) (name ?e) (impacto alto))
   ?c <- (candidato (ejercicio ?e) (valido si))
   =>
   (modify ?c (valido no) (motivo_descarte "REF3 impacto alto (tolerancia baja)")))

(defrule FILTRADO::REF3-solo-sentado
   "Si no se sostiene de pie, todo sentado"
   (perfil (estabilidad no_se_sostiene))
   (object (is-a Ejercicio) (name ?e) (posicion ?pos&~sentado))
   ?c <- (candidato (ejercicio ?e) (valido si))
   =>
   (modify ?c (valido no) (motivo_descarte (str-cat "REF3 posicion " ?pos " (no se sostiene de pie)"))))

(defrule FILTRADO::REF3-apoyo-estable
   "H17: si es inestable, de pie solo con apoyo"
   (perfil (estabilidad inestable))
   (object (is-a Ejercicio) (name ?e) (posicion de_pie))
   ?c <- (candidato (ejercicio ?e) (valido si))
   =>
   (modify ?c (valido no) (motivo_descarte "REF3 de pie sin apoyo (persona inestable)")))

;;; REF15 (H20): la persona con capacidad alta y estable no necesita las
;;; actividades adaptadas sentado (gimnasia en silla): no le dan estimulo
;;; suficiente. Las sesiones sentado son para quien no puede estar de pie.
(defrule FILTRADO::REF15-actividad-adaptada
   "H20: sin actividades adaptadas sentado para una persona capaz y estable"
   (perfil (capacidad_funcional alta) (estabilidad estable))
   (object (is-a Actividad) (name ?e) (posicion sentado))
   ?c <- (candidato (ejercicio ?e) (valido si))
   =>
   (modify ?c (valido no) (motivo_descarte "REF15 actividad adaptada sentado (capacidad alta)")))

(defrule FILTRADO::REF11-material
   "H48, H54: hace falta un material o instalacion que la persona no tiene"
   (object (is-a Persona) (material_disponible $?mp))
   (object (is-a Ejercicio) (name ?e) (material $?me))
   (test (not (subsetp ?me ?mp)))
   ?c <- (candidato (ejercicio ?e) (valido si))
   =>
   (modify ?c (valido no) (motivo_descarte (str-cat "REF11 falta material: " (implode$ ?me)))))


;;; ===========================================================================
;;; MODULO PUNTUACION: REF4-REF6 y REF12
;;; Cada regla anota en 'motivos' lo que ya ha sumado, para no sumarlo dos
;;; veces y para justificar la puntuacion en la salida.
;;; ===========================================================================
(defmodule PUNTUACION (import MAIN ?ALL) (export ?ALL))

;;; REF4 (H48): + peso del objetivo (3 alta, 2 general, 1 secundaria) por cada
;;; objetivo prioritario que trabaja el ejercicio.
(defrule PUNTUACION::REF4-objetivos
   (objetivo-prioritario (objetivo ?o) (peso ?w))
   (object (is-a Ejercicio) (name ?e) (trabaja_objetivo $? ?o $?))
   ?c <- (candidato (ejercicio ?e) (valido si) (puntuacion ?p) (motivos $?m))
   (test (not (member$ (sym-cat REF4_ (instance-name-to-symbol ?o)) ?m)))
   =>
   (modify ?c (puntuacion (+ ?p ?w))
              (motivos ?m (sym-cat REF4_ (instance-name-to-symbol ?o)))))

;;; REF5: +2 por cada enfermedad de la persona para la que esta indicado
(defrule PUNTUACION::REF5-indicado
   (object (is-a Padecimiento) (enfermedad ?enf))
   (object (is-a Ejercicio) (name ?e) (indicado_para $? ?enf $?))
   ?c <- (candidato (ejercicio ?e) (valido si) (puntuacion ?p) (motivos $?m))
   (test (not (member$ (sym-cat REF5_ (instance-name-to-symbol ?enf)) ?m)))
   =>
   (modify ?c (puntuacion (+ ?p 2))
              (motivos ?m (sym-cat REF5_ (instance-name-to-symbol ?enf)))))

;;; REF6: +1 si su intensidad es la maxima permitida
(defrule PUNTUACION::REF6-intensidad
   (solucion (intensidad_maxima ?i))
   (object (is-a Ejercicio) (name ?e) (intensidad ?i))
   ?c <- (candidato (ejercicio ?e) (valido si) (puntuacion ?p) (motivos $?m&:(not (member$ REF6 ?m))))
   =>
   (modify ?c (puntuacion (+ ?p 1)) (motivos ?m REF6)))

;;; REF12 (H17, H23): si es fragil o tiene riesgo de caidas alto, +2 a las
;;; actividades en grupo, que dan supervision y compania.
(defrule PUNTUACION::REF12-actividad-en-grupo
   (perfil (perfil_fragilidad ?fr) (riesgo_caidas ?r))
   (test (or (eq ?fr fragil) (eq ?r alto)))
   (object (is-a Actividad) (name ?e) (en_grupo si))
   ?c <- (candidato (ejercicio ?e) (valido si) (puntuacion ?p) (motivos $?m&:(not (member$ REF12 ?m))))
   =>
   (modify ?c (puntuacion (+ ?p 2)) (motivos ?m REF12)))


;;; ===========================================================================
;;; MODULO MONTAJE: REF7-REF10, REF13 y REF14 (parte constructiva)
;;; Se monta una sesion cada vez, en orden de dia. Dentro de la sesion se
;;; recorren las fases calentamiento -> principal -> estiramiento. En las
;;; sesiones completas, la parte principal se divide en tres bloques (uno por
;;; objetivo) en el orden y con los minutos que ha fijado la ASOCIACION.
;;; ===========================================================================
(defmodule MONTAJE (import MAIN ?ALL) (export ?ALL))

(defrule MONTAJE::crear-programa
   (solucion (opcion programa) (nivel ?n) (sesiones_completas ?c) (sesiones_ligeras ?l)
             (duracion_sesion ?dur) (intensidad_maxima ?i) (borg_min ?bmin) (borg_max ?bmax)
             (semanas_revision ?sr))
   (object (is-a Persona) (name ?p))
   (not (object (is-a Programa)))
   =>
   (make-instance [programa] of Programa
      (para ?p) (nivel ?n) (dias_por_semana (+ ?c ?l))
      (duracion_sesion ?dur) (intensidad_maxima ?i)
      (borg_min ?bmin) (borg_max ?bmax) (semanas_revision ?sr))
   (bind ?completos (dias-de-la-semana ?c))
   (progn$ (?dia ?completos)
      (assert (dia-pendiente (dia ?dia) (tipo completa))))
   (progn$ (?dia (dias-ligeros ?completos ?l))
      (assert (dia-pendiente (dia ?dia) (tipo ligera)))))

(defrule MONTAJE::iniciar-sesion
   "Empieza la sesion del primer dia pendiente si no hay ninguna en curso"
   (object (is-a Programa) (name ?prog) (duracion_sesion ?dur))
   ?dp <- (dia-pendiente (dia ?dia) (tipo ?t))
   (not (dia-pendiente (dia ?d2&:(< ?d2 ?dia))))
   (not (montaje))
   =>
   (retract ?dp)
   ;; REF13 (H38): los dias ligeros duran 30 min
   (bind ?durs (if (eq ?t ligera) then 30 else ?dur))
   (bind ?s (make-instance (sym-cat sesion- ?dia) of Sesion (dia_semana ?dia) (tipo ?t)))
   (slot-insert$ ?prog sesiones (+ 1 (length$ (send ?prog get-sesiones))) ?s)
   (assert (montaje (sesion ?s) (tipo ?t) (duracion ?durs) (fase calentamiento)
                    (limite (limite-fase calentamiento ?durs)))))

;;; REF7/REF8/REF9: anade a la fase (o bloque) actual el mejor candidato
;;; elegible: no esta ya en la sesion, trabaja el objetivo del bloque y cabe.
(defrule MONTAJE::REF7-9-anadir-ejercicio
   (object (is-a Programa) (nivel ?nivel))
   (solucion (variedad ?var))
   ?m <- (montaje (sesion ?s) (tipo ?t) (fase ?fase) (bloque ?b) (limite ?lim)
                  (total ?tot) (n_fase ?nf) (usados $?u))
   ?c <- (candidato (ejercicio ?e) (valido si) (puntuacion ?p) (veces_usado ?v))
   (test (elegible ?e ?u ?t ?fase ?b ?nf ?tot ?lim))
   ;; no hay otro candidato elegible que sea mejor
   (not (and (candidato (ejercicio ?e2&~?e) (valido si) (puntuacion ?p2) (veces_usado ?v2))
             (test (and (elegible ?e2 ?u ?t ?fase ?b ?nf ?tot ?lim)
                        (mejor-que ?var ?v2 ?p2 ?e2 ?v ?p ?e)))))
   =>
   (bind ?d (duracion-efectiva ?e ?tot ?lim))
   (bind ?r (send ?e get-repeticiones_base))
   (bind ?pres (make-instance of EjercicioPrescrito
      (ejercicio ?e) (fase ?fase) (duracion ?d)
      (series (series-por-nivel ?nivel ?r)) (repeticiones ?r)))
   (slot-insert$ ?s ejercicios (+ 1 (length$ (send ?s get-ejercicios))) ?pres)
   (modify ?c (veces_usado (+ ?v 1)))
   (modify ?m (total (+ ?tot ?d)) (n_fase (+ ?nf 1)) (usados ?u ?e)))

;;; REF14 (H42, H43): de calentamiento al primer bloque de la parte principal
(defrule MONTAJE::REF14-empezar-principal
   "Sesion completa: si no cabe nada mas en el calentamiento, empieza el primer bloque"
   ?m <- (montaje (tipo completa) (duracion ?dur) (fase calentamiento) (limite ?lim)
                  (total ?tot) (n_fase ?nf) (usados $?u))
   (bloque-principal (orden 1) (objetivo ?ob) (porcentaje ?pc))
   (not (and (candidato (ejercicio ?e) (valido si))
             (test (elegible ?e ?u completa calentamiento nil ?nf ?tot ?lim))))
   =>
   (modify ?m (fase principal) (bloque ?ob) (orden 1) (n_fase 0)
              (limite (limite-bloque ?lim ?dur ?pc))))

;;; REF14: siguiente bloque de la parte principal
(defrule MONTAJE::REF14-siguiente-bloque
   "Si no cabe nada mas en el bloque, pasa al siguiente"
   ?m <- (montaje (tipo completa) (duracion ?dur) (fase principal) (bloque ?b) (orden ?k)
                  (limite ?lim) (total ?tot) (n_fase ?nf) (usados $?u))
   (bloque-principal (orden ?k2&:(= ?k2 (+ ?k 1))) (objetivo ?ob) (porcentaje ?pc))
   (not (and (candidato (ejercicio ?e) (valido si))
             (test (elegible ?e ?u completa principal ?b ?nf ?tot ?lim))))
   =>
   (modify ?m (bloque ?ob) (orden ?k2) (n_fase 0) (limite (limite-bloque ?lim ?dur ?pc))))

;;; REF13: en un dia ligero la parte principal no tiene bloques
(defrule MONTAJE::REF13-empezar-principal-ligera
   "Dia ligero: si no cabe nada mas en el calentamiento, empieza la parte principal"
   ?m <- (montaje (tipo ligera) (duracion ?dur) (fase calentamiento) (limite ?lim)
                  (total ?tot) (n_fase ?nf) (usados $?u))
   (not (and (candidato (ejercicio ?e) (valido si))
             (test (elegible ?e ?u ligera calentamiento nil ?nf ?tot ?lim))))
   =>
   (modify ?m (fase principal) (n_fase 0) (limite (limite-fase principal ?dur))))

(defrule MONTAJE::pasar-a-estiramiento
   "Si no cabe nada mas en el ultimo bloque (o en la parte principal del dia ligero), estiramientos"
   ?m <- (montaje (tipo ?t) (duracion ?dur) (fase principal) (bloque ?b) (orden ?k)
                  (limite ?lim) (total ?tot) (n_fase ?nf) (usados $?u))
   (not (and (bloque-principal (orden ?k2&:(= ?k2 (+ ?k 1))))
             (test (eq ?t completa))))
   (not (and (candidato (ejercicio ?e) (valido si))
             (test (elegible ?e ?u ?t principal ?b ?nf ?tot ?lim))))
   =>
   (modify ?m (fase estiramiento) (bloque nil) (n_fase 0) (limite ?dur)))

(defrule MONTAJE::REF10-cerrar-sesion
   "Cuando no cabe ningun estiramiento mas, la sesion esta completa"
   ?m <- (montaje (sesion ?s) (tipo ?t) (fase estiramiento) (limite ?lim) (total ?tot)
                  (n_fase ?nf) (usados $?u))
   (not (and (candidato (ejercicio ?e) (valido si))
             (test (elegible ?e ?u ?t estiramiento nil ?nf ?tot ?lim))))
   =>
   (send ?s put-duracion_total ?tot)
   (retract ?m))


;;; ===========================================================================
;;; MODULO SALIDA: imprime el perfil y despues el programa o la derivacion
;;; ===========================================================================
(defmodule SALIDA (import MAIN ?ALL) (export ?ALL))

(defrule SALIDA::imprimir-perfil
   (perfil (franja_edad ?fe) (tolerancia_esfuerzo ?te) (imc ?imc) (riesgo_caidas ?rc)
           (capacidad_funcional ?cf) (riesgo_clinico ?rcl) (tolerancia_impacto ?ti)
           (grupos_patologicos $?gp) (perfil_fragilidad ?pf) (estabilidad ?es))
   (not (impreso (elemento perfil)))
   =>
   (printout t crlf "=====================================================" crlf)
   (printout t "PERFIL ABSTRACTO" crlf)
   (printout t "  franja_edad: " ?fe "   tolerancia_esfuerzo: " ?te "   imc: " ?imc crlf)
   (printout t "  riesgo_caidas: " ?rc "   capacidad_funcional: " ?cf "   riesgo_clinico: " ?rcl crlf)
   (printout t "  tolerancia_impacto: " ?ti "   perfil_fragilidad: " ?pf "   estabilidad: " ?es crlf)
   (printout t "  grupos_patologicos: " (implode$ ?gp) crlf)
   (assert (impreso (elemento perfil))))

(defrule SALIDA::imprimir-derivacion
   "H1, H2, H20: no se genera programa; se explica por que y se dan pautas"
   (impreso (elemento perfil))
   (solucion (opcion derivar) (motivos_derivacion $?mot))
   (not (impreso (elemento derivacion)))
   =>
   (printout t crlf "SOLUCION ABSTRACTA" crlf)
   (printout t "  opcion: derivar" crlf)
   (printout t crlf "=====================================================" crlf)
   (printout t "NO SE GENERA PROGRAMA: CONSULTE A SU MEDICO" crlf)
   (printout t "Motivos:" crlf)
   (progn$ (?x ?mot) (printout t "  - " ?x crlf))
   (printout t crlf "Mientras tanto:" crlf
      "  - Mantenga sus actividades de cada dia (asearse, vestirse, moverse por casa) sin forzar." crlf
      "  - Evite los esfuerzos que le den falta de aire, dolor en el pecho o mareo." crlf
      "  - Lleve este resultado a su medico; con su valoracion se puede generar el programa." crlf)
   (assert (impreso (elemento derivacion))))

(defrule SALIDA::imprimir-solucion
   (impreso (elemento perfil))
   (solucion (opcion programa) (sesiones_completas ?nc) (sesiones_ligeras ?nl) (variedad ?var))
   (object (is-a Programa) (nivel ?n) (dias_por_semana ?d) (duracion_sesion ?dur)
           (intensidad_maxima ?i) (borg_min ?bmin) (borg_max ?bmax))
   (not (impreso (elemento cabecera)))
   =>
   (printout t crlf "SOLUCION ABSTRACTA" crlf)
   (printout t "  opcion: programa   nivel: " ?n "   variedad: " ?var crlf)
   (printout t "  dias/semana: " ?d " (" ?nc " completas de " ?dur " min + " ?nl " ligeras de 30 min)" crlf)
   (printout t "  esfuerzo objetivo: Borg " ?bmin "-" ?bmax " (escala 6-20)   intensidad maxima: " ?i crlf)
   (printout t "  objetivos prioritarios:" crlf)
   (do-for-all-facts ((?o objetivo-prioritario)) TRUE
      (printout t "    " (send ?o:objetivo get-nombre) " (peso " ?o:peso ") <- "
                  (implode$ ?o:motivos) crlf))
   (printout t "  parte principal (orden y % del tiempo):")
   (loop-for-count (?k 1 3) do
      (do-for-fact ((?b bloque-principal)) (= ?b:orden ?k)
         (printout t " " (send ?b:objetivo get-nombre) " " ?b:porcentaje "%")))
   (printout t crlf)
   (printout t crlf "EJERCICIOS DESCARTADOS" crlf)
   (do-for-all-facts ((?c candidato)) (eq ?c:valido no)
      (printout t "    " (send ?c:ejercicio get-nombre) ": " ?c:motivo_descarte crlf))
   (printout t crlf "=====================================================" crlf)
   (printout t "PROGRAMA SEMANAL" crlf)
   (assert (impreso (elemento cabecera))))

;;; Imprime las sesiones en orden de dia
(defrule SALIDA::imprimir-sesion
   (impreso (elemento cabecera))
   (object (is-a Programa) (duracion_sesion ?dur))
   (object (is-a Sesion) (name ?s) (dia_semana ?d) (tipo ?t) (duracion_total ?tot) (ejercicios $?ejs))
   (not (impreso (elemento ?s)))
   (not (and (object (is-a Sesion) (name ?s2) (dia_semana ?d2&:(< ?d2 ?d)))
             (not (impreso (elemento ?s2)))))
   =>
   (printout t crlf "### " (nombre-dia ?d) " (" ?tot " min"
               (if (eq ?t ligera) then ", dia ligero" else "") ")" crlf)
   (bind ?fase-actual nil)
   (progn$ (?pe ?ejs)
      (bind ?f (send ?pe get-fase))
      (if (neq ?f ?fase-actual) then
         (printout t "  " (upcase ?f) crlf)
         (bind ?fase-actual ?f))
      (imprimir-ejercicio ?pe))
   ;; REF10: comprobaciones de la sesion
   (bind ?esperada (if (eq ?t ligera) then 30 else ?dur))
   (if (> (abs (- ?tot ?esperada)) 5) then
      (printout t "  AVISO: la sesion dura " ?tot " min y deberia durar " ?esperada " +-5" crlf))
   (if (< (length$ (fases-presentes ?ejs)) 3) then
      (printout t "  AVISO: falta alguna fase (hay: " (implode$ (fases-presentes ?ejs)) ")" crlf))
   (assert (impreso (elemento ?s))))

;;; Avisos personales y revision, despues de todas las sesiones (H60, H61).
;;; El riesgo de caidas no se dice tal cual: se traduce en instrucciones.
(defrule SALIDA::imprimir-avisos
   (impreso (elemento cabecera))
   (not (and (object (is-a Sesion) (name ?s)) (not (impreso (elemento ?s)))))
   (perfil (riesgo_caidas ?rc) (estabilidad ?es))
   (object (is-a Programa) (borg_min ?bmin) (borg_max ?bmax) (semanas_revision ?sr))
   (not (impreso (elemento avisos)))
   =>
   (printout t crlf "=====================================================" crlf)
   (printout t "AVISOS PERSONALES" crlf)
   (printout t "  - En la parte principal el esfuerzo debe notarse entre " ?bmin " y " ?bmax
               " (escala de Borg 6-20). Si nota mas, baje el ritmo." crlf)
   (do-for-all-instances ((?p Padecimiento)) (neq (send ?p:enfermedad get-aviso) "")
      (printout t "  - " (send ?p:enfermedad get-nombre) ": " (send ?p:enfermedad get-aviso) crlf))
   (if (eq ?es no_se_sostiene) then
      (printout t "  - Haga todos los ejercicios sentado en una silla estable, sin ruedas." crlf))
   (if (eq ?es inestable) then
      (printout t "  - Haga los ejercicios de pie junto a una silla estable o una encimera, mejor acompanado." crlf))
   (if (eq ?rc alto) then
      (printout t "  - Le conviene un grupo de ejercicio con monitor o de prevencion de caidas." crlf))
   (printout t "  - Revise el programa dentro de " ?sr " semanas, o antes si tiene una caida, un ingreso o un cambio de medicacion." crlf)
   (assert (impreso (elemento avisos))))
