;;; ===========================================================================
;;; main.clp - Modulo MAIN y hechos intermedios (deftemplates)
;;;
;;; Orden de carga (ver run.clp):
;;;   main.clp -> ontologia.clp -> instancias.clp -> reglas.clp
;;; MAIN exporta todo, asi las clases, plantillas y funciones se ven desde
;;; todos los modulos.
;;; ===========================================================================

(defmodule MAIN (export ?ALL))

;;; ---------------------------------------------------------------------------
;;; Perfil abstracto (resultado de la ABSTRACCION)
;;; Cada atributo empieza en 'desconocido' y lo rellena una regla.
;;; ---------------------------------------------------------------------------
(deftemplate MAIN::perfil
   (slot franja_edad (type SYMBOL)
      (allowed-symbols desconocido joven avanzada muy_avanzada))
   (slot tolerancia_esfuerzo (type SYMBOL)
      (allowed-symbols desconocido baja media alta))
   (slot imc (type SYMBOL)
      (allowed-symbols desconocido delgado saludable sobrepeso obesidad))
   (slot riesgo_caidas (type SYMBOL)
      (allowed-symbols desconocido bajo medio alto))
   (slot capacidad_funcional (type SYMBOL)
      (allowed-symbols desconocido muy_baja baja media alta))
   (slot riesgo_clinico (type SYMBOL)
      (allowed-symbols desconocido bajo medio alto))
   (slot tolerancia_impacto (type SYMBOL)
      (allowed-symbols desconocido nula baja normal))
   (multislot grupos_patologicos (type SYMBOL)
      (allowed-symbols cardiorrespiratorio metabolico osteoarticular))
   (slot perfil_fragilidad (type SYMBOL)
      (allowed-symbols desconocido no_fragil pre_fragil fragil))
   (slot necesita_apoyo (type SYMBOL)
      (allowed-symbols desconocido ninguno apoyo_estable sentado)))

;;; ---------------------------------------------------------------------------
;;; Solucion abstracta (resultado de la ASOCIACION HEURISTICA)
;;; ---------------------------------------------------------------------------
(deftemplate MAIN::solucion
   (slot nivel (type SYMBOL)
      (allowed-symbols desconocido inicial mejora mantenimiento))
   (slot dias_por_semana (type INTEGER) (default 0))
   (slot duracion_sesion (type INTEGER) (default 0))
   (slot intensidad_maxima (type INTEGER) (default 0))
   ;; reglas de ajuste ya aplicadas (AH4, AH5), para no aplicarlas dos veces
   (multislot ajustes (type SYMBOL)))

;;; Objetivo prioritario con su peso: 3 = alta, 2 = general, 1 = secundaria/minimo
(deftemplate MAIN::objetivo-prioritario
   (slot objetivo (type INSTANCE))
   (slot peso (type INTEGER))
   (multislot motivos (type SYMBOL)))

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
   (slot dia (type INTEGER)))

;;; Estado del montaje de la sesion en curso (solo hay uno a la vez)
(deftemplate MAIN::montaje
   (slot sesion (type INSTANCE))
   (slot fase (type SYMBOL) (allowed-symbols calentamiento principal estiramiento))
   ;; minutos acumulados de la sesion que hay que alcanzar en esta fase
   (slot limite (type INTEGER))
   ;; minutos acumulados de la sesion
   (slot total (type INTEGER) (default 0))
   ;; ejercicios anadidos en la fase actual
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
      "  Programa de ejercicio para personas mayores (v1)  " crlf
      "=====================================================" crlf crlf)
   (focus PREGUNTAS ABSTRACCION ASOCIACION FILTRADO PUNTUACION MONTAJE SALIDA))
