#!/usr/bin/env bash
# Actualiza el panel de NEOESTADO en el VPS: baja lo último de GitHub, respalda la base, construye y comprueba.
# Si el panel nuevo no responde, vuelve solo a la versión anterior. No toca el bot, el proxy ni otros proyectos.
#
#   bash /root/neoestado/deploy/vps/actualizar.sh
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

git pull --ff-only
docker tag neoestado-panel:latest neoestado-panel:anterior
docker compose build panel planificador # el panel sigue atendiendo mientras se construye

mkdir -p -m 700 /root/backups/neoestado
RESPALDO=/root/backups/neoestado/panel-$(date +%Y%m%d-%H%M%S).sqlite
DATOS=$(docker volume inspect neoestado-panel-data -f '{{.Mountpoint}}')
python3 - "$DATOS/database.sqlite" "$RESPALDO" <<'P'
import sqlite3, sys
origen = sqlite3.connect(f"file:{sys.argv[1]}?mode=ro", uri=True)
copia = sqlite3.connect(sys.argv[2])
origen.backup(copia)
assert copia.execute("pragma integrity_check").fetchone()[0] == "ok", "el respaldo no quedó íntegro"
P
chmod 600 "$RESPALDO"
echo "Respaldo de la base: $RESPALDO"

responde() {
    for _ in $(seq 30); do
        curl -fsS -m 5 -o /dev/null http://127.0.0.1:8010/up 2>/dev/null && return 0
        sleep 1
    done
    return 1
}

if docker compose up -d --no-build panel planificador && sleep 3 && responde; then
    echo "Listo: el panel nuevo está funcionando."
else
    echo "El panel nuevo no responde. Vuelvo a la versión anterior."
    docker logs --tail 40 neoestado-panel || true
    docker tag neoestado-panel:anterior neoestado-panel:latest
    docker compose up -d --no-build panel planificador
    responde && echo "La versión anterior está funcionando otra vez." || echo "¡Atención! Tampoco responde: revisa docker logs neoestado-panel"
    exit 1
fi
