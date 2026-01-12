# 🛡️O Network Watchdog: Telegram Alert System

![Bash](https://img.shields.io/badge/Language-Bash-green?style=flat&logo=gnu-bash) ![Security](https://img.shields.io/badge/Focus-BlueTeam-blue?style=flat&logo=security) ![Status](https://img.shields.io/badge/Status-Active-success)

##  Descripción

Herramienta de monitoreo de red automatizada (IDS ligero) desarrollada en **Bash**. 
El sistema escanea periódicamente la red local (LAN), compara la topología actual con un estado base previo y detecta dispositivos que se conectan o desconectan. Ante cualquier anomalía, envía una **alerta en tiempo real** al dispositivo móvil del administrador a través de la **API de Telegram**.

Este proyecto fue diseñado para mejorar la visibilidad de la red y detectar posibles intrusiones (Rogue Devices) de forma proactiva.

##  Funcionalidades Clave

* **🔍 Escaneo Silencioso:** Utiliza `Nmap` (Ping Sweep) para mapear la red sin levantar alertas excesivas.
* **🧠 Lógica Diferencial:** Implementa `ndiff` para comparar estados XML y detectar cambios precisos (Hosts Up/Down).
* **📱 Notificaciones Push:** Integración con la API de Telegram para alertas inmediatas.
* **⏰ Automatización:** Configurado mediante Cron Jobs para vigilancia 24/7 sin intervención humana.

## 🛠️ Requisitos Previos

* Sistema Operativo Linux (Kali, Ubuntu, Debian).
* Paquetes:
    * `nmap`
    * `curl`
* Un Bot de Telegram (creado con @BotFather).

## ⚙️ Instalación y Uso

1.  **Clonar el repositorio:**
    ```bash
    git clone [https://github.com/TU_USUARIO/network-watchdog.git](https://github.com/TU_USUARIO/network-watchdog.git)
    cd network-watchdog
    ```

2.  **Configuración:**
    Edita el script `scan_telegram.sh` y agrega tus credenciales:
    ```bash
    nano scan_telegram.sh
    # Reemplaza las variables:
    # TOKEN="TU_TOKEN_AQUI"
    # CHAT_ID="TU_CHAT_ID_AQUI"
    ```

3.  **Permisos de ejecución:**
    ```bash
    chmod +x scan_telegram.sh
    ```

4.  **Ejecución Manual (Prueba):**
    ```bash
    ./scan_telegram.sh
    ```

5.  **Automatización (Opcional):**
    Agrega la tarea al crontab para escanear cada 5 minutos:
    ```bash
    */5 * * * * /ruta/a/tu/script/scan_telegram.sh
    ```

## 📸 Ejemplo de Alerta

```text
🚨 ALERTA DE RED 🚨
Se detectaron cambios en la topología:
+ 192.168.100.45 (Nuevo Dispositivo)
- 192.168.100.12 (Desconectado)
