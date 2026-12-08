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
- Los datos de la app se guardan en `localStorage` del dispositivo; no se suben al repo.
- El botón **⬇ Exportar Excel** genera un `.xlsx` (hojas *Resumen* y *Movimientos*) como respaldo
  manual en el dispositivo.
- Dentro del botón **Historial** de cada deudor, **📄 Compartir PDF** genera el resumen y la
  tabla de operaciones de esa persona para enviarla por WhatsApp o descargarla manualmente.
