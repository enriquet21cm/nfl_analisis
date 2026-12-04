"""Paso 2: arma nfl.db desde los archivos de datos/. La borra y la reconstruye completa cada vez."""
import csv
import gzip
import sqlite3
from pathlib import Path

RAIZ = Path(__file__).resolve().parent
DATOS = RAIZ / "datos"
BASE = RAIZ / "nfl.db"
TEMPORADAS = range(2010, 2026)
# franquicias que se mudaron: se usa siempre la sigla actual para poder unir tablas
SIGLAS = {"OAK": "LV", "SD": "LAC", "STL": "LA"}


def leer(nombre):
    abrir = gzip.open if nombre.endswith(".gz") else open
    with abrir(DATOS / nombre, "rt", encoding="utf-8", newline="") as f:
        yield from csv.DictReader(f)


def texto(v):
    return None if v in ("", "NA") else v


def entero(v):
    return None if v in ("", "NA") else int(float(v))


def real(v):
    return None if v in ("", "NA") else float(v)


def equipo(v):
    return None if texto(v) is None else SIGLAS.get(v, v)


def insertar(con, tabla, filas):
    filas = list(filas)
    if filas:
        con.executemany(f"INSERT INTO {tabla} VALUES ({','.join('?' * len(filas[0]))})", filas)
    return len(filas)


def filas_partidos(ids):
    for r in leer("games.csv"):
        if int(r["season"]) not in TEMPORADAS or entero(r["home_score"]) is None:
            continue
        ids.add(r["game_id"])
        yield (r["game_id"], int(r["season"]), int(r["week"]), r["game_type"], texto(r["gameday"]), equipo(r["home_team"]),
               equipo(r["away_team"]), entero(r["home_score"]), entero(r["away_score"]), int(r["location"] == "Neutral"),
               texto(r["roof"]), texto(r["surface"].strip()), entero(r["home_rest"]), entero(r["away_rest"]))


def filas_jugadas(temporada, ids, huerfanas):
    for r in leer(f"play_by_play_{temporada}.csv.gz"):
        if entero(r["down"]) is None or equipo(r["posteam"]) is None:      # fuera saques, puntos extra y avisos del reloj
            continue
        if r["game_id"] not in ids:
            huerfanas.add(r["game_id"])
            continue
        yield (r["game_id"], entero(r["play_id"]), equipo(r["posteam"]), equipo(r["defteam"]), entero(r["qtr"]),
               entero(r["game_seconds_remaining"]), entero(r["down"]), entero(r["ydstogo"]), entero(r["yardline_100"]),
               entero(r["score_differential"]), texto(r["play_type"]), entero(r["yards_gained"]), entero(r["fourth_down_converted"]),
               entero(r["fourth_down_failed"]), real(r["epa"]))


def filas_jugadores(jugadores):
    for t in TEMPORADAS:
        for r in leer(f"stats_player_reg_{t}.csv"):
            pid = texto(r["player_id"])
            if pid is None:
                continue
            jugadores[pid] = (pid, texto(r["player_display_name"]) or texto(r["player_name"]) or pid, texto(r["position"]))   # queda lo más reciente
            yield (pid, t, equipo(r["recent_team"]), *(entero(r[c]) for c in (
                "games", "completions", "attempts", "passing_yards", "passing_tds", "passing_interceptions", "carries",
                "rushing_yards", "rushing_tds", "targets", "receptions", "receiving_yards", "receiving_tds")))


def main():
    BASE.unlink(missing_ok=True)
    con = sqlite3.connect(BASE)
    con.executescript((RAIZ / "esquema.sql").read_text(encoding="utf-8"))
    ids, huerfanas, jugadores = set(), set(), {}
    print("partidos:", insertar(con, "partidos", filas_partidos(ids)))
    total = 0
    for t in TEMPORADAS:
        n = insertar(con, "jugadas", filas_jugadas(t, ids, huerfanas))
        total += n
        print(f"jugadas {t}: {n}", flush=True)
    print("jugadas:", total, "| partidos sin ficha:", sorted(huerfanas) or "ninguno")
    por_temporada = list(filas_jugadores(jugadores))
    print("jugadores:", insertar(con, "jugadores", jugadores.values()))
    print("jugador_temporada:", insertar(con, "jugador_temporada", por_temporada))
    con.commit()
    con.close()
    print(f"Listo: {BASE.name} ({BASE.stat().st_size / 1e6:.0f} MB)")


if __name__ == "__main__":
    main()
