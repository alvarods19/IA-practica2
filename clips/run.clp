;;; run.clp - Carga y ejecuta el sistema.
;;; Uso (desde la carpeta clips/):
;;;   - CLIPS interactivo / CLIPSIDE:  (batch "run.clp")
;;;   - Con un caso de prueba:         cat run.clp ../pruebas/caso1.txt | clips
(clear)
(load* "main.clp")
(load* "ontologia.clp")
(load* "instancias.clp")
(load* "reglas.clp")
(reset)
(run)
