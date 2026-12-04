# Gráfica de la pregunta 2: ¿se la juegan más en 4ª oportunidad?
# Correr con:   python graficas/02_cuarta_oportunidad.py
import sqlite3
from pathlib import Path

import matplotlib.pyplot as plt

aqui = Path(__file__).resolve()
base = sqlite3.connect(aqui.parent.parent / "nfl.db")

# 1) LA CONSULTA: dos columnas. La primera va abajo (eje x), la segunda arriba (eje y).
consulta = """
SELECT p.temporada, ROUND(100 * AVG(CASE WHEN j.tipo_jugada IN ('pass', 'run') THEN 1.0 ELSE 0 END), 2) AS pct_se_la_juegan
FROM jugadas AS j
JOIN partidos AS p ON j.partido_id = p.partido_id
WHERE j.oportunidad = 4 AND j.tipo_jugada IN ('pass','run','punt','field_goal') AND p.tipo = 'REG'
GROUP BY p.temporada
ORDER BY p.temporada ASC
"""

filas = base.execute(consulta).fetchall()
x = [fila[0] for fila in filas]   # la primera columna
y = [fila[1] for fila in filas]   # la segunda columna

# 2) EL DIBUJO
plt.figure(figsize=(10, 5))
plt.plot(x, y, marker="o")
plt.title("¿Se la juegan más en 4ª? NFL, temporada regular")
plt.xlabel("Temporada")
plt.ylabel("% de 4ª en que se la juegan")
plt.grid(alpha=0.3)

# 3) GUARDAR: queda junto a este archivo, con el mismo nombre y terminado en .png
plt.savefig(aqui.with_suffix(".png"), dpi=150, bbox_inches="tight")
plt.show()
