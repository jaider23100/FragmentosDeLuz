# Fragmentos de Luz

Juego de plataformas 2D hecho en **Godot 4.5** para *Diseño Multimedia y Videojuegos* (Ingeniería de Software, semestre IX, FESC). Docente: Yeison Sanabria Ascanio. Versión actual: **2.0.0** (parcial final).

Morvak, el Hechicero de Sombra, robó el Cristal de Luz de Valdoria. Como Sir Aldric, recupera los fragmentos en el **Bosque Marchito**, enciende las lámparas de las **Cuevas de Valdoria** y sube a la **Torre de Morvak** para vencerlo.

## Enlaces

- Release v2.0.0 (ejecutable de Windows): https://github.com/jaider23100/FragmentosDeLuz/releases/tag/v2.0.0
- Tablero del proyecto: https://github.com/users/jaider23100/projects/4
- Video demo de la v2.0.0 (adjunto a la release): https://github.com/jaider23100/FragmentosDeLuz/releases/download/v2.0.0/FragmentosDeLuz_v2.0.0_demo.mp4
- Documento del parcial final (versión 2.0): [docs/ParcialFinal_Grupo2_FragmentosDeLuz.pdf](docs/ParcialFinal_Grupo2_FragmentosDeLuz.pdf)
- Documento del parcial final: `docs/ParcialFinal_Grupo2_FragmentosDeLuz.pdf` (se agrega con la entrega).

## Integrantes

| Integrante | Rol Scrum | Sistema a cargo |
|---|---|---|
| Jaider Villamizar | Product Owner y Developer | Jugador, progresión y jefe final |
| Camilo Vargas | Scrum Master y Developer | Niveles, narrativa y audio |
| Kevin Yaruro | Developer | Enemigos, física, plataformas y efectos |
| Diego Villamizar | Developer | Interfaz, persistencia y rendimiento |

## Versión de Godot

Godot **4.5-stable** (renderizador Compatibility). Las plantillas de exportación deben ser exactamente 4.5-stable.

## Cómo abrir y ejecutar

1. Clonar el repositorio: `git clone https://github.com/jaider23100/FragmentosDeLuz.git`
2. Abrir Godot 4.5 y, en el Project Manager, usar **Import** y seleccionar `project.godot`.
3. Ejecutar con **F5**.

## Cómo ejecutar las pruebas

Las pruebas usan **GUT 9.5.0** (`addons/gut/`) y están en `test/unit/` (25 archivos, 98 pruebas).

- **Desde el editor:** panel inferior **GUT** → *Run All*.
- **Por línea de comandos** (desde la carpeta del proyecto, en Windows):

```bash
"<ruta>\Godot_v4.5-stable_win64_console.exe" --headless --path . -s addons/gut/gut_cmdln.gd -d -gdir=res://test/unit -gexit -gjunit_xml_file=res://docs/reporte_gut.xml
```

El reporte JUnit XML queda en `docs/reporte_gut.xml`.

## Jugar sin instalar Godot

1. Descarga `FragmentosDeLuz-v2.0.0-windows.zip` desde la release v2.0.0 (enlace arriba).
2. Descomprímelo en cualquier carpeta.
3. Abre `FragmentosDeLuz.exe` (deja el `.pck` en la misma carpeta). Requiere Windows 10 u 11 de 64 bits.

El nivel desbloqueado, el volumen y las cinco mejores puntuaciones se guardan en `%APPDATA%\Godot\app_userdata\Fragmentos de Luz\partida.cfg`. Si existe el `config.cfg` de la versión 1.0.0, el juego copia de él el récord y el volumen.

## Controles

| Acción | Teclas |
|---|---|
| Moverse | A / D o ← / → |
| Saltar / doble salto | Espacio, W o ↑ |
| Impulso | Shift o K |
| Atacar | J o clic izquierdo |
| Pausa | Esc |

## Documentación en el repositorio

- `docs/adr/`: decisiones de arquitectura ADR-001 a ADR-007.
- `docs/diagramas/`: fuentes `.puml` de los diagramas y sus imágenes.
- `docs/planeacion/`: actas de planeación de las cuatro iteraciones.
- `docs/playtesting/`: kit y registros de las rondas 1 y 2.
- `docs/rendimiento/`: ficha de medición de rendimiento de la v2.0.0.

## Créditos de recursos de terceros

| Recurso | Autor | Licencia |
|---|---|---|
| Tileset del bosque (Four Seasons Platformer Tileset) | RottingPixels, reempaquetado por Brackeys (Brackeys Platformer Bundle) | CC0 |
| Fuente Pixel Operator 8 | Jayvee Enaguas (HarvettFox96), en Brackeys Platformer Bundle | CC0 |
| Efectos `salto`, `moneda`, `dano`, `fragmento`, `boton` y `derrota` | Brackeys y Asbjørn Thirslund (Brackeys Platformer Bundle) | CC0 |
| Música del nivel "Time for Adventure" | Brackeys y Sofia Thirslund (Brackeys Platformer Bundle) | CC0 |
| Música del menú "[Chiptune] Medieval: The Bard's Tale" | RandomMind (OpenGameArt) | CC0 |
| GUT 9.5.0 | Butch Wesley (bitwes) | MIT |
| Godot Engine 4.5 | Juan Linietsky, Ariel Manzur y colaboradores | MIT |

Los sprites, fondos, efectos, ilustraciones y los demás sonidos son propios del equipo. El detalle con rutas y fuentes está en [`assets/LICENCIAS.md`](assets/LICENCIAS.md).