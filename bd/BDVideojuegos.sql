DROP DATABASE IF EXISTS roqui_games;

CREATE DATABASE roqui_games
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE roqui_games;

-- ============================================================
-- 1. USUARIOS
-- ============================================================

CREATE TABLE usuarios (
                          id_usuario INT AUTO_INCREMENT PRIMARY KEY,
                          nombre VARCHAR(512) NOT NULL,
                          apellidos VARCHAR(512),
                          nick VARCHAR(50) NOT NULL UNIQUE,
                          email VARCHAR(512) NOT NULL,
                          email_hash CHAR(64) NOT NULL UNIQUE,
                          password VARCHAR(255) NOT NULL,
                          rol ENUM('CLIENTE', 'EMPLEADO', 'ADMIN') NOT NULL DEFAULT 'CLIENTE',
                          fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                          activo BOOLEAN NOT NULL DEFAULT TRUE
);

-- ============================================================
-- 2. PLATAFORMAS
-- ============================================================

CREATE TABLE plataformas (
                             id_plataforma INT AUTO_INCREMENT PRIMARY KEY,
                             nombre VARCHAR(100) NOT NULL UNIQUE
);

-- ============================================================
-- 3. GENEROS
-- ============================================================

CREATE TABLE generos (
                         id_genero INT AUTO_INCREMENT PRIMARY KEY,
                         nombre VARCHAR(80) NOT NULL UNIQUE
);

-- ============================================================
-- 4. VIDEOJUEGOS
-- ============================================================

CREATE TABLE videojuegos (
                             id_videojuego INT AUTO_INCREMENT PRIMARY KEY,
                             codigo_producto VARCHAR(50) NOT NULL UNIQUE,
                             titulo VARCHAR(200) NOT NULL,
                             descripcion TEXT,
                             anio_lanzamiento INT,
                             id_plataforma INT NOT NULL,
                             precio_compra DECIMAL(10,2),
                             precio_alquiler DECIMAL(10,2),
                             disponible_compra BOOLEAN NOT NULL DEFAULT TRUE,
                             disponible_alquiler BOOLEAN NOT NULL DEFAULT FALSE,
                             activo BOOLEAN NOT NULL DEFAULT TRUE,
                             imagen VARCHAR(255),
                             FOREIGN KEY (id_plataforma) REFERENCES plataformas(id_plataforma),
                             CHECK (precio_compra IS NULL OR precio_compra >= 0),
                             CHECK (precio_alquiler IS NULL OR precio_alquiler >= 0)
);

-- ============================================================
-- 5. VIDEOJUEGOS_GENEROS
-- ============================================================

CREATE TABLE videojuegos_generos (
                                     id_videojuego INT NOT NULL,
                                     id_genero INT NOT NULL,
                                     PRIMARY KEY (id_videojuego, id_genero),
                                     FOREIGN KEY (id_videojuego) REFERENCES videojuegos(id_videojuego),
                                     FOREIGN KEY (id_genero) REFERENCES generos(id_genero)
);

-- ============================================================
-- 6. EJEMPLARES
-- ============================================================

CREATE TABLE ejemplares (
                            id_ejemplar INT AUTO_INCREMENT PRIMARY KEY,
                            id_videojuego INT NOT NULL,
                            codigo_ejemplar VARCHAR(60) NOT NULL UNIQUE,
                            estado ENUM('DISPONIBLE', 'ALQUILADO', 'VENDIDO', 'BAJA')
        NOT NULL DEFAULT 'DISPONIBLE',
                            observaciones VARCHAR(500),
                            FOREIGN KEY (id_videojuego) REFERENCES videojuegos(id_videojuego)
);

-- ============================================================
-- 7. PEDIDOS
-- ============================================================

CREATE TABLE pedidos (
                         id_pedido INT AUTO_INCREMENT PRIMARY KEY,
                         id_usuario INT NOT NULL,
                         fecha_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                         estado ENUM('PENDIENTE', 'CONFIRMADO', 'COMPLETADO', 'CANCELADO')
        NOT NULL DEFAULT 'PENDIENTE',
                         importe_total DECIMAL(10,2) NOT NULL DEFAULT 0.00,
                         FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario),
                         CHECK (importe_total >= 0)
);

