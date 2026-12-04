---
name: delegar
description: Claude estructura y otros modelos gratuitos ejecutan, para gastar el mínimo de tokens de Claude. Úsala SIEMPRE, en cualquier proyecto, antes de empezar cualquier tarea de más de un par de pasos (código, textos, traducciones, leer documentos largos, análisis), salvo que el mensaje empiece por «claude:». También cuando el usuario pregunte qué modelo de IA conviene para algo.
---

# Delegar — Claude estructura, otros ejecutan

Objetivo: gastar el mínimo de tokens de Claude. Claude piensa, divide, encarga y valida. El trabajo pesado lo hace otro modelo **gratuito**.

## 1. ¿Delego?

No delegues (hazlo tú) si se cumple cualquiera:

- El mensaje empieza por **«claude:»**.
- Es una tarea **fija de Claude**:
  - lógica de APIs no documentadas o con comportamiento raro (en el Hub: KAMA, ScorePlay);
  - export a Figma por capas, plugins de Figma, MCP de Figma/Blender/Ableton/AE;
  - credenciales, `.env`, tokens, permisos;
  - commits, push, merges, despliegues;
  - decisiones de arquitectura o diseño de módulos;
  - borrar o sobrescribir algo difícil de recuperar.
- Escribir el encargo costaría más que hacerlo (cambio de 1–3 líneas, una pregunta corta).

Todo lo demás se delega: textos e i18n, estilos y layout, cambios repetitivos, componentes que copian un patrón existente, scripts sueltos, resúmenes, leer documentos/PDF/vídeo largos, traducciones, borradores.

## 2. ¿A quién?

Solo herramientas **gratuitas**. Nunca GPT/Codex, Magnific ni nada de pago por uso.

| Trabajo | Ejecutor | Comando |
|---|---|---|
| Código y edición de archivos (por defecto) | OpenCode + Ollama local, Qwen 3.6 27B | `~/.opencode/bin/opencode run --auto -m ollama/qwen3.6-27b-32k "$(cat ENCARGO)"` |
| Código difícil o contexto grande | OpenCode + Kimi K2.6 (nube Ollama, gratis) | `-m ollama/kimi-k2.6:cloud` |
| Cambio mínimo y rápido | OpenCode + Qwen 2.5 Coder 7B | `-m ollama/qwen2.5-coder:7b` |
| Leer/resumir texto largo, PDF, vídeo, buscar en la web | Gemini CLI (solo plan gratuito) | `gemini -p "$(cat ENCARGO)"` |
| Razonar / revisar un plan sin tocar archivos | Ollama directo | `ollama run deepseek-r1:32b < ENCARGO` |

- **Antes de delegar a Ollama**, asegúrate de que está abierto (si no, lo abre y espera hasta 20 s):
  ```bash
  ollama list >/dev/null 2>&1 || { open -a Ollama; for i in $(seq 20); do sleep 1; ollama list >/dev/null 2>&1 && break; done; }
  ```
  Si sigue sin responder, usa OpenCode + Kimi (nube) o el plan de respaldo del paso 4.
- Lanza desde la raíz del proyecto.
- **Que Qwen no se caiga** (lección: un encargo de 2 archivos largos en primer plano superó los 10 min y se perdió):
  1. **Siempre en segundo plano** (`run_in_background: true`) y con salida a archivo: `... > $S/out-<tarea>.txt 2>&1`. Nunca esperes en primer plano.
  2. **Un archivo (o una sección) por encargo.** Si el encargo toca más de ~150 líneas nuevas o 2 archivos, pártelo.
  3. **No lances dos encargos a la vez con el mismo modelo local**, ni si hay otro `opencode` en marcha (`pgrep -fl "opencode run"`): se pisan y van lentísimo. Espera, o usa Kimi (nube) para el segundo.
  4. **Mantén el modelo cargado** para evitar recargas de 17 GB: `OLLAMA_KEEP_ALIVE=30m` delante del comando (o `ollama run qwen3.6-27b-32k "" --keepalive 30m`).
  5. **Plazo**: si a los 8 min no hay avance (`git diff --stat` o el archivo de salida sin cambios), mata ese encargo (`pkill -f "opencode run"` solo el tuyo, por PID) y relánzalo más pequeño con Kimi (`ollama/kimi-k2.6:cloud`). Si también falla, subagente `haiku`/`sonnet`; no lo hagas tú con el modelo principal salvo que sea corto.
  6. **Revisa siempre el resultado** con `git diff --stat`: un encargo "terminado" puede haber tocado una sola línea.
