#!/bin/bash
# Informe mínimo: tokens, % y tokens/min por recurso. Uso: informe.sh [dias=1] [tokens_claude]
D="$(cd "$(dirname "$0")" && pwd)"; DIAS=${1:-1}; CL=${2:-0}
python3 - "$D/gasto.log" "$DIAS" "$CL" <<'PY'
import sys,datetime,collections
f,dias,cl=sys.argv[1],int(sys.argv[2]),int(sys.argv[3])
lim=(datetime.date.today()-datetime.timedelta(days=dias-1)).isoformat()
t=collections.defaultdict(lambda:[0,0]); apx=False
try:
    for l in open(f):
        d,e,k,s=l.split()
        if d<lim: continue
        if k.startswith("~"): apx=True; k=k[1:]
        t[e][0]+=int(k); t[e][1]+=int(s)
except FileNotFoundError: pass
if cl: t["claude"][0]+=cl
tot=sum(v[0] for v in t.values())
if not tot: sys.exit()
gr=sum(v[0] for e,v in t.items() if e!="claude")
sv=100*gr//tot
print(f"📊 Delegar · ahorro ≈{sv}% (≈{gr*3//1000000 if gr>=1e6 else gr//1000}k tok libres)")
def k(n): return f"{n/1000:.0f}k" if n>=1000 else str(n)
print(" · ".join(f"{e} {k(v[0])} {100*v[0]//tot}%"+(f" {v[0]*60//max(v[1],1)}t/min" if v[1] else "") for e,v in sorted(t.items(),key=lambda x:-x[1][0])))
if apx: print("(~ = tokens estimados)")
PY
