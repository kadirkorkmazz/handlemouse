<div align="center">

<img src="assets/icon.png" width="128" alt="Icono de HandleMouse">

# HandleMouse

Gestos, botones y desplazamiento de los Logitech MX Master en macOS, también con Control Universal.

[![Última versión](https://img.shields.io/github/v/release/kadirkorkmazz/handlemouse?label=versi%C3%B3n)](https://github.com/kadirkorkmazz/handlemouse/releases/latest)
[![Compilación](https://github.com/kadirkorkmazz/handlemouse/actions/workflows/build.yml/badge.svg?branch=main)](https://github.com/kadirkorkmazz/handlemouse/actions/workflows/build.yml)
[![Licencia MIT](https://img.shields.io/badge/licencia-MIT-blue)](LICENSE)

[![Descargar para macOS](assets/download-es.svg)](https://github.com/kadirkorkmazz/handlemouse/releases/latest/download/HandleMouse.zip)

macOS 13 o posterior · chip de Apple e Intel

[English](README.md) | [Deutsch](README.de.md) | Español | [Français](README.fr.md) | [Türkçe](README.tr.md)

</div>

Una pequeña app de macOS para la barra de menús, pensada para los ratones de la serie Logitech MX Master que se usan con
Logi Options+. Hace que los botones y las ruedas funcionen como quieres en tus dos Mac, incluido el que usas a través de
Control Universal.

Con Control Universal puedes usar un solo ratón en dos Mac. Pero los ajustes de Logi Options+ solo se aplican en el Mac
al que está conectado el ratón. En el otro, el botón del pulgar y tus ajustes de desplazamiento no funcionan como los
configuraste. HandleMouse sustituye a Logi Options+ para estos ajustes: se ejecuta por separado en cada Mac y procesa lo
que llega allí del ratón. Los ajustes se eligen en HandleMouse, no se leen de Logi Options+.

<img src="assets/settings-es.png" width="400" alt="La ventana de ajustes de HandleMouse">

## Funciones

- **Botón del pulgar:** mantenlo pulsado y mueve el ratón a la izquierda, a la derecha, hacia arriba o hacia abajo, o
  simplemente haz clic. Cada uno puede tener su propia acción. Por omisión, sirve para cambiar de espacio y abrir
  Mission Control y App Exposé.
- **Botones Adelante, Atrás y de la rueda:** una acción para cada uno.
- **Acciones:** espacios, Mission Control, App Exposé, mostrar el escritorio, zoom inteligente, atrás y adelante, clic
  central, teclas multimedia y de volumen, captura de pantalla o cualquier atajo de teclado que grabes.
- **Rueda de desplazamiento:** dirección, velocidad, desplazamiento suave, y con muescas o giro libre.
- **Rueda del pulgar:** dirección y velocidad.
- En español, alemán, francés, inglés y turco.

El trackpad y los demás ratones no se ven afectados.

## Requisitos

- macOS 13 o posterior, con chip de Apple o Intel
- Un ratón de la serie Logitech MX Master conectado por Bluetooth. Los receptores USB no son compatibles.

## Instalación

1. Descarga `HandleMouse.zip` desde [Releases](https://github.com/kadirkorkmazz/handlemouse/releases), ábrelo y mueve
   HandleMouse a la carpeta Aplicaciones.
2. Abre HandleMouse. macOS pregunta si quieres abrir una app descargada de internet: haz clic en **Abrir**.
3. Permite HandleMouse en **Ajustes del Sistema > Privacidad y seguridad > Accesibilidad**. Empieza a funcionar por sí
   solo.
4. Desactiva Logi Options+, como se explica más abajo.

HandleMouse no tiene icono en el Dock. Haz clic en su icono de ratón en la barra de menús para ver **Ajustes** y
**Abrir al iniciar sesión**.

### Desactivar Logi Options+

Mientras Logi Options+ está en ejecución, toma el control del botón del pulgar y HandleMouse no puede verlo. Cerrar su
ventana no basta, porque una parte sigue funcionando en segundo plano. Para detener esa parte, escribe esto en Terminal:

```
launchctl bootout gui/$(id -u)/com.logi.cp-dev-mgr
```

Vuelve al reiniciar el Mac. Si no necesitas Logi Options+ para nada más, desinstálalo.

Si usas otra app que cambia el desplazamiento, como LinearMouse, cámbialo solo en una de las dos.

## Permisos y privacidad

- **Accesibilidad** es necesario. macOS lo pide porque HandleMouse recibe lo que haces con el ratón y el teclado, lo
  modifica y ejecuta acciones. El teclado hace falta porque el botón del pulgar se presenta como ⌘Tab.
- **Monitorización de los dispositivos de entrada** puede hacer falta solo para elegir entre muescas y giro libre, que
  se guarda en el propio ratón. Si es así, la ventana de ajustes lo indica.

Todo se procesa en tu Mac. HandleMouse no registra lo que escribes ni lo que haces, y no contiene código que se conecte
a internet. Guarda tus ajustes y escribe notas breves en el registro del sistema de macOS, como qué acción se ejecutó o
que el ratón se conectó.

## Actualización

Sal de HandleMouse, sustituye la app en la carpeta Aplicaciones y ábrela.

## Desinstalación

1. Desactiva **Abrir al iniciar sesión** en el menú de HandleMouse y sal de la app.
2. Muévela de la carpeta Aplicaciones a la Papelera.
3. Quítala de la lista de Accesibilidad y, si aparece, de Monitorización de los dispositivos de entrada.
4. Para borrar también sus ajustes, escribe `defaults delete io.github.kadirkorkmazz.handlemouse` en Terminal.

## Limitaciones

HandleMouse no sustituye el resto de Logi Options+, como la velocidad del puntero (DPI), el nivel de batería o las
actualizaciones de firmware.

## Compilar desde el código fuente

Necesitas Xcode. Se usó la versión 27.2, las demás no se han probado.

```
swift test
./build.sh
```

Si `swift test` no encuentra XCTest, añade `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` delante.

`build.sh` crea `dist/HandleMouse.app` y `dist/HandleMouse.zip`. No instala nada.
Sin un certificado Developer ID, tu compilación se firma ad hoc y macOS vuelve a pedir el permiso de Accesibilidad
después de cada compilación.

## Licencia

[MIT](LICENSE). Algunas partes están adaptadas de [LinearMouse](THIRD_PARTY_NOTICES.md), también con licencia MIT.

Este proyecto no está afiliado a Logitech ni a Apple.
