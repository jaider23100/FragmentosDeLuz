# Acta de planeación · Iteración 3

| Campo | Valor |
|---|---|
| Proyecto | Fragmentos de Luz · parcial final (versión 2.0.0) |
| Iteración | 3 de 4 |
| Fecha de planeación | 2026-12-02 (miércoles) |
| Duración | Del miércoles 2 (tarde) al jueves 3 de diciembre |
| Asistentes | Jaider Villamizar (Product Owner), Camilo Vargas (Scrum Master), Kevin Yaruro (Developer), Diego Villamizar (Developer) |
| Velocidad anterior | Iteración 1: 21 de 21 puntos · Iteración 2: 20 de 20 puntos |
| Release de la iteración | Ninguna; la `v2.0.0` sale en la iteración 4 |

## Revisión de la iteración 2

- **Terminado:** 6 de 6 historias (HU-32 a HU-37), 20 de 20 puntos, sin desviación.
- **PR revisados:** #74 a #81 (incluye la release y los ADR).
- **Release:** `v1.2.0` con el ejecutable y los niveles 1 y 2.
- **Pruebas:** 74 de 74 GUT.
- **ADR:** ADR-005 a ADR-007 en `docs/adr/` (7 en total).
- **Qué pasó:** el navegador de Kevin no pudo adjuntar el ejecutable a la release (GitHub respondió «Something went really wrong»). La release la publicó el Product Owner; el borrador de Kevin se eliminó.
- **Cambio de plan:** la iteración 2 terminó en la mañana del miércoles, antes de lo previsto, así que **la iteración 3 se adelanta a hoy**. El jueves queda para terminarla y para corregir los hallazgos de la ronda 1.

## Objetivo de la iteración

Completar la campaña con el **nivel 3 · Torre de Morvak**: un nivel vertical con **plataformas que se derrumban** y el **combate final contra Morvak**. Cerrar la historia con el **final verdadero**. Además, hacer la **optimización** a partir del Profiler, con mediciones antes y después y un PR de tipo `perf`.

## Diseño del nivel 3 · Torre de Morvak

- **Historia:** al encender las lámparas, Aldric encuentra la escalera a la torre donde Morvak guarda la sombra. Arriba lo espera Morvak, que intenta apagar otra vez el Cristal.
- **Meta:** subir la torre y vencer a Morvak.
- **Elementos nuevos:**
  - Plataformas que se derrumban: tiemblan al pisarlas, caen al poco tiempo y vuelven a aparecer.
  - Orbes de sombra que lanza Morvak.
  - Morvak con 3 fases, más rápido en cada una.
- **Recorrido:** vertical. Se sube por plataformas, viento y plataformas móviles hasta la sala del jefe.
- **Dificultad por tramo (1 a 5):** 3 → 4 → 3 (antesala con estandarte) → 5 (jefe).
- **Victoria:** cuando Morvak pierde toda su vida, el nivel se completa y se muestra el final.

## Historias comprometidas (estimadas antes de construir)

Escala de puntos: 1, 2, 3, 5, 8, por planning poker. La rotación de revisores es la de la iteración 3: Jaider revisa a Diego, Camilo a Jaider, Kevin a Camilo y Diego a Kevin.

| Historia | Descripción corta | Puntos | Responsable (autor del PR) | Revisor |
|---|---|---|---|---|
| HU-38 | Plataformas que se derrumban al pisarlas y reaparecen | 3 | Kevin | Diego |
| HU-39 | Orbe de sombra: proyectil que daña al caballero y se destruye con la espada o al chocar | 2 | Kevin | Diego |
| HU-40 | Morvak, jefe final: máquina de estados (espera, ataca, vulnerable, herido, vencido), 3 fases y vida | 5 | Jaider | Camilo |
| HU-41 | Nivel 3 · Torre de Morvak: recorrido vertical, sala del jefe y estandartes | 5 | Camilo | Jaider |
| HU-42 | Historia hacia la torre y final verdadero tras vencer a Morvak | 2 | Camilo | Jaider |
| HU-43 | Barra de vida del jefe en el HUD | 2 | Diego | Kevin |
| HU-44 | Optimización a partir del Profiler (PR `perf`), con 3 mediciones antes y después | 3 | Diego | Kevin |

