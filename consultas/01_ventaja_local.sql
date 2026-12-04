-- LECCIÓN 2: COUNT, AVG, GROUP BY
-- PREGUNTA 1 DEL PROYECTO: ¿la ventaja de jugar en casa ha bajado con los años?
-- Corre este archivo con:   python consultar.py consultas/01_ventaja_local.sql

-- Hasta ahora cada fila del resultado era un partido. Ahora vamos a RESUMIR muchos partidos en uno.

-- Ejemplo A: contar filas. COUNT(*) = "cuántas hay".
SELECT COUNT(*) AS partidos
FROM partidos;

-- Ejemplo B: GROUP BY hace un resumen POR CADA valor de una columna.
-- "Cuántos partidos hay de cada tipo"
SELECT tipo, COUNT(*) AS partidos
FROM partidos
GROUP BY tipo
ORDER BY partidos DESC;

-- Ejemplo C: AVG = promedio. ROUND(numero, 1) lo deja con un decimal.
-- "Puntos totales por partido, en promedio, de cada temporada"
SELECT temporada, ROUND(AVG(puntos_local + puntos_visitante), 1) AS puntos_totales
FROM partidos
GROUP BY temporada
ORDER BY temporada;

-- El orden de las partes siempre es: SELECT, FROM, WHERE, GROUP BY, ORDER BY

-- AHORA TÚ. Termina cada consulta con punto y coma.

-- 1) ¿Cuántos partidos de temporada regular (tipo 'REG') hubo en cada temporada?
SELECT temporada, tipo, COUNT(*) AS partidos 
FROM partidos
WHERE tipo = 'REG'
GROUP BY temporada
ORDER BY partidos ASC;

-- 2) Por temporada: promedio de puntos del local y promedio de puntos del visitante (dos columnas).
SELECT temporada, ROUND(AVG(puntos_local), 1) AS prompts_local, ROUND(AVG(puntos_visitante), 1) AS prompts_visitante
FROM partidos
GROUP BY temporada
ORDER BY temporada ASC;

-- 3) LA IMPORTANTE. Por temporada: la ventaja de local = promedio de (puntos del local menos del visitante).
--    Usa solo temporada regular y deja fuera los estadios neutrales (ahí nadie juega en casa).
--    Muestra también cuántos partidos entran en cada promedio.
SELECT temporada, ROUND(AVG(puntos_local - puntos_visitante), 1) AS ventaja_local, COUNT(*) AS partidos
FROM partidos
WHERE tipo = 'REG' AND estadio_neutral = 0
GROUP BY temporada
ORDER BY temporada ASC;

-- 4) Reto: ¿qué porcentaje de partidos gana el local en cada temporada?
--    Pista: en SQL, (puntos_local > puntos_visitante) vale 1 si es cierto y 0 si no. ¿Qué da el promedio de eso?
SELECT temporada, ROUND(100*AVG(puntos_local > puntos_visitante), 2) AS pct_win_local, COUNT(*) AS partidos
FROM partidos
WHERE tipo = 'REG' AND estadio_neutral = 0
GROUP BY temporada
ORDER BY temporada ASC;

-- MI CONCLUSIÓN (escríbela con tus palabras después de ver la consulta 3 y 4, en líneas que empiecen con --):
-- ¿Bajó la ventaja de local? ¿Hay algún año raro? ¿Qué tan seguro estás?
-- ¿Bajó?: Parece que sí. De 2010 a 2018 el local ganaba cerca de 57 %; de 2022 a 2025, cerca de 54.5 %.
-- Años raros: de 2019 a 2021 estuvo cerca de 51 %. La caída empezó antes de la pandemia.
-- Qué tan seguro estoy: poco, porque son unos 260 partidos por temporada y el porcentaje brinca
-- varios puntos de un año a otro. Podría ser azar; todavía no se puede concluir nada.