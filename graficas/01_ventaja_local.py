# Gráfica de la pregunta 1: ¿cuánto gana el equipo local?
# Correr con:   python graficas/01_ventaja_local.py
import sqlite3
from pathlib import Path

import matplotlib.pyplot as plt

aqui = Path(__file__).resolve()
base = sqlite3.connect(aqui.parent.parent / "nfl.db")

# 1) LA CONSULTA: dos columnas. La primera va abajo (eje x), la segunda arriba (eje y).
consulta = """
SELECT temporada, 100 * AVG(CASE WHEN puntos_local > puntos_visitante THEN 1.0 ELSE 0 END)
FROM partidos
WHERE tipo = 'REG' AND estadio_neutral = 0
GROUP BY temporada
ORDER BY temporada
"""

filas = base.execute(consulta).fetchall()
x = [fila[0] for fila in filas]   # la primera columna
y = [fila[1] for fila in filas]   # la segunda columna

# 2) EL DIBUJO
plt.figure(figsize=(10, 5))
plt.plot(x, y, marker="o")
plt.axhline(50, color="gray", linestyle="--")   # referencia: 50 % = no hay ventaja
plt.title("¿Cuánto gana el equipo local? NFL, temporada regular")
plt.xlabel("Temporada")
plt.ylabel("% de partidos que gana el local")
plt.grid(alpha=0.3)

# 3) GUARDAR: queda junto a este archivo, con el mismo nombre y terminado en .png
plt.savefig(aqui.with_suffix(".png"), dpi=150, bbox_inches="tight")
plt.show()
