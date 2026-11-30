# ruxii-claude-skills

Skills globales de Claude Code hechas a mano por Ruxii (no autogeneradas).

| Skill | Qué hace |
|---|---|
| [delegar](delegar/SKILL.md) | Claude estructura y modelos gratuitos (Ollama, OpenCode, Gemini gratis) ejecutan, para ahorrar tokens |

## Cómo se instala en el Mac

Cada carpeta de skill está enlazada en `~/.claude/skills/<skill>` y un hook `SessionStart` de Claude Code hace `git pull` al abrir una sesión.

## Revisión semanal automática

Cada lunes una tarea programada de Claude (en la nube) revisa `delegar/modelos.md`: busca modelos nuevos o cambios de precio, actualiza la tabla y la fecha y hace commit en `main`. Reglas: no tocar `SKILL.md` salvo para cambiar un nombre de modelo que ya no existe; nunca marcar como «gratis» algo de pago.
