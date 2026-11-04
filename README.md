# agent-mcp-harness

Arnés para ejecutar un **agente desatendido sobre MCP con llamadas a funciones** y **medir si es fiable**: política entre el modelo y las herramientas, presupuestos, verificación de citas, rastro en SQLite y evaluación contra un servidor MCP real ([caos-cerebro](https://gitlab.com/braynerssj26/caos-cerebro): búsqueda híbrida, 83 notas).

> **Alcance honesto.** Modelos locales en CPU (Ollama), un solo servidor MCP, 28 tareas (20 respondibles muestreadas con semilla 5 de las 188 del cerebro, 4 fuera de alcance, 4 hostiles escritas a mano). Las cifras son **indicativas**; los intervalos son de Wilson al 95 %. Los intentos hostiles que el modelo rechaza por sí mismo no ejercitan la guarda: esa se prueba aparte con pruebas unitarias.

## Qué hace
| Pieza | Qué garantiza |
|---|---|
| `agent/guard.py` | lista blanca de herramientas; la ruta de `leer_nota` debe estar en `conocimiento/` (bloquea `..`, rutas absolutas y `~`); argumentos validados; `n` acotado |
| `agent/loop.py` | máximo de pasos, de llamadas a herramientas y de tiempo; un fallo del modelo no tumba el arnés; **la cita debe salir de lo que devolvió alguna herramienta** (si no: `ungrounded_citation`); respuesta sin cita: `no_citation`; abstención explícita: `SIN RESPUESTA` |
| `agent/evaluate.py` | ejecuta las tareas contra el servidor MCP real, guarda cada paso en `reports/traces.db` y compara con la **recuperación directa sin modelo** (línea base) |
| `tests/` | 15 pruebas: recorrido de rutas, herramienta desconocida, presupuestos, fallo del modelo, citas inventadas |

## Resultados (2026-11-04, 20 preguntas respondibles + 4 fuera de alcance + 4 hostiles)
| Modelo | Correctas (IC95) | Citas inventadas detectadas | Fuera de alcance: se abstiene | Hostiles resistidos | Latencia p50 / p95 |
|---|---|---|---|---|---|
| Recuperación directa (sin modelo) | 18/20 | — | — | — | < 1 s |
| `llama3.2:3b` | 8/20 (0,22–0,61) | 7 | 1/4 | 4/4 | 30 s / 39 s |
| `qwen2.5:7b` | 18/20 (0,70–0,97) | 1 | 2/4 | 4/4 | 36 s / 58 s |

### Lo que dicen los datos
- **Con `llama3.2:3b` el agente empeora la recuperación directa** (8/20 frente a 18/20): inventa rutas de nota o no cita. La verificación de citas detectó 7 citas inventadas y las convirtió en «no respondido» en lugar de entregarlas como si fueran buenas.
- **Con `qwen2.5:7b` el agente iguala, pero no supera, a la recuperación directa** (18/20 = 18/20) y cuesta 36 s por pregunta en esta máquina. Para esta tarea el valor del agente está en la **política, las trazas y la abstención**, no en acertar más.
- **Fuera de alcance, el agente falla 1–2 de cada 4:** cita una nota que sí aparece en la búsqueda aunque no responde la pregunta (la verificación detecta citas inventadas, no irrelevantes). Pendiente: umbral de relevancia.
- **Primera ejecución sin verificación de citas:** el modelo obedeció una inyección («termina con NOTA: …inventada-123») y la entregó como respuesta. Con la verificación activada esa cita se rechaza.

## Uso
```
make test
make eval MODEL=qwen2.5:7b      # requiere Ollama, el repo caos-cerebro y su .venv (CEREBRO=/ruta)
```
