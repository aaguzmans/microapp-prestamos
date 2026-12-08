# Préstamos y abonos — microapp-prestamos (PWA)

Aplicación web progresiva (PWA, *Progressive Web App*) para llevar el registro personal de
préstamos, abonos y saldos pendientes por deudor. **Se inicia vacía, sin datos de ejemplo**:
cada quien agrega sus propios deudores desde cero. No usa servidor ni base de datos: los datos
viven en el dispositivo; existe un botón para respaldarlos a Excel y otro para compartir el
historial de cada deudor en PDF por WhatsApp.

- **🌐 Demo publicada (GitHub Pages):** <https://aaguzmans.github.io/microapp-prestamos/>
- **📦 Código fuente:** <https://github.com/aaguzmans/microapp-prestamos>
- **Rama publicada:** `main` (raíz del repositorio)

---

## Capturas de pantalla

| Registro vacío al iniciar | Nuevo deudor | Ficha de un deudor con saldo |
| --- | --- | --- |
| ![Pantalla principal vacía con totales en cero](assets/docs/pantalla-lista.png) | ![Formulario para agregar un deudor](assets/docs/pantalla-nuevo.png) | ![Ficha de deudor con saldo y botones de acción](assets/docs/pantalla-ficha.png) |

Agregar otro préstamo a una persona que ya existe (sube el saldo en vez de bajarlo):

![Modal para registrar un préstamo adicional sobre un deudor existente](assets/docs/pantalla-prestamo.png)

Historial completo de una persona con resumen, operaciones y botón para compartir PDF:

![Historial por deudor con botón Compartir PDF](assets/docs/pantalla-historial.png)

---

## 1. Cómo funciona

### 1.1 Inicio limpio

- La primera apertura muestra los cuatro totales en cero y el mensaje *“Aún no hay préstamos
  registrados”*; no hay personas ni montos precargados.
- El botón **Vaciar registro** borra todos los datos guardados en ese dispositivo con confirmación.
- Al agregar el primer deudor, la información se guarda de forma automática en el navegador.

### 1.2 Cálculo del saldo por deudor

```text
Saldo pendiente = Préstamo inicial + Préstamo adicional − Abonos recibidos
```

- **Préstamo inicial:** monto principal prestado la primera vez.
- **Préstamo adicional:** acumula todas las veces que esa misma persona volvió a pedir dinero
  después; no crea un deudor nuevo, aumenta el saldo de la ficha existente.
- **Abonos recibidos:** total de pagos realizados; restan del saldo.

Las monedas se mantienen separadas: **dólares (USD, `$`)** y **colones costarricenses (CRC, `₡`)**.
Los totales nunca mezclan ambas divisas.

### 1.3 Pantalla principal

Cuatro tarjetas de resumen:

| Tarjeta | Qué muestra |
| --- | --- |
| Pendiente en USD | Suma de saldos pendientes en dólares. |
| Pendiente en colones | Suma de saldos pendientes en `₡`. |
| Deudores con saldo | Cuántas personas tienen saldo mayor a cero. |
| Abonos recibidos (₡) | Total de pagos registrados en colones. |

Debajo, una tarjeta por cada deudor con nombre, insignia de moneda, saldo grande, desglose
(préstamo inicial, adicional, abonos), fecha comprometida de pago, nota y botones de acción.

### 1.4 Flujo de uso

1. **Agregar deudor:** botón **Nuevo** (icono `+`); captura nombre, moneda, préstamo inicial,
   fecha de pago opcional y nota. Se crea el primer movimiento (préstamo inicial).
2. **Registrar abono:** en la ficha, botón **Abono** (icono de entrada); captura monto, fecha
   (hoy por defecto) y nota opcional. Al guardar: el total de abonos sube, el saldo baja y el
   movimiento se agrega al historial con su saldo corrido.
3. **Registrar préstamo:** si la misma persona vuelve a pedir dinero, botón **Préstamo**
   (icono de salida); captura monto, fecha y nota. Al guardar: el saldo **sube**, el campo
   *Préstamo adicional* se acumula y el movimiento queda con signo `+`. Usa esta acción en
   lugar de crear otro deudor con el mismo nombre.
