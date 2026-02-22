# MountVHost 🚀

**MountVHost** es una herramienta de automatización diseñada para simplificar la creación de VirtualHosts en Apache2 para entornos de desarrollo en Linux. Con un solo comando, configura el servidor web, actualiza tus archivos de sistema y prepara tu entorno de trabajo.

## 📋 Características
- 🛠 **Automatización total**: Crea el archivo `.conf` en Apache, habilita el sitio y recarga el servicio.
- 🌐 **Gestión de DNS**: Agrega automáticamente la URL al archivo `/etc/hosts` de tu sistema.
- 📂 **Configuración local**: Genera un archivo `.vhost-config.conf` en la raíz de tu proyecto con los datos del montaje.
- 📝 **Logs independientes**: Configura archivos de error y acceso específicos para cada VirtualHost en `/var/log/apache2/`.
- ⚡ **Soporte para Frameworks**: Configuraciones optimizadas para WordPress, Laravel y Symfony.

## 📥 Requisitos
Para utilizar este script, asegúrate de cumplir con lo siguiente:
- **Sistema Operativo**: Linux (Debian, Ubuntu o derivados).
- **Servidor Web**: Apache2 instalado y en ejecución.
- **Lenguaje**: PHP 8.4 (o superior recomendado).
- **Permisos**: Acceso a `sudo` para modificar archivos de sistema.

## 🚀 Uso básico

El script utiliza el siguiente formato:
```bash
./mountvhost.sh [ruta_absoluta] [url_deseada] [-t tipo]
```

### Argumentos:
1. `[ruta_absoluta]`: La ruta completa a la carpeta de tu proyecto.
2. `[url_deseada]`: El dominio local que quieres usar (ej: `miproyecto.local`).
3. `-t [tipo]`: (Opcional) El tipo de aplicación: `wordpress`, `laravel`, `symfony` o `generic` (por defecto).

---

## 💡 Ejemplos de uso

### 1. Proyecto Genérico o Estático
Si tienes un proyecto simple en una carpeta:
```bash
./mountvhost.sh /home/usuario/proyectos/mi-web miweb.local
```

### 2. Proyecto Laravel
Laravel requiere que el `DocumentRoot` apunte a la carpeta `/public`. El script lo maneja automáticamente:
```bash
./mountvhost.sh /home/usuario/proyectos/mi-laravel laravel.test -t laravel
```

### 3. Proyecto WordPress
Configura el VirtualHost listo para manejar las reglas de WordPress:
```bash
./mountvhost.sh /var/www/html/mi-blog miblog.dev -t wordpress
```

---

## 🛠 Configuración Avanzada

### Archivo de Configuración Local (`.vhost-config.conf`)
Cada vez que ejecutas el script, se crea un archivo oculto en la carpeta de tu proyecto llamado `.vhost-config.conf`. Este archivo contiene información útil del despliegue:
```ini
APP_URL=miweb.local
APP_TYPE=generic
DOC_ROOT=/home/usuario/proyectos/mi-web
```
Puedes usar estos valores en tus scripts de automatización o tareas de despliegue.

### Cambiar ubicaciones de sistema
Si tu instalación de Apache usa rutas diferentes, puedes editar las variables al inicio del archivo `mountvhost.sh`:
- `SITES_AVAILABLE`: Ruta donde Apache guarda las configuraciones (defecto: `/etc/apache2/sites-available`).
- `LOG_DIR`: Directorio de logs (defecto: `/var/log/apache2`).

### Logs
Puedes encontrar los logs específicos de tu sitio en:
- Acceso: `/var/log/apache2/TU_URL-access.log`
- Errores: `/var/log/apache2/TU_URL-error.log`

---

## ⚠️ Notas de Seguridad
- El script solicita permisos de `sudo` para escribir en `/etc/`.
- Asegúrate de que las rutas proporcionadas sean correctas antes de confirmar la ejecución en el preview que muestra el script.
