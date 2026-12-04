#!/bin/bash

# --- CONFIGURACIÓN ---
CARPETA="/home/kali/watchdog"
ENV_FILE="$CARPETA/.env"
OBJETIVO="192.168.1.0/24"

ARCHIVO_XML="$CARPETA/scan_actual.xml"
ESTADO_ACTUAL="$CARPETA/actual.txt"
ESTADO_BASE="$CARPETA/base.txt"
WHITELIST="$CARPETA/autorizados.txt"
LOG_FILE="$CARPETA/watchdog.log"

# 1. Cargar Webhook de Discord desde .env
if [ -f "$ENV_FILE" ]; then
    source "$ENV_FILE"
else
    echo "[ERROR] No se encontró el archivo $ENV_FILE"
    exit 1
fi

touch "$WHITELIST" "$LOG_FILE"
FECHA=$(date "+%Y-%m-%d %H:%M:%S")
echo "[$FECHA] Iniciando escaneo en $OBJETIVO..." >> "$LOG_FILE"

# 2. Escaneo silencioso (requiere sudo/root para obtener MACs por ARP)
nmap -sn "$OBJETIVO" -oX "$ARCHIVO_XML" > /dev/null

# 3. Extraer IP, MAC y Fabricante desde el XML
awk '
/<host>/ { ip=""; mac="LOCALHOST"; vendor="Este equipo" }
/addrtype="ipv4"/ { match($0, /addr="[^"]+"/); ip=substr($0, RSTART+6, RLENGTH-7) }
/addrtype="mac"/ {
    match($0, /addr="[^"]+"/); mac=substr($0, RSTART+6, RLENGTH-7)
    if (match($0, /vendor="[^"]+"/)) {
        vendor=substr($0, RSTART+8, RLENGTH-9)
    } else {
        vendor="Fabricante desconocido"
    }
}
/<\/host>/ { if (ip != "") print ip "|" mac "|" vendor }
' "$ARCHIVO_XML" | sort > "$ESTADO_ACTUAL"

ALERTAS=""

# 4. Verificar Lista Blanca (detecta intrusos persistentes)
while IFS='|' read -r IP MAC VENDOR; do
    if [ "$MAC" != "LOCALHOST" ]; then
        if ! grep -iq "^$MAC" "$WHITELIST"; then
            ALERTAS+="🚨 INTRUSO (MAC no autorizada): $IP | $MAC ($VENDOR)"$'\n'
        fi
    fi
done < "$ESTADO_ACTUAL"

# 5. Comparar altas y bajas respecto al escaneo anterior
if [ -f "$ESTADO_BASE" ]; then
    CONECTADOS=$(comm -13 "$ESTADO_BASE" "$ESTADO_ACTUAL")
    DESCONECTADOS=$(comm -23 "$ESTADO_BASE" "$ESTADO_ACTUAL")

    if [ -n "$CONECTADOS" ]; then
        while IFS='|' read -r IP MAC VENDOR; do
            ALERTAS+="➕ Conectado: $IP | $MAC ($VENDOR)"$'\n'
        done <<< "$CONECTADOS"
    fi

    if [ -n "$DESCONECTADOS" ]; then
        while IFS='|' read -r IP MAC VENDOR; do
            ALERTAS+="➖ Desconectado: $IP | $MAC ($VENDOR)"$'\n'
        done <<< "$DESCONECTADOS"
    fi
else
    echo "[$FECHA] Base inicial creada." >> "$LOG_FILE"
fi

# 6. Enviar alerta a Discord en formato JSON y registrar en log
if [ -n "$ALERTAS" ]; then
    ALERTAS_JSON="${ALERTAS//\"/\\\"}"
    ALERTAS_JSON="${ALERTAS_JSON//$'\n'/\\n}"
    MENSAJE="🛡️ **NETWORK WATCHDOG ($FECHA)**\n\n$ALERTAS_JSON"

    curl -s -H "Content-Type: application/json" \
         -X POST "$WEBHOOK_URL" \
         -d "{\"content\": \"$MENSAJE\"}" > /dev/null

    echo "[$FECHA] ALERTA ENVIADA:" >> "$LOG_FILE"
    echo "$ALERTAS" >> "$LOG_FILE"
else
    echo "[$FECHA] Sin novedades." >> "$LOG_FILE"
fi

# 7. Actualizar estado base
cp "$ARCHIVO_XML" "$CARPETA/base.xml"
cp "$ESTADO_ACTUAL" "$ESTADO_BASE"
