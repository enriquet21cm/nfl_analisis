-- PREGUNTA 1: ¿la ventaja de jugar en casa ha bajado con los años?
-- Correr con:   python consultar.py consultas/01_ventaja_local.sql

-- ¿Cuántos partidos de temporada regular hubo en cada temporada?
SELECT temporada, COUNT(*) AS partidos
FROM partidos
WHERE tipo = 'REG'
GROUP BY temporada
ORDER BY temporada;

-- ¿Cuántos puntos anotan en promedio el local y el visitante? (sin estadios neutrales)
SELECT temporada,
       ROUND(AVG(puntos_local), 1) AS puntos_local,
       ROUND(AVG(puntos_visitante), 1) AS puntos_visitante
FROM partidos
WHERE tipo = 'REG' AND estadio_neutral = 0
GROUP BY temporada
ORDER BY temporada;

-- ¿Por cuántos puntos gana en promedio el local?
SELECT temporada, ROUND(AVG(puntos_local - puntos_visitante), 1) AS ventaja_local, COUNT(*) AS partidos
FROM partidos
WHERE tipo = 'REG' AND estadio_neutral = 0
GROUP BY temporada
ORDER BY temporada;

-- ¿Qué porcentaje de los partidos gana el local? (un empate cuenta como no ganado)
SELECT temporada,
       ROUND(100 * AVG(CASE WHEN puntos_local > puntos_visitante THEN 1.0 ELSE 0 END), 2) AS pct_gana_local,
       COUNT(*) AS partidos
FROM partidos
WHERE tipo = 'REG' AND estadio_neutral = 0
GROUP BY temporada
ORDER BY temporada;

-- CONCLUSIÓN
-- ¿Bajó?: Parece que sí. De 2010 a 2018 el local ganaba cerca de 57 %; de 2022 a 2025, cerca de 54.5 %.
-- Años raros: de 2019 a 2021 estuvo cerca de 51 %. La caída empezó antes de la pandemia.
-- Qué tan seguro estoy: poco, porque son unos 260 partidos por temporada y el porcentaje brinca
-- varios puntos de un año a otro. Podría ser azar; todavía no se puede concluir nada.
