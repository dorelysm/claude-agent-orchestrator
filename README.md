# claude-agent-orchestrator

Plantilla para que la sesión principal de Claude Code planifique y verifique, y delegue el trabajo concreto a subagentes. Es un experimento personal, no un producto probado a fondo.

*English: a Claude Code template where the main session plans and verifies, and scoped subagents do the work. Agents and rules are in English; this README and the `/agentes` command name are in Spanish.*

## Para qué sirve

Lo hice para organizar mejor mi trabajo:

- **Trabajar en paralelo:** varios agentes avanzan a la vez en tareas independientes.
- **No pisarse:** cada uno tiene un rol, y en el tablero compartido solo escribe el orquestador. Son reglas, no un bloqueo técnico de archivos.
- **Gastar mejor los tokens:** para leer o documentar basta un modelo sencillo. Esto abarata cada token, pero no garantiza gastar menos en total: cada agente tiene un coste de arranque (ver [Coste](#coste)).
- **Usar IA local:** las tareas simples pueden ir a un modelo en tu equipo, sin coste por token (esta parte aún no está probada).

![La sesión principal planifica y verifica, y reparte el trabajo entre ocho agentes](docs/flujo.svg)

## Qué incluye

| Agente | Modelo | Para qué |
|---|---|---|
| `explorer` | haiku | Buscar y resumir código |
| `implementer` | sonnet | Escribir un plan ya decidido |
| `code-reviewer` | sonnet | Revisar lógica y mantenibilidad |
| `security-auditor` | sonnet | Auditoría defensiva |
| `tester` | sonnet | Escribir y ejecutar pruebas |
| `data-analyst` | sonnet | Explorar y analizar datos |
| `doc-writer` | haiku | Documentación |
| `local-worker` | haiku | Puente a un modelo en LM Studio |

Además:
- **Niveles por riesgo:** una tarea pequeña usa un agente; una que toca seguridad añade pruebas, revisión y auditoría.
- **Revisión independiente:** quien escribe el código no lo revisa.
- **Tablero compartido** en `.claude/board/` del proyecto (añádelo a `.gitignore`).
- **Modos:** `/agentes on|economy|off|status`.

## Instalación (PowerShell)

```powershell
.\install.ps1
```

Si Windows bloquea el script: `powershell -ExecutionPolicy Bypass -File .\install.ps1`, después de leerlo.

El instalador copia los archivos a `~/.claude` (o a `CLAUDE_CONFIG_DIR`, si la tienes definida), añade un bloque marcado a tu `CLAUDE.md` (con copia `.bak`) y no sobrescribe archivos distintos sin `-Force`. Para quitarlo: `.\uninstall.ps1`. Abre una sesión nueva después de instalar.

Queda en modo `on`, que delega sin preguntar. Si prefieres gastar menos, ejecuta `/agentes economy`.

## Ejemplo de uso

Pides, sin nombrar agentes:

```text
Revisa el endpoint de cierre de sesión y el servidor: encuentra problemas de seguridad, corrígelos, añade pruebas y documenta. No hagas commit.
```

En una ejecución real, en modo `on`, se clasificó como tarea de seguridad e intervinieron:

| Paso | Agente | Tokens aprox. |
|---|---|---|
| Correcciones | `implementer` | 27k |
| Pruebas | `tester` | 26k |
| Revisión | `code-reviewer` | 25k |
| Auditoría | `security-auditor` | 26k |
| Ajustes tras la revisión | `implementer` | 27k |
| Pruebas actualizadas | `tester` | 38k |
| Documentación | `doc-writer` | 30k |
| Corrección de una regresión | `implementer` | 19k |

La regresión apareció en los ajustes posteriores a la revisión y la encontró la sesión principal al leer el diff. De ahí la regla de volver a revisar o ejecutar lo que cambia después.

## Modelo local (opcional)

Define `LLM_URL` (por defecto `http://localhost:1234`) y `LLM_MODEL` (por defecto `google/gemma-4-12b-qat`).

## Coste

En las pruebas, cada agente usó entre 19.000 y 44.000 tokens, y una tarea de seguridad completa rondó los 219.000, sin contar la sesión principal.

## Limitaciones

- Las reglas son instrucciones: el modelo puede saltárselas.
- Solo `explorer` está limitado a lectura por sus herramientas. `code-reviewer` y `security-auditor` tienen Bash.
- `local-worker` y los modos `economy` y `off` no se han probado.
- No está demostrado que el tablero ahorre tokens.
- Probado en un solo proyecto, en Windows. No hay instalador para macOS o Linux.

## Licencia

MIT
