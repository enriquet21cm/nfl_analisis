-- LECCIÓN 1: SELECT, FROM, WHERE, ORDER BY, LIMIT
-- Corre este archivo con:   python consultar.py consultas/00_practica.sql
-- Las líneas que empiezan con -- son comentarios: SQL las ignora.

-- Ejemplo A: "enséñame 5 partidos, con todas sus columnas" (* = todas)
SELECT *
FROM partidos
LIMIT 5;

-- Ejemplo B: elegir columnas y filtrar filas. Los textos van entre comillas simples.
SELECT temporada, semana, visitante, local, puntos_visitante, puntos_local
FROM partidos
WHERE temporada = 2025 AND local = 'KC'
ORDER BY semana;

-- AHORA TÚ. Escribe cada consulta debajo de su pregunta y termínala con punto y coma.

-- 1) Los partidos de 2024 que se jugaron en estadio neutral.
SELECT semana, estadio_neutral, visitante, local, puntos_visitante, puntos_local
FROM partidos
WHERE temporada = 2024 AND estadio_neutral = 1
ORDER BY semana;

-- 2) Los 10 partidos en los que el equipo local anotó más puntos (pista: ORDER BY ... DESC).
SELECT temporada, local, visitante, puntos_local
FROM partidos
ORDER BY puntos_local DESC
LIMIT 10;

-- 3) Los Super Bowls de la base (pista: mira qué valores tiene la columna tipo en el README),
--    del más reciente al más antiguo.
SELECT temporada, tipo, local, visitante, puntos_local, puntos_visitante
FROM partidos
WHERE tipo = 'SB'
ORDER BY temporada DESC;

-- 4) Reto: los partidos de 2025 en que el local ganó por 20 puntos o más.
--    Muestra también una columna con la diferencia (puedes restar dentro del SELECT y usar AS para nombrarla).
SELECT temporada, local, visitante, puntos_local, puntos_visitante, puntos_local - puntos_visitante AS dif
FROM partidos
WHERE temporada = 2025 AND puntos_local - puntos_visitante >= 20
ORDER BY dif DESC;