# 🛡️ Network Watchdog: LAN Intrusion & Topology Monitor

![Bash](https://img.shields.io/badge/Language-Bash-green?style=flat&logo=gnu-bash) ![Security](https://img.shields.io/badge/Focus-BlueTeam-blue?style=flat&logo=security) ![Notifications](https://img.shields.io/badge/Alerts-Discord_Webhook-5865F2?style=flat&logo=discord)

## 📋 Descripción
Herramienta automatizada de monitoreo y detección temprana en red local (**IDS ligero**) desarrollada en **Bash**. Escanea periódicamente la subred LAN mediante descubrimiento ARP/ICMP, valida las direcciones físicas (MAC) contra una lista blanca de equipos confiables y envía **alertas en tiempo real a Discord** mediante Webhooks.

## ✨ Funcionalidades Clave
- **🔍 Descubrimiento Capa 2/3:** Utiliza `nmap -sn` con privilegios para resolver direcciones **IPv4**, **MAC** y **fabricante del hardware** (*Vendor*).
- **🛡️ Lista Blanca de MACs (`autorizados.txt`):** Detecta dispositivos desconocidos de forma persistente hasta que el administrador los autorice o desconecte.
- **🧠 Comparación Diferencial Limpia (`awk` + `comm`):** Extrae solo los datos clave del XML de Nmap para evitar falsas alarmas por latencia y reportar altas (`➕`) y bajas (`➖`).
- **🔐 Gestión Segura de Credenciales (`.env`):** Aísla la URL del Webhook de Discord fuera del código fuente mediante `.env` y `.gitignore`.
- **📜 Auditoría y Automatización:** Registra cada ejecución y alerta en `watchdog.log` y opera 24/7 mediante `cron`.

## 🛠️ Requisitos Previos
- Sistema operativo Linux (Kali, Ubuntu, Debian) con `nmap`, `curl`, `awk` y `comm`.
- Permisos de superusuario (`sudo`) para resolución ARP en red local.
- Un **Webhook de Discord** configurado en el canal de alertas.

## ⚙️ Instalación y Uso
1. **Clonar el repositorio:**
   ```bash
   git clone [https://github.com/xaviercaceres-dot/Network-Watchdog.git](https://github.com/xaviercaceres-dot/Network-Watchdog.git)
   cd Network-Watchdog
   ```
2. **Configurar el Webhook en `.env`:**
   ```bash
   echo 'WEBHOOK_URL="[https://discord.com/api/webhooks/TU_ID/TU_TOKEN](https://discord.com/api/webhooks/TU_ID/TU_TOKEN)"' > .env
   chmod 600 .env
   ```
3. **Cargar MACs autorizadas y dar permisos al script:**
   ```bash
   touch autorizados.txt
   chmod +x watchdog.sh
   ```
4. **Ejecución manual de prueba:**
   ```bash
   sudo ./watchdog.sh
   ```
5. **Automatización con Cron (cada 5 minutos):**
   ```bash
   (sudo crontab -l 2>/dev/null; echo "*/5 * * * * /home/kali/watchdog/watchdog.sh") | sudo crontab -
   ```

## 📸 Ejemplo de Alerta en Discord
```text
🛡️ NETWORK WATCHDOG (2026-12-03 23:15:01)

🚨 INTRUSO (MAC no autorizada): 192.168.1.55 | A6:68:3B:DD:A0:FC (Fabricante desconocido)
➕ Conectado: 192.168.1.55 | A6:68:3B:DD:A0:FC (Fabricante desconocido)
```
