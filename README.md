# Préstamos y abonos — microapp-prestamos (PWA)

Aplicación web progresiva (PWA, *Progressive Web App*) para llevar el registro personal de
préstamos, abonos y saldos pendientes por deudor. No usa servidor ni base de datos: toda la
información se guarda en el dispositivo y la app funciona también sin conexión.

- **🌐 Demo publicada (GitHub Pages):** <https://aaguzmans.github.io/microapp-prestamos/>
- **📦 Código fuente:** <https://github.com/aaguzmans/microapp-prestamos>
- **Rama publicada:** `main` (raíz del repositorio)

---

## Capturas de pantalla

| Lista de deudores y totales | Registrar un abono | Historial de movimientos |
| --- | --- | --- |
| ![Pantalla principal con la lista de deudores y totales](assets/docs/pantalla-lista.png) | ![Modal para registrar un abono con monto, fecha y nota](assets/docs/pantalla-abono.png) | ![Historial de movimientos con saldo corrido](assets/docs/pantalla-movimientos.png) |

---

## 1. Cómo funciona

### 1.1 Modelo sencillo por deudor

Cada persona debe un saldo que se calcula con tres números:

```text
Saldo pendiente = Préstamo inicial + Préstamo adicional − Abonos recibidos
```

- **Préstamo inicial:** monto principal prestado.
- **Préstamo adicional:** préstamos extra que se suman después (por ejemplo, el adelanto para
  pagarle a otra persona).
- **Abonos recibidos:** total de pagos que ya realizó; restan del saldo.

Las monedas se mantienen separadas: **dólares (USD, `$`)** y **colones costarricenses (CRC, `₡`)**.
Los totales nunca mezclan ambas divisas.

### 1.2 Pantalla principal

Cuatro tarjetas de resumen arriba:

| Tarjeta | Qué muestra |
| --- | --- |
| Pendiente en USD | Suma de saldos pendientes en dólares. |
| Pendiente en colones | Suma de saldos pendientes en `₡`. |
| Deudores con saldo | Cuántas personas tienen saldo mayor a cero. |
| Abonos recibidos (₡) | Total de pagos registrados en colones. |

Debajo, una tarjeta por cada deudor con nombre, insignia de moneda, saldo grande, desglose
(préstamo inicial, adicional, abonos), fecha comprometida de pago, nota y botones de acción.

### 1.3 Flujo de uso

1. **Revisar el resumen:** los pendientes por moneda y el conteo de deudores activos.
2. **Registrar un abono:** botón *Registrar abono* en la ficha; se capturan monto, fecha
   (hoy por defecto) y nota opcional. Al guardar:
   - el total de abonos sube,
   - el saldo baja automáticamente,
   - el movimiento se agrega al historial con su saldo corrido.
3. **Ver movimientos:** botón *Movimientos*; cada línea muestra fecha, concepto, monto
   (`+` préstamo en azul, `−` abono en verde) y saldo después de esa operación.
4. **Agregar deudor:** botón *＋ Nuevo deudor*; pide nombre, moneda, préstamo inicial,
   fecha de pago opcional y nota.
5. **Eliminar un registro:** botón *Eliminar* con confirmación.
6. **Restablecer:** botón *Restablecer* para volver a cargar los datos de ejemplo de fábrica
   (borra los cambios guardados en ese dispositivo).

### 1.4 Dónde se guardan los datos

- Clave de almacenamiento local en `localStorage`: **`prestamos_pwa_v1`**.
- Persisten entre cierres del navegador y permiten usar la app sin conexión.
- No se suben al repositorio de GitHub: el código y los datos de ejemplo van en el repo;
  los abonos nuevos viven solo en el navegador del dispositivo donde se registran.
- El botón *Restablecer* elimina esa clave y restaura el arreglo `SEED` del código.

### 1.5 Modo offline e instalación (PWA)

- `manifest.webmanifest` define nombre, colores, orientación vertical e íconos de 192 y 512 px.
- `sw.js` (service worker) guarda en caché la página, el manifest y los íconos; la primera
  carga queda disponible sin conexión y el navegador ofrece instalar la app.
- En Chrome/Android: menú **⋮ → Agregar a pantalla de inicio**. En iOS Safari:
  **Compartir → Agregar a pantalla de inicio**.
- El service worker solo opera en `https://` o `localhost`; por eso en desarrollo local se
  sirve con un servidor pequeño.

---

## 2. Estructura del proyecto

