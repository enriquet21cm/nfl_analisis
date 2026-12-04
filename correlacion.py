"""¿Qué tanto se parece un año al siguiente? Corredores con 100+ acarreos en los dos años.

    python correlacion.py

Correlación: 0 = un año no dice nada del siguiente; 1 = lo predice perfecto.
Necesita Python 3.10 o más nuevo.
"""
import sqlite3
from pathlib import Path
from statistics import correlation

BASE = Path(__file__).resolve().parent / "nfl.db"

CONSULTA = """
SELECT a.temporada,
       a.yardas_carrera, s.yardas_carrera,
       1.0 * a.yardas_carrera / a.acarreos, 1.0 * s.yardas_carrera / s.acarreos
FROM jugador_temporada AS a
JOIN jugador_temporada AS s ON s.jugador_id = a.jugador_id AND s.temporada = a.temporada + 1
JOIN jugadores AS ju ON a.jugador_id = ju.jugador_id
WHERE ju.posicion = 'RB' AND a.acarreos >= 100 AND s.acarreos >= 100
"""

filas = sqlite3.connect(BASE).execute(CONSULTA).fetchall()

for nombre, grupo in (("2023 contra 2024", [f for f in filas if f[0] == 2023]), ("Todos los años", filas)):
    _, yardas, yardas_sig, por_acarreo, por_acarreo_sig = zip(*grupo)
    print(f"{nombre} ({len(grupo)} casos)")
    print(f"  yardas totales:     {correlation(yardas, yardas_sig):.2f}")
    print(f"  yardas por acarreo: {correlation(por_acarreo, por_acarreo_sig):.2f}")
