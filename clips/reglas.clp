;;; ===========================================================================
;;; reglas.clp - Funciones y modulos del sistema (v1 del prototipo)
;;;
;;; Metodo: clasificacion heuristica + montaje constructivo de sesiones
;;;   PREGUNTAS    -> datos concretos de la persona (instancia de Persona)
;;;   ABSTRACCION  -> perfil abstracto (deftemplate perfil)
;;;   ASOCIACION   -> solucion abstracta (solucion + objetivo-prioritario)
;;;   FILTRADO     -> REF1-REF3: descarta ejercicios no aptos
;;;   PUNTUACION   -> REF4-REF6: puntua los candidatos
;;;   MONTAJE      -> REF7-REF10: construye Programa, Sesion y EjercicioPrescrito
;;;   SALIDA       -> imprime el programa y su justificacion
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
                     " (0 controlada, 1 leve, 2 moderada, 3 grave)") 0 3)))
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

;;; Gravedad maxima de las enfermedades de una clase, p. ej. Osteoarticular (-1 si ninguna)
(deffunction MAIN::max-gravedad-grupo (?clase)
   (bind ?max -1)
   (do-for-all-instances ((?p Padecimiento))
      (or (eq (class ?p:enfermedad) ?clase) (subclassp (class ?p:enfermedad) ?clase))
      (bind ?max (max ?max ?p:gravedad)))
   ?max)

(deffunction MAIN::num-padecimientos ()
   (length$ (find-all-instances ((?p Padecimiento)) TRUE)))

;;; capacidad_funcional: suma de forma (0-2), tolerancia (0-2) y zonas moviles (0-2)
(deffunction MAIN::banda-capacidad (?forma ?tolerancia $?zonas)
   (bind ?pts (+ (switch ?forma (case sedentario then 0) (case moderado then 1) (default 2))
                 (switch ?tolerancia (case baja then 0) (case media then 1) (default 2))
                 (length$ ?zonas)))
   (if (<= ?pts 1) then muy_baja
    else (if (<= ?pts 3) then baja
    else (if (= ?pts 4) then media
    else alta))))

;;; perfil_fragilidad: criterios cumplidos de 4 (inspirado en Fried)
(deffunction MAIN::banda-fragilidad (?franja ?imc ?forma ?riesgo)
   (bind ?n (+ (if (eq ?franja muy_avanzada) then 1 else 0)
               (if (eq ?imc delgado) then 1 else 0)
               (if (eq ?forma sedentario) then 1 else 0)
               (if (eq ?riesgo alto) then 1 else 0)))
   (if (= ?n 0) then no_fragil
    else (if (<= ?n 2) then pre_fragil
    else fragil)))

;;; --- Asociacion -----------------------------------------------------------

(deffunction MAIN::duracion-minima (?nivel)
   (switch ?nivel
      (case inicial then 30)
      (case mejora then 45)
      (default 60)))

;;; Anade un objetivo prioritario o sube su peso si ya estaba.
(deffunction MAIN::priorizar (?objetivo ?peso ?motivo)
   (bind ?f (find-fact ((?o objetivo-prioritario)) (eq ?o:objetivo ?objetivo)))
   (if (= (length$ ?f) 0)
      then (assert (objetivo-prioritario (objetivo ?objetivo) (peso ?peso) (motivos ?motivo)))
      else (bind ?f (nth$ 1 ?f))
           (modify ?f (peso (max ?peso (fact-slot-value ?f peso)))
                      (motivos (fact-slot-value ?f motivos) ?motivo))))

;;; --- Montaje --------------------------------------------------------------

;;; Tabla de dias del apartado C del refinamiento
(deffunction MAIN::dias-de-la-semana (?n)
   (switch ?n
      (case 3 then (create$ 0 2 4))
      (case 4 then (create$ 0 1 3 5))
      (case 5 then (create$ 0 1 2 4 5))
      (case 6 then (create$ 0 1 2 3 4 5))
      (default (create$ 0 1 2 3 4 5 6))))

