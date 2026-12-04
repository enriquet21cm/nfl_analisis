# Análisis de la NFL con SQL (2010-2025)

Tres preguntas sobre cómo ha cambiado el juego, respondidas con datos públicos, SQL y un poco de Python. Todo es temporada regular.

## 1. ¿La ventaja de jugar en casa ha bajado?

![Porcentaje de partidos que gana el local por temporada](graficas/01_ventaja_local.png)

| Temporadas | Partidos que gana el local |
|---|---|
| 2010-2018 | 57.3 % |
| 2019-2021 | 51.0 % |
| 2022-2025 | 54.5 % |

- Parece que sí bajó, y la caída empieza **antes** de la pandemia.
- La evidencia es **débil**: cada temporada tiene unos 260 partidos y el porcentaje brinca varios puntos de un año a otro. Podría ser azar.
- Se excluyen los estadios neutrales.

Consultas: [01_ventaja_local.sql](consultas/01_ventaja_local.sql)

## 2. ¿Los equipos se la juegan más en 4ª oportunidad, y les funciona?

![Porcentaje de cuartas oportunidades que se juegan por temporada](graficas/02_cuarta_oportunidad.png)

| Temporadas | Se la juegan | Lo logran |
|---|---|---|
| 2010-2017 | 12.1 % | 48.1 % |
| 2022-2025 | 20.4 % | 53.8 % |

- Se la juegan mucho más: el cambio empieza en **2018** y 2025 es el máximo (23.3 %).
- También les sale mejor. La distancia pesa mucho: 66 % de éxito con 1 yarda por avanzar, 30 % con 10.
- Con solo 1 yarda la mejora es más chica (de 63.6 % a 67.7 %), así que parte de la subida general podría venir de las distancias que escogen. No está probado.
- **Lo que los datos no dicen es por qué.** Mis hipótesis, sin probar: la ola de head coaches ofensivos y analíticos (como el árbol de Sean McVay), y jugadas como el *tush push* de los Eagles.

"Se la juegan" = jugada de pase o carrera, sobre el total de cuartas con pase, carrera, despeje o gol de campo.

Consultas: [02_cuarta_oportunidad.sql](consultas/02_cuarta_oportunidad.sql)

## 3. ¿Qué estadísticas de un corredor se repiten al año siguiente?

Corredores con al menos 100 acarreos en dos temporadas seguidas. La correlación va de 0 (un año no dice nada del siguiente) a 1 (lo predice perfecto).

| Grupo | Yardas totales | Yardas por acarreo |
|---|---|---|
| 2023 contra 2024 (33 casos) | 0.40 | 0.19 |
| Todos los años (428 casos) | 0.33 | 0.21 |

- Las **yardas totales** se repiten más que las yardas por acarreo, aunque ninguna se repite mucho.
- Mi hipótesis, sin probar: las totales dependen de cuánto le dan el balón al jugador, y eso cambia menos que qué tan bien corre.
- Solo cuenta a quienes siguieron teniendo 100 acarreos, así que deja fuera a lesionados y a los que perdieron el puesto.

Consultas: [03_jugadores.sql](consultas/03_jugadores.sql) y [correlacion.py](correlacion.py)

## Cómo lo hice

Es mi primer proyecto con SQL. Aprendí con Claude Code como tutor: escribí las consultas de los ejercicios, y Claude me ayudó a corregirlas y a dejarlas limpias. La carga de datos, los scripts de apoyo y buena parte de la redacción de este README y de las conclusiones también los hice con su ayuda.

## Datos

Fuente: [nflverse-data](https://github.com/nflverse/nflverse-data) (calendario, jugada por jugada y estadísticas por temporada), temporadas 2010 a 2025.
Los archivos descargados y la base no se suben al repositorio: se reconstruyen con los comandos de abajo.

```mermaid
erDiagram
    partidos ||--o{ jugadas : "partido_id"
    jugadores ||--o{ jugador_temporada : "jugador_id"
    partidos {
        text partido_id PK
        int temporada
        text tipo
        text local
        text visitante
        int puntos_local
        int puntos_visitante
        int estadio_neutral
    }
    jugadas {
        text partido_id PK, FK
        int jugada_id PK
        text equipo_ofensivo
        int oportunidad
        int yardas_por_avanzar
        text tipo_jugada
        int cuarta_convertida
        real epa
    }
    jugadores {
        text jugador_id PK
        text nombre
        text posicion
    }
    jugador_temporada {
        text jugador_id PK, FK
        int temporada PK
        text equipo
        int yardas_pase
        int yardas_carrera
        int yardas_recepcion
    }
```

| Tabla | Una fila es | Filas |
|---|---|---|
| `partidos` | un partido jugado | 4,363 |
| `jugadas` | una jugada con oportunidad (1ª a 4ª) | 648,935 |
| `jugadores` | un jugador | 7,736 |
| `jugador_temporada` | un jugador en una temporada regular | 30,437 |

Todas las columnas, con su explicación, están en [esquema.sql](esquema.sql).

Cosas que conviene saber:

- `tipo`: `REG` (temporada regular), `WC`, `DIV`, `CON`, `SB` (playoffs).
- Las franquicias que se mudaron usan su sigla actual (`LV`, `LAC`, `LA`).
- `jugadas` no incluye saques, puntos extra ni conversiones de dos puntos.
- 2022 tiene un partido menos en temporada regular (se canceló BUF-CIN).

## Cómo reproducirlo

Se necesita Python 3.10 o más nuevo. La única librería externa es `matplotlib`, para las gráficas.

```powershell
python -m pip install matplotlib
python descargar.py     # unos 320 MB en datos/
python cargar.py        # crea nfl.db
python verificar.py     # comprobaciones de calidad
python consultar.py consultas/01_ventaja_local.sql
python consultar.py consultas/02_cuarta_oportunidad.sql
python consultar.py consultas/03_jugadores.sql
python graficas/01_ventaja_local.py
python graficas/02_cuarta_oportunidad.py
python correlacion.py
```