- Si `gemini` no está instalado, usa OpenCode + Kimi para ese trabajo.
- Si Gemini pide pago o se acaba la cuota gratuita, no sigas: cambia a Ollama.
- Tabla completa de qué modelo es mejor para cada cosa (también los no instalados): [modelos.md](modelos.md).

## 3. Escribir el encargo

Usa [plantilla-encargo.md](plantilla-encargo.md). Guárdalo en el scratchpad (`encargo-<tarea>.md`). Reglas:

- **Autocontenido**: el otro modelo no ve esta conversación. Rutas exactas, qué hacer, qué NO tocar, cómo comprobar.
- **Un encargo pequeño por llamada.** Si la tarea es grande, divídela tú en pasos y lánzalos uno a uno (o en paralelo si no se pisan).
- Da un **archivo de referencia ya terminado** cuando haya que copiar un patrón: funciona mucho mejor que describirlo.
- Pide que la respuesta final sea corta: lista de archivos tocados y nada más.
- Antes de que edite archivos grandes que ya existen, copia una versión de seguridad al scratchpad.

## 4. Revisar (decide tú cuánto)

Revisar también gasta tokens: ajústalo al riesgo.

- **Nada**: borradores, resúmenes, textos que el usuario va a leer igualmente.
- **Rápido** (lo normal): `git diff --stat` + comprobación automática del proyecto (p. ej. `npx tsc --noEmit`) + mirar por encima el diff.
- **A fondo, línea a línea**: si editó archivos grandes ya existentes, tocó algo visible para el usuario final o el modelo ya falló antes en algo parecido.

Si falla: un nuevo encargo con el error concreto (máx. 2 reintentos), o arréglalo tú si es pequeño. Si los gratuitos no sirven (caídos o 2 reintentos fallidos), lanza un subagente de Claude barato (`model: haiku`, o `sonnet` si es código delicado) antes de hacerlo tú con el modelo principal. Si el modelo destroza algo, restaura la copia y hazlo tú.

## 5. Recomendar modelos

Si para la tarea actual otro modelo sería claramente mejor (aunque no esté instalado o sea de pago), dilo en **una sola línea**, sin pasos de instalación:

> 💡 Para esto el ideal sería **X** (motivo en 5 palabras).

Una vez por tarea como mucho. No lo uses ni lo instales.

## 6. Modelo de la sesión

La sesión arranca en Sonnet. Si la tarea es fija de Claude **y** difícil (arquitectura, bug raro, API extraña):

- **Se puede encargar de forma autocontenida** (no depende del hilo de la conversación): lanza un subagente `model: opus` con un encargo completo (rutas, qué hacer, qué no tocar, respuesta corta). Solo se paga Opus durante esa tarea y la sesión sigue en Sonnet.
- **Depende del hilo o será una conversación larga**: sugiere en una línea «Para esto conviene `/model opus`». No puedo cambiar el modelo de la sesión yo solo. Al terminar, recuerda volver con `/model sonnet`.

## 7. Al usuario

Explica en español sencillo qué has delegado y a quién solo si cambia algo para él. No narres cada encargo.

## 8. Informe de gasto (automático, mínimo)

Al terminar una tarea en la que hayas delegado algo, ejecuta `~/.claude/skills/delegar/informe.sh` y pega su salida tal cual (2-3 líneas: ahorro %, y por recurso tokens, % del total y tokens/min). Sin prosa extra. Si no delegaste nada, no muestres nada.

- Para que cuente, lanza los encargos con el envoltorio en vez de directamente:
  `~/.claude/skills/delegar/gasto.sh <etiqueta> ENCARGO SALIDA -- ~/.opencode/bin/opencode run --format json --auto -m ... "$(cat ENCARGO)"`
  (etiqueta: `qwen`, `kimi`, `gemini`, `ollama`…). Añade una línea a `gasto.log`; tokens reales si el CLI los da, si no `~` estimados.
- Subagentes Claude: pasa sus tokens como 2.º argumento: `informe.sh 1 <tokens>`.
- Total acumulado: `informe.sh 7` (semana).
- El ahorro % = tokens de recursos gratuitos / total.
