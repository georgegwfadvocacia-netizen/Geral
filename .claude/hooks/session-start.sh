#!/bin/bash
# Registra uma linha de mapeamento a cada sessao do Claude Code.
#
# Por que existe: o container e efemero e nao ha memoria entre sessoes.
# Este hook APENAS grava a linha no arquivo local. Para a linha sobreviver,
# alguem precisa commitar e dar push -- veja .claude/LOG-SESSOES.md.
#
# Para desligar: remova o bloco SessionStart de .claude/settings.json

set -uo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
LOG_FILE="$PROJECT_DIR/.claude/LOG-SESSOES.md"
SKILLS_DIR="${HOME}/.claude/skills"

# Le o payload do SessionStart (stdin). Sem stdin, segue com valores vazios.
PAYLOAD=""
if [ ! -t 0 ]; then
  PAYLOAD="$(cat || true)"
fi

campo() {
  [ -n "$PAYLOAD" ] || { echo "-"; return; }
  echo "$PAYLOAD" | jq -r ".$1 // \"-\"" 2>/dev/null || echo "-"
}

SESSION_ID="$(campo session_id)"
SOURCE="$(campo source)"

# Encurta o session_id: a linha precisa caber na tela.
[ "${#SESSION_ID}" -gt 12 ] && SESSION_ID="${SESSION_ID:0:12}"

STAMP="$(date -u '+%Y-%m-%d %H:%M UTC')"
BRANCH="$(git -C "$PROJECT_DIR" branch --show-current 2>/dev/null || echo '-')"
SKILLS="$(find "$SKILLS_DIR" -maxdepth 1 -mindepth 1 -type d 2>/dev/null | wc -l | tr -d ' ')"
ENVKIND="local"
[ "${CLAUDE_CODE_REMOTE:-}" = "true" ] && ENVKIND="web"

# Rede: o proxy nega hosts fora da allowlist com 403 no CONNECT, e curl
# devolve 000. Serve para datar quando (e se) a allowlist mudar.
REDE="nao-testada"
if command -v curl >/dev/null 2>&1; then
  # Sem `|| echo`: quando o proxy nega, curl ja imprime 000 e sai != 0,
  # e o fallback concatenaria um segundo 000 no resultado.
  CODE="$(curl -s -o /dev/null -w '%{http_code}' --max-time 8 https://gwfadvocacia.com.br 2>/dev/null)"
  case "$CODE" in
    2*|3*|4*|5*) REDE="gwf:ok($CODE)" ;;
    *)           REDE="gwf:bloqueada" ;;
  esac
fi

# Cabecalho na primeira execucao.
if [ ! -f "$LOG_FILE" ]; then
  mkdir -p "$(dirname "$LOG_FILE")"
  {
    echo "# Log de sessoes"
    echo
    echo "Uma linha por sessao do Claude Code, gerada por \`.claude/hooks/session-start.sh\`."
    echo "As linhas so persistem apos commit e push -- o container e efemero."
    echo
    echo "| Data (UTC) | Sessao | Origem | Branch | Ambiente | Skills | Rede |"
    echo "|---|---|---|---|---|---|---|"
  } > "$LOG_FILE"
fi

echo "| $STAMP | \`$SESSION_ID\` | $SOURCE | \`$BRANCH\` | $ENVKIND | $SKILLS | $REDE |" >> "$LOG_FILE"

exit 0
