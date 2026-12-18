# PixelCatchr

Aplicación de escritorio para capturar zonas de la pantalla, añadir anotaciones y guardar o copiar la imagen resultante.

## Tabla de contenidos

- [Requisitos](#requisitos)
- [Instalación](#instalación)
- [Uso](#uso)
- [Configuración](#configuración)
- [Crear paquetes para Linux](#crear-paquetes-para-linux)
- [Pruebas](#pruebas)
- [Estructura del proyecto](#estructura-del-proyecto)
- [Licencia](#licencia)

## Requisitos

- Python 3. El proyecto no declara una versión mínima exacta.
- `pip` y soporte para entornos virtuales.
- Un entorno de escritorio compatible con PyQt6.
- Linux X11 para el flujo de captura probado por el proyecto. Wayland puede restringir la captura y los atajos globales.
- Para crear el paquete `.deb`: Bash, `dpkg`, `dpkg-deb` y Python con `venv`.

Las dependencias de ejecución están fijadas en [`requirements.txt`](requirements.txt). La dependencia de compilación está fijada en [`requirements-build.txt`](requirements-build.txt).

## Instalación

```bash
git clone https://github.com/ejgarciaq/PixelCatchr.git
cd PixelCatchr
python3 -m venv venv
source venv/bin/activate
python -m pip install -r requirements.txt
```

Ejecuta la aplicación desde la raíz del proyecto:

```bash
python run.py
```

PixelCatchr permanece en la bandeja del sistema. Desde el menú puedes iniciar una captura de zona, capturar la pantalla completa, abrir la configuración, consultar la información o cerrar la aplicación.

## Uso

Durante una captura puedes:

- Seleccionar una zona o capturar toda la pantalla.
- Añadir lápiz, resaltador, flecha, rectángulo, texto y desenfoque.
- Cambiar el color de las herramientas.
- Deshacer anotaciones con `Ctrl+Z`.
- Guardar la captura en disco.
- Copiar la captura al portapapeles con `Ctrl+C` o el botón **Copiar**.
- Cancelar la captura con `Esc`.

`Ctrl+V` pega el contenido del portapapeles en otra aplicación. PixelCatchr no implementa pegar dentro del overlay.

Los atajos globales se manejan mediante `pynput`. En Linux, el flujo actual está orientado a X11; en Wayland el entorno puede impedir que los atajos globales o la captura funcionen como se espera.

## Configuración

La configuración se guarda con `QSettings`, usando la organización `Webtechcrafter` y la aplicación `PixelCatchr`.

Desde la ventana de ajustes puedes configurar:

- Idioma: español o inglés.
- Inicio automático con el sistema.
- Notificaciones después de capturar.
- Inclusión del cursor en la imagen.
- Fecha y hora quemada en la captura.
- Coordenadas del cursor.
- Opacidad del fondo de selección.
- Carpeta de guardado.
- Atajos globales y atajo de copia durante la captura.
- Formato de imagen: PNG, JPG o BMP.
- Patrón de nombre de archivo basado en fecha y hora.

En Linux, la opción de inicio automático crea o elimina `~/.config/autostart/pixelcatchr.desktop`, o el archivo dentro de `XDG_CONFIG_HOME/autostart` cuando esa variable está definida.

## Crear paquetes para Linux

El empaquetado genera un ejecutable independiente y un paquete Debian:

```bash
bash packaging/linux/build.sh
bash packaging/linux/build-deb.sh
```

El primer script crea el entorno `venv` si no existe, instala las dependencias de [`requirements.txt`](requirements.txt) y [`requirements-build.txt`](requirements-build.txt), y ejecuta PyInstaller con [`pixelcatchr.spec`](packaging/linux/pixelcatchr.spec).

Los artefactos se generan en `dist/linux/`:

- `pixelcatchr`: ejecutable independiente.
- `pixelcatchr_1.0_<arquitectura>.deb`: paquete Debian.

Ejecuta el binario:

```bash
./dist/linux/pixelcatchr
```

Instala el paquete `.deb`:

```bash
sudo dpkg -i dist/linux/pixelcatchr_1.0_amd64.deb
pixelcatchr
```

La arquitectura del nombre del paquete depende de `dpkg --print-architecture`.

## Pruebas

El repositorio no incluye una suite automatizada. Antes de publicar cambios, verifica al menos:

- Captura de zona y captura completa.
- Selección, movimiento y ajuste de zona.
- Herramientas de anotación y deshacer.
- Guardado en los formatos configurados.
- Copia al portapapeles con `Ctrl+C` y el botón **Copiar**.
- Inicio automático en Linux.
- Ejecución del ejecutable y del paquete `.deb` generados.

## Estructura del proyecto

```text
PixelCatchr/
├── run.py                     # Punto de entrada
├── requirements.txt           # Dependencias de ejecución
├── requirements-build.txt     # Dependencia de PyInstaller
├── src/
│   ├── main.py                # Ciclo principal y señales
│   ├── platform_linux.py      # Inicio automático en Linux
│   ├── utils.py               # Resolución de recursos
│   ├── core/
│   │   ├── hotkeys.py         # Atajos globales con pynput
│   │   ├── i18n.py            # Traducciones
│   │   └── uploader.py        # Ejemplo de carga no conectado al flujo principal
│   └── ui/
│       ├── overlay.py         # Selección, captura y anotaciones
│       ├── toolbar.py         # Barra de acciones
│       ├── tray.py            # Icono de bandeja
│       └── settings.py        # Ventana de configuración
├── assets/
│   ├── icon.png
│   ├── icon.ico
│   └── locales/
├── packaging/
│   └── linux/
│       ├── build.sh
│       ├── build-deb.sh
│       ├── pixelcatchr.spec
│       └── pixelcatchr.desktop
└── COPYRIGHT
```

## Licencia

PixelCatchr es software propietario. Copyright © 2025 Edson Jahir García Quirós. Todos los derechos reservados.

No se permite copiar, modificar, distribuir, realizar ingeniería inversa ni usar el software sin autorización explícita por escrito. Consulta [`COPYRIGHT`](COPYRIGHT) para el texto completo.
