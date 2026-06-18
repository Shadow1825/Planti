# Planti

Aplicación Flutter para analizar hojas de plantas, estimar riesgo y guardar un resumen local de diagnósticos.

## Ejecutar

La clave de Roboflow no se guarda en el código. Debe pasarse como variable de compilación:

```bash
flutter run --dart-define=ROBOFLOW_API_KEY=TU_CLAVE
```

Opcionalmente puedes cambiar el modelo y versión:

```bash
flutter run --dart-define=ROBOFLOW_API_KEY=TU_CLAVE --dart-define=ROBOFLOW_MODEL=detector-de-enferemedades --dart-define=ROBOFLOW_VERSION=2
```

## Verificación

```bash
flutter analyze
flutter test
```