-- ============================================================
-- 8. DETALLES_PEDIDO
-- ============================================================

CREATE TABLE detalles_pedido (
                                 id_detalle INT AUTO_INCREMENT PRIMARY KEY,
                                 id_pedido INT NOT NULL,
                                 id_videojuego INT NOT NULL,
                                 id_ejemplar INT NOT NULL,
                                 codigo_producto VARCHAR(50) NOT NULL,
                                 codigo_ejemplar VARCHAR(60) NOT NULL,
                                 nombre_videojuego VARCHAR(200) NOT NULL,
                                 tipo_operacion ENUM('COMPRA', 'ALQUILER') NOT NULL,
                                 precio_unitario DECIMAL(10,2) NOT NULL,
                                 FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido),
                                 FOREIGN KEY (id_videojuego) REFERENCES videojuegos(id_videojuego),
                                 FOREIGN KEY (id_ejemplar) REFERENCES ejemplares(id_ejemplar),
                                 CHECK (precio_unitario >= 0),
                                 INDEX idx_detalles_pedido (id_pedido),
                                 INDEX idx_detalles_ejemplar (id_ejemplar)
);

-- ============================================================
-- 9. VENTAS
-- ============================================================

CREATE TABLE ventas (
                        id_venta INT AUTO_INCREMENT PRIMARY KEY,
                        id_detalle INT NOT NULL UNIQUE,
                        fecha_venta DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                        importe DECIMAL(10,2) NOT NULL,
                        estado ENUM('REGISTRADA', 'ANULADA') NOT NULL DEFAULT 'REGISTRADA',
                        FOREIGN KEY (id_detalle) REFERENCES detalles_pedido(id_detalle),
                        CHECK (importe >= 0)
);

-- ============================================================
-- 10. ALQUILERES
-- ============================================================

CREATE TABLE alquileres (
                            id_alquiler INT AUTO_INCREMENT PRIMARY KEY,
                            id_detalle INT NOT NULL UNIQUE,
                            fecha_inicio DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                            fecha_devolucion_prevista DATE NOT NULL,
                            fecha_devolucion_real DATETIME,
                            estado ENUM('ACTIVO', 'DEVUELTO', 'RETRASADO', 'CANCELADO')
        NOT NULL DEFAULT 'ACTIVO',
                            fianza DECIMAL(10,2) NOT NULL DEFAULT 10.00,
                            recargo DECIMAL(10,2) NOT NULL DEFAULT 0.00,
                            FOREIGN KEY (id_detalle) REFERENCES detalles_pedido(id_detalle),
                            CHECK (fianza >= 0),
                            CHECK (recargo >= 0)
);

-- ============================================================
-- 11. VALORACIONES
-- ============================================================

CREATE TABLE valoraciones (
                              id_valoracion INT AUTO_INCREMENT PRIMARY KEY,
                              id_usuario INT NOT NULL,
                              id_videojuego INT NOT NULL,
                              puntuacion TINYINT NOT NULL,
                              critica TEXT,
                              fecha_valoracion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                              FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario),
                              FOREIGN KEY (id_videojuego) REFERENCES videojuegos(id_videojuego),
                              UNIQUE (id_usuario, id_videojuego),
                              CHECK (puntuacion BETWEEN 1 AND 10)
);

-- ============================================================
-- FOTOS_VIDEOJUEGOS
-- ============================================================

CREATE TABLE fotos_videojuegos (
                                   id_foto INT AUTO_INCREMENT PRIMARY KEY,
                                   id_videojuego INT NOT NULL,
                                   foto VARCHAR(255) NOT NULL,
                                   FOREIGN KEY (id_videojuego) REFERENCES videojuegos(id_videojuego)
);

-- ============================================================
-- DATOS DE PRUEBA
-- ============================================================

-- PLATAFORMAS

INSERT INTO plataformas (nombre) VALUES
                                     ('PC'),
                                     ('PlayStation'),
                                     ('PlayStation 2'),
                                     ('PlayStation 3'),
                                     ('PlayStation 4'),
                                     ('PlayStation 5'),
                                     ('Xbox'),
                                     ('Xbox 360'),
                                     ('Nintendo Entertainment System'),
                                     ('Super Nintendo'),
                                     ('Nintendo 64'),
                                     ('Game Boy'),
                                     ('Game Boy Advance'),
                                     ('Nintendo DS'),
                                     ('Nintendo Switch'),
                                     ('Sega Mega Drive');