(deffunction MAIN::nombre-dia (?d)
   (nth$ (+ ?d 1) (create$ Lunes Martes Miercoles Jueves Viernes Sabado Domingo)))

;;; Minutos acumulados de la sesion que hay que alcanzar al final de cada fase:
;;; calentamiento ~15% (min. 5), principal hasta el 85% (dejando 5 para estirar)
(deffunction MAIN::limite-fase (?fase ?duracion)
   (switch ?fase
      (case calentamiento then (max 5 (round (* 0.15 ?duracion))))
      (case principal then (min (round (* 0.85 ?duracion)) (- ?duracion 5)))
      (default ?duracion)))

(deffunction MAIN::siguiente-fase (?fase)
   (if (eq ?fase calentamiento) then principal else estiramiento))

(deffunction MAIN::series-por-nivel (?nivel ?repeticiones)
   (if (= ?repeticiones 0) then 0
    else (switch ?nivel (case inicial then 1) (case mejora then 2) (default 3))))

;;; Un ejercicio cabe si la fase aun no ha llegado a su limite (o esta vacia)
;;; y no se pasa del limite de la fase en mas de 3 min (asi la sesion queda
;;; dentro del margen de +-5 min de REF10).
(deffunction MAIN::cabe (?n_fase ?total ?limite ?duracion)
   (and (or (= ?n_fase 0) (< ?total ?limite))
        (<= (+ ?total ?duracion) (+ ?limite 3))))

;;; Criterio de REF7: elegir el mejor candidato.
;;; Puntuacion efectiva = puntuacion - 2 * veces_usado, para combinar
;;; "mayor puntuacion" y "menos usado" (da variedad sin olvidar los objetivos).
;;; Empates: el menos usado y, al final, el nombre (para que sea determinista).
(deffunction MAIN::mejor-que (?v1 ?p1 ?e1 ?v2 ?p2 ?e2)
   (bind ?ef1 (- ?p1 (* 2 ?v1)))
   (bind ?ef2 (- ?p2 (* 2 ?v2)))
   (or (> ?ef1 ?ef2)
       (and (= ?ef1 ?ef2) (< ?v1 ?v2))
       (and (= ?ef1 ?ef2) (= ?v1 ?v2) (< (str-compare (str-cat ?e1) (str-cat ?e2)) 0))))

;;; --- Salida ---------------------------------------------------------------

(deffunction MAIN::imprimir-ejercicio (?pe)
   (bind ?e (send ?pe get-ejercicio))
   (printout t "    - " (send ?e get-nombre) " (" (send ?pe get-duracion) " min")
   (if (> (send ?pe get-series) 0) then
      (printout t ", " (send ?pe get-series) " x " (send ?pe get-repeticiones) " rep"))
   (printout t ")" crlf "        " (send ?e get-descripcion) crlf)
   (bind ?c (find-fact ((?c candidato)) (eq ?c:ejercicio ?e)))
   (if (> (length$ ?c) 0) then
      (bind ?c (nth$ 1 ?c))
      (printout t "        [puntuacion " (fact-slot-value ?c puntuacion) ": "
                  (implode$ (fact-slot-value ?c motivos)) "]" crlf)))

(deffunction MAIN::fases-presentes (?ejercicios)
   (bind ?fases (create$))
   (progn$ (?pe ?ejercicios)
      (bind ?f (send ?pe get-fase))
      (if (not (member$ ?f ?fases)) then (bind ?fases (create$ ?fases ?f))))
   ?fases)


