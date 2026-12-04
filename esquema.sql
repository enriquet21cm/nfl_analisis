-- Estructura de la base. Cada tabla tiene una llave primaria (qué hace única a una fila)
-- y las llaves foráneas dicen cómo se conectan entre sí.

CREATE TABLE partidos (
    partido_id        TEXT PRIMARY KEY,
    temporada         INTEGER NOT NULL,
    semana            INTEGER NOT NULL,
    tipo              TEXT NOT NULL,        -- REG = temporada regular; WC, DIV, CON, SB = playoffs
    fecha             TEXT,
    local             TEXT NOT NULL,
    visitante         TEXT NOT NULL,
    puntos_local      INTEGER NOT NULL,
    puntos_visitante  INTEGER NOT NULL,
    estadio_neutral   INTEGER NOT NULL,     -- 1 = nadie juega en casa (Londres, Super Bowl...)
    techo             TEXT,
    superficie        TEXT,
    descanso_local     INTEGER,             -- días desde su partido anterior
    descanso_visitante INTEGER
);

CREATE TABLE jugadas (
    partido_id           TEXT NOT NULL REFERENCES partidos (partido_id),
    jugada_id            INTEGER NOT NULL,
    equipo_ofensivo      TEXT NOT NULL,
    equipo_defensivo     TEXT NOT NULL,
    cuarto               INTEGER,
    segundos_restantes   INTEGER,           -- del partido
    oportunidad          INTEGER NOT NULL,  -- 1 a 4
    yardas_por_avanzar   INTEGER,
    yardas_a_anotacion   INTEGER,
    diferencia_marcador  INTEGER,           -- puntos del ofensivo menos los del defensivo, antes de la jugada
    tipo_jugada          TEXT,              -- pass, run, punt, field_goal, no_play...
    yardas_ganadas       INTEGER,
    cuarta_convertida    INTEGER,           -- 1 si se la jugó en 4ª y consiguió el primero y diez
    cuarta_fallada       INTEGER,           -- 1 si se la jugó en 4ª y no lo consiguió
    epa                  REAL,              -- puntos esperados que sumó (o restó) la jugada
    PRIMARY KEY (partido_id, jugada_id)
);

CREATE TABLE jugadores (
    jugador_id  TEXT PRIMARY KEY,
    nombre      TEXT NOT NULL,
    posicion    TEXT
);

CREATE TABLE jugador_temporada (            -- solo temporada regular
    jugador_id        TEXT NOT NULL REFERENCES jugadores (jugador_id),
    temporada         INTEGER NOT NULL,
    equipo            TEXT,
    partidos          INTEGER,
    pases_completos   INTEGER,
    pases_intentados  INTEGER,
    yardas_pase       INTEGER,
    td_pase           INTEGER,
    intercepciones    INTEGER,
    acarreos          INTEGER,
    yardas_carrera    INTEGER,
    td_carrera        INTEGER,
    objetivos         INTEGER,              -- veces que le lanzaron el balón
    recepciones       INTEGER,
    yardas_recepcion  INTEGER,
    td_recepcion      INTEGER,
    PRIMARY KEY (jugador_id, temporada)
);

CREATE INDEX idx_partidos_temporada ON partidos (temporada);
CREATE INDEX idx_jugadas_oportunidad ON jugadas (oportunidad);