```text
microapp-prestamos/
├── index.html            # App completa: HTML, CSS y JavaScript inline (sin dependencias)
├── manifest.webmanifest  # Manifesto PWA: nombre, tema, íconos, modo standalone
├── sw.js                 # Service worker: caché del cascarón y soporte offline
├── assets/
│   ├── icon-192.png      # Ícono 192×192
│   ├── icon-512.png      # Ícono 512×512 (maskable)
│   └── docs/             # Capturas usadas en este README
│       ├── pantalla-lista.png
│       ├── pantalla-abono.png
│       └── pantalla-movimientos.png
├── .nojekyll             # Indica a GitHub Pages que no procese con Jekyll
├── publicar.sh           # Asistente opcional para crear el repo y activar Pages
├── INSTRUCCIONES.md      # Pasos manuales de publicación
└── README.md             # Esta documentación
```

`index.html` es un solo archivo autocontenido: estilos en `<style>`, lógica en `<script>` y
estado en objetos JavaScript simples; no usa frameworks ni herramientas de build.

---

## 3. Modelo de datos

Cada deudor en `state.debtors[]` sigue esta forma:

```json
{
  "id": "anderson",
  "name": "Anderson",
  "currency": "CRC",
  "principal": 150000,
  "extra": 40000,
  "paid": 80000,
  "due": "—",
  "note": "Adicional de ₡40,000 para pagarle a Esteban.",
  "movements": [
    { "date": "s/f",   "label": "Préstamo inicial", "kind": "prestamo", "amount": 150000, "balance": 150000 },
    { "date": "s/f",   "label": "Abono",             "kind": "abono",    "amount":  50000, "balance": 100000 },
    { "date": "19-08", "label": "Abono",             "kind": "abono",    "amount":  10000, "balance": 130000 }
  ]
}
```

| Campo | Tipo | Significado |
| --- | --- | --- |
| `id` | texto | Identificador único del deudor. |
| `name` | texto | Nombre visible en la tarjeta. |
| `currency` | `USD` \| `CRC` | Moneda; define el formato de los montos. |
| `principal` | número | Préstamo inicial. |
| `extra` | número | Préstamo adicional. |
| `paid` | número | Suma de abonos registrados. |
| `due` | texto | Fecha o compromiso de pago mostrado como etiqueta. |
| `note` | texto | Comentario libre debajo del saldo. |
| `movements[]` | arreglo | Historial ordenado de operaciones. |
| `movements[].kind` | `prestamo` \| `abono` | Suma (`+`) o resta (`−`). |
| `movements[].amount` | número | Monto de la operación en la moneda del deudor. |
| `movements[].balance` | número | Saldo corrido después de esa operación. |

Cálculo en código:

```js
const balance = (d) => d.principal + d.extra - d.paid;
```

---

## 4. Ejecución local

El service worker requiere `https://` u `localhost`; abrir el archivo con `file://` muestra la
app pero el modo offline no se activa:

```bash
cd microapp-prestamos
python3 -m http.server 8080
# abrir http://localhost:8080
```

No requiere instalación de paquetes ni compilación.

---

## 5. Despliegue en GitHub Pages

- GitHub Pages publica la rama `main` desde la **raíz** (`/`) del repositorio.
- `.nojekyll` evita que Jekyll modifique los archivos; los assets se sirven tal cual.
- Cada `git push` a `main` dispara un nuevo build (suele tardar menos de un minuto).
- URLs resultantes:
  - Sitio: <https://aaguzmans.github.io/microapp-prestamos/>
  - Repo: <https://github.com/aaguzmans/microapp-prestamos>

Publicación manual resumida:

```bash
git remote add origin https://github.com/aaguzmans/microapp-prestamos.git
git push -u origin main
# Luego: Settings → Pages → Source: Deploy from branch → main / (root)
```

El script opcional `publicar.sh` crea el repositorio, hace push y activa Pages cuando la CLI
`gh` está autenticada; detalles en `INSTRUCCIONES.md`.

---

## 6. Personalización

| Qué cambiar | Dónde |
| --- | --- |
| Datos de ejemplo iniciales | Arreglo `SEED` al inicio del `<script>` en `index.html`. |
| Nombre corto de la app, colores e íconos | `manifest.webmanifest` (`name`, `theme_color`, `icons`). |
| Nombre de la caché offline | Constante `CACHE_NAME` en `sw.js` (cambiarla en cada versión para invalidar la caché vieja). |
| Formatos de moneda | Funciones `fmtUSD` y `fmtCRC` en `index.html`. |

---

## 7. Notas y límites actuales

- El almacenamiento es local por navegador/dispositivo; no hay sincronización entre varios
  celulares ni copia automática en la nube.
- No hay backend, usuarios ni contraseñas: cualquiera que abra la URL puede ver el código y,
  en su propio dispositivo, modificar los datos locales.
- Los abonos aceptan montos positivos; no se valida que no excedan el saldo.
- Las fechas de los abonos previos del registro (por ejemplo `19-08`) se conservan como texto
  corto y no incluyen año.
