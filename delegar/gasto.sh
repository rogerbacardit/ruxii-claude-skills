#!/bin/bash
# Uso: gasto.sh <etiqueta> <encargo.md> <salida.txt> -- <comando...>
# Ejecuta el comando, mide minutos y tokens (reales si el CLI los da, si no ~chars/4) y añade una línea a gasto.log
D="$(cd "$(dirname "$0")" && pwd)"; L="$D/gasto.log"
E="$1"; ENC="$2"; OUT="$3"; shift 4
T0=$(date +%s); "$@" > "$OUT" 2>&1; RC=$?; S=$(( $(date +%s)-T0 ))
TOK=$(python3 - "$OUT" "$ENC" <<'PY'
import sys,re,os
o=open(sys.argv[1],errors="ignore").read(); e=open(sys.argv[2],errors="ignore").read() if os.path.exists(sys.argv[2]) else ""
m=re.findall(r'"(?:input|output|reasoning)"\s*:\s*(\d+)',o)
print(sum(map(int,m)) if m else "~%d"%((len(o)+len(e))//4))
PY
)
echo "$(date +%F) $E $TOK $S" >> "$L"
exit $RC
