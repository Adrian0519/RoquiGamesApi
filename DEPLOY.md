# Despliegue de RoquiGames

Guía para pasar el proyecto del entorno local a producción. Las razones de cada
decisión se explican en el apartado 7 de la memoria del proyecto.

## Dónde se despliega

| Parte | Dónde | Por qué |
|---|---|---|
| API REST y base de datos MySQL | VPS de OVHcloud (VPS-1) con Ubuntu | Permite instalar Java y MySQL y tener la API encendida todo el día a bajo coste |
| Aplicación Android | Google Play | Es la tienda oficial y transmite más confianza que distribuir el APK directamente |

## Variables de entorno en producción

El servidor tiene su propio archivo `.env`, que nunca se sube al repositorio.

| Variable | Valor en producción |
|---|---|
| `ROQUI_DB_PASSWORD` | Contraseña del usuario de MySQL del servidor |
| `ROQUI_AES_KEY` | Clave nueva, generada con `openssl rand -base64 32` |
| `ROQUI_HMAC_KEY` | Clave nueva, generada con `openssl rand -base64 32` |
| `JWT_SECRET` | Clave nueva, generada con `openssl rand -base64 32` |
| `ROQUI_IMAGENES_RUTA` | Ruta absoluta de la carpeta de portadas, por ejemplo `/opt/roqui/imagenes` |

Las claves de producción tienen que ser distintas de las de `.env.example`.
Una vez creada la base de datos, `ROQUI_AES_KEY` y `ROQUI_HMAC_KEY` no se pueden
cambiar sin volver a cifrar los datos de los usuarios.

## Pasos para la API

1. **Preparar el servidor.** Instalar Java 21 y MySQL 8.
2. **Crear la base de datos.** Ejecutar `bd/BDVideojuegos.sql`, quitando antes los
   usuarios de prueba.
3. **Crear un usuario de MySQL propio para la API**, con permisos solo sobre su base
   de datos, en lugar de usar `root`.
4. **Configurar.** Crear el `.env` con los valores de producción y la carpeta de
   imágenes indicada en `ROQUI_IMAGENES_RUTA`.
5. **Compilar y arrancar como servicio.** Generar el `.jar` con
   `./mvnw clean package` y arrancarlo como servicio del sistema, para que se
   inicie solo al encender el servidor y se reinicie si falla.
6. **HTTPS.** Poner Nginx delante de la API con un certificado gratuito de
   Let's Encrypt. En cada petición viaja el token de sesión, así que no puede ir
   sin cifrar.
7. **Cortafuegos y copias de seguridad.** Abrir solo los puertos necesarios (SSH,
   HTTP y HTTPS) y programar copias de la base de datos y de la carpeta de
   imágenes juntas, porque la base de datos solo guarda el nombre de cada portada.

## Pasos para la aplicación Android

1. **Cambiar la dirección de la API.** En `RetrofitClient`, sustituir
   `http://localhost:8080/` por el dominio del servidor con `https://`.
2. **Quitar el permiso de conexiones sin cifrar.** Eliminar
   `android:usesCleartextTraffic="true"` del `AndroidManifest.xml`, que solo hace
   falta en local.
3. **Generar el paquete firmado.** En Android Studio, crear un Android App Bundle
   (AAB) firmado con una clave propia, guardada fuera del repositorio.
4. **Prueba cerrada.** Con una cuenta personal nueva de Google Play Console, la
   aplicación tiene que pasar una prueba cerrada con al menos 12 personas durante
   14 días.
5. **Publicar** en Google Play.

## Qué le falta a la API antes de producción

- **Desactivar Swagger**, añadiendo en la configuración de producción:
  `springdoc.api-docs.enabled=false` y `springdoc.swagger-ui.enabled=false`.
- **Hacer configurables la dirección y el usuario de la base de datos.** Ahora
  están fijos en `application.properties` (`localhost` y `root`); en producción
  deben leerse del `.env`, igual que la contraseña.
- **Separar los usuarios de prueba del script de la base de datos**, para que no
  lleguen a producción.
- **HTTPS y copias de seguridad**, según los pasos anteriores.