"""Paso 3: comprobaciones de que la base tiene sentido. Termina con error si alguna falla."""
import sqlite3
import sys
from pathlib import Path

BASE = Path(__file__).resolve().parent / "nfl.db"

# cada consulta cuenta casos MALOS: lo correcto es 0
COMPROBACIONES = {
    "filas que apuntan a algo que no existe (llaves foráneas)": "SELECT COUNT(*) FROM pragma_foreign_key_check",
    "temporadas regulares con un número raro de partidos": """
        SELECT COUNT(*) FROM (
            SELECT temporada, COUNT(*) AS n FROM partidos WHERE tipo = 'REG' GROUP BY temporada
        ) WHERE n <> CASE WHEN temporada < 2021 THEN 256 WHEN temporada = 2022 THEN 271 ELSE 272 END""",   # 2022: se canceló BUF-CIN
    "jugadas de un equipo que no jugó ese partido": """
        SELECT COUNT(*) FROM jugadas j JOIN partidos p USING (partido_id)
        WHERE j.equipo_ofensivo NOT IN (p.local, p.visitante) OR j.equipo_defensivo NOT IN (p.local, p.visitante)""",
    "partidos sin ninguna jugada": "SELECT COUNT(*) FROM partidos p WHERE NOT EXISTS (SELECT 1 FROM jugadas j WHERE j.partido_id = p.partido_id)",
    "oportunidades fuera de 1 a 4": "SELECT COUNT(*) FROM jugadas WHERE oportunidad NOT BETWEEN 1 AND 4",
    "4ª convertida y fallada a la vez": "SELECT COUNT(*) FROM jugadas WHERE cuarta_convertida = 1 AND cuarta_fallada = 1",
    "equipos en jugador_temporada que no aparecen en partidos": """
        SELECT COUNT(*) FROM jugador_temporada
        WHERE equipo IS NOT NULL AND equipo NOT IN (SELECT local FROM partidos)""",
}

if __name__ == "__main__":
    con = sqlite3.connect(f"file:{BASE.as_posix()}?mode=ro", uri=True)
    fallas = 0
    for nombre, consulta in COMPROBACIONES.items():
        malos = con.execute(consulta).fetchone()[0]
        fallas += malos > 0
        print("OK   " if not malos else "FALLA", f"{nombre}: {malos}")
    print("equipos distintos:", con.execute("SELECT COUNT(DISTINCT local) FROM partidos").fetchone()[0])
    sys.exit(1 if fallas else 0)
