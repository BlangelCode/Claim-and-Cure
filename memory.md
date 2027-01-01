## Estado
- Reparto, expresiones y ajuste de escala implementados; validación runtime headless en Godot 4.8 pasada.

## Decisiones
- Seis casos por día: los tres personajes de cada jornada aparecen dos veces en orden barajado.
- La expresión refleja la acción `approve`/`block`, no si el veredicto fue correcto.
- Sprite escalado uniformemente al 90% del espacio disponible, centrado y recalculado al cambiar personaje/tamaño; filtrado NEAREST.

## Assets y casos
- Día 1: `tiktoker.png`, `student-fitness.png`, `reposter.png`.
- Día 2: `grandmother.png`, `uncle.png`, `grandfather.png`.
- Frames en orden `idle`, `approve`, `decline`; `grandmother.png` es una tira vertical y las demás horizontales.

## Riesgos y pendientes
- Godot configurado en VS Code: `C:\Program Files (x86)\Steam\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe`.
- Prueba runtime: `AvatarStage` 188x204; frame 96x96 escalado uniformemente a 1.7625.
