# Préstamos y abonos — microapp-prestamos (PWA)

Aplicación web progresiva (PWA, *Progressive Web App*) para llevar el registro personal de
préstamos, abonos y saldos pendientes por deudor. **Se inicia vacía, sin datos de ejemplo**:
cada quien agrega sus propios deudores desde cero. No usa servidor ni base de datos: los datos
viven en el dispositivo; una persona puede tener varios préstamos separados, existe un botón
para respaldar todo a Excel y otro para compartir el historial de cada préstamo en PDF por
WhatsApp. La barra superior incluye un botón para cambiar entre cuatro temas de color.

- **🌐 Demo publicada (GitHub Pages):** <https://aaguzmans.github.io/microapp-prestamos/>
- **📦 Código fuente:** <https://github.com/aaguzmans/microapp-prestamos>
- **Rama publicada:** `main` (raíz del repositorio)

---

## Capturas de pantalla

| Registro vacío al iniciar | Nuevo deudor | Ficha con varios préstamos |
| --- | --- | --- |
| ![Pantalla principal vacía con totales en cero](assets/docs/pantalla-lista.png) | ![Formulario para agregar un deudor](assets/docs/pantalla-nuevo.png) | ![Persona con dos préstamos independientes](assets/docs/pantalla-ficha.png) |

Préstamo aparte: crea una obligación nueva para la misma persona, sin mezclarla con el primer préstamo:

![Modal para agregar un préstamo aparte](assets/docs/pantalla-prestamo.png)

Historial del préstamo seleccionado, con su propio PDF para compartir por WhatsApp:

![Historial de un préstamo con botón PDF](assets/docs/pantalla-historial.png)

Tema nocturno disponible con el botón de colores de la barra superior:

![Tema oscuro de la app](assets/docs/pantalla-tema.png)

---

## 1. Cómo funciona

### 1.1 Inicio limpio

- La primera apertura muestra los cuatro totales en cero y el mensaje *“Aún no hay préstamos
  registrados”*; no hay personas ni montos precargados.
- El botón **Vaciar registro** borra todos los datos guardados en ese dispositivo con confirmación.
- Al agregar el primer deudor, la información se guarda de forma automática en el navegador.

### 1.2 Préstamos separados y saldo

Cada persona puede tener varios préstamos independientes (segmentos):

```text
Saldo de un préstamo = Monto prestado − Abonos de ese préstamo
Saldo de la persona  = Suma de los saldos de sus préstamos
```

- **Préstamo aparte:** obligación nueva e independiente para la misma persona; sus abonos no
  se mezclan con los del primer préstamo.
- **Aumentar:** suma más dinero al mismo préstamo; el saldo de ese segmento sube.
- **Abono:** paga contra el préstamo seleccionado; solo baja ese segmento.

Las monedas se mantienen separadas: **dólares (USD, `$`)** y **colones costarricenses (CRC, `₡`)**.
Los totales nunca mezclan ambas divisas.

### 1.3 Pantalla principal

Cinco tarjetas de resumen:

| Tarjeta | Qué muestra |
| --- | --- |
| Pendiente en USD | Suma de saldos pendientes en dólares. |
| Pendiente en colones | Suma de saldos pendientes en `₡`. |
| Deudores con saldo | Cuántas personas tienen saldo mayor a cero. |
| Préstamos vencidos | Personas con saldo y fecha de pago anterior a hoy. |
| Abonos recibidos (₡) | Total de pagos registrados en colones. |

Debajo, una tarjeta por cada deudor con su saldo total y una caja por cada préstamo: nombre
del préstamo, nota opcional, monto prestado, abonos y saldo. El lápiz de la tarjeta edita los
datos de la persona; el lápiz de cada caja edita nombre y nota del préstamo. Cuando la persona
tiene teléfono, aparece el botón **WhatsApp** con un mensaje preparado con el saldo y estado.
Cada caja tiene sus propios botones de abono, aumento, historial y eliminación.

### 1.4 Flujo de uso

1. **Agregar deudor:** botón **Nuevo** (icono `+`); captura nombre, teléfono opcional, moneda,
   préstamo inicial, fecha de pago opcional y nota. Se crea el *Préstamo 1* con su primer
   movimiento.
2. **Editar persona:** el lápiz de la tarjeta corrige nombre, teléfono, fecha y nota general.
3. **Préstamo aparte:** botón **Préstamo aparte** de la tarjeta; captura nombre opcional del
   préstamo, monto, fecha y nota. Crea un segmento independiente para esa misma persona.
4. **Editar préstamo:** el lápiz dentro de cada caja cambia el nombre y la nota de ese segmento;
   el monto histórico se mantiene y se ajusta con Abono o Aumentar.
