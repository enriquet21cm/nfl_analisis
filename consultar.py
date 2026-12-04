"""Corre un archivo .sql contra nfl.db y muestra los resultados.

    python consultar.py consultas/00_practica.sql

La base se abre en solo lectura: nada de lo que escribas puede romperla.
"""
import sqlite3
import sys
from pathlib import Path

BASE = Path(__file__).resolve().parent / "nfl.db"
MAX_FILAS = 40


def sentencias(texto):
    """Separa el archivo en consultas (terminan en ';'). Lo que solo es comentario se ignora."""
    actual = ""
    for linea in texto.splitlines():
        if not actual and (not linea.strip() or linea.strip().startswith("--")):
            continue
        actual += linea + "\n"
        if sqlite3.complete_statement(actual):
            yield actual.strip()
            actual = ""
    if actual.strip():
        yield actual.strip()                 # la última puede ir sin ';'


def mostrar(cursor):
    columnas = [c[0] for c in cursor.description]
    filas = cursor.fetchmany(MAX_FILAS + 1)
    celdas = [["" if v is None else str(round(v, 3)) if isinstance(v, float) else str(v) for v in f] for f in filas[:MAX_FILAS]]
    anchos = [max([len(c)] + [len(f[i]) for f in celdas]) for i, c in enumerate(columnas)]
    print("  ".join(c.ljust(a) for c, a in zip(columnas, anchos)))
    print("  ".join("-" * a for a in anchos))
    for f in celdas:
        print("  ".join(v.ljust(a) for v, a in zip(f, anchos)))
    if len(filas) > MAX_FILAS:
        print(f"... (solo se muestran las primeras {MAX_FILAS} filas)")
    elif not filas:
        print("(sin resultados)")


def main():
    if len(sys.argv) != 2:
        sys.exit("Uso: python consultar.py consultas/archivo.sql")
    sys.stdout.reconfigure(encoding="utf-8")
    con = sqlite3.connect(f"file:{BASE.as_posix()}?mode=ro", uri=True)
    for n, consulta in enumerate(sentencias(Path(sys.argv[1]).read_text(encoding="utf-8-sig")), 1):
        print(f"\n=== Consulta {n} ===")
        try:
            mostrar(con.execute(consulta))
        except sqlite3.Error as error:
            print(f"Error de SQL: {error}")


if __name__ == "__main__":
    main()