;;; ===========================================================================
;;; MODULO PREGUNTAS: obtiene los datos concretos de la persona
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
      "Esfuerzo que nota al caminar 10 min a paso normal (Borg: 0 nada, 10 maximo)" 0 10)))
   (printout t crlf "--- Caidas y movilidad ---" crlf)
   (bind ?caidas (integer (pregunta-numerica "Caidas en los ultimos 12 meses" 0 50)))
   (bind ?zonas (create$))
   (if (pregunta-si-no "Puede mover los brazos con normalidad?") then
      (bind ?zonas (create$ ?zonas tren_superior)))
   (if (pregunta-si-no "Puede ponerse de pie y dar unos pasos, aunque sea con ayuda?") then
      (bind ?zonas (create$ ?zonas tren_inferior)))
   (make-instance [persona] of Persona
      (edad ?edad) (altura_cm ?altura) (peso_kg ?peso)
      (nivel_de_forma ?forma) (nivel_borg ?borg)
      (num_caidas ?caidas) (zonas_moviles ?zonas)))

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

;;; --- franja_edad (edad) ---------------------------------------------------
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

;;; --- tolerancia_esfuerzo (nivel_borg) -------------------------------------
;;; Cuanto mas le cuesta un esfuerzo estandar, menos tolerancia tiene.
(defrule ABSTRACCION::tolerancia-esfuerzo-baja
   (object (is-a Persona) (nivel_borg ?b&:(>= ?b 7)))
   ?p <- (perfil (tolerancia_esfuerzo desconocido))
   =>
   (modify ?p (tolerancia_esfuerzo baja)))

(defrule ABSTRACCION::tolerancia-esfuerzo-media
   (object (is-a Persona) (nivel_borg ?b&:(>= ?b 4)&:(<= ?b 6)))
   ?p <- (perfil (tolerancia_esfuerzo desconocido))
   =>
   (modify ?p (tolerancia_esfuerzo media)))

