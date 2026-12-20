# YouTube Hide Ads Lab 1

Esta variante de diagnóstico parte de la versión 1.5.1. Permite aislar la pantalla negra al iniciar un vídeo con publicidad. El resultado de las pruebas en un teléfono está pendiente.

## Instalación y reversión

El APK usa el paquete `io.github.devagmi.ythavideolab` y se limita a YouTube. En Vector, quita YouTube del ámbito del módulo original y habilita YouTube Hide Ads Lab solo para YouTube. Puedes dejar el original para Music. Evita cargar ambos en el mismo proceso. Fuerza la detención de YouTube y vuelve a abrirlo. Si quieres revertir la prueba, invierte los ámbitos y vuelve a detener YouTube. Conserva los datos de la aplicación.

## Pruebas

En YouTube abre Tú → Configuración → YouTube Hide Ads → Anuncios y promociones. Mantén activados el filtro general, Anuncios de Shorts y Diagnóstico de reproducción. Cambia solo los dos controles de vídeo de esta tabla.

| Prueba | Activación | Diseño | Objetivo |
| --- | --- | --- | --- |
| C | No | No | Comprobar que el anuncio y el vídeo se reproducen |
| A | Sí | No | Aislar la activación del anuncio |
| B | No | Sí | Aislar la preparación del anuncio en el reproductor |
| AB | Sí | Sí | Reproducir el comportamiento conjunto de la versión original |

Después de cada cambio fuerza la detención de YouTube, ábrelo y toma una captura nueva. Abre un solo vídeo por intento y espera unos 15 segundos sin cambiarlo. Si no aparece ninguna llamada, prueba otro vídeo. YouTube puede dejar de servir anuncios al repetir el mismo vídeo. Evita atribuir el resultado al filtro si no hubo llamada.

En PowerShell, inicia esto con YouTube ya abierto y antes de tocar el vídeo. Sustituye C por A, B o AB según corresponda. Pulsa Ctrl+C para terminar.

```powershell
$prueba = "C"
$yt = (adb shell pidof -s com.google.android.youtube)
if (-not $yt) { throw "Abre YouTube antes de iniciar la captura" }
adb logcat --pid=$($yt.Trim()) -T 1 -v time YTHALab:I '*:S' | Tee-Object -FilePath "lab-$prueba.txt"
```

`pass` invoca el método original. `suppress` omite esa llamada. Las líneas `positionMs` indican la posición comunicada por el reproductor. Una posición creciente no garantiza que la imagen se vea. El módulo registra hasta 60 muestras de calibración por proceso, incluidas las reproducciones automáticas. El observador conserva los requisitos de la versión original. Si faltan muestras, mantén SponsorBlock habilitado y reinicia el proceso. No se registran URL, cuentas, títulos ni identificadores de vídeo en la etiqueta YTHALab.

## Compilación

Ejecuta `bash .github/video-lab/build.sh` desde la raíz en Linux x86-64 con Bash, curl, unzip, Python 3, OpenSSL y JDK 17 o superior. El flujo YouTube Hide Ads Lab hace lo mismo al recibir cambios en la rama de diagnóstico. El APK queda en `build/lab/YouTubeHideAds-Lab1.apk`. Cada compilación genera una firma de prueba efímera. Para cambiar entre firmas, desinstala únicamente el APK Lab anterior.

El archivo `diagnostic.xax` es la fuente semántica completa de esta variante, con los 13 insumos externos fijados en el snapshot. El compilador nativo Linux procede del commit de XAX indicado en toolchains.json. Los recursos se enlazan con AAPT2 y el SDK 36, conservando targetSdk 37. El script verifica el hash y el firmante del APK oficial 1.5.1 y reutiliza únicamente sus once bibliotecas y classes4.dex. XAX genera el código y los metadatos del módulo. Los controles se almacenan en las preferencias de YouTube bajo lab_shorts, lab_activation, lab_layout y lab_trace. Los demás ajustes son compartidos con el original.

Los dos controladores conservan la política suppress_video_slot. El primer byte es el interruptor general combinado con el control de cada función. Los tres bytes restantes conservan los valores de la versión de referencia. El filtro de Shorts mantiene la combinación de su preferencia con el interruptor general. La prueba permite aislar un fallo y no intenta detectar automáticamente si la transición es segura.