-- GENEROS

INSERT INTO generos (nombre) VALUES
                                 ('Acción'),
                                 ('Aventura'),
                                 ('Plataformas'),
                                 ('Rol (RPG)'),
                                 ('Acción RPG'),
                                 ('Estrategia'),
                                 ('Deportes'),
                                 ('Carreras'),
                                 ('Lucha'),
                                 ('Disparos'),
                                 ('Terror'),
                                 ('Supervivencia'),
                                 ('Puzles'),
                                 ('Simulación'),
                                 ('Metroidvania');

-- ============================================================
-- USUARIOS DE PRUEBA
-- ============================================================
-- Las contraseñas están almacenadas mediante BCrypt.
-- Los email_hash se han generado con HMAC-SHA-256.
-- ============================================================

INSERT INTO usuarios
(nombre, apellidos, nick, email, email_hash, password, rol)
VALUES
    (
        'PSqef+oKx4gpWCnO/lLH27qjRXqBRdZiANQsGXXdopRoMg==',
        'KaPh8ozZLp7U6I59o3lrhVDHgttFgt19IY88B4Xo6rINMXty+VGLeeA=',
        'CarlosRetro',
        'rpkLmf6L3frqtABKUfizIvq3+PJhOMxisZ2g+n6z3yjVSgUR+4gEhv0yVprsjA==',
        'c3f5e7ffdfdf8751907378864c086699cd0ff3e06a54792ee244018772c88942',
        '$2y$10$A.fUQOO3aXL6nZv0HmHqsO1tReranIUzizepCXFTSlv0Uig/weZjG',
        'CLIENTE'
    ),
    (
        'vW+gmYaVn3ADpkbQf3VLGxAjg+4RWa+iJJ3TwOlP/Qka',
        'H/4P13/AiNrhF7VxvYWChRBvgGYC0L8rROPEpOD/cLU+GV2uH2dEZDN8Vg==',
        'LauraRetro',
        'T6aWWqgSc3fH6d425Zby1ndPLcMkIwCU9xnJ2fT9vE1msRQjV+IGL9iuHt+P',
        'c9a3a07c6bbfa2eebec50ce139fc6c59bffed4bc177faf2193b6fa05240b0213',
        '$2y$10$JuG34YJGsENNs4TCyfCrHOgOqA9EVpfU9tElBR9qMOHcqxW8Wr3y.',
        'CLIENTE'
    ),
    (
        'fwK7kICnw8MLfxY6UtkTwJD0e9w44evFtwA3KHdS4faePg==',
        'P+dwctirKB46sCNEDlQhnuCJ/XXLlSiGNaCpag/Q5tDaxxbTnAsEkgc=',
        'MiguelTienda',
        'ycZNkZF6jiXm+TqgIrIvgymUJVOxrivynTD9HEufR1Nknq3bahMu7xtnhFox2g==',
        '90600c68e07a635589f3f492e594311e90dc328b16d6fd2cf45bab479150607f',
        '$2y$10$MS9Q2BpSPI8khOdHobTt8.iMIBmIX9IqTHJ9tkMxkDQ87NH4TK.uC',
        'EMPLEADO'
    ),
    (
        'rj7A1xb/RV3l5TZH3aZAImc6fKydjeOwklkl8tMU3GQ3Bbmm+5awKt0=',
        '9A/EyqbvZ3Q5FmYQLf6N95J07zN/n68arxICMmfR1sezK6uNS5eq',
        'AdminRoqui',
        'bEgXxoVCJ0zyJFizkogBSUgjNZySrUmvoWpAjfyBLuUNdaQy/zbzpKv+T7Ix',
        '62108bbd6255ad4ced93b33d9b5fc5d4a42f852f1edbfac8f1bef8c7c557fd4d',
        '$2y$10$L6/8RDIxcDV2ux1.PaQtJOWEuZemNrAHhE0azaZjeT2VpJQ6RusAm',
        'ADMIN'
    );

