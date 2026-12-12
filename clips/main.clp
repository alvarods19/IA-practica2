;;; ===========================================================================
;;; main.clp - Modulo MAIN y hechos intermedios (deftemplates)  [v2]
;;;
;;; Orden de carga (ver run.clp):
;;;   main.clp -> ontologia.clp -> instancias.clp -> reglas.clp
;;; MAIN exporta todo, asi las clases, plantillas y funciones se ven desde
;;; todos los modulos.
;;;
;;; Las conclusiones intermedias son deftemplates, no clases de la ontologia:
;;; describen el razonamiento sobre una persona concreta, no el dominio.
;;; Las heuristicas se citan con el codigo de la regla (AHn, REFn) y con el
;;; de la entrevista con el experto (Hn, ver experto/).
;;; ===========================================================================

(defmodule MAIN (export ?ALL))

;;; ---------------------------------------------------------------------------
;;; Perfil abstracto (resultado de la ABSTRACCION)
;;; Describe a la persona; no decide nada sobre los ejercicios.
;;; Cada atributo empieza en 'desconocido' y lo rellena una regla.
;;; ---------------------------------------------------------------------------
(deftemplate MAIN::perfil
   ;; 65-74 / 75-84 / 85 o mas
   (slot franja_edad (type SYMBOL)
      (allowed-symbols desconocido joven avanzada muy_avanzada))
   ;; a partir del Borg (6-20) que nota al caminar 10 min a paso normal
   (slot tolerancia_esfuerzo (type SYMBOL)
      (allowed-symbols desconocido muy_baja baja media alta))
   (slot imc (type SYMBOL)
      (allowed-symbols desconocido delgado saludable sobrepeso obesidad))
   (slot riesgo_caidas (type SYMBOL)
      (allowed-symbols desconocido bajo medio alto))
   (slot capacidad_funcional (type SYMBOL)
      (allowed-symbols desconocido muy_baja baja media alta))
   (slot riesgo_clinico (type SYMBOL)
      (allowed-symbols desconocido bajo medio alto))
   ;; cuanto impacto aguantan sus articulaciones y huesos
   (slot tolerancia_impacto (type SYMBOL)
      (allowed-symbols desconocido nula baja normal))
   (multislot grupos_patologicos (type SYMBOL)
      (allowed-symbols cardiorrespiratorio metabolico osteoarticular))
   (slot perfil_fragilidad (type SYMBOL)
      (allowed-symbols desconocido no_fragil pre_fragil fragil))
   ;; si se sostiene de pie con seguridad (D2: antes 'necesita_apoyo')
   (slot estabilidad (type SYMBOL)
      (allowed-symbols desconocido estable inestable no_se_sostiene)))

;;; ---------------------------------------------------------------------------
;;; Solucion abstracta (resultado de la ASOCIACION HEURISTICA)
;;; ---------------------------------------------------------------------------
(deftemplate MAIN::solucion
   ;; programa: se genera un programa; derivar: se deriva al medico (H1, H2, H20)
   (slot opcion (type SYMBOL) (allowed-symbols desconocido programa derivar))
   (multislot motivos_derivacion (type STRING))
   (slot nivel (type SYMBOL)
      (allowed-symbols desconocido inicial mejora mantenimiento))
   ;; sesiones con calentamiento, parte principal y estiramientos
   (slot sesiones_completas (type INTEGER) (default 0))
   ;; dias ligeros: actividad suave + movilidad, 30 min (H37, H38)
   (slot sesiones_ligeras (type INTEGER) (default 0))
   (slot duracion_sesion (type INTEGER) (default 0))
   ;; rango de esfuerzo objetivo en la escala de Borg 6-20 (H29)
   (slot borg_min (type INTEGER) (default 0))
   (slot borg_max (type INTEGER) (default 0))
   ;; intensidad maxima de los ejercicios (0 ligera, 1 moderada, 2 vigorosa)
   (slot intensidad_maxima (type INTEGER) (default 0))
   ;; cuanto cambian las sesiones de la semana entre si (H46)
   (slot variedad (type SYMBOL) (allowed-symbols desconocido baja alta))
   (slot semanas_revision (type INTEGER) (default 0))
   ;; reglas de ajuste ya aplicadas, para no aplicarlas dos veces
   (multislot ajustes (type SYMBOL)))

;;; Objetivo prioritario con su peso: 3 = alta, 2 = general, 1 = secundaria/minimo
(deftemplate MAIN::objetivo-prioritario
   (slot objetivo (type INSTANCE))
   (slot peso (type INTEGER))
   (multislot motivos (type SYMBOL)))

;;; Bloque de la parte principal de las sesiones completas: en que orden va
;;; cada objetivo (H42) y que porcentaje del tiempo se lleva (H43)
(deftemplate MAIN::bloque-principal
   (slot orden (type INTEGER))
   (slot objetivo (type INSTANCE))
   (slot porcentaje (type INTEGER) (default 0)))

;;; ---------------------------------------------------------------------------
;;; Refinamiento
;;; ---------------------------------------------------------------------------
;;; Un ejercicio del catalogo candidato a entrar en el programa
(deftemplate MAIN::candidato
   (slot ejercicio (type INSTANCE))
   (slot valido (type SYMBOL) (allowed-symbols si no))
   (slot motivo_descarte (type STRING) (default ""))
   (slot puntuacion (type INTEGER) (default 0))
   ;; reglas de puntuacion ya aplicadas (explican la puntuacion)
   (multislot motivos (type SYMBOL))
   (slot veces_usado (type INTEGER) (default 0)))

;;; Dia de la semana que todavia no tiene sesion
(deftemplate MAIN::dia-pendiente
   (slot dia (type INTEGER))
   (slot tipo (type SYMBOL) (allowed-symbols completa ligera)))

;;; Estado del montaje de la sesion en curso (solo hay uno a la vez)
(deftemplate MAIN::montaje
   (slot sesion (type INSTANCE))
   (slot tipo (type SYMBOL) (allowed-symbols completa ligera))
   ;; minutos que tiene que durar esta sesion
   (slot duracion (type INTEGER))
   (slot fase (type SYMBOL) (allowed-symbols calentamiento principal estiramiento))
   ;; objetivo del bloque actual de la parte principal (nil fuera de ella)
   (slot bloque (type SYMBOL INSTANCE-NAME) (default nil))
   (slot orden (type INTEGER) (default 0))
   ;; minutos acumulados de la sesion que hay que alcanzar en esta fase o bloque
   (slot limite (type INTEGER))
   ;; minutos acumulados de la sesion
   (slot total (type INTEGER) (default 0))
   ;; ejercicios anadidos en la fase o bloque actual
   (slot n_fase (type INTEGER) (default 0))
   ;; ejercicios ya usados en esta sesion
   (multislot usados (type INSTANCE)))

;;; ---------------------------------------------------------------------------
;;; Control
;;; ---------------------------------------------------------------------------
(deftemplate MAIN::pregunta-hecha
   (slot tema (type SYMBOL)))

(deftemplate MAIN::impreso
   (slot elemento))

;;; Arranque: fija el orden de las fases del metodo de clasificacion heuristica
(defrule MAIN::inicio
   =>
   (printout t crlf
      "=====================================================" crlf
      "  Programa de ejercicio para personas mayores (v2)  " crlf
      "=====================================================" crlf crlf)
   (focus PREGUNTAS ABSTRACCION ASOCIACION FILTRADO PUNTUACION MONTAJE SALIDA))
