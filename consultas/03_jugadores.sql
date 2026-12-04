-- LECCIÓN 4: unir una tabla CONSIGO MISMA
-- PREGUNTA 3 DEL PROYECTO: ¿qué estadísticas de un jugador se repiten al año siguiente?
-- Corre este archivo con:   python consultar.py consultas/03_jugadores.sql

-- Tablas nuevas:
--   jugadores          = una fila por jugador (jugador_id, nombre, posicion)
--   jugador_temporada  = una fila por jugador POR AÑO (yardas, acarreos, recepciones...)

-- Ejemplo A: el JOIN que ya conoces, para ponerle nombre a los números.
SELECT ju.nombre, t.temporada, t.partidos, t.acarreos, t.yardas_carrera
FROM jugador_temporada AS t
JOIN jugadores AS ju ON t.jugador_id = ju.jugador_id
WHERE ju.nombre = 'Derrick Henry'
ORDER BY t.temporada;

-- Ejemplo B: LO NUEVO. Queremos en la MISMA fila un año y el siguiente.
-- Truco: usar la misma tabla dos veces, con dos apodos:
--   a = el año          s = el año siguiente
-- Se unen con dos condiciones: es el mismo jugador Y la temporada de s es la de a más 1.
SELECT ju.nombre, a.temporada, a.yardas_carrera AS yardas, s.yardas_carrera AS yardas_siguiente
FROM jugador_temporada AS a
JOIN jugador_temporada AS s ON s.jugador_id = a.jugador_id AND s.temporada = a.temporada + 1
JOIN jugadores AS ju ON a.jugador_id = ju.jugador_id
WHERE ju.nombre = 'Derrick Henry'
ORDER BY a.temporada;

-- AHORA TÚ. Termina cada consulta con punto y coma.

-- 1) Repaso: los 10 jugadores con más yardas_recepcion en 2024. Muestra nombre, posicion y yardas.
--    (Se parece al ejemplo A. Deben salir 10 filas.)
SELECT t.temporada, ju.nombre, ju.posicion, t.partidos, t.recepciones, t.yardas_recepcion
FROM jugador_temporada AS t
JOIN jugadores AS ju ON t.jugador_id = ju.jugador_id
WHERE t.temporada = 2024
ORDER BY t.yardas_recepcion DESC
LIMIT 10;

-- 2) Copia el ejemplo B y cámbialo para comparar RECEPCIONES de 'Travis Kelce' en un año y el siguiente.
SELECT ju.nombre, a.temporada, a.recepciones AS yardas, s.recepciones AS recepciones_siguiente
FROM jugador_temporada AS a
JOIN jugador_temporada AS s ON s.jugador_id = a.jugador_id AND s.temporada = a.temporada + 1
JOIN jugadores AS ju ON a.jugador_id = ju.jugador_id
WHERE ju.nombre = 'Travis Kelce'
ORDER BY a.temporada;

-- 3) LA IMPORTANTE. Todos los corredores (posicion 'RB'), solo del año 2023 contra el 2024,
--    con al menos 100 acarreos en LOS DOS años. Muestra nombre, yardas 2023 y yardas 2024,
--    ordenado de más a menos yardas en 2023.
--    Pista: son cuatro condiciones en el WHERE, unidas con AND (una de a.temporada, una de posicion, dos de acarreos).
SELECT ju.nombre, a.acarreos AS acarreos_2023, s.acarreos AS acarreos_2024,
       a.yardas_carrera AS yardas_2023, s.yardas_carrera AS yardas_2024
FROM jugador_temporada AS a
JOIN jugador_temporada AS s ON s.jugador_id = a.jugador_id AND s.temporada = a.temporada + 1
JOIN jugadores AS ju ON a.jugador_id = ju.jugador_id
WHERE a.temporada = 2023 AND a.acarreos >= 100 AND s.acarreos >= 100 AND ju.posicion = 'RB'
ORDER BY a.yardas_carrera DESC;

-- 4) Lo mismo que la 3, pero en lugar de yardas totales muestra las yardas POR ACARREO de cada año.
--    Pista: ROUND(1.0 * yardas / acarreos, 2). El 1.0 evita que SQL corte los decimales.
SELECT ju.nombre, a.acarreos AS acarreos_2023, s.acarreos AS acarreos_2024,
       ROUND(1.0 * a.yardas_carrera / a.acarreos, 2) AS yardasac_2023, ROUND(1.0 * s.yardas_carrera / s.acarreos, 2) AS yardasac_2024
FROM jugador_temporada AS a
JOIN jugador_temporada AS s ON s.jugador_id = a.jugador_id AND s.temporada = a.temporada + 1
JOIN jugadores AS ju ON a.jugador_id = ju.jugador_id
WHERE a.temporada = 2023 AND a.acarreos >= 100 AND s.acarreos >= 100 AND ju.posicion = 'RB'
ORDER BY yardasac_2023 DESC;

-- MI CONCLUSIÓN
-- Comparando la 3 y la 4: ¿qué se parece más de un año al otro, las yardas totales o las yardas por acarreo?
-- Se repiten más las yardas totales que las yardas por acarreo (3 de 5 contra 2 de 5 siguieron arriba).
-- Creo que es porque las totales dependen de cuánto te dan el balón, y eso cambia menos que qué tan bien corres.
-- Aun así ninguna se repite mucho, y aquí solo comparé 33 corredores en dos temporadas.