5. **Abono dirigido:** en la caja del préstamo, botón **Abono**; el pago solo resta de ese
   préstamo y registra su saldo corrido. Al quedar en cero muestra **Pagado**; si el monto
   excede el saldo, pide confirmación y permite registrar el exceso.
6. **Aumentar un préstamo:** botón **Aumentar** sobre el mismo préstamo; suma dinero a esa
   obligación y el saldo sube con signo `+`.
7. **Buscar y ordenar:** el campo superior busca por nombre, teléfono, nota o préstamo; el
   selector ordena por urgencia, mayor/menor saldo, nombre o filtra vencidos, por vencer y
   pagados.
8. **Estado de pago:** la fecha real se clasifica como **vencido**, **vence en ≤7 días**,
   **al día** o **pagado**; las tarjetas vencidas aparecen primero.
9. **WhatsApp:** si la persona tiene teléfono, el botón **WhatsApp** abre un panel con el
   mensaje ajustable, el saldo y el estado. **Compartir PDF** usa el menú nativo con archivo y
   texto cuando el dispositivo lo admite; **Copiar texto**, **Descargar PDF** y **Abrir chat**
   sirven como respaldo en navegadores que no adjuntan archivos directo.
10. **Historial y PDF:** botón **Historial** de cada préstamo; en el modal, botón **PDF** para
    ese préstamo específico (ver sección 1.5).
11. **Bloqueo con PIN:** el candado de la barra superior activa un PIN local; al volver a abrir
    la app pide el número hasta desbloquearla en esa sesión.
12. **Eliminar:** la papelera de cada caja borra ese préstamo; la papelera de la tarjeta borra
    a la persona con todos sus préstamos. **Vaciar** borra todo el registro local.
13. **Respaldar, Excel y restaurar:** **Respaldo** descarga un JSON; **Restaurar** lo recupera;
    **Excel** genera el libro con tres hojas (ver secciones 1.6 y 1.7).

### 1.5 Historial por préstamo y PDF para compartir por WhatsApp

El botón **Historial** de cada caja abre el detalle de ese préstamo (no mezcla los demás
préstamos de la persona):

- Encabezado con monto prestado, total de abonos y saldo pendiente.
- Lista en orden de registro: etiqueta **Préstamo** (azul, suma) o **Abono** (verde, resta),
  fecha, concepto, monto con signo `+`/`−` y saldo después de cada operación.
- Pie con total de abonos, monto prestado y saldo final.

El botón **PDF** genera `historial-nombre-persona-nombre-prestamo-AAAA-MM-DD.pdf` con
encabezado, resumen, tabla (Fecha, Tipo, Concepto, Monto, Saldo) y totales:

- En celulares compatibles con la API nativa de compartir archivos aparece el menú del
  sistema; se elige **WhatsApp** (también puede enviarse por correo u otra aplicación).
- En navegadores que no permiten compartir archivos directamente, el PDF se descarga y se
  adjunta manualmente en el chat.
- La librería **jsPDF** se carga desde CDN; la primera visita con conexión la descarga y queda
  en caché para usos posteriores.

### 1.6 Respaldo JSON y restauración

- **Respaldo** descarga `prestamos-respaldo-AAAA-MM-DD.json` con deudores, teléfonos, fechas,
  notas, préstamos, abonos y movimientos.
- **Restaurar** abre el selector de archivos del dispositivo, valida que el JSON tenga deudores
  y reemplaza el registro local tras una confirmación.
- El respaldo no depende de conexión: guárdalo en correo, Drive, mensajes o almacenamiento del
  equipo para recuperar la app en otro teléfono o después de limpiar datos del navegador.

### 1.7 Exportar a Excel (respaldo)

El botón **Excel** genera un libro `.xlsx` con tres hojas:

- **Resumen:** una fila por persona con moneda, teléfono, total prestado, abonos, saldo
  pendiente, próximo pago y nota; al final los totales de pendiente en USD y CRC.
- **Prestamos:** una fila por cada préstamo independiente con persona, nombre del préstamo,
  monto prestado, abonos, saldo y nota del segmento.
- **Movimientos:** una fila por operación con persona, préstamo, fecha, concepto, tipo
  (Préstamo/Abono), monto y saldo corrido.

Detalles del guardado:

- Nombre del archivo: `prestamos-AAAA-MM-DD.xlsx` (fecha del día de exportación).
- En navegadores de escritorio compatibles con *File System Access* (Chrome, Edge) el sistema
  muestra el cuadro para elegir carpeta y nombre.
- En navegadores sin esa API el archivo se descarga directamente a las descargas del dispositivo.
- La generación usa **SheetJS (`xlsx`)** desde CDN; la primera carga requiere conexión y luego
  queda en caché.

