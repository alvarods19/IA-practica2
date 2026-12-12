;;; ===========================================================================
;;; instancias.clp - Instancias de la ontologia  [v2]
;;;
;;; 8 enfermedades, 4 objetivos, 39 ejercicios y 8 actividades (47 en el catalogo).
;;; Las reglas NO dependen de los nombres de instancia ([hipertension]...):
;;; usan las clases y los slots (nombre, grupo_patologico...).
;;;
;;; De donde sale cada dato (ver experto/):
;;;   - enfermedades: las imprescindibles del experto que encajan en los tres
;;;     grupos patologicos; la obesidad no es instancia porque sale del IMC
;;;   - borg_maximo y aviso de cada enfermedad: H29 y H60
;;;   - contraindicaciones: marcas de exclusion de H47 (V = Valsalva o carga
;;;     sobre la cabeza; I = impacto; R = flexion profunda de rodilla;
;;;     FC = flexion o rotacion de columna; G = giros)
;;;   - ejercicios de fuerza: bloques A y B del experto (silla, rodilla,
;;;     flexion plantar, brazos, cadera...); de equilibrio: progresion con apoyo
;;;   - actividades: lista del experto (2.4) y del enunciado (golf, natacion, caminar)
;;; ===========================================================================

(definstances ontologia

   ;; ------------------------------------------------------------------ ENFERMEDADES
   ([hipertension] of Enfermedad (grupo_patologico cardiorrespiratorio) (nombre "Hipertension arterial")
      (borg_maximo 13)
      (aviso "No haga la sesion si la tension es de 160/100 o mas. No aguante la respiracion al hacer fuerza."))
   ([cardiopatia] of Enfermedad (grupo_patologico cardiorrespiratorio) (nombre "Cardiopatia isquemica")
      (borg_maximo 13)
      (aviso "Lleve siempre su medicacion de rescate. Pare si nota dolor u opresion en el pecho."))
   ([epoc] of Enfermedad (grupo_patologico cardiorrespiratorio) (nombre "EPOC")
      (borg_maximo 14)
      (aviso "Lleve el inhalador. Pare si le falta el aire hasta no poder hablar."))
   ([diabetes] of Enfermedad (grupo_patologico metabolico) (nombre "Diabetes tipo 2")
      (aviso "Mida la glucosa antes: con menos de 100 tome algo de azucar; con mas de 250 no haga la sesion. Revise sus pies."))
   ([colesterol] of Enfermedad (grupo_patologico metabolico) (nombre "Colesterol alto"))
   ([osteoporosis] of Enfermedad (grupo_patologico osteoarticular) (nombre "Osteoporosis")
      (aviso "No doble ni gire la espalda cargando peso. Evite saltos y golpes."))
   ([artrosis] of Enfermedad (grupo_patologico osteoarticular) (nombre "Artrosis (rodilla o cadera)")
      (aviso "No doble del todo las rodillas. Si la articulacion le duele mas de 2 horas despues, haga menos repeticiones."))
   ([lumbalgia] of Enfermedad (grupo_patologico osteoarticular) (nombre "Dolor lumbar cronico")
      (aviso "Mantenga la espalda recta y no haga movimientos bruscos."))

   ;; ------------------------------------------------------------------ OBJETIVOS
   ;; beneficia_a recoge H33: cardiorrespiratorio y metabolico -> resistencia;
   ;; osteoarticular y diabetes -> fuerza; osteoporosis -> equilibrio (caidas)
   ([obj_resistencia] of Objetivo
      (nombre "resistencia")
      (beneficia_a [hipertension] [cardiopatia] [epoc] [diabetes] [colesterol]))
   ([obj_fortalecimiento] of Objetivo
      (nombre "fortalecimiento_muscular")
      (beneficia_a [diabetes] [osteoporosis] [artrosis] [lumbalgia]))
   ([obj_equilibrio] of Objetivo
      (nombre "equilibrio")
      (beneficia_a [osteoporosis]))
   ([obj_flexibilidad] of Objetivo
      (nombre "flexibilidad")
      (beneficia_a [osteoporosis] [artrosis] [lumbalgia]))

   ;; ------------------------------------------------------------------ CALENTAMIENTO
   ([ej_movilidad_sentado] of Ejercicio
      (nombre "Movilidad articular sentado")
      (descripcion "Circulos lentos de cuello, hombros, munecas y tobillos sentado en una silla")
      (fases_posibles calentamiento) (intensidad 0) (duracion_base 5)
      (zonas_requeridas) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_flexibilidad]) (indicado_para [artrosis]))

   ([ej_respiracion] of Ejercicio
      (nombre "Respiracion diafragmatica")
      (descripcion "Inspirar por la nariz hinchando el abdomen y espirar lento por la boca")
      (fases_posibles calentamiento estiramiento) (intensidad 0) (duracion_base 3)
      (zonas_requeridas) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_resistencia]) (indicado_para [epoc] [hipertension]))

   ([ej_brazos_sentado] of Ejercicio
      (nombre "Circulos de brazos sentado")
      (descripcion "Circulos amplios con los brazos hacia delante y hacia atras")
      (fases_posibles calentamiento) (intensidad 0) (duracion_base 4)
      (zonas_requeridas tren_superior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_flexibilidad]))

   ([ej_marcha_sitio] of Ejercicio
      (nombre "Marcha en el sitio con apoyo")
      (descripcion "Levantar las rodillas alternativamente, con una mano en el respaldo de una silla")
      (fases_posibles calentamiento) (intensidad 0) (duracion_base 5)
      (zonas_requeridas tren_inferior) (posicion apoyo_estable) (impacto bajo)
      (trabaja_objetivo [obj_resistencia] [obj_equilibrio]))

   ([ej_caminar_suave] of Ejercicio
      (nombre "Caminar a ritmo suave")
      (descripcion "Caminar a un ritmo que permita hablar sin esfuerzo")
      (fases_posibles calentamiento principal) (intensidad 0) (duracion_base 10)
      (zonas_requeridas tren_inferior) (posicion de_pie) (impacto bajo)
      (trabaja_objetivo [obj_resistencia]) (indicado_para [hipertension] [diabetes] [colesterol]))

   ([ej_pedaleo_sentado] of Ejercicio
      (nombre "Pedaleo sentado")
      (descripcion "Sentado, mover las piernas como si se pedaleara, sin resistencia")
      (fases_posibles calentamiento principal) (intensidad 0) (duracion_base 8)
      (zonas_requeridas tren_inferior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_resistencia]) (indicado_para [artrosis] [diabetes]))

   ([ej_marcha_sentado] of Ejercicio
      (nombre "Marcha sentado")
      (descripcion "Sentado, levantar las rodillas alternativamente como si caminara, moviendo tambien los brazos")
      (fases_posibles calentamiento principal) (intensidad 0) (duracion_base 5)
      (zonas_requeridas tren_inferior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_resistencia]) (indicado_para [epoc]))

   ;; ------------------------------------------------------------------ PRINCIPAL: resistencia
   ([ej_caminar_ligero] of Ejercicio
      (nombre "Caminar a paso ligero")
      (descripcion "Caminar a un ritmo que cueste algo hablar")
      (fases_posibles principal) (intensidad 1) (duracion_base 15)
      (zonas_requeridas tren_inferior) (posicion de_pie) (impacto bajo)
      (trabaja_objetivo [obj_resistencia])
      (indicado_para [hipertension] [diabetes] [colesterol] [osteoporosis]))

   ([ej_bici_estatica] of Ejercicio
      (nombre "Bicicleta estatica")
      (descripcion "Pedalear con resistencia suave a ritmo constante")
      (fases_posibles principal) (intensidad 1) (duracion_base 15)
      (zonas_requeridas tren_inferior) (posicion sentado) (impacto nulo)
      (material bicicleta_estatica)
      (trabaja_objetivo [obj_resistencia]) (indicado_para [artrosis] [diabetes] [hipertension]))

   ([ej_aerobic_brazos] of Ejercicio
      (nombre "Aerobic de brazos sentado")
      (descripcion "Golpes al aire y elevaciones de brazos alternas a ritmo continuo")
      (fases_posibles principal) (intensidad 0) (duracion_base 10)
      (zonas_requeridas tren_superior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_resistencia]) (indicado_para [hipertension] [diabetes]))

   ([ej_trote_suave] of Ejercicio
      (nombre "Trote suave")
      (descripcion "Trote lento en terreno llano")
      (fases_posibles principal) (intensidad 2) (duracion_base 15)
      (zonas_requeridas tren_inferior) (posicion de_pie) (impacto alto)
      (trabaja_objetivo [obj_resistencia])
      (contraindicado_para [osteoporosis] [artrosis] [cardiopatia]))

   ([ej_step] of Ejercicio
      (nombre "Subir y bajar un escalon")
      (descripcion "Subir y bajar un escalon de 15-20 cm alternando la pierna")
      (fases_posibles principal) (intensidad 2) (duracion_base 10)
      (zonas_requeridas tren_inferior) (posicion de_pie) (impacto alto)
      (trabaja_objetivo [obj_resistencia] [obj_fortalecimiento])
      (contraindicado_para [osteoporosis] [artrosis]))

   ;; ------------------------------------------------------------------ PRINCIPAL: fuerza
   ;; Bloques A y B del experto. Sin pesas se hacen con botellas de agua de 0,5 l (H54).
   ([ej_sentarse_levantarse] of Ejercicio
      (nombre "Sentarse y levantarse de la silla")
      (descripcion "Levantarse de una silla sin usar los brazos (o con ellos si hace falta) y volver a sentarse despacio")
      (fases_posibles principal) (intensidad 0) (duracion_base 4) (repeticiones_base 10)
      (zonas_requeridas tren_inferior) (posicion apoyo_estable) (impacto nulo)
      (trabaja_objetivo [obj_fortalecimiento] [obj_equilibrio])
      (indicado_para [osteoporosis] [diabetes]))

   ([ej_puntillas] of Ejercicio
      (nombre "Elevacion de talones con apoyo")
      (descripcion "De pie agarrado al respaldo de una silla, subir a puntillas y bajar despacio")
      (fases_posibles principal) (intensidad 0) (duracion_base 4) (repeticiones_base 12)
      (zonas_requeridas tren_inferior) (posicion apoyo_estable) (impacto nulo)
      (trabaja_objetivo [obj_fortalecimiento] [obj_equilibrio])
      (indicado_para [osteoporosis]))

   ([ej_extension_rodilla] of Ejercicio
      (nombre "Extension de rodilla sentado")
      (descripcion "Sentado, estirar una pierna hasta dejarla recta, mantener 2 s y bajar")
      (fases_posibles principal) (intensidad 0) (duracion_base 4) (repeticiones_base 10)
      (zonas_requeridas tren_inferior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_fortalecimiento]) (indicado_para [artrosis]))

   ([ej_extension_cadera] of Ejercicio
      (nombre "Extension de cadera con apoyo")
      (descripcion "De pie agarrado al respaldo de una silla, llevar una pierna recta hacia atras sin inclinar el tronco")
      (fases_posibles principal) (intensidad 0) (duracion_base 4) (repeticiones_base 10)
      (zonas_requeridas tren_inferior) (posicion apoyo_estable) (impacto nulo)
      (trabaja_objetivo [obj_fortalecimiento] [obj_equilibrio])
      (indicado_para [osteoporosis]))

   ([ej_abduccion_cadera] of Ejercicio
      (nombre "Elevacion lateral de pierna con apoyo")
      (descripcion "De pie agarrado a una silla, separar una pierna hacia el lado y volver despacio")
      (fases_posibles principal) (intensidad 0) (duracion_base 4) (repeticiones_base 10)
      (zonas_requeridas tren_inferior) (posicion apoyo_estable) (impacto nulo)
      (trabaja_objetivo [obj_fortalecimiento] [obj_equilibrio])
      (indicado_para [artrosis]))

   ([ej_elevacion_lateral_brazos] of Ejercicio
      (nombre "Elevacion lateral de brazos sentado")
      (descripcion "Sentado, subir los brazos hacia los lados hasta la altura de los hombros, con una botella de agua en cada mano")
      (fases_posibles principal) (intensidad 0) (duracion_base 4) (repeticiones_base 10)
      (zonas_requeridas tren_superior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_fortalecimiento]) (indicado_para [osteoporosis]))

   ([ej_flexion_hombros] of Ejercicio
      (nombre "Elevacion frontal de brazos sentado")
      (descripcion "Sentado, subir los brazos estirados por delante hasta la altura de los hombros y bajar despacio")
      (fases_posibles principal) (intensidad 0) (duracion_base 4) (repeticiones_base 10)
      (zonas_requeridas tren_superior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_fortalecimiento] [obj_flexibilidad]))

   ([ej_biceps] of Ejercicio
      (nombre "Flexion de codos (biceps)")
      (descripcion "Sentado, doblar los codos subiendo una botella de agua o una mancuerna ligera hacia el hombro")
      (fases_posibles principal) (intensidad 0) (duracion_base 4) (repeticiones_base 12)
      (zonas_requeridas tren_superior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_fortalecimiento]))

   ([ej_triceps] of Ejercicio
      (nombre "Extension de codos (triceps)")
      (descripcion "Sentado, con los codos pegados al cuerpo, estirar los brazos hacia atras con una botella en cada mano")
      (fases_posibles principal) (intensidad 0) (duracion_base 4) (repeticiones_base 10)
      (zonas_requeridas tren_superior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_fortalecimiento]))

   ([ej_remo_banda] of Ejercicio
      (nombre "Remo con banda elastica sentado")
      (descripcion "Tirar de una banda elastica hacia el pecho juntando las escapulas")
      (fases_posibles principal) (intensidad 0) (duracion_base 4) (repeticiones_base 12)
      (zonas_requeridas tren_superior) (posicion sentado) (impacto nulo)
      (material banda_elastica)
      (trabaja_objetivo [obj_fortalecimiento]) (indicado_para [osteoporosis] [lumbalgia]))

   ([ej_flexion_pared] of Ejercicio
      (nombre "Flexiones contra la pared")
      (descripcion "De pie frente a la pared, flexionar los codos acercando el pecho y empujar")
      (fases_posibles principal) (intensidad 1) (duracion_base 4) (repeticiones_base 10)
      (zonas_requeridas tren_superior tren_inferior) (posicion de_pie) (impacto nulo)
      (trabaja_objetivo [obj_fortalecimiento]))

   ([ej_press_hombros] of Ejercicio
      (nombre "Press de hombros con mancuernas ligeras")
      (descripcion "Sentado, subir dos mancuernas ligeras por encima de la cabeza")
      (fases_posibles principal) (intensidad 1) (duracion_base 4) (repeticiones_base 12)
      (zonas_requeridas tren_superior) (posicion sentado) (impacto nulo)
      (material pesas)
      (trabaja_objetivo [obj_fortalecimiento])
      (contraindicado_para [hipertension] [cardiopatia] [epoc] [osteoporosis]))

   ([ej_sentadilla_peso] of Ejercicio
      (nombre "Sentadilla con peso")
      (descripcion "Sentadilla con mancuernas en las manos")
      (fases_posibles principal) (intensidad 2) (duracion_base 5) (repeticiones_base 12)
      (zonas_requeridas tren_superior tren_inferior) (posicion de_pie) (impacto bajo)
      (material pesas)
      (trabaja_objetivo [obj_fortalecimiento])
      (contraindicado_para [osteoporosis] [artrosis] [hipertension] [cardiopatia]))

   ;; ------------------------------------------------------------------ PRINCIPAL: equilibrio
   ;; Progresion del experto: sentado -> con apoyo -> sin apoyo
   ([ej_apoyo_unipodal] of Ejercicio
      (nombre "Apoyo sobre una pierna con apoyo")
      (descripcion "Agarrado a una silla, levantar un pie y mantener 10 s; cambiar de pierna")
      (fases_posibles principal) (intensidad 0) (duracion_base 5)
      (zonas_requeridas tren_inferior) (posicion apoyo_estable) (impacto nulo)
      (trabaja_objetivo [obj_equilibrio]) (indicado_para [osteoporosis]))

   ([ej_transferencia_peso] of Ejercicio
      (nombre "Transferencia de peso con apoyo")
      (descripcion "Con las manos en una silla, pasar el peso de una pierna a otra y de delante atras")
      (fases_posibles principal) (intensidad 0) (duracion_base 5)
      (zonas_requeridas tren_inferior) (posicion apoyo_estable) (impacto nulo)
      (trabaja_objetivo [obj_equilibrio]))

   ([ej_tandem_apoyo] of Ejercicio
      (nombre "Pie delante de pie con apoyo")
      (descripcion "De pie junto a una encimera, poner un pie justo delante del otro y mantener 10 s; cambiar de pie")
      (fases_posibles principal) (intensidad 0) (duracion_base 5)
      (zonas_requeridas tren_inferior) (posicion apoyo_estable) (impacto nulo)
      (trabaja_objetivo [obj_equilibrio]) (indicado_para [osteoporosis]))

   ([ej_marcha_lateral] of Ejercicio
      (nombre "Pasos laterales junto a la encimera")
      (descripcion "Agarrado a una encimera, dar pasos hacia un lado y volver")
      (fases_posibles principal) (intensidad 0) (duracion_base 5)
      (zonas_requeridas tren_inferior) (posicion apoyo_estable) (impacto bajo)
      (trabaja_objetivo [obj_equilibrio] [obj_resistencia]))

   ([ej_alcances_sentado] of Ejercicio
      (nombre "Alcances sentado")
      (descripcion "Sentado sin apoyar la espalda, alcanzar objetos a los lados y al frente")
      (fases_posibles principal) (intensidad 0) (duracion_base 5)
      (zonas_requeridas tren_superior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_equilibrio]) (indicado_para [lumbalgia]))

   ([ej_inclinaciones_sentado] of Ejercicio
      (nombre "Inclinaciones de tronco sentado")
      (descripcion "Sentado sin respaldo, inclinar el tronco despacio hacia delante y a los lados y volver al centro")
      (fases_posibles principal) (intensidad 0) (duracion_base 5)
      (zonas_requeridas) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_equilibrio])
      (contraindicado_para [osteoporosis]))

   ([ej_talon_punta] of Ejercicio
      (nombre "Caminar talon-punta")
      (descripcion "Caminar en linea recta poniendo el talon justo delante de la punta del otro pie")
      (fases_posibles principal) (intensidad 1) (duracion_base 5)
      (zonas_requeridas tren_inferior) (posicion de_pie) (impacto bajo)
      (trabaja_objetivo [obj_equilibrio]) (indicado_para [osteoporosis]))

   ;; ------------------------------------------------------------------ ESTIRAMIENTO
   ([ej_est_isquios] of Ejercicio
      (nombre "Estiramiento de isquiotibiales sentado")
      (descripcion "Sentado en el borde de la silla con una pierna estirada, inclinarse un poco hacia delante")
      (fases_posibles estiramiento) (intensidad 0) (duracion_base 3)
      (zonas_requeridas tren_inferior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_flexibilidad]) (indicado_para [artrosis] [lumbalgia]))

   ([ej_est_pectoral] of Ejercicio
      (nombre "Estiramiento de pecho y hombros")
      (descripcion "Entrelazar las manos detras de la espalda y abrir el pecho")
      (fases_posibles estiramiento) (intensidad 0) (duracion_base 3)
      (zonas_requeridas tren_superior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_flexibilidad]))

   ([ej_est_gemelos] of Ejercicio
      (nombre "Estiramiento de gemelos en la pared")
      (descripcion "Manos en la pared, una pierna atras con el talon en el suelo")
      (fases_posibles estiramiento) (intensidad 0) (duracion_base 3)
      (zonas_requeridas tren_inferior) (posicion apoyo_estable) (impacto nulo)
      (trabaja_objetivo [obj_flexibilidad]))

   ([ej_est_cuadriceps] of Ejercicio
      (nombre "Estiramiento de cuadriceps con apoyo")
      (descripcion "De pie agarrado a una silla, llevar el talon hacia el gluteo con ayuda de la mano o de una toalla")
      (fases_posibles estiramiento) (intensidad 0) (duracion_base 3)
      (zonas_requeridas tren_inferior) (posicion apoyo_estable) (impacto nulo)
      (trabaja_objetivo [obj_flexibilidad]) (indicado_para [artrosis]))

   ([ej_est_cuello] of Ejercicio
      (nombre "Estiramiento suave de cuello")
      (descripcion "Inclinar la cabeza hacia cada hombro y mantener 15 s")
      (fases_posibles estiramiento) (intensidad 0) (duracion_base 2)
      (zonas_requeridas) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_flexibilidad]))

   ([ej_est_triceps] of Ejercicio
      (nombre "Estiramiento de brazos por detras")
      (descripcion "Llevar una mano a la espalda por encima del hombro y empujar suave el codo con la otra mano")
      (fases_posibles estiramiento) (intensidad 0) (duracion_base 2)
      (zonas_requeridas tren_superior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_flexibilidad]))

   ([ej_rotacion_tronco] of Ejercicio
      (nombre "Rotacion de tronco sentado")
      (descripcion "Sentado, girar el tronco hacia un lado ayudandose del respaldo")
      (fases_posibles estiramiento) (intensidad 0) (duracion_base 3)
      (zonas_requeridas tren_superior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_flexibilidad]) (indicado_para [lumbalgia])
      (contraindicado_para [osteoporosis]))

   ;; ------------------------------------------------------------------ ACTIVIDADES
   ;; Ocupan un bloque largo de la parte principal o el dia ligero (las de intensidad 0).
   ([act_paseo] of Actividad
      (nombre "Paseo")
      (descripcion "Paseo por terreno llano a un ritmo que permita hablar")
      (fases_posibles principal) (intensidad 0) (duracion_base 20)
      (zonas_requeridas tren_inferior) (posicion de_pie) (impacto bajo)
      (trabaja_objetivo [obj_resistencia]) (indicado_para [hipertension] [diabetes] [colesterol])
      (en_grupo no))

   ([act_marcha_nordica] of Actividad
      (nombre "Marcha nordica")
      (descripcion "Caminar con dos bastones, empujando con los brazos; suele hacerse en grupo")
      (fases_posibles principal) (intensidad 1) (duracion_base 25)
      (zonas_requeridas tren_superior tren_inferior) (posicion de_pie) (impacto bajo)
      (trabaja_objetivo [obj_resistencia] [obj_fortalecimiento])
      (indicado_para [hipertension] [diabetes] [colesterol] [osteoporosis])
      (en_grupo si))

   ([act_natacion] of Actividad
      (nombre "Natacion suave")
      (descripcion "Nadar a ritmo suave y constante, parando cuando haga falta")
      (fases_posibles principal) (intensidad 1) (duracion_base 25)
      (zonas_requeridas tren_superior tren_inferior) (posicion apoyo_estable) (impacto nulo)
      (material piscina)
      (trabaja_objetivo [obj_resistencia] [obj_fortalecimiento])
      (indicado_para [artrosis] [lumbalgia])
      (contraindicado_para [epoc])
      (en_grupo no))

   ([act_aquagym] of Actividad
      (nombre "Aquagym")
      (descripcion "Clase de gimnasia en el agua con monitor; el agua sostiene el cuerpo")
      (fases_posibles principal) (intensidad 0) (duracion_base 20)
      (zonas_requeridas tren_superior tren_inferior) (posicion apoyo_estable) (impacto nulo)
      (material piscina)
      (trabaja_objetivo [obj_resistencia] [obj_fortalecimiento] [obj_equilibrio])
      (indicado_para [artrosis] [lumbalgia] [diabetes])
      (en_grupo si))

   ([act_taichi] of Actividad
      (nombre "Tai chi adaptado")
      (descripcion "Secuencia lenta de movimientos de tai chi, en grupo con monitor")
      (fases_posibles principal) (intensidad 1) (duracion_base 20)
      (zonas_requeridas tren_superior tren_inferior) (posicion de_pie) (impacto nulo)
      (trabaja_objetivo [obj_equilibrio] [obj_flexibilidad])
      (indicado_para [osteoporosis] [artrosis] [hipertension])
      (en_grupo si))

   ([act_baile] of Actividad
      (nombre "Baile en grupo")
      (descripcion "Baile de salon o en linea a ritmo moderado, en el centro de mayores")
      (fases_posibles principal) (intensidad 1) (duracion_base 20)
      (zonas_requeridas tren_superior tren_inferior) (posicion de_pie) (impacto bajo)
      (trabaja_objetivo [obj_resistencia] [obj_equilibrio])
      (indicado_para [diabetes] [colesterol])
      (en_grupo si))

   ([act_gimnasia_silla] of Actividad
      (nombre "Gimnasia en silla en grupo")
      (descripcion "Clase en grupo sentados en una silla: movilidad, brazos y ritmo suave")
      (fases_posibles principal) (intensidad 0) (duracion_base 20)
      (zonas_requeridas tren_superior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_resistencia] [obj_fortalecimiento])
      (en_grupo si))

   ([act_golf] of Actividad
      (nombre "Golf (recorrido a pie)")
      (descripcion "Recorrido corto de golf caminando; el swing tiene giros de tronco")
      (fases_posibles principal) (intensidad 1) (duracion_base 30)
      (zonas_requeridas tren_superior tren_inferior) (posicion de_pie) (impacto bajo)
      (trabaja_objetivo [obj_resistencia])
      (contraindicado_para [osteoporosis] [lumbalgia])
      (en_grupo no))
)