4. **Ver historial:** botón **Historial** (icono de reloj; visible a partir de dos operaciones);
   muestra el resumen de la ficha y la lista completa de préstamos y abonos, cada línea con
   etiqueta *Préstamo* o *Abono*, monto con signo `+`/`−`, concepto y saldo corrido.
5. **Compartir PDF:** dentro del historial, botón **PDF** (icono de compartir); ver sección 1.5.
6. **Eliminar un deudor:** botón con icono de papelera y confirmación.
7. **Vaciar registro:** botón **Vaciar** de la barra superior; borra todo el contenido local.
8. **Exportar a Excel:** botón **Excel** de la barra superior; ver sección 1.6.

### 1.5 Historial por deudor y PDF para compartir por WhatsApp

El botón **Historial** de cada ficha abre el detalle completo de esa persona (no de todo el
registro):

- Encabezado con préstamo inicial, préstamos adicionales, total de abonos y saldo actual.
- Lista en orden de registro: fecha, etiqueta **Préstamo** (azul, suma) o **Abono** (verde,
  resta), nota del movimiento, monto y saldo después de cada operación.
- Pie con totales de abonos, préstamos adicionales y saldo final.

El botón **PDF** (icono de compartir) genera un archivo `historial-nombre-deudor-AAAA-MM-DD.pdf` con
encabezado, resumen, tabla (Fecha, Tipo, Concepto, Monto, Saldo) y totales:

- En celulares compatibles con la API nativa de compartir archivos (Android Chrome, la mayoría
  de navegadores modernos) aparece el menú del sistema; se elige **WhatsApp** (también puede
  enviarse por correo u otra aplicación).
- En navegadores que no permiten compartir archivos directamente, el PDF se descarga al
  dispositivo y se adjunta manualmente en el chat de WhatsApp.
- La librería **jsPDF** se carga desde CDN; la primera visita con conexión la descarga y queda
  en caché para usos posteriores.

### 1.6 Exportar a Excel (respaldo)

El botón verde **Excel** genera un libro `.xlsx` con dos hojas:

- **Resumen:** una fila por deudor con nombre, moneda, préstamo inicial, préstamo adicional
  (acumula todos los nuevos préstamos de esa persona), abonos recibidos, saldo pendiente,
  próximo pago y notas; al final los totales de pendiente en USD y en CRC.
- **Movimientos:** una fila por operación con persona, fecha, concepto, tipo (Préstamo/Abono),
  monto y saldo corrido.

Detalles del guardado:

- Nombre del archivo: `prestamos-AAAA-MM-DD.xlsx` (fecha del día de exportación).
- En navegadores de escritorio compatibles con *File System Access* (Chrome, Edge) el sistema
  operativo muestra el cuadro para elegir carpeta y nombre del archivo.
- En navegadores sin esa API (iOS Safari, varios navegadores Android) el archivo se descarga
  directamente a la carpeta de descargas del dispositivo.
- La generación usa la librería **SheetJS (`xlsx`)** cargada desde CDN; la primera carga de la
  página requiere conexión para bajarla. La app en sí funciona sin conexión después de la primera visita.

### 1.7 Dónde se guardan los datos

- Clave de `localStorage`: **`prestamos_pwa_v2`**.
- Persisten al cerrar el navegador; son locales al dispositivo/navegador y no se sincronizan
  entre varios equipos.
- No se suben al repositorio de GitHub: el código no contiene datos del usuario; el Excel es
  el respaldo manual que el usuario guarda donde quiera.

### 1.8 Modo offline e instalación (PWA)

- `manifest.webmanifest` define nombre, colores, orientación vertical e íconos de 192 y 512 px.
- `sw.js` (service worker, caché `prestamos-pwa-v4`) guarda la página, el manifest, los íconos
  y las dos librerías de CDN (Excel y PDF); la primera visita con conexión queda disponible sin
  conexión.
- Instalación: en Chrome/Android, menú **⋮ → Agregar a pantalla de inicio**; en iOS Safari,
  **Compartir → Agregar a pantalla de inicio**.
- El service worker solo opera en `https://` o `localhost`; en desarrollo local se sirve con
  un servidor pequeño (ver sección 4).

### 1.9 Diseño adaptable e iconos

- La interfaz usa espaciados, radios y tipados escalables (`clamp`) para que los totales, tarjetas
  y botones no se rompan en pantallas angostas; no hay desplazamiento horizontal en teléfonos de
  ~360–390 px ni en escritorio.
