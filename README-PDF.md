# Ver la tesina en PDF mientras editamos

El proyecto compila `main.tex` a `main.pdf` con **MiKTeX (pdflatex)**, instalado en modo usuario (no necesita administrador).

## En VS Code (recomendado)

1. Abre esta carpeta en VS Code y espera a que cargue la extensión **LaTeX Workshop**.
2. Abre `main.tex` y ejecuta el comando **“LaTeX Workshop: View LaTeX PDF”** (paleta de comandos, `Ctrl+Shift+P`). Elige **“View in VS Code tab”**.
3. A partir de ahí, cada vez que guardes un cambio en cualquier `.tex`, `.bib` o imagen, se recompila automáticamente y el PDF se actualiza solo en la pestaña.

También puedes usar `Ctrl+Alt+B` para compilar manualmente.

La configuración está en `.vscode/settings.json`: usa una receta `pdflatex → bibtex → pdflatex → pdflatex` con rutas absolutas a MiKTeX, así que no depende de variables de entorno.

## Desde la terminal (fuera de VS Code)

```powershell
.\build.ps1 -Open           # compila y abre el PDF
.\build.ps1 -Watch -Open    # además recompila automáticamente al guardar cambios
```

En VS Code también hay tareas con esos mismos nombres (`Terminal > Run Task`).

## Notas

- El archivo generado es `main.pdf` (ignorado por Git). `Anexos19_20_21.pdf` es un archivo de entrada y se mantiene.
- La primera compilación puede tardar más porque MiKTeX instala paquetes y fuentes que falten; las siguientes son rápidas.
- Si aparece un error, revisa el panel **LaTeX Workshop / LaTeX Compiler** o el archivo `main.log`.
