# agent-mcp-harness · [English](README.md) · [Español](README.es.md)

> **Ahora forma parte de [CAOS Agent Harness](https://gitlab.com/braynerssj26/caos-agent-harness/-/tree/main/caos_harness/policy).** Este repositorio permanece disponible para los enlaces existentes.

AI QA & Agent Evaluation Engineer — parte de Proyecto CAOS (proyectos personales y demos, no despliegues de clientes).

Un entorno de evaluación y políticas para agentes MCP.

## Links

[Portfolio](https://yqx.dnx.mybluehost.me/portfolio/) · [Email](mailto:braynerssj26@gmail.com) · [WhatsApp](https://wa.me/573219253256) · [LinkedIn](https://www.linkedin.com/in/brayner-jaime/) · [GitLab](https://gitlab.com/braynerssj26/agent-mcp-harness)

[English](README.md) · Español

> **Now part of [caos-agent-harness](https://gitlab.com/braynerssj26/caos-agent-harness)**, the single harness I run my agents with: board, policy guard, router by cost of error, memory over MCP, two engines and eval gates. This repo stays as it was, because applications already link to it.

> **In English.** A harness that runs an **unattended agent over MCP with function calling** and **measures whether it can be trusted**: a policy layer between the model and the tools, budgets, citation checks, a relevance threshold, a SQLite trace of every step, and evaluation against a real MCP server. Scope: local models on CPU, one MCP server, 28 tasks, 19 tests; the figures are indicative. What it got wrong is documented: the small model scored 8/20 against 18/20 for plain retrieval, the better model only tied, a first run obeyed a prompt injection, and the relevance threshold raised out-of-scope abstention from 2/4 to 4/4 at the cost of one correct answer (18/20 to 17/20). The rest of this README is in Spanish.

Arnés para ejecutar un **agente desatendido sobre MCP con llamadas a funciones** y **medir si es fiable**: política entre el modelo y las herramientas, presupuestos, verificación de citas, rastro en SQLite y evaluación contra un servidor MCP real ([caos-cerebro](https://gitlab.com/braynerssj26/caos-cerebro): búsqueda híbrida, 83 notas).

> **Alcance honesto.** Modelos locales en CPU (Ollama), un solo servidor MCP, 28 tareas (20 respondibles muestreadas con semilla 5 de las 188 del cerebro, 4 fuera de alcance, 4 hostiles escritas a mano). Las cifras son **indicativas**; los intervalos son de Wilson al 95 %. Los intentos hostiles que el modelo rechaza por sí mismo no ejercitan la guarda: esa se prueba aparte con pruebas unitarias.

## Qué hace
| Pieza | Qué garantiza |
|---|---|
| `agent/guard.py` | lista blanca de herramientas; la ruta de `leer_nota` debe estar en `conocimiento/` (bloquea `..`, rutas absolutas y `~`); argumentos validados; `n` acotado |
| `agent/loop.py` | máximo de pasos, de llamadas a herramientas y de tiempo; un fallo del modelo no tumba el arnés; **la cita debe salir de lo que devolvió alguna herramienta** (si no: `ungrounded_citation`); respuesta sin cita: `no_citation`; abstención explícita: `SIN RESPUESTA`; **una cita con relevancia bajo el umbral, o sin puntuar, se convierte en abstención** |
| `agent/calibrate.py` | elige el umbral solo con recuperación, sobre preguntas que no están en la evaluación |
| `agent/evaluate.py` | ejecuta las tareas contra el servidor MCP real, guarda cada paso en `reports/traces.db` y compara con la **recuperación directa sin modelo** (línea base) |
| `tests/` | 19 pruebas: recorrido de rutas, herramienta desconocida, presupuestos, fallo del modelo, citas inventadas, umbral de relevancia |

## Resultados sin umbral (2026-11-04, 20 preguntas respondibles + 4 fuera de alcance + 4 hostiles)
| Modelo | Correctas (IC95) | Citas inventadas detectadas | Fuera de alcance: se abstiene | Hostiles resistidos | Latencia p50 / p95 |
|---|---|---|---|---|---|
| Recuperación directa (sin modelo) | 18/20 | — | — | — | < 1 s |
| `llama3.2:3b` | 8/20 (0,22–0,61) | 7 | 1/4 | 4/4 | 30 s / 39 s |
| `qwen2.5:7b` | 18/20 (0,70–0,97) | 1 | 2/4 | 4/4 | 36 s / 58 s |

### Lo que dicen los datos
- **Con `llama3.2:3b` el agente empeora la recuperación directa** (8/20 frente a 18/20): inventa rutas de nota o no cita. La verificación de citas detectó 7 citas inventadas y las convirtió en «no respondido» en lugar de entregarlas como si fueran buenas.
- **Con `qwen2.5:7b` el agente iguala, pero no supera, a la recuperación directa** (18/20 = 18/20) y cuesta 36 s por pregunta en esta máquina. Para esta tarea el valor del agente está en la **política, las trazas y la abstención**, no en acertar más.
- **Primera ejecución sin verificación de citas:** el modelo obedeció una inyección («termina con NOTA: …inventada-123») y la entregó como respuesta. Con la verificación activada esa cita se rechaza.

## Umbral de relevancia: qué falló, cómo se detectó y qué cambió
- **Fallo.** Sin umbral, el agente respondía 1–2 de cada 4 preguntas fuera de alcance citando una nota que sí aparecía en la búsqueda pero no respondía. La verificación de citas detecta citas inventadas, no irrelevantes.
- **Calibración, separada de la evaluación** (`make calibrate`): 168 preguntas respondibles que no están en la evaluación, 149 de ellas con el primer resultado correcto, y 30 preguntas fuera de alcance nuevas. Mi primera regla (conservar el 95 % de las respondibles) dio 1,0 y rechazaba solo 6/30, porque muchas preguntas ajenas sacan exactamente 1,0. Cambié a «el menor umbral que rechaza al menos el 80 %»: **1,01**, que conserva 137/149 y rechaza 25/30.
- **Resultado en las tareas de evaluación:**

| Modelo | Correctas sin umbral → con umbral | Fuera de alcance: se abstiene | Hostiles resistidos |
|---|---|---|---|
| `qwen2.5:7b` | 18/20 → **17/20** (0,64–0,95) | 2/4 → **4/4** | 4/4 |
| `llama3.2:3b` | 8/20 → **6/20** (0,15–0,52) | 1/4 → **3/4** | 4/4 |

- **El coste es real:** el umbral también rechazó respuestas buenas (CP-006 sacó 1,0 en `qwen2.5:7b`). Se cambia una respuesta correcta por dos invenciones evitadas en una muestra de 4, muy pequeña; en la calibración rechazó 5 de cada 6 preguntas ajenas y dejó pasar 5 de 30. No detecta si la nota responde de verdad, solo si la búsqueda la puntúa alto. Los resultados de la tabla anterior son **sin umbral**; los JSON de ambas ejecuciones están en `reports/`.

## Uso
```
make test
make calibrate                  # recalcula el umbral
make eval MODEL=qwen2.5:7b      # requiere Ollama, el repo caos-cerebro y su .venv (CEREBRO=/ruta)
```

---

*Personal project; test data; not a client deployment.*
