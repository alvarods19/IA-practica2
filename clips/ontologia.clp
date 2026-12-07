;;; ===========================================================================
;;; ontologia.clp - Clases de la ontologia (v1 del prototipo)
;;;
;;; Traduccion a COOL de la ontologia de Protege (ontologia/ontologia.owl).
;;; Si regeneráis este fichero con owl2clips, revisad a mano lo que el
;;; conversor no sabe hacer (ver ontologia/README.md, paso 8):
;;;   - slot simple vs multislot (owl2clips genera todo como multislot)
;;;   - valores permitidos (allowed-symbols) y rangos (range)
;;;
;;; Convenciones:
;;;   - Los nombres de clases y slots son los mismos que en Protege.
;;;   - Las relaciones entre clases son slots de tipo INSTANCE.
;;;   - Los enumerados son slots SYMBOL con allowed-symbols.
;;; ===========================================================================

;;; ---------------------------------------------------------------------------
;;; ENFERMEDADES
;;; La jerarquia permite razonar por grupo patologico con (is-a ...).
;;; ---------------------------------------------------------------------------
(defclass Enfermedad "Enfermedad cronica que condiciona el ejercicio"
   (is-a USER)
   (role concrete)
   (pattern-match reactive)
   (slot nombre (type STRING) (create-accessor read-write)))

(defclass Cardiorrespiratoria "Enfermedades del corazon, la circulacion o la respiracion"
   (is-a Enfermedad)
   (role concrete)
   (pattern-match reactive))

(defclass Metabolica "Enfermedades metabolicas (diabetes, colesterol...)"
   (is-a Enfermedad)
   (role concrete)
   (pattern-match reactive))

(defclass Osteoarticular "Enfermedades de huesos, articulaciones o musculos"
   (is-a Enfermedad)
   (role concrete)
   (pattern-match reactive))

;;; ---------------------------------------------------------------------------
;;; PADECIMIENTO: relacion reificada Persona-Enfermedad con su gravedad.
;;; La gravedad es de la persona, no de la enfermedad.
;;; ---------------------------------------------------------------------------
(defclass Padecimiento "Una enfermedad concreta que tiene una persona, con su gravedad"
   (is-a USER)
   (role concrete)
   (pattern-match reactive)
   (slot enfermedad (type INSTANCE) (create-accessor read-write))
   ;; 0 = controlada, 1 = leve, 2 = moderada, 3 = grave
   (slot gravedad (type INTEGER) (range 0 3) (default 0) (create-accessor read-write)))

;;; ---------------------------------------------------------------------------
;;; OBJETIVO: resistencia, fortalecimiento_muscular, equilibrio, flexibilidad
;;; (son instancias, no un enumerado)
;;; ---------------------------------------------------------------------------
(defclass Objetivo "Capacidad fisica que trabaja un ejercicio"
   (is-a USER)
   (role concrete)
   (pattern-match reactive)
   (slot nombre (type STRING) (create-accessor read-write))
   (multislot beneficia_a (type INSTANCE) (create-accessor read-write)))

;;; ---------------------------------------------------------------------------
;;; EJERCICIO: catalogo. Solo propiedades intrinsecas del ejercicio.
;;; Lo que depende de la persona (series, fase en la que se usa...) va en
;;; EjercicioPrescrito.
;;; ---------------------------------------------------------------------------
(defclass Ejercicio "Ejercicio del catalogo"
   (is-a USER)
   (role concrete)
   (pattern-match reactive)
   (slot nombre (type STRING) (create-accessor read-write))
   (slot descripcion (type STRING) (create-accessor read-write))
   ;; fases de la sesion en las que se puede usar
   (multislot fases_posibles (type SYMBOL)
      (allowed-symbols calentamiento principal estiramiento)
      (create-accessor read-write))
   ;; 0 baja, 1 media, 2 alta
   (slot intensidad (type INTEGER) (range 0 2) (create-accessor read-write))
   ;; duracion de un bloque del ejercicio, en minutos
   (slot duracion_base (type INTEGER) (range 1 60) (create-accessor read-write))
   ;; repeticiones por serie; 0 = el ejercicio se hace por tiempo
   (slot repeticiones_base (type INTEGER) (range 0 50) (default 0) (create-accessor read-write))
   ;; partes del cuerpo que hay que poder mover. Vacio = vale con muy poca movilidad
   (multislot zonas_requeridas (type SYMBOL)
      (allowed-symbols tren_superior tren_inferior)
      (create-accessor read-write))
   (slot posicion (type SYMBOL)
      (allowed-symbols sentado apoyo_estable de_pie)
      (create-accessor read-write))
   (slot impacto (type SYMBOL)
      (allowed-symbols nulo bajo alto)
      (create-accessor read-write))
   (multislot trabaja_objetivo (type INSTANCE) (create-accessor read-write))
   (multislot indicado_para (type INSTANCE) (create-accessor read-write))
   (multislot contraindicado_para (type INSTANCE) (create-accessor read-write)))

