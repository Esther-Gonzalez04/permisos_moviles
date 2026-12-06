# Permisos Móviles

App en Flutter de la práctica de la Semana 13 (Gestión y Políticas de Permisos Móviles) de Desarrollo Móvil Integral, IDGS 10° B, UTXJ.

Pide permisos del celular en tiempo de ejecución con `permission_handler`. Antes del aviso del sistema muestra un diálogo que explica para qué se necesita el permiso, y si el usuario lo rechaza la app sigue funcionando y le da acceso a Ajustes.

## Permisos

| Permiso | Tipo | Para qué se usa | Si se rechaza |
|---|---|---|---|
| CAMERA | Peligroso | Escaneo de códigos QR | Ingreso manual de folio |
| FINE_LOCATION | Peligroso | Geolocalización de reporte | Selección manual en mapa |
| RECORD_AUDIO | Peligroso | Dictado de observaciones | Entrada por teclado |
| INTERNET | Normal | Sincronización con API Cloud | Modo Offline-First local |

El plan ante rechazo solo se muestra como texto en la app, no se hicieron las pantallas alternativas.

## Cómo correrla

```bash
git clone https://github.com/Esther-Gonzalez04/permisos_moviles.git
cd permisos_moviles
flutter pub get
flutter run
```

Nota: `permission_handler_android` necesita `compileSdk = 37` en `android/app/build.gradle.kts`, y ya está configurado así.

Probada en un celular Realme con Android.

## Autora

Esther González Peralta