-- ============================================================
-- VIDEOJUEGOS
-- ============================================================

INSERT INTO videojuegos
(codigo_producto, titulo, descripcion, anio_lanzamiento,
 id_plataforma, precio_compra, precio_alquiler,
 disponible_compra, disponible_alquiler, imagen)
VALUES
    (
        'NES-MARIO-001',
        'Super Mario Bros.',
        'Acompaña a Mario en una aventura clásica a través del Reino Champiñón para rescatar a la princesa Peach de las garras de Bowser. Recorre niveles llenos de plataformas, enemigos, tuberías secretas y bloques sorpresa mientras buscas monedas y potenciadores. Un título fundamental de la historia de los videojuegos que destaca por su diseño de niveles preciso, sus controles sencillos y una dificultad que recompensa la habilidad.',
        1985, 9, 25.00, 5.00, TRUE, TRUE, 'mario.jpg'
    ),
    (
        'SNES-ZELDA-001',
        'The Legend of Zelda: A Link to the Past',
        'Explora el reino de Hyrule en una aventura que combina exploración, combates, resolución de puzles y mazmorras repletas de secretos. Link deberá reunir objetos legendarios, enfrentarse a peligrosos enemigos y descubrir la conexión entre el Mundo de la Luz y el Mundo Oscuro para detener una amenaza que pone en peligro el reino. Su mundo interconectado, sus mazmorras ingeniosas y su variedad de herramientas lo convierten en una de las grandes aventuras de la era de los 16 bits.',
        1991, 10, 35.00, 7.00, TRUE, TRUE, 'zelda.jpg'
    ),
    (
        'PS2-GTA-001',
        'Grand Theft Auto: San Andreas',
        'Ponte en la piel de Carl Johnson, conocido como CJ, que regresa a Los Santos tras conocer la muerte de su madre y descubre que su barrio y su familia atraviesan una situación complicada. Recorre un enorme mundo abierto inspirado en California y Nevada, participa en misiones de la historia, conduce una gran variedad de vehículos y explora ciudades, pueblos y zonas rurales. Su libertad de acción, la personalización del personaje y la amplitud de sus actividades lo convirtieron en uno de los títulos más emblemáticos de PlayStation 2.',
        2004, 3, 20.00, 4.00, TRUE, TRUE, 'gta.jpg'
    ),
    (
        'MD-SONIC-001',
        'Sonic the Hedgehog',
        'Controla a Sonic, el veloz erizo azul, mientras atraviesas escenarios coloridos a toda velocidad para frustrar los planes del malvado Dr. Robotnik. Corre por colinas, bucles y plataformas, recoge anillos para protegerte de los golpes y descubre rutas alternativas escondidas en cada zona. Su combinación de velocidad, reflejos y exploración, junto con su música y su estilo visual, ayudó a convertirlo en uno de los grandes iconos de Sega y de los juegos de plataformas.',
        1991, 16, 18.00, 3.00, TRUE, TRUE, 'sonic.jpg'
    ),
    (
        'PC-DOOM-001',
        'DOOM',
        'Adéntrate en una instalación marciana invadida por criaturas demoníacas tras un experimento que ha abierto una puerta al infierno. Armado con un arsenal de armas, tendrás que recorrer complejos laberínticos, encontrar llaves, descubrir zonas secretas y sobrevivir a oleadas de enemigos cada vez más peligrosos. Su ritmo frenético, sus enfrentamientos directos y su diseño de niveles contribuyeron a definir el género de los disparos en primera persona.',
        1993, 1, 15.00, NULL, TRUE, FALSE, 'doom.jpg'
    ),
    (
        'GBA-POKEMON-001',
        'Pokémon Esmeralda',
        'Viaja por la región de Hoenn como entrenador Pokémon y emprende una aventura en la que tendrás que capturar criaturas, entrenarlas y formar un equipo capaz de superar los desafíos de los gimnasios. Durante el recorrido te enfrentarás al Equipo Aqua y al Equipo Magma, cuyos planes amenazan el equilibrio de la región, mientras descubres el papel de Pokémon legendarios como Groudon, Kyogre y Rayquaza. La aventura combina exploración, estrategia por turnos, intercambios y combates que premian la preparación del equipo.',
        2004, 13, 45.00, 8.00, TRUE, TRUE, 'pokemon.jpg'
    ),
    (
        'N64-MARIO-001',
        'Super Mario 64',
        'Mario da el salto a las tres dimensiones en una aventura por el castillo de la princesa Peach, cuyos cuadros esconden mundos llenos de estrellas por conseguir. Cada nivel plantea varios objetivos distintos y anima a explorar con libertad gracias a un control muy preciso de la cámara y los movimientos.',
        1996, 11, 40.00, 7.00, TRUE, TRUE, 'mario64.jpg'
    ),
    (
        'N64-ZELDA-001',
        'The Legend of Zelda: Ocarina of Time',
        'Link viaja entre dos épocas de Hyrule para impedir que Ganondorf se haga con la Trifuerza. Combina exploración, mazmorras con puzles y combates con fijación de objetivo, y usa la ocarina para cambiar el tiempo, abrir caminos y resolver acertijos.',
        1998, 11, 45.00, 8.00, TRUE, TRUE, 'ocarina.jpg'
    ),
    (
        'GB-TETRIS-001',
        'Tetris',
        'Encaja las piezas que caen para completar líneas antes de que la pila llegue arriba. Sencillo de aprender y difícil de dominar, fue el compañero inseparable de la Game Boy y sigue siendo uno de los puzles más jugados de la historia.',
        1989, 12, 15.00, 3.00, TRUE, TRUE, 'tetris.jpg'
    ),
    (
        'GB-POKEMON-001',
        'Pokémon Rojo',
        'Comienza tu viaje en Pueblo Paleta con tu primer Pokémon y recorre la región de Kanto para capturar criaturas, vencer a los líderes de gimnasio y frenar al Team Rocket. El inicio de la saga que convirtió el coleccionismo y el intercambio en un fenómeno.',
        1996, 12, 35.00, 6.00, TRUE, TRUE, 'pokemonrojo.jpg'
    ),
    (
        'PS1-FF7-001',
        'Final Fantasy VII',
        'Cloud se une a un grupo rebelde que lucha contra la todopoderosa corporación Shinra y acaba persiguiendo a Sefirot por todo el planeta. Un juego de rol por turnos con un sistema de materias muy flexible, una historia larga y escenarios prerenderizados que marcaron una época.',
        1997, 2, 30.00, 6.00, TRUE, TRUE, 'ff7.jpg'
    ),
    (
        'PS1-MGS-001',
        'Metal Gear Solid',
        'Solid Snake se infiltra en una base de Alaska tomada por un grupo terrorista que amenaza con lanzar un ataque nuclear. El sigilo es la clave: esconderse, distraer a los guardias y aprovechar el entorno, con una narrativa cinematográfica muy avanzada para su tiempo.',
        1998, 2, 28.00, 5.00, TRUE, TRUE, 'mgs.jpg'
    ),
    (
        'PS1-RE-001',
        'Resident Evil',
        'Un equipo de operaciones especiales queda atrapado en una mansión aislada llena de criaturas y secretos. Hay que administrar con cuidado la munición y los objetos, resolver puzles y abrir caminos poco a poco en uno de los títulos que definieron el survival horror.',
        1996, 2, 25.00, 5.00, TRUE, TRUE, 'residentevil.jpg'
    ),
    (
        'PS1-CRASH-001',
        'Crash Bandicoot',
        'Crash recorre islas tropicales, ruinas y fábricas para rescatar a su novia y detener al Doctor Neo Cortex. Plataformas en tres dimensiones con niveles lineales, cajas por romper y un ritmo rápido que exige buenos reflejos.',
        1996, 2, 20.00, 4.00, TRUE, TRUE, 'crash.jpg'
    ),
    (
        'SNES-SF2-001',
        'Street Fighter II',
        'Elige a uno de los luchadores del torneo mundial y enfréntate a rivales de todo el planeta con combos, golpes especiales y combates uno contra uno. La versión doméstica del arcade que llenó los salones recreativos de los noventa.',
        1992, 10, 22.00, 4.00, TRUE, TRUE, 'streetfighter2.jpg'
    ),
    (
        'SNES-METROID-001',
        'Super Metroid',
        'Samus Aran vuelve al planeta Zebes para recuperar una cría de Metroid robada por los piratas espaciales. Un mapa enorme e interconectado en el que cada mejora abre zonas antes inaccesibles, en una aventura de exploración que dio nombre a todo un género.',
        1994, 10, 40.00, 7.00, TRUE, TRUE, 'supermetroid.jpg'
    ),
    (
        'N64-MK64-001',
        'Mario Kart 64',
        'Carreras de karts con los personajes de Nintendo en circuitos llenos de curvas, atajos y objetos para fastidiar a los rivales. Sus partidas a pantalla partida para cuatro jugadores lo convirtieron en un clásico de las reuniones con amigos.',
        1996, 11, 35.00, 6.00, TRUE, TRUE, 'mariokart64.jpg'
    ),
    (
        'XBOX-HALO-001',
        'Halo: Combat Evolved',
        'El Jefe Maestro combate al Covenant en un misterioso mundo anillo en una campaña de disparos en primera persona con vehículos, escenarios abiertos y enemigos que reaccionan con inteligencia. El juego que dio a la primera Xbox su gran éxito.',
        2001, 7, 15.00, 3.00, TRUE, TRUE, 'halo.jpg'
    ),
    (
        'PS2-GT3-001',
        'Gran Turismo 3: A-Spec',
        'Un simulador de conducción con cientos de coches reales, carnés de conducir y campeonatos en los que ir mejorando el garaje. Su manejo realista y su apartado técnico lo convirtieron en una referencia de las carreras en PlayStation 2.',
        2001, 3, 12.00, 3.00, TRUE, TRUE, 'granturismo3.jpg'
    ),
    (
        'PS1-SOTN-001',
        'Castlevania: Symphony of the Night',
        'Alucard explora el castillo de Drácula en una aventura que mezcla acción, exploración y progresión de personaje con equipo y niveles. Un mapa lleno de secretos que se recorre de nuevo con cada habilidad conseguida.',
        1997, 2, 50.00, NULL, TRUE, FALSE, 'castlevania.jpg'
    ),
    (
        'PC-AOE2-001',
        'Age of Empires II: The Age of Kings',
        'Dirige una civilización desde la Edad Oscura hasta la Edad Imperial recogiendo recursos, levantando ciudades y formando ejércitos. Estrategia en tiempo real con campañas históricas y partidas contra la máquina o contra otros jugadores.',
        1999, 1, 20.00, NULL, TRUE, FALSE, 'aoe2.jpg'
    ),
    (
        'DS-NSMB-001',
        'New Super Mario Bros.',
        'Mario vuelve a las plataformas en dos dimensiones con nuevos objetos, como el champiñón gigante y el mini champiñón, que abren caminos secretos. Niveles clásicos con un estilo renovado, pensados para jugar en cualquier parte.',
        2006, 14, 20.00, 4.00, TRUE, TRUE, 'nsmb.jpg'
    )