**Total comprometido: 22 puntos** (velocidad anterior: 20 y 21).

### Criterios de aceptación resumidos

- **HU-38:** Dado una plataforma que se derrumba, cuando el caballero la pisa, entonces tiembla 0,5 s, cae y vuelve a su lugar a los 3 s.
- **HU-39:** Dado un orbe de sombra, cuando toca al caballero, entonces le quita 1 corazón y desaparece. Y cuando lo golpea la espada o choca con el mundo, entonces desaparece sin hacer daño.
- **HU-40:** Dado Morvak con vida completa, cuando ataca, entonces lanza orbes y queda vulnerable unos segundos. Cuando recibe un golpe en ese momento pierde vida, y al perder un tercio pasa a la fase siguiente, más rápida. Con vida 0 el nivel se completa.
- **HU-41:** Dado el nivel 3, cuando se juega de principio a fin, entonces tiene el ascenso con plataformas que se derrumban, un estandarte antes de la sala del jefe y la sala donde aparece Morvak.
- **HU-42:** Dado que termino las cuevas, cuando se completan, entonces una pantalla cuenta la subida a la torre. Y cuando vence a Morvak, entonces el final cierra la historia y lleva a la pantalla de victoria.
- **HU-43:** Dado que entro a la sala del jefe, cuando Morvak aparece, entonces el HUD muestra su barra de vida, que baja con cada golpe y desaparece al vencerlo.
- **HU-44:** Dado los dos escenarios de medición, cuando se repiten las 3 mediciones después del PR `perf`, entonces se registra la mejora obtenida (o, si no la hay, el análisis de por qué) con V-Sync desactivada.

### Orden de integración

1. HU-38 y HU-39 (piezas del nivel y del jefe), y las mediciones «antes» de HU-44.
2. HU-40 (usa el orbe).
3. HU-41 (usa las plataformas y a Morvak) y HU-43 en paralelo.
4. HU-42 (conecta las cuevas, la torre y el final).
5. HU-44 (optimización) sobre el juego completo.

## Rendimiento (HU-44)

- **Equipo de referencia:** este PC (Dell OptiPlex AIO 7410, Intel UHD 770), con **V-Sync desactivada**, como pide la guía para que un promedio de 60 FPS sea alcanzable (respuesta al hallazgo G2-03).
- **Escenarios:** E1, la zona de mayor carga del nivel 3 (sala del jefe con orbes); E2, la transición entre niveles. Tres mediciones por escenario, antes y después.
- **Evidencia:** fichas y capturas del Profiler en `docs/rendimiento/`.

## Hallazgos de la ronda 1

Los hallazgos de la ronda 1 de playtesting (2026-12-02) se estiman en un anexo a esta acta **antes** de corregirlos, con su fecha, y se integran por PR enlazados a sus issues.

## Definición de terminado

Es la misma de las iteraciones anteriores: PR revisado con comentario, título del commit en Conventional Commits y pruebas en verde. Se agrega una regla: las piezas nuevas de la torre tienen prueba unitaria antes de usarse en el nivel.

## Riesgos

| Riesgo | Respuesta |
|---|---|
| El jefe es la historia más compleja y puede no alcanzar | Se construye primero una versión jugable (una fase con orbes y vulnerabilidad) y luego se agregan las fases; si no alcanza, se declara en deuda técnica |
| El nivel vertical cambia la cámara y la caída al vacío | `Nivel` ya tiene `limites_camara` y `limite_caida_y` por nivel; se prueba la caída en la torre |
| Los hallazgos de la ronda 1 compiten con el nivel 3 | Se priorizan por severidad; los de severidad baja pueden quedar como trabajo futuro |

## Cierre (se diligencia al terminar la iteración)

Terminado: 22 de 22 puntos (HU-38 a HU-44) · Desviación: 0 · Nivel 3, jefe Morvak y final verdadero integrados; PR `perf` #96 con mediciones antes y después (docs/rendimiento). PR: #90 a #96. La ronda 1 de playtesting se hizo el 2026-12-02 sobre la v1.2.0 (docs/playtesting/ronda1).
