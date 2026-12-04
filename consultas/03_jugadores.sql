-- PREGUNTA 3: ¿qué estadísticas de un corredor se repiten al año siguiente?
-- Correr con:   python consultar.py consultas/03_jugadores.sql
-- Corredores con al menos 100 acarreos en 2023 y en 2024.
-- La tabla jugador_temporada se une consigo misma: a = un año, s = el siguiente.

-- ¿Se repiten las yardas totales?
SELECT ju.nombre, a.acarreos AS acarreos_2023, s.acarreos AS acarreos_2024,
       a.yardas_carrera AS yardas_2023, s.yardas_carrera AS yardas_2024
FROM jugador_temporada AS a
JOIN jugador_temporada AS s ON s.jugador_id = a.jugador_id AND s.temporada = a.temporada + 1
JOIN jugadores AS ju ON a.jugador_id = ju.jugador_id
WHERE a.temporada = 2023 AND a.acarreos >= 100 AND s.acarreos >= 100 AND ju.posicion = 'RB'
ORDER BY a.yardas_carrera DESC;

-- ¿Se repiten las yardas por acarreo?
SELECT ju.nombre, a.acarreos AS acarreos_2023, s.acarreos AS acarreos_2024,
       ROUND(1.0 * a.yardas_carrera / a.acarreos, 2) AS por_acarreo_2023,
       ROUND(1.0 * s.yardas_carrera / s.acarreos, 2) AS por_acarreo_2024
FROM jugador_temporada AS a
JOIN jugador_temporada AS s ON s.jugador_id = a.jugador_id AND s.temporada = a.temporada + 1
JOIN jugadores AS ju ON a.jugador_id = ju.jugador_id
WHERE a.temporada = 2023 AND a.acarreos >= 100 AND s.acarreos >= 100 AND ju.posicion = 'RB'
ORDER BY por_acarreo_2023 DESC;

-- CONCLUSIÓN
-- Se repiten más las yardas totales que las yardas por acarreo
-- (de los 5 mejores de 2023, 3 contra 2 siguieron en el top 10 de 2024).
-- Creo que es porque las totales dependen de cuánto te dan el balón, y eso cambia menos que qué tan bien corres.
-- Aun así ninguna se repite mucho, y aquí solo comparé 33 corredores en dos temporadas.
