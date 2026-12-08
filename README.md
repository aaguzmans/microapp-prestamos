# Préstamos y abonos (PWA)

Aplicación web progresiva (PWA) para registrar préstamos personales, abonos y saldos pendientes por deudor.

## Funciones

- Resumen de pendientes por moneda: USD y colones (₡).
- Ficha por deudor: préstamo inicial, préstamo adicional, abonos y saldo calculado.
- Registrar abonos con fecha y nota; el saldo se descuenta automáticamente.
- Historial de movimientos con saldo corrido.
- Agregar deudores nuevos y eliminar registros.
- Datos guardados en el dispositivo (`localStorage`).
- Funciona sin conexión mediante service worker y es instalable desde el navegador.

## Estructura

```
prestamos-pwa/
├── index.html          # App (HTML, CSS y JS inline, sin dependencias externas)
├── manifest.webmanifest # Manifesto PWA (nombre, colores, íconos, standalone)
├── sw.js               # Service worker (caché del cascarón y offline)
└── assets/
    ├── icon-192.png
    └── icon-512.png
```

## Ejecución local

El service worker solo opera en `https://` o `localhost`:

```bash
python3 -m http.server 8080
# abrir http://localhost:8080
```

## GitHub Pages

Publicado desde la rama `main`, en la raíz del repositorio (raíz del sitio Pages).