;;; ---------------------------------------------------------------------------
;;; PERSONA
;;; ---------------------------------------------------------------------------
(defclass Persona "Persona de 65 o mas anos que pide el programa"
   (is-a USER)
   (role concrete)
   (pattern-match reactive)
   (slot edad (type INTEGER) (range 65 120) (create-accessor read-write))
   (slot altura_cm (type INTEGER) (range 100 220) (create-accessor read-write))
   (slot peso_kg (type FLOAT) (range 30.0 250.0) (create-accessor read-write))
   ;; partes del cuerpo que puede mover: (tren_superior tren_inferior) = completa
   (multislot zonas_moviles (type SYMBOL)
      (allowed-symbols tren_superior tren_inferior)
      (create-accessor read-write))
   (slot nivel_de_forma (type SYMBOL)
      (allowed-symbols sedentario moderado activo)
      (create-accessor read-write))
   ;; Borg CR-10 (0-10) percibido tras caminar 10 min a paso normal
   (slot nivel_borg (type INTEGER) (range 0 10) (create-accessor read-write))
   ;; caidas en los ultimos 12 meses
   (slot num_caidas (type INTEGER) (range 0 50) (default 0) (create-accessor read-write))
   (multislot padece (type INSTANCE) (create-accessor read-write)))

;;; ---------------------------------------------------------------------------
;;; SALIDA: Programa -> Sesion -> EjercicioPrescrito -> Ejercicio
;;; ---------------------------------------------------------------------------
(defclass Programa "Programa semanal de ejercicio generado para una persona"
   (is-a USER)
   (role concrete)
   (pattern-match reactive)
   (slot para (type INSTANCE) (create-accessor read-write))
   (slot nivel (type SYMBOL)
      (allowed-symbols inicial mejora mantenimiento)
      (create-accessor read-write))
   (slot dias_por_semana (type INTEGER) (range 3 7) (create-accessor read-write))
   (slot duracion_sesion (type INTEGER) (range 30 90) (create-accessor read-write))
   (slot intensidad_maxima (type INTEGER) (range 0 2) (create-accessor read-write))
   (multislot sesiones (type INSTANCE) (create-accessor read-write)))

(defclass Sesion "Sesion de un dia de la semana"
   (is-a USER)
   (role concrete)
   (pattern-match reactive)
   ;; 0 = lunes ... 6 = domingo
   (slot dia_semana (type INTEGER) (range 0 6) (create-accessor read-write))
   (slot duracion_total (type INTEGER) (default 0) (create-accessor read-write))
   (multislot ejercicios (type INSTANCE) (create-accessor read-write)))

(defclass EjercicioPrescrito "Un ejercicio del catalogo con los parametros para esta persona"
   (is-a USER)
   (role concrete)
   (pattern-match reactive)
   (slot ejercicio (type INSTANCE) (create-accessor read-write))
   (slot fase (type SYMBOL)
      (allowed-symbols calentamiento principal estiramiento)
      (create-accessor read-write))
   ;; minutos
   (slot duracion (type INTEGER) (create-accessor read-write))
   ;; 0 si el ejercicio es por tiempo
   (slot series (type INTEGER) (default 0) (create-accessor read-write))
   (slot repeticiones (type INTEGER) (default 0) (create-accessor read-write)))
