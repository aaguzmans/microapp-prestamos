# Publicar en GitHub Pages

El proyecto ya es una PWA estática con rutas relativas (`./`), por lo que funciona tal cual
bajo `https://USUARIO.github.io/NOMBRE-REPO/` sin ninguna configuración de build.

## Opción A — GitHub CLI (recomendada)

1. Instala la CLI: <https://cli.github.com/>
2. Inicia sesión (abre el navegador y autoriza la cuenta):

   ```bash
   gh auth login
   ```

3. Dentro de esta carpeta ejecuta:

   ```bash
   bash publicar.sh prestamos-abonos-pwa public
   ```

4. Espera ~1 minuto al primer build y abre:
   `https://USUARIO.github.io/prestamos-abonos-pwa/`

El script crea el repositorio, hace push de la rama `main` y activa Pages desde la raíz.

## Opción B — Manual desde la web

1. Crea un repositorio **vacío y público** en <https://github.com/new>
   (sin marcar “Add a README”, .gitignore ni licencia).
2. En esta carpeta:

   ```bash
   git remote add origin https://github.com/USUARIO/NOMBRE-REPO.git
   git push -u origin main
   ```

3. En el repo ve a **Settings → Pages**:
   - Source: *Deploy from a branch*
   - Branch: `main`, carpeta `/(root)` → **Save**
4. Cuando termine el build, el sitio estará en
   `https://USUARIO.github.io/NOMBRE-REPO/`

## Identidad del commit (opcional)

El commit local usa una identidad genérica. Si quieres tu nombre/correo en el historial:

```bash
git config user.name "Tu Nombre"
git config user.email "tu-correo@ejemplo.com"
git commit --amend --reset-author --no-edit
git push -u origin main
```

## Notas técnicas

- `sw.js` y `manifest.webmanifest` usan rutas relativas; el service worker solo opera en
  `https://` (Pages ya lo cumple) o en `localhost`.
- El archivo `.nojekyll` evita que Jekyll procese la carpeta.
- Los datos de la app se guardan en `localStorage` del dispositivo (`prestamos_pwa_v3`); no se
  suben al repo. Los registros de versiones anteriores se migran al abrir la app.
- El botón **Excel** genera un `.xlsx` con las hojas *Resumen*, *Prestamos* y *Movimientos*;
  *Resumen* incluye el teléfono de cada persona.
- El botón **Respaldo** descarga un JSON con todo el registro; **Restaurar** lo recupera y
  reemplaza el local tras confirmar.
- Cada persona puede tener varios préstamos separados; el botón **Abono** aplica al préstamo
  seleccionado y **Aumentar** suma al mismo préstamo.
- El lápiz de la tarjeta edita nombre, teléfono, fecha de pago y nota general; el lápiz de cada
  préstamo edita su nombre y nota. El monto histórico no se reescribe: usa Abono o Aumentar.
- El cuadro de búsqueda filtra personas, teléfonos, notas y préstamos; el selector ordena por
  urgencia, saldo o nombre, y puede mostrar solo vencidos, por vencer o pagados.
- Cuando un abono deja el saldo en cero, el préstamo se marca **Pagado**. Si el abono excede el
  saldo, la app avisa el exceso y pide confirmación antes de guardarlo negativo.
- El candado activa un PIN local de cuatro caracteres o más; cambia o quita el PIN desde el
  mismo menú. Es un bloqueo visual de la app en este dispositivo, no cifrado de respaldos.
- La fecha de pago real muestra **vencido**, **vence pronto** o **al día**; las tarjetas
  vencidas aparecen primero.
- Con teléfono registrado, el botón **WhatsApp** abre un panel con el mensaje editable, el
  botón para compartir el PDF, copiar texto, descargar el PDF y abrir el chat. La web no puede
  forzar el adjunto dentro de WhatsApp: en Android con la API de archivos el PDF viaja en el
  compartido; en navegadores sin soporte se descarga y se adjunta desde el clip de WhatsApp.
- Dentro del botón **Historial** de cada préstamo, el botón **PDF** genera el resumen y la
  tabla de ese segmento para enviarla por WhatsApp o descargarla manualmente.
- El botón de colores de la barra superior cambia entre Azul, Océano, Atardecer y Noche; la
  paleta elegida se guarda en el dispositivo.
- Los modales se ajustan a la pantalla sin zoom horizontal; los errores de monto se muestran en
  línea y los botones de guardado quedan accesibles al pie del panel.