### 1.8 Dónde se guardan los datos

- Clave de `localStorage`: **`prestamos_pwa_v3`** para el registro; `prestamos_pin_v1` guarda
  únicamente el hash del bloqueo local y `prestamos_theme` la paleta elegida.
- Persisten al cerrar el navegador; son locales al dispositivo/navegador y no se sincronizan
  entre varios equipos.
- Los registros guardados con versiones anteriores (`prestamos_pwa_v2`, `prestamos_pwa_v1`) se
  convierten automáticamente al abrir la app: cada deudor pasa a tener su primer préstamo y
  mantiene su saldo, abonos e historial.
- No se suben al repositorio de GitHub: el código no contiene datos del usuario. Usa
  **Respaldo JSON** para mover el registro completo entre dispositivos y **Excel** para revisión
  en hojas de cálculo.

### 1.9 Modo offline e instalación (PWA)

- `manifest.webmanifest` define nombre, colores, orientación vertical e íconos de 192 y 512 px.
- `sw.js` (service worker, caché `prestamos-pwa-v11`) guarda la página, el manifest, los íconos
  y las dos librerías de CDN (Excel y PDF); la primera visita con conexión queda disponible sin
  conexión.
- Instalación: en Chrome/Android, menú **⋮ → Agregar a pantalla de inicio**; en iOS Safari,
  **Compartir → Agregar a pantalla de inicio**.
- El service worker solo opera en `https://` o `localhost`; en desarrollo local se sirve con
  un servidor pequeño (ver sección 4).

### 1.10 Diseño adaptable, modales e iconos

- La interfaz usa espaciados, radios y tipados escalables (`clamp`) para que totales, tarjetas
  y botones no se rompan en pantallas angostas; no hay desplazamiento horizontal a 360, 390 px
  ni en escritorio.
- Los campos de captura usan `font-size: 16px` en móvil para que el navegador no acerque la
  pantalla al escribir; el panel queda con altura máxima y desplazamiento interno, y el fondo
  se bloquea mientras está abierto.
- Los campos de fecha ocupan el ancho disponible y no provocan desplazamiento horizontal; los
  botones de acción quedan fijos al pie del panel con altura táctil de 42 px.
- Los errores de validación se muestran dentro del modal; el monto acepta punto y coma como
  separadores comunes (por ejemplo `10.000`, `10,000` o `1.250,50`).
- Los botones combinan icono y etiqueta corta; las eliminaciones usan solo la papelera. El modal
  es hoja inferior en móvil y centrado en pantallas grandes.
- En pantallas de al menos 720 px las tarjetas pasan a dos columnas; en móvil se apilan.

### 1.11 Temas de color

El botón de colores en la barra superior recorre cuatro paletas armoniosas:

1. **Azul** (predeterminado).
2. **Océano** (turquesa y ámbar).
3. **Atardecer** (rosa y naranja).
4. **Noche** (fondo oscuro con azul y verde suaves).

La elección se guarda en `localStorage` con la clave `prestamos_theme` y se conserva al cerrar
la app; los colores están centralizados en variables CSS bajo `:root` y los selectores
`[data-theme="ocean"]`, `[data-theme="sunset"]` y `[data-theme="noche"]`.

### 1.12 Búsqueda, orden y filtros

- El cuadro superior busca en vivo por nombre, teléfono, nota general, nombre de préstamo, nota
  del segmento y conceptos del historial.
- El selector permite ver: **Por urgencia** (predeterminado), **Mayor saldo**, **Menor saldo**,
  **Nombre A–Z**, **Vencidos**, **Por vencer** y **Pagados**.
- Los totales superiores siguen sumando todo el registro; el filtro solo cambia qué tarjetas se
  muestran debajo.

### 1.13 Pagos liquidados y pagos en exceso

- Cuando un abono deja el saldo del préstamo exactamente en cero, la caja muestra la etiqueta
  **Pagado**; si todos los segmentos de la persona están en cero, su estado pasa a *Pagado*.
- Si el abono es mayor que el saldo, la app muestra el monto del exceso y pide confirmación
  antes de guardarlo. Al aceptarlo, el saldo queda negativo como “saldo a favor”; no se marca
  como Pagado y queda visible para revisarlo.

### 1.14 Bloqueo local con PIN

- El candado de la barra superior activa un PIN de al menos cuatro caracteres. El PIN se guarda
  como resumen hash en el dispositivo, no en texto plano ni en el repositorio.
- Mientras la sesión esté desbloqueada puedes trabajar; con **Bloquear ahora** o al cerrar y
  volver a abrir la PWA, la pantalla pide el PIN antes de mostrar los datos.