(defrule ABSTRACCION::tolerancia-esfuerzo-alta
   (object (is-a Persona) (nivel_borg ?b&:(<= ?b 3)))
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

;;; --- riesgo_caidas (num_caidas, franja_edad, movilidad) -------------------
(defrule ABSTRACCION::riesgo-caidas-alto
   "2 o mas caidas, o 1 caida con edad muy avanzada"
   (object (is-a Persona) (num_caidas ?c))
   ?p <- (perfil (franja_edad ?f&~desconocido) (riesgo_caidas desconocido))
   (test (or (>= ?c 2) (and (= ?c 1) (eq ?f muy_avanzada))))
   =>
   (modify ?p (riesgo_caidas alto)))

(defrule ABSTRACCION::riesgo-caidas-medio
   "1 caida, o edad muy avanzada, o no puede usar las piernas (y no es alto)"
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

;;; --- grupos_patologicos (padece): usa la jerarquia de Enfermedad ----------
(defrule ABSTRACCION::grupo-cardiorrespiratorio
   (object (is-a Padecimiento) (enfermedad ?e))
   (object (is-a Cardiorrespiratoria) (name ?e))
   ?p <- (perfil (grupos_patologicos $?g&:(not (member$ cardiorrespiratorio ?g))))
   =>
   (modify ?p (grupos_patologicos ?g cardiorrespiratorio)))

(defrule ABSTRACCION::grupo-metabolico
   (object (is-a Padecimiento) (enfermedad ?e))
   (object (is-a Metabolica) (name ?e))
   ?p <- (perfil (grupos_patologicos $?g&:(not (member$ metabolico ?g))))
   =>
   (modify ?p (grupos_patologicos ?g metabolico)))

(defrule ABSTRACCION::grupo-osteoarticular
   (object (is-a Padecimiento) (enfermedad ?e))
   (object (is-a Osteoarticular) (name ?e))
   ?p <- (perfil (grupos_patologicos $?g&:(not (member$ osteoarticular ?g))))
   =>
   (modify ?p (grupos_patologicos ?g osteoarticular)))

;;; --- tolerancia_impacto (padece osteoarticular, imc, franja_edad) ---------
(defrule ABSTRACCION::tolerancia-impacto-nula
   "Problema osteoarticular moderado o grave, o edad muy avanzada"
   ?p <- (perfil (franja_edad ?f&~desconocido) (imc ~desconocido) (tolerancia_impacto desconocido))
   (test (or (>= (max-gravedad-grupo Osteoarticular) 2) (eq ?f muy_avanzada)))
   =>
   (modify ?p (tolerancia_impacto nula)))

(defrule ABSTRACCION::tolerancia-impacto-baja
   "Algun problema osteoarticular, sobrepeso/obesidad o edad avanzada"
   ?p <- (perfil (franja_edad ?f&~desconocido) (imc ?i&~desconocido) (tolerancia_impacto desconocido))
   (test (not (or (>= (max-gravedad-grupo Osteoarticular) 2) (eq ?f muy_avanzada))))
   (test (or (>= (max-gravedad-grupo Osteoarticular) 0)
             (member$ ?i (create$ sobrepeso obesidad))
             (eq ?f avanzada)))
   =>
   (modify ?p (tolerancia_impacto baja)))

(defrule ABSTRACCION::tolerancia-impacto-normal
   ?p <- (perfil (franja_edad joven) (imc delgado|saludable) (tolerancia_impacto desconocido))
   (test (< (max-gravedad-grupo Osteoarticular) 0))
   =>
   (modify ?p (tolerancia_impacto normal)))

;;; --- perfil_fragilidad (franja_edad, imc, nivel_de_forma, riesgo_caidas) ---
(defrule ABSTRACCION::perfil-fragilidad
   (object (is-a Persona) (nivel_de_forma ?fo))
   ?p <- (perfil (franja_edad ?f&~desconocido) (imc ?i&~desconocido)
                 (riesgo_caidas ?r&~desconocido) (perfil_fragilidad desconocido))
   =>
   (modify ?p (perfil_fragilidad (banda-fragilidad ?f ?i ?fo ?r))))

;;; --- necesita_apoyo (movilidad, riesgo_caidas) ----------------------------
(defrule ABSTRACCION::necesita-apoyo-sentado
   "Si no puede usar las piernas, todo sentado"
   (object (is-a Persona) (zonas_moviles $?z&:(not (member$ tren_inferior ?z))))
   ?p <- (perfil (necesita_apoyo desconocido))
   =>
   (modify ?p (necesita_apoyo sentado)))

(defrule ABSTRACCION::necesita-apoyo-estable
   (object (is-a Persona) (zonas_moviles $? tren_inferior $?))
   ?p <- (perfil (riesgo_caidas alto|medio) (necesita_apoyo desconocido))
   =>
   (modify ?p (necesita_apoyo apoyo_estable)))

(defrule ABSTRACCION::necesita-apoyo-ninguno
   (object (is-a Persona) (zonas_moviles $? tren_inferior $?))
   ?p <- (perfil (riesgo_caidas bajo) (necesita_apoyo desconocido))
   =>
   (modify ?p (necesita_apoyo ninguno)))


;;; ===========================================================================
;;; MODULO ASOCIACION: perfil abstracto -> solucion abstracta
;;; ===========================================================================
(defmodule ASOCIACION (import MAIN ?ALL) (export ?ALL))

(defrule ASOCIACION::crear-solucion
   (not (solucion))
   =>
   (assert (solucion)))

;;; --- A) nivel_programa (AH1-AH3, mutuamente excluyentes) ------------------
(defrule ASOCIACION::AH1-nivel-inicial
   (perfil (capacidad_funcional ?c) (riesgo_clinico ?r) (perfil_fragilidad ?f))
   (test (or (eq ?c muy_baja) (eq ?c baja) (eq ?r alto) (eq ?f fragil)))
   ?s <- (solucion (nivel desconocido))
   =>
   (modify ?s (nivel inicial)))

(defrule ASOCIACION::AH2-nivel-mejora
   (perfil (capacidad_funcional ?c) (riesgo_clinico ?r) (perfil_fragilidad ?f&~fragil))
   (test (or (and (eq ?c media) (neq ?r alto))
             (and (eq ?c alta) (eq ?r medio))))
   ?s <- (solucion (nivel desconocido))
   =>
   (modify ?s (nivel mejora)))

(defrule ASOCIACION::AH3-nivel-mantenimiento
   (perfil (capacidad_funcional alta) (riesgo_clinico bajo) (perfil_fragilidad ~fragil))
   ?s <- (solucion (nivel desconocido))
   =>
   (modify ?s (nivel mantenimiento)))

;;; --- B) parametros segun el nivel (tabla) --------------------------------
(defrule ASOCIACION::parametros-inicial
   ?s <- (solucion (nivel inicial) (dias_por_semana 0))
   =>
   (modify ?s (dias_por_semana 3) (duracion_sesion 35) (intensidad_maxima 0)))

