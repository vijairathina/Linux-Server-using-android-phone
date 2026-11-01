<p align="center">
  <img src="assets/banner.jpg" alt="24/7 Android Linux Home Server Banner" width="100%">
</p>

<h1 align="center">🚀 Turn Any Old Android Phone or Tablet into a 24/7 Linux Server</h1>

<p align="center">
  <strong>Transform unused, broken-screen, or spare Android devices into silent, ultra-low-power (~2W) Linux home servers with an integrated battery UPS, Home Assistant, ESPHome, and Tailscale VPN.</strong>
</p>

<p align="center">
  <a href="https://www.debian.org/"><img src="https://img.shields.io/badge/Debian-13%20Trixie-A81D33?style=for-the-badge&logo=debian&logoColor=white" alt="Debian"></a>
  <a href="https://termux.dev/"><img src="https://img.shields.io/badge/Termux-PRoot--Distro-000000?style=for-the-badge&logo=gnu-bash&logoColor=white" alt="Termux"></a>
  <a href="https://www.home-assistant.io/"><img src="https://img.shields.io/badge/Home%20Assistant-Core%202026-41BDF5?style=for-the-badge&logo=home-assistant&logoColor=white" alt="Home Assistant"></a>
  <a href="https://esphome.io/"><img src="https://img.shields.io/badge/ESPHome-Device%20Builder-orange?style=for-the-badge&logo=esphome&logoColor=white" alt="ESPHome"></a>
  <a href="https://tailscale.com/"><img src="https://img.shields.io/badge/Tailscale-Mesh%20VPN-gray?style=for-the-badge&logo=tailscale&logoColor=white" alt="Tailscale"></a>
  <a href="#"><img src="https://img.shields.io/badge/Power%20Usage-~2W%20Ultra--Eco-brightgreen?style=for-the-badge&logo=lightning&logoColor=white" alt="Power"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue?style=for-the-badge" alt="License"></a>
</p>

---

## 📖 Table of Contents

