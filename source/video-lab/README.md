# YouTube Hide Ads Lab 2

Esta variante de diagnóstico parte de la versión 1.5.1. Permite aislar la pantalla negra al iniciar un vídeo con publicidad. El resultado de las pruebas en un teléfono está pendiente.

## Instalación y reversión

El APK usa el paquete `io.github.devagmi.ythavideolab` y se limita a YouTube. En Vector, quita YouTube del ámbito del módulo original y habilita YouTube Hide Ads Lab solo para YouTube. Puedes dejar el original para Music. Evita cargar ambos en el mismo proceso. Fuerza la detención de YouTube y vuelve a abrirlo. Si quieres revertir la prueba, invierte los ámbitos y vuelve a detener YouTube. Conserva los datos de la aplicación.

## Pruebas

En YouTube abre Tú → Configuración → YouTube Hide Ads → Anuncios y promociones. Deja activos Ocultar anuncios, Anuncios de Shorts y Diagnóstico de reproducción. Para cambiar de Lab 1 a Lab 2 desinstala únicamente Lab 1. El nuevo control de Activación comienza apagado.

| Prueba | Activación | Diseño | Liberar espera inicial |
| --- | --- | --- | --- |
| C, reproducción normal | No | No | No |
| A con liberación | Sí | No | Sí |
| AB con liberación | Sí | Sí | Sí |
| A original, control del fallo | Sí | No | No |

Prueba primero A con liberación. Si el vídeo sigue mostrando publicidad, prueba AB con liberación. Si vuelve a congelarse, desactiva Activación. El interruptor de espera solo interviene con Activación y el filtro general habilitados.

Después de cada cambio fuerza la detención de YouTube, ábrelo y toma una captura nueva. Abre un solo vídeo por intento y espera unos 15 segundos sin cambiarlo. Si no aparece ninguna llamada, prueba otro vídeo. YouTube puede dejar de servir anuncios al repetir el mismo vídeo. Evita atribuir el resultado al filtro si no hubo llamada.

En PowerShell, inicia la captura antes de abrir YouTube para incluir el diagnóstico de instalación. Pulsa Ctrl+C para terminar.

```powershell
adb logcat -T 1 -v time YTHALab:I '*:S' | Tee-Object -FilePath lab2.txt
```

`pass` invoca el método original. `suppress` omite esa llamada. Las líneas `positionMs` indican la posición comunicada por el reproductor. Una posición creciente no garantiza que la imagen se vea. El módulo registra muestras de calibración sin el límite de 60 por proceso, incluidas las reproducciones automáticas. El observador conserva los requisitos de la versión original. Si faltan muestras, mantén SponsorBlock habilitado y reinicia el proceso. No se registran URL, cuentas, títulos ni identificadores de vídeo en la etiqueta YTHALab.

## Qué cambia

La [corrección de Morphe para la espera inicial](https://github.com/MorpheApp/morphe-patches/pull/4670) sirve de referencia. Lab 2 busca, en la clase del método de diseño, un único método público de instancia con dos parámetros de referencia seguidos de String y retorno j$.util.Optional. Obtiene el objeto vacío del propio tipo de retorno. El diagnóstico muestra `schedule=installed` al instalar el hook y `schedule=empty` al devolver ese objeto. Si no hay coincidencia única, registra `schedule=unresolved` y conserva el proveedor original. El filtro A continúa siendo independiente, por lo que en ese caso conviene desactivarlo.

Las trazas de Activación muestran la clase del argumento y, para listas no vacías, el tamaño y la clase del primer elemento si está presente. No indican la categoría de cada evento. Esta prueba conserva el comportamiento de A para aislar la espera. No implementa el [tratamiento de caducidad de espacios publicitarios](https://github.com/MorpheApp/morphe-patches/commit/8c9ac12ba63e694a3417cfbe6f58580fd4f1730c) de Morphe. Limita la prueba a sesiones cortas y desactiva el diagnóstico al terminar.

## Compilación

Ejecuta `bash .github/video-lab/build.sh` desde la raíz en Linux x86-64 con Bash, curl, unzip, Python 3, OpenSSL y JDK 17 o superior. El flujo YouTube Hide Ads Lab hace lo mismo al recibir cambios en la rama de diagnóstico. El APK queda en `build/lab/YouTubeHideAds-Lab2.apk`. Cada compilación genera una firma de prueba efímera. Para cambiar entre firmas, desinstala únicamente el APK Lab anterior.

El archivo `diagnostic.xax` es la fuente semántica completa de esta variante, con los 13 insumos externos fijados en el snapshot. El compilador nativo Linux procede del commit de XAX indicado en toolchains.json. Los recursos se enlazan con AAPT2 y el SDK 36, conservando targetSdk 37. El script verifica el hash y el firmante del APK oficial 1.5.1 y reutiliza únicamente sus once bibliotecas y classes4.dex. XAX genera el código y los metadatos del módulo. Los controles se almacenan en las preferencias de YouTube bajo lab_shorts, lab2_activation, lab_layout, lab_release y lab_trace. Los demás ajustes son compartidos con el original.

Los dos controladores conservan la política suppress_video_slot. El primer byte es el interruptor general combinado con el control de cada función. Los tres bytes restantes conservan los valores de la versión de referencia. El filtro de Shorts mantiene la combinación de su preferencia con el interruptor general. La prueba permite aislar un fallo y no intenta detectar automáticamente si la transición es segura.