(defrule ASOCIACION::parametros-mejora
   ?s <- (solucion (nivel mejora) (dias_por_semana 0))
   =>
   (modify ?s (dias_por_semana 4) (duracion_sesion 50) (intensidad_maxima 1)))

(defrule ASOCIACION::parametros-mantenimiento
   ?s <- (solucion (nivel mantenimiento) (dias_por_semana 0))
   =>
   (modify ?s (dias_por_semana 5) (duracion_sesion 70) (intensidad_maxima 2)))

;;; AH4 y AH5 solo pueden bajar la duracion (min), asi el resultado no
;;; depende del orden en que se disparen.
(defrule ASOCIACION::AH4-edad-o-tolerancia
   (perfil (franja_edad ?f) (tolerancia_esfuerzo ?t))
   (test (or (eq ?f muy_avanzada) (eq ?t baja)))
   ?s <- (solucion (nivel ?n&~desconocido) (dias_por_semana ~0) (duracion_sesion ?dur)
                   (ajustes $?a&:(not (member$ AH4 ?a))))
   =>
   (modify ?s (duracion_sesion (min ?dur (duracion-minima ?n)))
              (intensidad_maxima 0)
              (ajustes ?a AH4)))

(defrule ASOCIACION::AH5-sobrepeso
   (perfil (imc sobrepeso|obesidad))
   ?s <- (solucion (nivel mejora|mantenimiento) (dias_por_semana ~0) (duracion_sesion ?dur)
                   (ajustes $?a&:(not (member$ AH5 ?a))))
   =>
   (modify ?s (dias_por_semana 5) (duracion_sesion (min ?dur 45)) (ajustes ?a AH5)))

;;; --- C) objetivos prioritarios -------------------------------------------
;;; Los objetivos se buscan por su nombre, no por el nombre de la instancia.
(defrule ASOCIACION::AH6-equilibrio
   (perfil (riesgo_caidas alto|medio))
   (object (is-a Objetivo) (nombre "equilibrio") (name ?o))
   =>
   (priorizar ?o 3 AH6))

(defrule ASOCIACION::AH6-fuerza-piernas
   "Secundaria: fuerza de piernas si la movilidad lo permite"
   (perfil (riesgo_caidas alto|medio))
   (object (is-a Persona) (zonas_moviles $? tren_inferior $?))
   (object (is-a Objetivo) (nombre "fortalecimiento_muscular") (name ?o))
   =>
   (priorizar ?o 1 AH6))

(defrule ASOCIACION::AH7-AH8-enfermedades
   "Prioridad alta a los objetivos que benefician a sus enfermedades (Objetivo.beneficia_a)"
   (object (is-a Padecimiento) (enfermedad ?e))
   (object (is-a Objetivo) (name ?o) (beneficia_a $? ?e $?))
   =>
   (priorizar ?o 3 (sym-cat AH7-8_ (instance-name-to-symbol ?e))))