- [🌟 Why Turn an Old Android Device into a Server?](#-why-turn-an-old-android-device-into-a-server)
- [🏛️ System Architecture](#️-system-architecture)
- [📋 Hardware & Software Prerequisites](#-hardware--software-prerequisites)
- [🛠️ Step-by-Step Installation Guide](#️-step-by-step-installation-guide)
  - [Step 1: Install & Prepare Termux](#step-1-install--prepare-termux)
  - [Step 2: Deploy Debian Linux via PRoot](#step-2-deploy-debian-linux-via-proot)
  - [Step 3: Install Home Assistant Core](#step-3-install-home-assistant-core)
  - [Step 4: Install ESPHome & Web Dashboard](#step-4-install-esphome--web-dashboard)
  - [Step 5: Real-Time Battery & Charging Telemetry](#step-5-real-time-battery--charging-telemetry)
  - [Step 6: Configure Static IP & Custom Hostname](#step-6-configure-static-ip--custom-hostname)
  - [Step 7: Global Remote Access with Tailscale VPN](#step-7-global-remote-access-with-tailscale-vpn)
  - [Step 8: Headless Auto-Start on Boot (Termux:Boot)](#step-8-headless-auto-start-on-boot-termuxboot)
  - [Step 9: Daily Automated Maintenance Restart (Hardware RTC)](#step-9-daily-automated-maintenance-restart-hardware-rtc)
- [🔋 Battery Longevity & Safety Best Practices](#-battery-longevity--safety-best-practices)
- [📂 Included Scripts & Automation](#-included-scripts--automation)
- [🔍 Useful Diagnostics & Troubleshooting](#-useful-diagnostics--troubleshooting)
- [📜 License & Contributing](#-license--contributing)

---

## 🌟 Why Turn an Old Android Device into a Server?

Instead of letting old smartphones gather dust in drawers or end up in landfills as e-waste, you can repurpose them into powerful, 24/7 dedicated home servers.

| Feature | ⚡ Android Phone Server | 🍓 Raspberry Pi 4/5 | 🖥️ Old PC / Mini-PC |
| :--- | :--- | :--- | :--- |
| **Initial Cost** | **$0 (Repurposed)** | $60 – $120+ | $100 – $300 |
| **Power Consumption** | **~1.5W – 3W (Ultra-Low)** | ~5W – 12W | 25W – 65W+ |
| **Yearly Electricity Bill** | **<$3 / year** | ~$15 / year | ~$60 – $120 / year |
| **Built-in UPS Battery** | **Yes (Built-in 3000–5000mAh)** | ❌ No (Requires $30+ HAT) | ❌ No (Requires $100+ UPS) |
| **Built-in Connectivity** | **Wi-Fi, Bluetooth, 4G LTE Backup** | Wi-Fi, Bluetooth only | Wi-Fi / Ethernet only |
| **Built-in Display / Touch** | **Yes (Emergency on-device console)**| ❌ No (Headless) | ❌ No (Needs Monitor) |
| **Noise & Heat** | **100% Silent (Passive Cooling)** | Fan noise / Throttling | Fan noise / Heavy Heat |

> [!TIP]
> **Built-In UPS Advantage:** During power cuts or brownouts, the phone's lithium battery acts as an uninterruptible power supply (UPS). While Raspberry Pis risk microSD filesystem corruption when power drops, an Android server continues running uninterrupted for 8 to 24+ hours on battery!

---

## 🏛️ System Architecture

<p align="center">
  <img src="assets/architecture.jpg" alt="Android Linux Server Architecture" width="100%">
</p>

```mermaid
graph TD
    subgraph Android["📱 Android OS Layer (Android 7.0 - 14+)"]
        HW["Hardware: ARM64 CPU, Wi-Fi, Battery, Hardware RTC"]
        TMX["Termux Environment (Userspace)"]
        WAKE["Wake Lock (termux-wake-lock)"]
        API["Termux:API (Battery Telemetry)"]
        TS["Tailscale Daemon (Userspace Mode :1055)"]
        SSH["OpenSSH Server (Port 8022)"]
    end

    subgraph Linux["🐧 Debian Linux Container (PRoot-Distro)"]
        GLIBC["Standard GNU C Library (glibc)"]
        HASS["Home Assistant Core (Python 3.13 venv :8123)"]
        ESP["ESPHome Device Builder (Port 6052)"]
        BAT_SENS["Command Line Battery Sensors (15s Poll)"]
    end

    subgraph Network["🌐 Global & Local Network Access"]
        LOCAL["Local LAN (http://192.168.0.x:8123)"]
        TAILNET["Tailscale Mesh VPN (http://server:8123)"]
        CLIENTS["Phone, Laptop, Tablet, PC"]
    end

    HW --> TMX
    TMX --> WAKE
    TMX --> SSH
    TMX --> TS
    TMX --> API
    TMX --> GLIBC
    GLIBC --> HASS
    GLIBC --> ESP
    API --> BAT_SENS --> HASS
    SSH & HASS & ESP --> LOCAL
    TS --> TAILNET --> CLIENTS
```

---

## 📋 Hardware & Software Prerequisites

| Component | Minimum Requirement | Recommended Specification |
| :--- | :--- | :--- |
| **Device Architecture** | 64-bit ARM (`aarch64` / `arm64`) | MediaTek Helio/Dimensity or Qualcomm Snapdragon (Quad/Octa-core) |
| **RAM** | 1.5 GB | 2.0 GB to 4.0 GB+ (ZRAM swap supported) |
| **Internal Storage** | 8.0 GB free | 16.0 GB to 64.0 GB eMMC / UFS |
| **Android Version** | Android 7.0 (Nougat, API 24) or newer | Android 8.0 to Android 14+ |
| **Base App** | Termux (from [F-Droid](https://f-droid.org/en/packages/com.termux/)) | Termux v0.118+ |
| **Companion App** | Termux:Boot (from [F-Droid](https://f-droid.org/en/packages/com.termux.boot/)) | For autostarting services on device boot |
| **API Companion** | Termux:API (from [F-Droid](https://f-droid.org/en/packages/com.termux.api/)) | For reading battery status and charging states |

> [!IMPORTANT]
> **Always install Termux from F-Droid, NEVER Google Play Store.** The Google Play Store build of Termux is deprecated and will fail when downloading packages.

---

## 🛠️ Step-by-Step Installation Guide

### Step 1: Install & Prepare Termux

1. **Install Apps:**
   Download and install from F-Droid:
   - [Termux](https://f-droid.org/en/packages/com.termux/)
   - [Termux:Boot](https://f-droid.org/en/packages/com.termux.boot/)
   - [Termux:API](https://f-droid.org/en/packages/com.termux.api/)

2. **Grant Storage & Wake Lock:**
   Open Termux on the phone and execute:
   ```bash
   termux-setup-storage
   termux-wake-lock
   ```
   *(Grant storage permission when the Android prompt appears).*

3. **Whitelist Termux from Android Battery Optimization (Crucial):**
   - Go to Android **Settings** -> **Battery** -> **Battery Optimization** (or *Special App Access* -> *Optimize Battery Usage*).
   - Switch dropdown to **All Apps**.
   - Find **Termux**, **Termux:Boot**, and **Termux:API** and set them to **Don't Optimize** (Allow background activity).

4. **Update Packages & Install Core Tools:**
   ```bash
   pkg update -y
   pkg install -y openssh proot-distro git curl termux-api net-tools
   ```

5. **Configure SSH for Remote Headless Management:**
   ```bash
   passwd
   sshd
   ```
   Find your phone's local IP using `ifconfig` or `ip addr show wlan0`. Now you can connect to your phone from your PC terminal:
   ```powershell
   ssh -p 8022 u0_aXXX@192.168.0.100
   ```

---

### Step 2: Deploy Debian Linux via PRoot

Android uses Google's bionic libc, which lacks compatibility with many precompiled Linux wheels. `proot-distro` runs a complete Debian Linux rootfs inside Termux using userspace system call interception—**no root required!**

1. **Install Debian 13 (Trixie):**
   ```bash
   proot-distro install debian
   ```

2. **Log into Debian Root Shell:**
   ```bash
   proot-distro login debian
   ```

3. **Install Compilers, Python 3, and System Libraries:**
   ```bash
   apt-get update -y
   apt-get install -y --no-install-recommends        python3 python3-pip python3-venv python3-dev        build-essential gcc gcc-aarch64-linux-gnu g++ g++-aarch64-linux-gnu        libffi-dev libssl-dev libjpeg-dev zlib1g-dev        libpcap-dev libturbojpeg0-dev libsqlite3-dev        libxml2-dev libxslt1-dev ffmpeg ca-certificates curl nano
   ```

> [!NOTE]
> **Pro Tip (Seccomp Fix):** Android kernels (especially on older devices) enforce seccomp syscall filters that can conflict with PRoot. Always run with:
> ```bash
> export PROOT_NO_SECCOMP=1
> ```

---

### Step 3: Install Home Assistant Core

Home Assistant turns your Android phone into an autonomous smart home hub that controls Zigbee, Matter, ESPHome, Wi-Fi smart plugs, lights, and sensors.

1. **Create an Isolated Virtual Environment:**
   ```bash
   python3 -m venv /opt/ha-venv
   /opt/ha-venv/bin/pip install --upgrade pip wheel setuptools
   ```

2. **Install Performance & C-Extension Dependencies:**
   ```bash
   /opt/ha-venv/bin/pip install maturin cffi "cryptography>=43.0.0"        "pytz>=2024.1" "PyYAML>=6.0.1" "aiohttp>=3.9.0"        "yarl>=1.9.4" "multidict>=6.0.5" "attrs>=23.2.0"        "async-timeout>=4.0.3" "typing-extensions>=4.12.0"        "pydantic>=2.7.0" "awesomeversion>=24.2.0"
   ```

3. **Install Home Assistant Core:**
   ```bash
   /opt/ha-venv/bin/pip install homeassistant
   ```

4. **Start Home Assistant:**
   ```bash
   /opt/ha-venv/bin/hass -c /root/.homeassistant
   ```
   Open `http://<PHONE_IP>:8123` in any browser on your network to complete the setup wizard!

---

### Step 4: Install ESPHome & Web Dashboard

With ESPHome installed directly on the phone, you can write micro-controller code, compile firmware, and flash ESP8266 / ESP32 smart devices wirelessly over Wi-Fi (OTA) — **without touching a PC!**

1. **Create ESPHome Virtual Environment:**
   ```bash
   python3 -m venv /opt/esphome-venv
   /opt/esphome-venv/bin/pip install --upgrade pip wheel
   /opt/esphome-venv/bin/pip install esphome esphome-device-builder
   ```

2. **Create Configurations Folder & Launch Dashboard:**
   ```bash
   mkdir -p /root/config/esphome
   /opt/esphome-venv/bin/esphome-device-builder /root/config/esphome --host 0.0.0.0 --port 6052
   ```
   Access the dashboard at `http://<PHONE_IP>:6052`.

---

### Step 5: Real-Time Battery & Charging Telemetry

Because the phone operates as a 24/7 server, monitoring battery state, charge percentage, and temperature directly inside Home Assistant gives you complete peace of mind.

1. **Background Battery Monitor Script (`~/battery_monitor.sh`):**
   ```bash
   cat << 'EOF' > ~/battery_monitor.sh
   #!/data/data/com.termux/files/usr/bin/bash
   while true; do
       termux-battery-status > ~/battery.json.tmp 2>/dev/null
       if [ -s ~/battery.json.tmp ]; then
           mv ~/battery.json.tmp ~/battery.json
       fi
       sleep 15
   done
   EOF
   chmod +x ~/battery_monitor.sh
   ```

2. **Add Battery Sensors to Home Assistant:**
   Add to `/root/.homeassistant/configuration.yaml`:
   ```yaml
   command_line:
     - sensor:
         name: "Server Battery Level"
         unique_id: server_battery_level
         command: "cat /data/data/com.termux/files/home/battery.json"
         value_template: "{{ value_json.percentage }}"
         unit_of_measurement: "%"
         device_class: battery
         state_class: measurement
         scan_interval: 15
     - sensor:
         name: "Server Battery Status"
         unique_id: server_battery_status
         command: "cat /data/data/com.termux/files/home/battery.json"
         value_template: "{{ value_json.status }}"
         icon: "mdi:battery-charging"
         scan_interval: 15
     - binary_sensor:
         name: "Server Charging"
         unique_id: server_charging
         command: "cat /data/data/com.termux/files/home/battery.json"
         value_template: "{{ value_json.status in ['CHARGING', 'FULL'] or value_json.plugged in ['PLUGGED_USB', 'PLUGGED_AC'] }}"
         payload_on: "True"
         payload_off: "False"
         device_class: battery_charging
         scan_interval: 15
     - sensor:
         name: "Server Battery Temperature"
         unique_id: server_battery_temperature
         command: "cat /data/data/com.termux/files/home/battery.json"
         value_template: "{{ value_json.temperature }}"
         unit_of_measurement: "°C"
         device_class: temperature
         state_class: measurement
         scan_interval: 15
   ```

---

### Step 6: Configure Static IP & Custom Hostname

Assigning a fixed IP address and hostname ensures your server stays reachable even if your Wi-Fi router reboots.

1. **Set Static IP in Android Wi-Fi Settings:**
   - Go to **Settings** -> **Wi-Fi** -> Long press your connected Wi-Fi -> **Modify Network**.
   - Change IP settings from **DHCP** to **Static**:
     - **IP address:** `192.168.0.100` (choose an address outside your router's DHCP pool)
     - **Gateway:** `192.168.0.1`
     - **Prefix length:** `24`
     - **DNS 1:** `1.1.1.1` (or `8.8.8.8`)
     - **DNS 2:** `1.0.0.1` (or `8.8.4.4`)

2. **Automated Hostname Setup:**
   Run our included script `.\scripts\set_hostname.ps1`:
   ```powershell
   .\scripts\set_hostname.ps1 -DeviceIp "192.168.0.100" -Hostname "server"
   ```
   *This configures the hostname consistently across Android OS, Termux, Debian rootfs, and shell prompts (`u0_aXXX@server:~$ `).*

---

### Step 7: Global Remote Access with Tailscale VPN

Older Android versions (Android 7.0–8.0) cannot run modern Tailscale APKs (`INSTALL_FAILED_OLDER_SDK`). We solve this by running official **Linux ARM64 static binaries inside Termux in Userspace Networking Mode**!

1. **Download & Install Tailscale Binary in Termux:**
   ```bash
   curl -LO https://pkgs.tailscale.com/stable/tailscale_1.104.2_arm64.tgz
   tar -xzf tailscale_1.104.2_arm64.tgz
   cp tailscale_1.104.2_arm64/tailscaled tailscale_1.104.2_arm64/tailscale $PREFIX/bin/
   chmod +x $PREFIX/bin/tailscaled $PREFIX/bin/tailscale
   ```

2. **Launch Tailscaled Daemon in Userspace Mode:**
   Use our launcher script `scripts/tailscaled-start`:
   ```bash
   nohup $PREFIX/bin/tailscaled      --tun=userspace-networking      --statedir=$HOME/.tailscale      --socket=$PREFIX/var/run/tailscale/tailscaled.sock      --socks5-server=localhost:1055      --outbound-http-proxy-listen=localhost:1056      < /dev/null > $HOME/tailscaled.log 2>&1 &
   ```

3. **Authenticate & Enable Tailscale Serve:**
   ```bash
   tailscale up --hostname=server
   ```
   Visit the provided authentication URL. Now you can securely access your server from **anywhere in the world** through Tailscale's encrypted wireguard mesh:
   - **Home Assistant:** `http://server:8123`
   - **ESPHome:** `http://server:6052`
   - **SSH Remote Shell:** `ssh -p 8022 u0_aXXX@server`

---

### Step 8: Headless Auto-Start on Boot (Termux:Boot)

To ensure the server starts automatically whenever the phone powers on or reboots:

1. **Create the Termux:Boot Directory:**
   ```bash
   mkdir -p ~/.termux/boot
   ```

2. **Link Master Service Launcher:**
   Copy `scripts/start_services.sh` to `~/.termux/boot/start_services.sh` and make it executable:
   ```bash
   chmod +x ~/.termux/boot/start_services.sh
   ```

3. **What `start_services.sh` Does Automatically:**
   - ✅ Acquires Android background `termux-wake-lock`
   - ✅ Starts OpenSSH server on port `8022`
   - ✅ Starts Tailscale VPN daemon
   - ✅ Starts battery telemetry monitor loop
   - ✅ Starts ESPHome Device Builder on port `6052`
   - ✅ Starts Home Assistant Core on port `8123`

---

### Step 9: Daily Automated Maintenance Restart (Hardware RTC)

Running a server on budget mobile hardware 24/7 can cause memory fragmentation over weeks. MediaTek and Qualcomm chipsets include a **Hardware Real-Time Clock (RTC)** feature in the PMIC that powers down the phone and **powers it back on automatically without touching the physical power button**!

1. **Launch Hardware RTC Alarm Menu via ADB:**
   ```powershell
   adb shell am start -n com.mediatek.schpwronoff/.AlarmClock
   ```
   *(Or navigate on phone: **Settings** -> **Accessibility** -> **Scheduled Power On & Off**).*

2. **Configure Daily Schedule:**
   - **Power OFF:** `00:00` (Midnight), Repeat: *Every day*
   - **Power ON:** `00:05` (12:05 AM), Repeat: *Every day*

3. **The Zero-Touch Reboot Cycle:**
   - At midnight, Android executes a graceful shutdown.
   - For 5 minutes, the hardware enters deep zero-power standby, cooling down the processor and clearing RAM cache.
   - At 12:05 AM, the hardware PMIC alarm triggers and boots the device.
   - `Termux:Boot` immediately launches all server daemons headlessly!

---

## 🔋 Battery Longevity & Safety Best Practices

To prevent battery degradation and swelling when connected to power 24/7:

1. **Automate a Smart Plug (Recommended):**
   - Plug the phone charger into a smart plug integrated into Home Assistant (Tuya, Shelly, Sonoff, or Zigbee).
   - Create a simple Home Assistant automation:
     - **Turn OFF charger:** When `sensor.server_battery_level >= 80%`
     - **Turn ON charger:** When `sensor.server_battery_level <= 25%`
   - This keeps the lithium battery cycling naturally in its optimal health zone (20%–80%)!
2. **Use a 5V / 1A or 5V / 1.5A Charger:**
   - Avoid fast/super-chargers (33W, 65W, etc.) for 24/7 server operation. A standard 5V slow charger generates virtually zero heat.
3. **Keep the Screen Off:**
   - Termux runs in the background. The phone screen remains completely dark and sleep-mode enabled.

---

## 📂 Included Scripts & Automation

This repository includes battle-tested automation scripts in the [`scripts/`](scripts/) directory:

| Script | Purpose |
| :--- | :--- |
| [`scripts/start_services.sh`](scripts/start_services.sh) | Master startup script: acquires wake lock, launches SSH, Tailscale, battery monitor, ESPHome, and Home Assistant |
| [`scripts/install_ha.sh`](scripts/install_ha.sh) | Automated installer for Debian dependencies, Python virtualenv, and Home Assistant Core |
| [`scripts/ha_battery_sensors.yaml`](scripts/ha_battery_sensors.yaml) | Ready-to-paste YAML snippet for Home Assistant battery and charging sensors |
| [`scripts/battery_monitor.sh`](scripts/battery_monitor.sh) | Lightweight 15-second loop reading battery telemetry into JSON |
| [`scripts/tailscaled-start`](scripts/tailscaled-start) | Background userspace launcher for Tailscale VPN |
| [`scripts/set_hostname.ps1`](scripts/set_hostname.ps1) | One-click PowerShell script to set device hostname across Android, Termux, and Debian |
| [`scripts/optimize_battery.ps1`](scripts/optimize_battery.ps1) | ADB script to disable bloatware, disable screen sleep locks, and grant Doze exemptions |

---

## 🔍 Useful Diagnostics & Troubleshooting

| Task | Command (via Termux SSH) |
| :--- | :--- |
| **Check Active Ports** | `netstat -tulpn | grep -E '8022|6052|8123|1055'` |
| **Check Tailscale Status** | `tailscale status` |
| **View Live Battery Data** | `cat ~/battery.json` |
| **View Home Assistant Log** | `tail -f /data/data/com.termux/files/usr/var/lib/proot-distro/installed-rootfs/debian/root/.homeassistant/home-assistant.log` |
| **View ESPHome Output** | `cat ~/esphome.log` |
| **Check RAM & Swap Usage** | `free -m` |
| **Check Storage Free** | `df -h /data` |
| **Restart All Services** | `killall -9 python3 2>/dev/null; ~/start_services.sh` |

### Common Issues & Quick Fixes

1. **PRoot Assertion Error `IS_IN_SYSENTER(tracee)`:**
   - *Cause:* Android kernel seccomp filter mismatch.
   - *Solution:* Run `export PROOT_NO_SECCOMP=1` before entering `proot-distro`.
2. **Services Stop When Phone Screen Turns Off:**
   - *Cause:* Android Doze mode killed Termux.
   - *Solution:* Run `termux-wake-lock` and set Termux to "Don't optimize" in Android battery settings.
3. **Tailscale APK Install Failed (`INSTALL_FAILED_OLDER_SDK`):**
   - *Cause:* Official Android APK requires Android 8.0+ (API 26).
   - *Solution:* Use our standalone Linux ARM64 static binary setup in Step 7.

---

## 📜 License & Contributing

Distributed under the **MIT License**. Contributions, issues, and feature requests are welcome!

Made with ❤️ by [Vijairathina](https://github.com/vijairathina)
