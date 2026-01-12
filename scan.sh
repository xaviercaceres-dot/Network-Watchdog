#!/bin/bash
TOKEN="TU_TOKEN_AQUI"
CHAT_ID="TU_CHAT_ID_AQUI"

# --- CONFIGURACIÓN ---
OBJETIVO="192.168.100.0/24"
CARPETA="/home/kali/watchdog"
ARCHIVO_HOY="$CARPETA/scan_actual.xml"
ARCHIVO_BASE="$CARPETA/base.xml"

echo "[*] Iniciando escaneo para Telegram..."

# 1. Escaneo
nmap -sn $OBJETIVO -oX $ARCHIVO_HOY > /dev/null

# 2. Comprobación
if [ -f "$ARCHIVO_BASE" ]; then
    
    DIFERENCIA=$(ndiff $ARCHIVO_BASE $ARCHIVO_HOY)
    
    if [ "$DIFERENCIA" ]; then
        echo "[!] ¡CAMBIOS DETECTADOS! Enviando Telegram..."
        
        # Mensaje
        MENSAJE="🚨 ALERTA DE RED 🚨"$'\n'"Se detectaron cambios en la topología:"$'\n'"$DIFERENCIA"
        
        # 3. ENVIAR A TELEGRAM (Usamos POST, es más limpio)
        curl -s -X POST "https://api.telegram.org/bot$TOKEN/sendMessage" \
             -d chat_id=$CHAT_ID \
             -d text="$MENSAJE" > /dev/null
             
    else
        echo "[OK] Sin cambios."
    fi

else
    echo "[!] Creando base inicial."
fi

# 4. Actualizar base
cp $ARCHIVO_HOY $ARCHIVO_BA