(defrule ASOCIACION::AH7-sobrepeso
   (perfil (imc sobrepeso|obesidad))
   (object (is-a Objetivo) (nombre "resistencia") (name ?o))
   =>
   (priorizar ?o 3 AH7))

(defrule ASOCIACION::AH8-delgadez
   (perfil (imc delgado))
   (object (is-a Objetivo) (nombre "fortalecimiento_muscular"|"flexibilidad") (name ?o))
   =>
   (priorizar ?o 3 AH8))

(defrule ASOCIACION::AH9-flexibilidad-minima
   (object (is-a Objetivo) (nombre "flexibilidad") (name ?o))
   =>
   (priorizar ?o 1 AH9))

;;; AH10 (propuesta, no esta en Todo.pdf): si ninguna regla ha dado prioridad
;;; alta a nada (persona sana y sin riesgos), objetivos generales.
;;; Salience -10: es una regla por defecto y tiene que esperar a las demas.
(defrule ASOCIACION::AH10-objetivos-generales
   (declare (salience -10))
   (not (objetivo-prioritario (peso 3)))
   (object (is-a Objetivo) (nombre "resistencia"|"fortalecimiento_muscular") (name ?o))
   =>
   (priorizar ?o 2 AH10))


;;; ===========================================================================
;;; MODULO FILTRADO: REF1-REF3, descarta los ejercicios no aptos
;;; Los descartados se quedan marcados (valido no) con el motivo, para
;;; poder explicarlos en la salida.
;;; ===========================================================================
(defmodule FILTRADO (import MAIN ?ALL) (export ?ALL))

(defrule FILTRADO::crear-candidato
   (object (is-a Ejercicio) (name ?e))
   (not (candidato (ejercicio ?e)))
   =>
   (assert (candidato (ejercicio ?e))))

(defrule FILTRADO::REF1-contraindicado
   (object (is-a Padecimiento) (enfermedad ?enf))
   (object (is-a Ejercicio) (name ?e) (contraindicado_para $? ?enf $?))
   ?c <- (candidato (ejercicio ?e) (valido si))
   =>
   (modify ?c (valido no)
              (motivo_descarte (str-cat "REF1 contraindicado para " (send ?enf get-nombre)))))

(defrule FILTRADO::REF2-intensidad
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
   (perfil (necesita_apoyo sentado))
   (object (is-a Ejercicio) (name ?e) (posicion ?pos&~sentado))
   ?c <- (candidato (ejercicio ?e) (valido si))
   =>
   (modify ?c (valido no) (motivo_descarte (str-cat "REF3 posicion " ?pos " (necesita estar sentado)"))))

(defrule FILTRADO::REF3-apoyo-estable
   (perfil (necesita_apoyo apoyo_estable))
   (object (is-a Ejercicio) (name ?e) (posicion de_pie))
   ?c <- (candidato (ejercicio ?e) (valido si))
   =>
   (modify ?c (valido no) (motivo_descarte "REF3 de pie sin apoyo (necesita apoyo estable)")))


;;; ===========================================================================
;;; MODULO PUNTUACION: REF4-REF6
;;; Cada regla anota en 'motivos' lo que ya ha sumado, para no sumarlo dos
;;; veces y para justificar la puntuacion en la salida.
;;; ===========================================================================
(defmodule PUNTUACION (import MAIN ?ALL) (export ?ALL))

;;; REF4: + peso del objetivo (3 alta, 2 general, 1 secundaria) por cada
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


;;; ===========================================================================
;;; MODULO MONTAJE: REF7-REF10 (parte constructiva)
;;; Se monta una sesion cada vez, en orden de dia. Dentro de la sesion se
;;; recorren las fases calentamiento -> principal -> estiramiento.
;;; ===========================================================================
(defmodule MONTAJE (import MAIN ?ALL) (export ?ALL))