- El menú del candado permite **Cambiar PIN** o **Quitar PIN** tras verificar el número actual.
- Limitación: este bloqueo oculta la interfaz y no cifra `localStorage`; no sustituye el bloqueo
  del sistema del teléfono ni un servidor con cuentas.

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
│       ├── pantalla-historial.png
│       └── pantalla-tema.png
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

Cada deudor en `state.debtors[]` posee un arreglo de préstamos independientes:

```json
{
  "id": "d-ab12c3",
  "name": "Ejemplo",
  "currency": "CRC",
  "phone": "8888 8888",
  "due": "2026-12-15",
  "note": "…",
  "loans": [
    {
      "id": "l-01",
      "title": "Préstamo familiar",
      "principal": 70000,
      "paid": 20000,
      "movements": [
        { "date": "2026-12-08", "label": "Préstamo inicial", "kind": "prestamo", "amount": 70000, "balance": 70000 },
        { "date": "2026-12-09", "label": "Pago", "kind": "abono", "amount": 20000, "balance": 50000 }
      ]
    }
  ]
}
```

| Campo | Tipo | Significado |
| --- | --- | --- |
| `id` | texto | Identificador único del deudor. |
| `name` | texto | Nombre visible en la tarjeta. |
| `currency` | `USD` \| `CRC` | Moneda; define el formato de los montos. |
| `phone` | texto | Teléfono opcional usado por el botón de WhatsApp. |
| `due` | texto ISO `AAAA-MM-DD` | Fecha general de pago; alimenta el estado vencido/próximo/al día. |
| `note` | texto | Comentario libre de la persona. |
| `loans[]` | arreglo | Préstamos independientes de esa persona. |
| `loans[].id` | texto | Identificador del préstamo. |
| `loans[].title` | texto | Nombre visible del segmento. |
| `loans[].note` | texto | Nota opcional de ese préstamo. |
| `loans[].principal` | número | Monto prestado en ese segmento (crece con *Aumentar*). |
| `loans[].paid` | número | Suma de abonos dirigidos a ese préstamo. |
| `loans[].movements[]` | arreglo | Historial ordenado de ese préstamo. |
| `movements[].kind` | `prestamo` \| `abono` | Suma (`+`) o resta (`−`). |
| `movements[].amount` | número | Monto de la operación en la moneda de la persona. |
| `movements[].balance` | número | Saldo corrido después de esa operación. |

Cálculo en código:

```js
const loanBalance = (l) => l.principal - l.paid;
const debtorBalance = (d) => d.loans.reduce((s, l) => s + loanBalance(l), 0);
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
| Contenido y diseño del PDF de un préstamo | Funciones `buildHistoryPDF()` y `shareHistoryPDF()` en `index.html`. |
| Resumen PDF enviado por WhatsApp de una persona | Funciones `buildDebtorPDF()` y `whatsappDebtor()` en `index.html`. |
| Paletas y ciclo de temas | Bloque de variables CSS `:root` / `[data-theme]` y funciones `applyTheme()`, `cycleTheme()`. |
| Nombre corto de la app e íconos | `manifest.webmanifest` (`name`, `icons`). |
| Nombre de la caché offline | Constante `CACHE_NAME` en `sw.js` (cambiarla en cada versión para invalidar la caché vieja). |
| Textos de ayuda y mensajes | Bloque de HTML y funciones de modal en `index.html`. |

---

## 7. Notas y límites actuales

- El almacenamiento es local por navegador/dispositivo; no hay sincronización entre varios
  celulares ni copia automática en la nube: usa **Respaldo JSON** o **Excel** como copia manual.
- No hay backend, usuarios ni contraseñas; cualquiera que abra la URL usa la app con sus datos
  locales, que son independientes por dispositivo.
- Los abonos aceptan montos positivos; no se valida que no excedan el saldo de ese préstamo.
- El selector de tema es local: cada dispositivo conserva su paleta elegida.
- La librería de Excel y la de PDF se cargan desde CDN: la primera carga requiere conexión para
  bajarlas; sin conexión en esa primera carga el aviso indica que se reintente más tarde.
- La web no puede forzar un archivo dentro de un chat de WhatsApp ni elegir contacto por
  seguridad. Cuando el dispositivo admite la API nativa de archivos, **Compartir PDF** envía el
  archivo con el texto; en iOS Safari o navegadores sin soporte se descarga el PDF y el chat se
  abre con el texto para adjuntarlo desde el clip de WhatsApp.
- Las fechas de los abonos se guardan con el selector de fecha (`AAAA-MM-DD`); el historial las
  muestra tal cual se capturan.
