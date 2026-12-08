# Android (GUI)

Aplicación Android nativa (WebView + JavaScript) que permite consultar el catálogo local de pisos y fincas sin conexión.

- Paquete: `com.bender35.sclistpisosfincas`
- SDK mínimo: 24 (Android 7)
- Datos: se generan desde `data/pisos.json` y `data/webs.json`
- Compilación: `bash android/build.sh` (requiere Android SDK build-tools 35.0.0 y JDK 17+)

También incluye integración con **Termux**: el botón de consola abre la app en Termux si está instalada.

## Compilar

```bash
export ANDROID_SDK_ROOT="$HOME/Android/Sdk"
bash android/build.sh
```

El APK queda en `android/build/sc-list-pisos-fincas.apk`.