(defrule MONTAJE::crear-programa
   (solucion (nivel ?n) (dias_por_semana ?d) (duracion_sesion ?dur) (intensidad_maxima ?i))
   (object (is-a Persona) (name ?p))
   (not (object (is-a Programa)))
   =>
   (make-instance [programa] of Programa
      (para ?p) (nivel ?n) (dias_por_semana ?d)
      (duracion_sesion ?dur) (intensidad_maxima ?i))
   (progn$ (?dia (dias-de-la-semana ?d))
      (assert (dia-pendiente (dia ?dia)))))

(defrule MONTAJE::iniciar-sesion
   "Empieza la sesion del primer dia pendiente si no hay ninguna en curso"
   (object (is-a Programa) (name ?prog) (duracion_sesion ?dur))
   ?dp <- (dia-pendiente (dia ?dia))
   (not (dia-pendiente (dia ?d2&:(< ?d2 ?dia))))
   (not (montaje))
   =>
   (retract ?dp)
   (bind ?s (make-instance (sym-cat sesion- ?dia) of Sesion (dia_semana ?dia)))
   (slot-insert$ ?prog sesiones (+ 1 (length$ (send ?prog get-sesiones))) ?s)
   (assert (montaje (sesion ?s) (fase calentamiento)
                    (limite (limite-fase calentamiento ?dur)))))

;;; REF7/REF8/REF9: anade a la fase actual el mejor candidato que cabe y
;;; que no esta ya en la sesion.
(defrule MONTAJE::REF7-9-anadir-ejercicio
   (object (is-a Programa) (nivel ?nivel))
   ?m <- (montaje (sesion ?s) (fase ?fase) (limite ?lim) (total ?tot) (n_fase ?nf) (usados $?u))
   ?c <- (candidato (ejercicio ?e) (valido si) (puntuacion ?p) (veces_usado ?v))
   (object (is-a Ejercicio) (name ?e) (fases_posibles $? ?fase $?)
           (duracion_base ?d) (repeticiones_base ?r))
   (test (and (not (member$ ?e ?u)) (cabe ?nf ?tot ?lim ?d)))
   ;; no hay otro candidato posible que sea mejor
   (not (and (candidato (ejercicio ?e2&~?e) (valido si) (puntuacion ?p2) (veces_usado ?v2))
             (object (is-a Ejercicio) (name ?e2) (fases_posibles $? ?fase $?) (duracion_base ?d2))
             (test (and (not (member$ ?e2 ?u))
                        (cabe ?nf ?tot ?lim ?d2)
                        (mejor-que ?v2 ?p2 ?e2 ?v ?p ?e)))))
   =>
   (bind ?pres (make-instance of EjercicioPrescrito
      (ejercicio ?e) (fase ?fase) (duracion ?d)
      (series (series-por-nivel ?nivel ?r)) (repeticiones ?r)))
   (slot-insert$ ?s ejercicios (+ 1 (length$ (send ?s get-ejercicios))) ?pres)
   (modify ?c (veces_usado (+ ?v 1)))
   (modify ?m (total (+ ?tot ?d)) (n_fase (+ ?nf 1)) (usados ?u ?e)))

(defrule MONTAJE::avanzar-fase
   "Si no cabe ningun ejercicio mas en la fase, pasa a la siguiente"
   (object (is-a Programa) (duracion_sesion ?dur))
   ?m <- (montaje (fase ?fase&~estiramiento) (limite ?lim) (total ?tot) (n_fase ?nf) (usados $?u))
   (not (and (candidato (ejercicio ?e) (valido si))
             (object (is-a Ejercicio) (name ?e) (fases_posibles $? ?fase $?) (duracion_base ?d))
             (test (and (not (member$ ?e ?u)) (cabe ?nf ?tot ?lim ?d)))))
   =>
   (bind ?sig (siguiente-fase ?fase))
   (modify ?m (fase ?sig) (limite (limite-fase ?sig ?dur)) (n_fase 0)))