;

-- ============================================================
-- RELACION VIDEOJUEGOS - GENEROS
-- ============================================================

INSERT INTO videojuegos_generos (id_videojuego, id_genero) VALUES
                                                               (1, 3),
                                                               (1, 2),
                                                               (2, 2),
                                                               (2, 4),
                                                               (2, 13),
                                                               (3, 1),
                                                               (3, 2),
                                                               (3, 8),
                                                               (4, 3),
                                                               (4, 1),
                                                               (5, 10),
                                                               (5, 1),
                                                               (6, 4),
                                                               (6, 2),
                                                               (6, 6),
                                                               (7, 3),
                                                               (7, 2),
                                                               (8, 2),
                                                               (8, 5),
                                                               (8, 13),
                                                               (9, 13),
                                                               (10, 4),
                                                               (10, 2),
                                                               (11, 4),
                                                               (11, 2),
                                                               (12, 1),
                                                               (12, 2),
                                                               (13, 11),
                                                               (13, 12),
                                                               (13, 13),
                                                               (14, 3),
                                                               (14, 2),
                                                               (15, 9),
                                                               (16, 15),
                                                               (16, 1),
                                                               (16, 2),
                                                               (17, 8),
                                                               (18, 10),
                                                               (18, 1),
                                                               (19, 8),
                                                               (19, 14),
                                                               (20, 15),
                                                               (20, 5),
                                                               (21, 6),
                                                               (22, 3),
                                                               (22, 2);

