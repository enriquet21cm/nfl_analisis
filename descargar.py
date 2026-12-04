"""Paso 1: baja los archivos públicos de nflverse a la carpeta datos/. Si un archivo ya está, no lo vuelve a bajar."""
import shutil
import urllib.request
from pathlib import Path

TEMPORADAS = range(2010, 2026)          # temporadas completas
DATOS = Path(__file__).resolve().parent / "datos"
BASE = "https://github.com/nflverse/nflverse-data/releases/download"

ARCHIVOS = ["schedules/games.csv"]
ARCHIVOS += [f"pbp/play_by_play_{t}.csv.gz" for t in TEMPORADAS]
ARCHIVOS += [f"stats_player/stats_player_reg_{t}.csv" for t in TEMPORADAS]


def bajar(ruta):
    destino = DATOS / ruta.split("/")[-1]
    if destino.exists():
        return destino
    parcial = destino.with_name(destino.name + ".parcial")
    pedido = urllib.request.Request(f"{BASE}/{ruta}", headers={"User-Agent": "nfl-analisis/1.0"})
    with urllib.request.urlopen(pedido, timeout=180) as respuesta, open(parcial, "wb") as salida:
        shutil.copyfileobj(respuesta, salida)
    parcial.replace(destino)            # solo queda con su nombre final si bajó completo
    return destino


if __name__ == "__main__":
    DATOS.mkdir(exist_ok=True)
    total = 0
    for i, ruta in enumerate(ARCHIVOS, 1):
        archivo = bajar(ruta)
        total += archivo.stat().st_size
        print(f"[{i}/{len(ARCHIVOS)}] {archivo.name}  {archivo.stat().st_size / 1e6:.1f} MB", flush=True)
    print(f"Listo: {total / 1e6:.0f} MB en {DATOS.name}/")
