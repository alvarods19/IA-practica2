;;; ===========================================================================
;;; ontologia.clp - Clases de la ontologia  [v2]
;;;
;;; Traduccion a COOL de la ontologia de Protege (ontologia/ontologia_practica2.rdf).
;;; Si regeneras este fichero con owl2clips, revisa a mano lo que el
;;; conversor no sabe hacer (ver ontologia/README.md):
;;;   - slot simple vs multislot (owl2clips genera todo como multislot)
;;;   - valores permitidos (allowed-symbols), rangos (range) y valores por defecto
;;;
;;; Convenciones:
;;;   - Los nombres de clases y slots son los mismos que en Protege.
;;;   - Las relaciones entre clases son slots de tipo INSTANCE.
;;;   - Los enumerados son slots SYMBOL con allowed-symbols.
;;; ===========================================================================

;;; ---------------------------------------------------------------------------
;;; ENFERMEDADES
;;; El grupo patologico es un atributo, no una subclase: los grupos no tienen
;;; propiedades propias que los distingan (ver informe/registro-decisiones.md, D1).
;;; ---------------------------------------------------------------------------
(defclass Enfermedad "Enfermedad cronica que condiciona el ejercicio"
   (is-a USER)
   (role concrete)
   (pattern-match reactive)
   (slot nombre (type STRING) (create-accessor read-write))
   ;; una enfermedad pertenece a un solo grupo (propiedad funcional en Protege)
   (slot grupo_patologico (type SYMBOL)
      (allowed-symbols cardiorrespiratorio metabolico osteoarticular)
      (create-accessor read-write))
   ;; esfuerzo maximo recomendado con esta enfermedad (Borg 6-20). 20 = sin limite propio (H29)
   (slot borg_maximo (type INTEGER) (range 6 20) (default 20) (create-accessor read-write))
   ;; aviso que se da a la persona con el programa (H60). "" = ninguno
   (slot aviso (type STRING) (default "") (create-accessor read-write)))

;;; ---------------------------------------------------------------------------
;;; PADECIMIENTO: relacion reificada Persona-Enfermedad con su gravedad.
;;; La gravedad es de la persona, no de la enfermedad.
;;; ---------------------------------------------------------------------------
(defclass Padecimiento "Una enfermedad concreta que tiene una persona, con su gravedad"
   (is-a USER)
   (role concrete)
   (pattern-match reactive)
   (slot enfermedad (type INSTANCE) (create-accessor read-write))
   ;; 0 = controlada, 1 = leve, 2 = moderada, 3 = grave o no controlada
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
   ;; 0 ligera (Borg 12 o menos), 1 moderada (Borg 13), 2 vigorosa (Borg 14 o mas)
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
   ;; material o instalacion necesarios, ademas de una silla (H54). Vacio = ninguno
   (multislot material (type SYMBOL)
      (allowed-symbols pesas banda_elastica bicicleta_estatica piscina)
      (create-accessor read-write))
   (multislot trabaja_objetivo (type INSTANCE) (create-accessor read-write))
   (multislot indicado_para (type INSTANCE) (create-accessor read-write))
   (multislot contraindicado_para (type INSTANCE) (create-accessor read-write)))

;;; ---------------------------------------------------------------------------
;;; ACTIVIDAD: actividad o deporte (caminar, natacion, baile...) que puede
;;; ocupar la parte principal o un dia ligero. Es subclase de Ejercicio porque
;;; comparte todas sus propiedades y tiene una propia: si se hace en grupo.
;;; ---------------------------------------------------------------------------
(defclass Actividad "Actividad o deporte que complementa o sustituye ejercicios"
   (is-a Ejercicio)
   (role concrete)
   (pattern-match reactive)
   ;; en grupo o con monitor: da supervision y compania (H17, H23)
   (slot en_grupo (type SYMBOL) (allowed-symbols no si) (create-accessor read-write)))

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
   ;; Borg 6-20 percibido tras caminar 10 min a paso normal
   (slot nivel_borg (type INTEGER) (range 6 20) (create-accessor read-write))
   ;; caidas en los ultimos 12 meses
   (slot num_caidas (type INTEGER) (range 0 50) (default 0) (create-accessor read-write))
   ;; dolor en el pecho, mareo o perdida de conocimiento con el esfuerzo (PAR-Q, H1)
   (slot sintomas_alarma (type SYMBOL) (allowed-symbols no si) (create-accessor read-write))
   ;; material o instalaciones de que dispone, ademas de una silla
   (multislot material_disponible (type SYMBOL)
      (allowed-symbols pesas banda_elastica bicicleta_estatica piscina)
      (create-accessor read-write))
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
   ;; total de dias con sesion (completas + ligeras)
   (slot dias_por_semana (type INTEGER) (range 3 7) (create-accessor read-write))
   ;; duracion de las sesiones completas
   (slot duracion_sesion (type INTEGER) (range 30 90) (create-accessor read-write))
   (slot intensidad_maxima (type INTEGER) (range 0 2) (create-accessor read-write))
   ;; esfuerzo objetivo de la parte principal, escala de Borg 6-20
   (slot borg_min (type INTEGER) (range 6 20) (create-accessor read-write))
   (slot borg_max (type INTEGER) (range 6 20) (create-accessor read-write))
   ;; cuando hay que volver a evaluar a la persona y rehacer el programa
   (slot semanas_revision (type INTEGER) (create-accessor read-write))
   (multislot sesiones (type INSTANCE) (create-accessor read-write)))

(defclass Sesion "Sesion de un dia de la semana"
   (is-a USER)
   (role concrete)
   (pattern-match reactive)
   ;; 0 = lunes ... 6 = domingo
   (slot dia_semana (type INTEGER) (range 0 6) (create-accessor read-write))
   ;; completa: calentamiento + principal + estiramientos; ligera: actividad suave
   (slot tipo (type SYMBOL) (allowed-symbols completa ligera) (create-accessor read-write))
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
