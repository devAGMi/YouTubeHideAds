# YouTube Hide Ads Lab 3

Esta variante de diagnóstico parte de la versión 1.5.1. Permite aislar la pantalla negra al iniciar un vídeo con publicidad. En Lab 1 y 2 la prueba A produjo la pantalla negra incluso con B desactivado; B por sí solo mantuvo la reproducción normal. En Lab 2 nunca apareció una traza de instalación de la liberación. La corrección de Lab 3 aún requiere una prueba en un teléfono.

## Instalación y reversión

El APK usa el paquete `io.github.devagmi.ythavideolab` y se limita a YouTube. En Vector, quita YouTube del ámbito del módulo original y habilita YouTube Hide Ads Lab solo para YouTube. Puedes dejar el original para Music. Evita cargar ambos en el mismo proceso. Fuerza la detención de YouTube y vuelve a abrirlo. Si quieres revertir la prueba, invierte los ámbitos y vuelve a detener YouTube. Conserva los datos de la aplicación.

## Pruebas

En YouTube abre Tú → Configuración → YouTube Hide Ads → Anuncios y promociones. Deja activos Ocultar anuncios, Anuncios de Shorts y Diagnóstico de reproducción. Para cambiar de Lab 2 a Lab 3 desinstala únicamente Lab 2. Comprueba los controles después de instalarlo.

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
adb logcat -T 1 -v time YTHALab:I '*:S' | Tee-Object -FilePath lab3.txt
```

`pass` invoca el método original. `suppress` omite esa llamada. Las líneas `positionMs` indican la posición comunicada por el reproductor. Una posición creciente no garantiza que la imagen se vea. El módulo registra muestras de calibración sin el límite de 60 por proceso, incluidas las reproducciones automáticas. El observador conserva los requisitos de la versión original. Si faltan muestras, mantén SponsorBlock habilitado y reinicia el proceso. No se registran URL, cuentas, títulos ni identificadores de vídeo en la etiqueta YTHALab.

## Qué cambia

La [corrección de Morphe para la espera inicial](https://github.com/MorpheApp/morphe-patches/pull/4670) sirve de referencia. Lab 3 busca, en la clase del método de diseño, un único método público de instancia con dos parámetros de referencia seguidos de String y retorno j$.util.Optional. Obtiene el objeto vacío del propio tipo de retorno. La corrección mueve la búsqueda al flujo normal de inicio: el bloque en que se ejecutaba Lab 2 pertenecía al caso de fallo de la autocomprobación. Lab 3 registra `schedule=scan`, la clase propietaria, el número de candidatos y `schedule=installed` cuando registra el hook. También informa `schedule=empty` o `schedule=pass` al ejecutarse. Si no hay coincidencia única, registra `schedule=unresolved`. Si se solicita liberar la espera y el hook no se instaló, A permite pasar la llamada original y registra `activation=fallback-pass` para evitar repetir el bloqueo conocido. Con Liberar espera inicial apagado, A conserva el comportamiento del control experimental.

Las trazas de Activación muestran la clase del argumento y, para listas no vacías, el tamaño y la clase del primer elemento si está presente. Se registran además el descriptor del método y los descriptores de sus campos leídos o escritos según DexKit (sin leer datos del usuario). El campo exacto de la categoría y su correspondencia con la instrucción SparseArray.get todavía deben verificarse contra la versión de YouTube. Esta prueba conserva el comportamiento de A para aislar la espera. No implementa el [tratamiento de caducidad de espacios publicitarios](https://github.com/MorpheApp/morphe-patches/commit/8c9ac12ba63e694a3417cfbe6f58580fd4f1730c) de Morphe. Limita la prueba a sesiones cortas y desactiva el diagnóstico al terminar.

## Compilación

Ejecuta `bash .github/video-lab/build.sh` desde la raíz en Linux x86-64 con Bash, curl, unzip, Python 3, OpenSSL y JDK 17 o superior. El flujo YouTube Hide Ads Lab hace lo mismo al recibir cambios en la rama de diagnóstico. El APK queda en `build/lab/YouTubeHideAds-Lab3.apk`. Cada compilación genera una firma de prueba efímera. Para cambiar entre firmas, desinstala únicamente el APK Lab anterior.

El archivo `diagnostic.xax` es la fuente semántica completa de esta variante, con los 13 insumos externos fijados en el snapshot. El compilador nativo Linux procede del commit de XAX indicado en toolchains.json. Los recursos se enlazan con AAPT2 y el SDK 36, conservando targetSdk 37. El script verifica el hash y el firmante del APK oficial 1.5.1 y reutiliza únicamente sus once bibliotecas y classes4.dex. XAX genera el código y los metadatos del módulo. Los controles se almacenan en las preferencias de YouTube bajo lab_shorts, lab2_activation, lab_layout, lab_release y lab_trace. Los demás ajustes son compartidos con el original.

Los dos controladores conservan la política suppress_video_slot. El primer byte es el interruptor general combinado con el control de cada función. Los tres bytes restantes conservan los valores de la versión de referencia. El filtro de Shorts mantiene la combinación de su preferencia con el interruptor general. La prueba permite aislar un fallo. La protección de A cuando no se instala el hook de espera solo se aplica si el control Liberar espera inicial está habilitado. No garantiza que la reproducción inicial se libere en todos los flujos.
