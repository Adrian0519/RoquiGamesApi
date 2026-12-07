# RoquiGames API

RoquiGames es una aplicación para la gestión de una tienda especializada en
videojuegos retro, que ofrece sus juegos tanto para la venta como para el alquiler.

API REST hecha con Spring Boot. La app Android que la usa está en: https://github.com/Adrian0519/RoquiGames

## Requisitos

- Java 21
- MySQL 8
- Git Bash (o cualquier terminal)

## Configuración del entorno

### 1. Base de datos

Ejecutar el script `bd/BDVideojuegos.sql` en MySQL (por ejemplo, desde Workbench).
Crea la base de datos con los datos de prueba.

Los usuarios de prueba van en texto plano en el script. La API los cifra
automáticamente la primera vez que arranca, con las claves del `.env`.

### 2. Archivo .env

Copiar `.env.example` como `.env` en la raíz del proyecto y rellenarlo:

| Variable | Qué es |
|---|---|
| `ROQUI_DB_PASSWORD` | Contraseña de MySQL |
| `ROQUI_AES_KEY` | Clave para cifrar los datos de los usuarios |
| `ROQUI_HMAC_KEY` | Clave para el hash del email |
| `JWT_SECRET` | Clave para firmar los tokens de sesión |
| `ROQUI_IMAGENES_RUTA` | Carpeta donde se guardan las portadas (por defecto `imagenes`; puede ser cualquier ruta) |

El `.env` no se sube al repositorio (está en el `.gitignore`).

### 3. Generar las claves

Las tres claves (`ROQUI_AES_KEY`, `ROQUI_HMAC_KEY`, `JWT_SECRET`) tienen que ser
de 32 bytes en Base64. Se generan con este comando, una vez por cada clave:

```bash
openssl rand -base64 32
```

Las claves de `.env.example` son solo de ejemplo. Para un uso real hay que generar
claves propias.

Si se cambian `ROQUI_AES_KEY` o `ROQUI_HMAC_KEY` con la base de datos ya creada,
los usuarios cifrados con las claves anteriores dejan de funcionar (no se pueden
descifrar ni hacer login). En ese caso hay que volver a ejecutar
`bd/BDVideojuegos.sql` para recrear la base de datos.

### 4. Carpeta de imágenes

Por defecto, las portadas se guardan en la carpeta `imagenes` de la raíz del proyecto.
La API la crea sola al arrancar si no existe. Puede usarse otra carpeta indicándola
en `ROQUI_IMAGENES_RUTA`.

Las portadas de los juegos de prueba no están en el repositorio. Se descargan en el zip
`portadas_prueba.zip` de la Release `V1.0_EntregaFinal` y se descomprimen en esa carpeta.

Las portadas nuevas que se suban desde la aplicación se guardan en esa misma carpeta.

## Arrancar la API

Desde la terminal, en la raíz del proyecto:

```bash
./mvnw clean spring-boot:run
```

O desde IntelliJ IDEA: abrir la carpeta del proyecto y ejecutar la clase
`RoquiGamesApplication`.

En los dos casos, la API lee el `.env` de la raíz del proyecto y queda en
`http://localhost:8080`.

## Documentación (Swagger)

Con la API arrancada:

`http://localhost:8080/swagger-ui.html`

Para probar los endpoints protegidos: hacer login, copiar el token y pegarlo
en el botón **Authorize**.

## Usuarios de prueba

| Email | Contraseña | Rol |
|---|---|---|
| carlos@example.com | Carlos123 | CLIENTE |
| laura@example.com | Laura123 | CLIENTE |
| miguel@example.com | Miguel123 | EMPLEADO |
| admin@example.com | Admin123 | ADMIN |