-- ============================================================
-- EJEMPLARES
-- ============================================================

INSERT INTO ejemplares (id_videojuego, codigo_ejemplar, estado) VALUES
                                                                    (1, 'EJ-MARIO-001', 'VENDIDO'),
                                                                    (1, 'EJ-MARIO-002', 'DISPONIBLE'),
                                                                    (2, 'EJ-ZELDA-001', 'DISPONIBLE'),
                                                                    (3, 'EJ-GTA-001', 'ALQUILADO'),
                                                                    (3, 'EJ-GTA-002', 'DISPONIBLE'),
                                                                    (4, 'EJ-SONIC-001', 'VENDIDO'),
                                                                    (5, 'EJ-DOOM-001', 'DISPONIBLE'),
                                                                    (6, 'EJ-POKEMON-001', 'DISPONIBLE'),
                                                                    (1, 'EJ-MARIO-003', 'DISPONIBLE'),
                                                                    (1, 'EJ-MARIO-004', 'DISPONIBLE'),
                                                                    (2, 'EJ-ZELDA-002', 'DISPONIBLE'),
                                                                    (2, 'EJ-ZELDA-003', 'DISPONIBLE'),
                                                                    (3, 'EJ-GTA-003', 'DISPONIBLE'),
                                                                    (4, 'EJ-SONIC-002', 'DISPONIBLE'),
                                                                    (4, 'EJ-SONIC-003', 'DISPONIBLE'),
                                                                    (5, 'EJ-DOOM-002', 'DISPONIBLE'),
                                                                    (6, 'EJ-POKEMON-002', 'DISPONIBLE'),
                                                                    (6, 'EJ-POKEMON-003', 'DISPONIBLE'),
                                                                    (7, 'EJ-MARIO64-001', 'DISPONIBLE'),
                                                                    (7, 'EJ-MARIO64-002', 'DISPONIBLE'),
                                                                    (7, 'EJ-MARIO64-003', 'DISPONIBLE'),
                                                                    (8, 'EJ-OCARINA-001', 'DISPONIBLE'),
                                                                    (8, 'EJ-OCARINA-002', 'DISPONIBLE'),
                                                                    (9, 'EJ-TETRIS-001', 'DISPONIBLE'),
                                                                    (9, 'EJ-TETRIS-002', 'DISPONIBLE'),
                                                                    (9, 'EJ-TETRIS-003', 'DISPONIBLE'),
                                                                    (9, 'EJ-TETRIS-004', 'DISPONIBLE'),
                                                                    (10, 'EJ-POKEROJO-001', 'DISPONIBLE'),
                                                                    (10, 'EJ-POKEROJO-002', 'DISPONIBLE'),
                                                                    (10, 'EJ-POKEROJO-003', 'DISPONIBLE'),
                                                                    (11, 'EJ-FF7-001', 'DISPONIBLE'),
                                                                    (11, 'EJ-FF7-002', 'DISPONIBLE'),
                                                                    (12, 'EJ-MGS-001', 'DISPONIBLE'),
                                                                    (12, 'EJ-MGS-002', 'DISPONIBLE'),
                                                                    (13, 'EJ-RE-001', 'DISPONIBLE'),
                                                                    (13, 'EJ-RE-002', 'DISPONIBLE'),
                                                                    (14, 'EJ-CRASH-001', 'DISPONIBLE'),
                                                                    (14, 'EJ-CRASH-002', 'DISPONIBLE'),
                                                                    (14, 'EJ-CRASH-003', 'DISPONIBLE'),
                                                                    (15, 'EJ-SF2-001', 'DISPONIBLE'),
                                                                    (15, 'EJ-SF2-002', 'DISPONIBLE'),
                                                                    (17, 'EJ-MK64-001', 'DISPONIBLE'),
                                                                    (17, 'EJ-MK64-002', 'DISPONIBLE'),
                                                                    (17, 'EJ-MK64-003', 'DISPONIBLE'),
                                                                    (18, 'EJ-HALO-001', 'DISPONIBLE'),
                                                                    (18, 'EJ-HALO-002', 'DISPONIBLE'),
                                                                    (19, 'EJ-GT3-001', 'DISPONIBLE'),
                                                                    (19, 'EJ-GT3-002', 'DISPONIBLE'),
                                                                    (19, 'EJ-GT3-003', 'DISPONIBLE'),
                                                                    (20, 'EJ-SOTN-001', 'DISPONIBLE'),
                                                                    (21, 'EJ-AOE2-001', 'DISPONIBLE'),
                                                                    (21, 'EJ-AOE2-002', 'DISPONIBLE'),
                                                                    (22, 'EJ-NSMB-001', 'DISPONIBLE'),
                                                                    (22, 'EJ-NSMB-002', 'DISPONIBLE'),
                                                                    (22, 'EJ-NSMB-003', 'DISPONIBLE');

