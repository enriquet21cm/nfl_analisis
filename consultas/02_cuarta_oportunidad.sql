-- PREGUNTA 2: ¿los equipos se la juegan más en 4ª oportunidad que antes, y les funciona?
-- Correr con:   python consultar.py consultas/02_cuarta_oportunidad.sql
-- Solo temporada regular. "Se la juegan" = pase o carrera; "no" = despeje o gol de campo.

-- ¿En qué porcentaje de las 4ª oportunidades se la juegan?
SELECT p.temporada,
       ROUND(100 * AVG(CASE WHEN j.tipo_jugada IN ('pass', 'run') THEN 1.0 ELSE 0 END), 2) AS pct_se_la_juegan
FROM jugadas AS j
JOIN partidos AS p ON j.partido_id = p.partido_id
WHERE j.oportunidad = 4 AND j.tipo_jugada IN ('pass', 'run', 'punt', 'field_goal') AND p.tipo = 'REG'
GROUP BY p.temporada
ORDER BY p.temporada;

-- Cuando se la juegan, ¿cuántas veces lo logran?
SELECT p.temporada, COUNT(*) AS intentos, ROUND(100.0 * AVG(j.cuarta_convertida), 2) AS pct_exito
FROM jugadas AS j
JOIN partidos AS p ON j.partido_id = p.partido_id
WHERE j.oportunidad = 4 AND j.tipo_jugada IN ('pass', 'run') AND p.tipo = 'REG'
GROUP BY p.temporada
ORDER BY p.temporada;

-- ¿Cómo cambia el éxito según las yardas que faltan?
SELECT j.yardas_por_avanzar, COUNT(*) AS intentos, ROUND(100.0 * AVG(j.cuarta_convertida), 2) AS pct_exito
FROM jugadas AS j
JOIN partidos AS p ON j.partido_id = p.partido_id
WHERE j.oportunidad = 4 AND j.tipo_jugada IN ('pass', 'run') AND p.tipo = 'REG'
GROUP BY j.yardas_por_avanzar
ORDER BY j.yardas_por_avanzar;

-- Con solo 1 yarda por avanzar, ¿ha mejorado el éxito?
SELECT p.temporada, COUNT(*) AS intentos, ROUND(100.0 * AVG(j.cuarta_convertida), 2) AS pct_exito
FROM jugadas AS j
JOIN partidos AS p ON j.partido_id = p.partido_id
WHERE j.oportunidad = 4 AND j.tipo_jugada IN ('pass', 'run') AND p.tipo = 'REG' AND j.yardas_por_avanzar = 1
GROUP BY p.temporada
ORDER BY p.temporada;

-- CONCLUSIÓN
-- De 2010 a 2017 se la jugaban cerca de 12 %; en 2025, 23 %.
-- El cambio empezó en 2018.
-- Cuando se la juegan, el éxito pasó de cerca de 48 % (2010-2017) a 54 % (2022-2025); solo en 2025 fue 55 %.
-- Lo que esta gráfica NO dice es por qué. Mis hipótesis (sin probar): la ola de head coaches
-- ofensivos y analíticos, como el árbol de Sean McVay; y jugadas como el tush push de los Eagles,
-- que tal vez ayude a que el éxito haya subido en 2024.
