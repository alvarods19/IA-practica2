;;; ===========================================================================
;;; instancias.clp - Instancias de la ontologia (v1 del prototipo)
;;;
;;; Pocas instancias, las justas para probar el prototipo de punta a punta.
;;; Las reglas NO dependen de los nombres de instancia ([hipertension]...):
;;; usan las clases y los slots (nombre, grupo_patologico...), asi que los nombres que ponga Protege
;;; pueden ser otros.
;;; ===========================================================================

(definstances ontologia

   ;; ------------------------------------------------------------------ ENFERMEDADES
   ([hipertension] of Enfermedad (grupo_patologico cardiorrespiratorio) (nombre "Hipertension arterial"))
   ([epoc]         of Enfermedad (grupo_patologico cardiorrespiratorio) (nombre "EPOC"))
   ([diabetes]     of Enfermedad (grupo_patologico metabolico)          (nombre "Diabetes tipo 2"))
   ([colesterol]   of Enfermedad (grupo_patologico metabolico)          (nombre "Colesterol alto"))
   ([osteoporosis] of Enfermedad (grupo_patologico osteoarticular)      (nombre "Osteoporosis"))
   ([artrosis]     of Enfermedad (grupo_patologico osteoarticular)      (nombre "Artrosis (rodilla o cadera)"))
   ([lumbalgia]    of Enfermedad (grupo_patologico osteoarticular)      (nombre "Dolor lumbar cronico"))

   ;; ------------------------------------------------------------------ OBJETIVOS
   ;; beneficia_a recoge AH7 (cardiorrespiratorio/metabolico -> resistencia)
   ;; y AH8 (osteoarticular -> fortalecimiento y flexibilidad)
   ([obj_resistencia] of Objetivo
      (nombre "resistencia")
      (beneficia_a [hipertension] [epoc] [diabetes] [colesterol]))
   ([obj_fortalecimiento] of Objetivo
      (nombre "fortalecimiento_muscular")
      (beneficia_a [osteoporosis] [artrosis] [lumbalgia]))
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

   ;; ------------------------------------------------------------------ PRINCIPAL: resistencia
   ([ej_caminar_ligero] of Ejercicio
      (nombre "Caminar a paso ligero")
      (descripcion "Caminar a un ritmo que cueste algo hablar (Borg 4-5)")
      (fases_posibles principal) (intensidad 1) (duracion_base 15)
      (zonas_requeridas tren_inferior) (posicion de_pie) (impacto bajo)
      (trabaja_objetivo [obj_resistencia])
      (indicado_para [hipertension] [diabetes] [colesterol] [osteoporosis]))

   ([ej_bici_estatica] of Ejercicio
      (nombre "Bicicleta estatica")
      (descripcion "Pedalear con resistencia suave a ritmo constante")
      (fases_posibles principal) (intensidad 1) (duracion_base 15)
      (zonas_requeridas tren_inferior) (posicion sentado) (impacto nulo)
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
      (contraindicado_para [osteoporosis] [artrosis]))

   ;; ------------------------------------------------------------------ PRINCIPAL: fuerza
   ([ej_sentarse_levantarse] of Ejercicio
      (nombre "Sentarse y levantarse de la silla")
      (descripcion "Levantarse de una silla sin usar los brazos (o con ellos si hace falta) y volver a sentarse despacio")
      (fases_posibles principal) (intensidad 0) (duracion_base 6) (repeticiones_base 10)
      (zonas_requeridas tren_inferior) (posicion apoyo_estable) (impacto nulo)
      (trabaja_objetivo [obj_fortalecimiento] [obj_equilibrio])
      (indicado_para [osteoporosis] [diabetes]))

   ([ej_puntillas] of Ejercicio
      (nombre "Elevacion de talones con apoyo")
      (descripcion "De pie agarrado al respaldo de una silla, subir a puntillas y bajar despacio")
      (fases_posibles principal) (intensidad 0) (duracion_base 5) (repeticiones_base 12)
      (zonas_requeridas tren_inferior) (posicion apoyo_estable) (impacto nulo)
      (trabaja_objetivo [obj_fortalecimiento] [obj_equilibrio])
      (indicado_para [osteoporosis]))

   ([ej_extension_rodilla] of Ejercicio
      (nombre "Extension de rodilla sentado")
      (descripcion "Sentado, estirar una pierna hasta dejarla recta, mantener 2 s y bajar")
      (fases_posibles principal) (intensidad 0) (duracion_base 6) (repeticiones_base 10)
      (zonas_requeridas tren_inferior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_fortalecimiento]) (indicado_para [artrosis]))

   ([ej_remo_banda] of Ejercicio
      (nombre "Remo con banda elastica sentado")
      (descripcion "Tirar de una banda elastica hacia el pecho juntando las escapulas")
      (fases_posibles principal) (intensidad 0) (duracion_base 6) (repeticiones_base 12)
      (zonas_requeridas tren_superior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_fortalecimiento]) (indicado_para [osteoporosis] [lumbalgia]))

   ([ej_flexion_pared] of Ejercicio
      (nombre "Flexiones contra la pared")
      (descripcion "De pie frente a la pared, flexionar los codos acercando el pecho y empujar")
      (fases_posibles principal) (intensidad 1) (duracion_base 6) (repeticiones_base 10)
      (zonas_requeridas tren_superior tren_inferior) (posicion de_pie) (impacto nulo)
      (trabaja_objetivo [obj_fortalecimiento]))

   ([ej_press_hombros] of Ejercicio
      (nombre "Press de hombros con mancuernas ligeras")
      (descripcion "Sentado, subir dos mancuernas ligeras por encima de la cabeza")
      (fases_posibles principal) (intensidad 1) (duracion_base 6) (repeticiones_base 12)
      (zonas_requeridas tren_superior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_fortalecimiento])
      (contraindicado_para [hipertension]))

   ([ej_sentadilla_peso] of Ejercicio
      (nombre "Sentadilla con peso")
      (descripcion "Sentadilla con mancuernas en las manos")
      (fases_posibles principal) (intensidad 2) (duracion_base 8) (repeticiones_base 12)
      (zonas_requeridas tren_superior tren_inferior) (posicion de_pie) (impacto bajo)
      (trabaja_objetivo [obj_fortalecimiento])
      (contraindicado_para [osteoporosis] [artrosis]))

   ([ej_step] of Ejercicio
      (nombre "Subir y bajar un escalon")
      (descripcion "Subir y bajar un escalon de 15-20 cm alternando la pierna")
      (fases_posibles principal) (intensidad 2) (duracion_base 10)
      (zonas_requeridas tren_inferior) (posicion de_pie) (impacto alto)
      (trabaja_objetivo [obj_resistencia] [obj_fortalecimiento])
      (contraindicado_para [osteoporosis] [artrosis]))

   ;; ------------------------------------------------------------------ PRINCIPAL: equilibrio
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

   ([ej_alcances_sentado] of Ejercicio
      (nombre "Alcances sentado")
      (descripcion "Sentado sin apoyar la espalda, alcanzar objetos a los lados y al frente")
      (fases_posibles principal) (intensidad 0) (duracion_base 5)
      (zonas_requeridas tren_superior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_equilibrio]) (indicado_para [lumbalgia]))

   ([ej_talon_punta] of Ejercicio
      (nombre "Caminar talon-punta")
      (descripcion "Caminar en linea recta poniendo el talon justo delante de la punta del otro pie")
      (fases_posibles principal) (intensidad 1) (duracion_base 5)
      (zonas_requeridas tren_inferior) (posicion de_pie) (impacto bajo)
      (trabaja_objetivo [obj_equilibrio]) (indicado_para [osteoporosis]))

   ([ej_taichi] of Ejercicio
      (nombre "Tai chi adaptado")
      (descripcion "Secuencia lenta de movimientos de tai chi")
      (fases_posibles principal) (intensidad 1) (duracion_base 15)
      (zonas_requeridas tren_superior tren_inferior) (posicion de_pie) (impacto nulo)
      (trabaja_objetivo [obj_equilibrio] [obj_flexibilidad])
      (indicado_para [osteoporosis] [artrosis] [hipertension]))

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

   ([ej_est_cuello] of Ejercicio
      (nombre "Estiramiento suave de cuello")
      (descripcion "Inclinar la cabeza hacia cada hombro y mantener 15 s")
      (fases_posibles estiramiento) (intensidad 0) (duracion_base 2)
      (zonas_requeridas) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_flexibilidad]))

   ([ej_rotacion_tronco] of Ejercicio
      (nombre "Rotacion de tronco sentado")
      (descripcion "Sentado, girar el tronco hacia un lado ayudandose del respaldo")
      (fases_posibles estiramiento) (intensidad 0) (duracion_base 3)
      (zonas_requeridas tren_superior) (posicion sentado) (impacto nulo)
      (trabaja_objetivo [obj_flexibilidad]) (indicado_para [lumbalgia])
      (contraindicado_para [osteoporosis]))
)