INSERT INTO ejemplares (id_videojuego, codigo_ejemplar, estado, observaciones) VALUES
                                                                                   (16, 'EJ-METROID-001', 'BAJA', 'Cartucho dañado, retirado de la venta'),
                                                                                   (16, 'EJ-METROID-002', 'BAJA', 'Cartucho dañado, retirado de la venta');

-- ============================================================
-- PEDIDOS
-- ============================================================

INSERT INTO pedidos
(id_usuario, fecha_pedido, estado, importe_total)
VALUES
    (1, '2026-10-20 12:00:00', 'COMPLETADO', 43.00),
    (2, '2026-10-21 16:30:00', 'COMPLETADO', 4.00);

-- ============================================================
-- DETALLES DE PEDIDOS
-- ============================================================

INSERT INTO detalles_pedido
(id_pedido, id_videojuego, id_ejemplar, codigo_producto,
 codigo_ejemplar, nombre_videojuego, tipo_operacion, precio_unitario)
VALUES
    (1, 1, 1, 'NES-MARIO-001', 'EJ-MARIO-001',
     'Super Mario Bros.', 'COMPRA', 25.00),
    (1, 4, 6, 'MD-SONIC-001', 'EJ-SONIC-001',
     'Sonic the Hedgehog', 'COMPRA', 18.00),
    (2, 3, 4, 'PS2-GTA-001', 'EJ-GTA-001',
     'Grand Theft Auto: San Andreas', 'ALQUILER', 4.00);