(defrule MONTAJE::REF10-cerrar-sesion
   "Cuando no cabe ningun estiramiento mas, la sesion esta completa"
   ?m <- (montaje (sesion ?s) (fase estiramiento) (limite ?lim) (total ?tot) (n_fase ?nf) (usados $?u))
   (not (and (candidato (ejercicio ?e) (valido si))
             (object (is-a Ejercicio) (name ?e) (fases_posibles $? estiramiento $?) (duracion_base ?d))
             (test (and (not (member$ ?e ?u)) (cabe ?nf ?tot ?lim ?d)))))
   =>
   (send ?s put-duracion_total ?tot)
   (retract ?m))


;;; ===========================================================================
;;; MODULO SALIDA: imprime el perfil, la solucion abstracta y el programa
;;; ===========================================================================
(defmodule SALIDA (import MAIN ?ALL) (export ?ALL))

(defrule SALIDA::imprimir-cabecera
   (perfil (franja_edad ?fe) (tolerancia_esfuerzo ?te) (imc ?imc) (riesgo_caidas ?rc)
           (capacidad_funcional ?cf) (riesgo_clinico ?rcl) (tolerancia_impacto ?ti)
           (grupos_patologicos $?gp) (perfil_fragilidad ?pf) (necesita_apoyo ?na))
   (object (is-a Programa) (nivel ?n) (dias_por_semana ?d) (duracion_sesion ?dur)
           (intensidad_maxima ?i))
   (not (impreso (elemento cabecera)))
   =>
   (printout t crlf "=====================================================" crlf)
   (printout t "PERFIL ABSTRACTO" crlf)
   (printout t "  franja_edad: " ?fe "   tolerancia_esfuerzo: " ?te "   imc: " ?imc crlf)
   (printout t "  riesgo_caidas: " ?rc "   capacidad_funcional: " ?cf "   riesgo_clinico: " ?rcl crlf)
   (printout t "  tolerancia_impacto: " ?ti "   perfil_fragilidad: " ?pf "   necesita_apoyo: " ?na crlf)
   (printout t "  grupos_patologicos: " (implode$ ?gp) crlf)
   (printout t crlf "SOLUCION ABSTRACTA" crlf)
   (printout t "  nivel: " ?n "   dias/semana: " ?d "   duracion: " ?dur
               " min   intensidad maxima: " ?i crlf)
   (printout t "  objetivos prioritarios:" crlf)
   (do-for-all-facts ((?o objetivo-prioritario)) TRUE
      (printout t "    " (send ?o:objetivo get-nombre) " (peso " ?o:peso ") <- "
                  (implode$ ?o:motivos) crlf))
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
   (object (is-a Sesion) (name ?s) (dia_semana ?d) (duracion_total ?t) (ejercicios $?ejs))
   (not (impreso (elemento ?s)))
   (not (and (object (is-a Sesion) (name ?s2) (dia_semana ?d2&:(< ?d2 ?d)))
             (not (impreso (elemento ?s2)))))
   =>
   (printout t crlf "### " (nombre-dia ?d) " (" ?t " min)" crlf)
   (bind ?fase-actual nil)
   (progn$ (?pe ?ejs)
      (bind ?f (send ?pe get-fase))
      (if (neq ?f ?fase-actual) then
         (printout t "  " (upcase ?f) crlf)
         (bind ?fase-actual ?f))
      (imprimir-ejercicio ?pe))
   ;; REF10: comprobaciones de la sesion
   (if (> (abs (- ?t ?dur)) 5) then
      (printout t "  AVISO: la sesion dura " ?t " min y deberia durar " ?dur " +-5" crlf))
   (if (< (length$ (fases-presentes ?ejs)) 3) then
      (printout t "  AVISO: falta alguna fase (hay: " (implode$ (fases-presentes ?ejs)) ")" crlf))
   (assert (impreso (elemento ?s))))
