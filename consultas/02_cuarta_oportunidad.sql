-- LECCIÓN 3: JOIN (unir tablas), IN, SUM
-- PREGUNTA 2 DEL PROYECTO: ¿los equipos se la juegan más en 4ª oportunidad que antes, y les funciona?
-- Corre este archivo con:   python consultar.py consultas/02_cuarta_oportunidad.sql

-- Ahora usamos la tabla jugadas (una fila por jugada). Qué significa "jugársela" en 4ª:
--   tipo_jugada 'pass' o 'run'  = se la jugaron
--   'punt' o 'field_goal'       = no se la jugaron (despeje o gol de campo)
--   lo demás (castigos, rodilla) lo dejamos fuera

-- Ejemplo A: IN es un atajo para "es alguno de estos".
SELECT COUNT(*) AS cuartas_jugadas
FROM jugadas
WHERE oportunidad = 4 AND tipo_jugada IN ('pass', 'run');

-- Ejemplo B: JOIN. La tabla jugadas NO sabe de qué temporada es cada jugada; partidos sí.
-- Las dos tienen partido_id: por ahí se unen. "j" y "p" son apodos para no escribir los nombres completos.
SELECT p.temporada, p.semana, j.equipo_ofensivo, j.yardas_por_avanzar, j.tipo_jugada
FROM jugadas AS j
JOIN partidos AS p ON j.partido_id = p.partido_id
WHERE j.oportunidad = 4
LIMIT 8;

-- Ejemplo C: SUM suma los valores de una columna. Aquí: yardas ganadas por tierra en cada temporada.
SELECT p.temporada, SUM(j.yardas_ganadas) AS yardas_por_tierra
FROM jugadas AS j
JOIN partidos AS p ON j.partido_id = p.partido_id
WHERE j.tipo_jugada = 'run' AND p.tipo = 'REG'
GROUP BY p.temporada
ORDER BY p.temporada;

-- AHORA TÚ. Termina cada consulta con punto y coma.

-- 1) De todas las jugadas de 4ª oportunidad, ¿cuántas hay de cada tipo_jugada? (no necesitas JOIN)
SELECT tipo_jugada, COUNT(*) AS jugadas
FROM jugadas
WHERE oportunidad = 4
GROUP BY tipo_jugada;

-- 2) Por temporada (solo REG): ¿cuántas veces se la jugaron en 4ª? (JOIN + COUNT)
SELECT p.temporada, COUNT(*) AS jugadas
FROM jugadas AS j
JOIN partidos AS p ON j.partido_id = p.partido_id
WHERE j.oportunidad = 4 AND j.tipo_jugada IN('run','pass') AND p.tipo = 'REG'
GROUP BY p.temporada
ORDER BY p.temporada ASC;

-- 3) LA IMPORTANTE. Por temporada: ¿en qué PORCENTAJE de las 4ª se la jugaron?
--    Filtra las 4ª que sean 'pass', 'run', 'punt' o 'field_goal'.
--    Usa tu truco del 1 y 0: ¿qué comparación te dice si en esa fila se la jugaron?
SELECT ROUND(100*AVG(j.tipo_jugada IN('pass','run')), 2) AS pct_4jugada, p.temporada
FROM jugadas AS j
JOIN partidos AS p ON j.partido_id = p.partido_id
WHERE j.oportunidad = 4 AND j.tipo_jugada IN ('pass','run','punt','field_goal') AND p.tipo = 'REG'
GROUP BY p.temporada
ORDER BY p.temporada ASC;

-- 4) Por temporada: cuando se la jugaron, ¿qué porcentaje de veces lo lograron? (columna cuarta_convertida)
--    Muestra también cuántos intentos hubo.
SELECT p.temporada, COUNT(*) AS intentos, ROUND(100*AVG(j.cuarta_convertida),2) AS pct_exitoso
FROM jugadas AS j
JOIN partidos AS p ON j.partido_id = p.partido_id
WHERE j.oportunidad = 4 AND j.tipo_jugada IN('pass','run') AND p.tipo = 'REG'
GROUP BY p.temporada
ORDER BY p.temporada ASC;

-- 5) Reto: el porcentaje de éxito según las yardas que faltaban (yardas_por_avanzar), sin separar por año.
SELECT j.yardas_por_avanzar, COUNT(*) AS intentos, ROUND(100*AVG(j.cuarta_convertida),2) AS pct_exitoso
FROM jugadas AS j
JOIN partidos AS p ON j.partido_id = p.partido_id
WHERE j.oportunidad = 4 AND j.tipo_jugada IN('pass','run') AND p.tipo = 'REG'
GROUP BY j.yardas_por_avanzar
ORDER BY j.yardas_por_avanzar ASC;

-- Extra: solo con 1 yarda, por temporada.
SELECT p.temporada, COUNT(*) AS intentos, ROUND(100*AVG(j.cuarta_convertida),2) AS pct_exitoso
FROM jugadas AS j
JOIN partidos AS p ON j.partido_id = p.partido_id
WHERE j.oportunidad = 4 AND j.tipo_jugada IN('pass','run') AND p.tipo = 'REG' AND j.yardas_por_avanzar = 1
GROUP BY p.temporada
ORDER BY p.temporada ASC;

-- MI CONCLUSIÓN (cada línea empieza con --):
-- De 2010 a 2017 se la jugaban cerca de 12 %; en 2025, 23 %.
-- El cambio empezó en 2018.
-- Cuando se la juegan, el éxito pasó de cerca de 48 % a 55 % (consulta 4).
-- Lo que esta gráfica NO dice es por qué. Mis hipótesis (sin probar): la ola de head coaches
-- ofensivos y analíticos, como el árbol de Sean McVay; y jugadas como el tush push de los Eagles,
-- que tal vez ayude a que el éxito haya subido en 2024.