-- ============================================================
-- VENTAS
-- ============================================================

INSERT INTO ventas (id_detalle, fecha_venta, importe, estado) VALUES
                                                                  (1, '2026-10-20 12:00:00', 25.00, 'REGISTRADA'),
                                                                  (2, '2026-10-20 12:00:00', 18.00, 'REGISTRADA');

-- ============================================================
-- ALQUILERES
-- ============================================================

INSERT INTO alquileres
(id_detalle, fecha_inicio, fecha_devolucion_prevista, estado)
VALUES
    (3, '2026-10-21 16:30:00', '2026-10-28', 'ACTIVO');

-- ============================================================
-- VALORACIONES
-- ============================================================

INSERT INTO valoraciones
(id_usuario, id_videojuego, puntuacion, critica)
VALUES
    (
        1, 1, 9,
        'Un clásico de plataformas que sigue siendo divertido décadas después. Su diseño de niveles es sencillo de entender, pero exige precisión y buenos reflejos para superar las últimas fases.'
    ),
    (
        2, 3, 8,
        'Un mundo abierto enorme para su época, con muchas actividades y una historia memorable. La libertad para explorar las ciudades y el campo hace que siempre haya algo distinto que hacer.'
    ),
    (
        1, 2, 10,
        'Una aventura sobresaliente por la variedad de sus mazmorras, los secretos que esconde Hyrule y la forma en que introduce nuevas herramientas para descubrir zonas antes inaccesibles.'
    );

-- ============================================================
-- CONTRASENAS --
--       Usuario	Correo	Contraseña	Rol
--  Carlos	carlos@example.com	Carlos123	CLIENTE
--  Laura	laura@example.com	Laura123	CLIENTE
--  Miguel	miguel@example.com	Miguel123	EMPLEADO
--  Administrador	admin@example.com	Admin123	ADMIN
-- ============================================================