- Los botones combinan icono y etiqueta corta; la eliminación de deudor usa solo el icono de
  papelera para reducir texto. El modal de captura se muestra como hoja inferior en móvil y
  centrado en pantallas grandes.
- En pantallas de al menos 720 px las tarjetas pasan a una rejilla de dos columnas; en móvil se
  apilan en una sola columna.

---

## 2. Estructura del proyecto

```text
microapp-prestamos/
├── index.html            # App completa: HTML, CSS y JavaScript inline
├── manifest.webmanifest  # Manifesto PWA: nombre, tema, íconos, modo standalone
├── sw.js                 # Service worker: caché del cascarón y soporte offline
├── assets/
│   ├── icon-192.png      # Ícono 192×192
│   ├── icon-512.png      # Ícono 512×512 (maskable)
│   └── docs/             # Capturas usadas en este README
│       ├── pantalla-lista.png
│       ├── pantalla-nuevo.png
│       ├── pantalla-ficha.png
│       ├── pantalla-prestamo.png
│       └── pantalla-historial.png
├── .nojekyll             # Indica a GitHub Pages que no procese con Jekyll
├── publicar.sh           # Asistente opcional para crear el repo y activar Pages
├── INSTRUCCIONES.md      # Pasos manuales de publicación
└── README.md             # Esta documentación
```

`index.html` es un solo archivo autocontenido (estilos en `<style>`, lógica en `<script>`); las
únicas dependencias externas se cargan desde CDN: **SheetJS (`xlsx`)** para el `.xlsx` y
**jsPDF (`jspdf`)** para el historial en PDF.

---

## 3. Modelo de datos (esquema)

Cada deudor en `state.debtors[]` sigue esta forma (el arrancador inicial es un arreglo vacío):

```json
{
  "id": "d-ab12c3",
  "name": "Ejemplo",
  "currency": "CRC",
  "principal": 25000,
  "extra": 0,
  "paid": 0,
  "due": "15 de diciembre",
  "note": "…",
  "movements": [
    { "date": "2026-12-08", "label": "Préstamo inicial", "kind": "prestamo", "amount": 25000, "balance": 25000 }
  ]
}
```

| Campo | Tipo | Significado |
| --- | --- | --- |
| `id` | texto | Identificador único del deudor. |
| `name` | texto | Nombre visible en la tarjeta. |
| `currency` | `USD` \| `CRC` | Moneda; define el formato de los montos. |
| `principal` | número | Préstamo inicial. |
| `extra` | número | Préstamos adicionales acumulados sobre el mismo deudor. |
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
- URLs:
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
| Formatos de moneda | Funciones `fmtUSD` y `fmtCRC` en `index.html`. |
| Columnas y hojas del Excel exportado | Función `exportExcel()` en `index.html`. |
| Contenido y diseño del PDF de un deudor | Funciones `buildHistoryPDF()` y `shareHistoryPDF()` en `index.html`. |
| Nombre corto de la app, colores e íconos | `manifest.webmanifest` (`name`, `theme_color`, `icons`). |
| Nombre de la caché offline | Constante `CACHE_NAME` en `sw.js` (cambiarla en cada versión para invalidar la caché vieja). |
| Textos de ayuda y mensajes | Bloque de HTML y funciones de modal en `index.html`. |

---

## 7. Notas y límites actuales

- El almacenamiento es local por navegador/dispositivo; no hay sincronización entre varios
  celulares ni copia automática en la nube: el Excel es el respaldo manual.
- No hay backend, usuarios ni contraseñas; cualquiera que abra la URL usa la app con sus datos
  locales, que son independientes por dispositivo.
- Los abonos aceptan montos positivos; no se valida que no excedan el saldo.
- La librería de Excel y la de PDF se cargan desde CDN: la primera carga requiere conexión para
  bajarlas; sin conexión en esa primera carga el aviso indica que se reintente más tarde.
- El envío directo del PDF a WhatsApp usa la API nativa de compartir archivos; si el navegador
  no la soporta, la app descarga el PDF para adjuntarlo manualmente.
- Las fechas de los abonos se guardan con el selector de fecha (`AAAA-MM-DD`); el historial las
  muestra tal cual se capturan.
