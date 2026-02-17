#!/bin/bash

# ==============================================================================
# 👽 BLEXS SAFE KILLER - SYSTEM MONITOR v3.2
# Autor: BLEXS
# Descripción: Monitor de procesos con Whitelist mejorada y diseño Alien.
# ==============================================================================

# --- PALETA DE COLORES BLEXS ---
R='\033[0;31m'          # Rojo (Peligro)
G='\033[0;32m'          # Verde (Éxito/Matrix)
Y='\033[1;33m'          # Amarillo (Advertencia)
P='\033[0;35m'          # Púrpura (Bordes/Cajas - NUEVO COLOR PRINCIPAL)
C='\033[0;36m'          # Cyan (Títulos/Holograma)
W='\033[1;37m'          # Blanco Brillante (Texto)
NC='\033[0m'            # Reset

# --- LISTA BLANCA (WHITELIST) ---
# Se han agregado 'kworker' y 'i915' para ignorar procesos del Kernel y Gráficos
CRITICAL_PROCESSES="systemd|init|kthreadd|rcu_sched|kworker|i915|Xorg|wayland|gnome-shell|kwin|dbus-daemon|networkmanager|sshd|bash|zsh|login|swapper"

# --- TRAP CTRL+C (Salida Segura) ---
trap ctrl_c INT
function ctrl_c() { echo -e "\n\n${R}[!] 👽 BLEXS: Abortando misión.${NC}"; exit 1; }

# --- INTERFAZ GRÁFICA ---

function draw_logo() {
    clear
    echo -e "${P}   ▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄${NC}"
    echo -e "${P}   █   ${W}         👽  B L E X S  👽           ${P}   █${NC}"
    echo -e "${P}   █   ${C}     FORCE KILLER & ZOMBIE HUNTER      ${P}   █${NC}"
    echo -e "${P}   ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀${NC}"
}

function loading_bar() {
    echo -ne "${C}[SCAN] ${NC}"
    for i in {1..20}; do echo -ne "${P}▓${NC}"; sleep 0.02; done
    echo -e "${G} LISTO 👽${NC}"
}

function print_table_header() {
    # Bordes cambiados a PÚRPURA (P)
    echo -e "${P}┌──────────┬──────────────┬────────┬───────┬───────┬──────────────────────────┐${NC}"
    printf "${P}│ ${C}%-8s ${P}│ ${C}%-12s ${P}│ ${C}%-6s ${P}│ ${C}%-5s ${P}│ ${C}%-5s ${P}│ ${C}%-24s ${P}│${NC}\n" "PID" "USER" "STAT" "CPU%" "MEM%" "COMMAND"
    echo -e "${P}├──────────┼──────────────┼────────┼───────┼───────┼──────────────────────────┤${NC}"
}

function print_table_row() {
    printf "${P}│ ${W}%-8s ${P}│ ${W}%-12s ${P}│ ${W}%-6s ${P}│ ${W}%-5s ${P}│ ${W}%-5s ${P}│ ${W}%-24s ${P}│${NC}\n" "$1" "$2" "$3" "$4" "$5" "$6"
}

function print_table_footer() {
    echo -e "${P}└──────────┴──────────────┴────────┴───────┴───────┴──────────────────────────┘${NC}"
}

# --- MOTORES DE BÚSQUEDA ---

function check_stuck_processes() {
    echo -e "\n${Y}🔍 Escaneando procesos RESISTENTES (Zombies/Trabados)...${NC}"
    loading_bar
    
    # Filtramos procesos Z (Zombie) o D (Disco) PERO EXCLUYENDO LA WHITELIST
    local raw_output=$(ps -eo pid,user,state,%cpu,%mem,comm --sort=-%cpu | awk '$3 ~ /^[ZD]s?$/ {print $0}' | grep -vE "$CRITICAL_PROCESSES")

    if [ -z "$raw_output" ]; then
        echo -e "${G}   ✅ Zona despejada. Ningún zombie amenaza el sistema.${NC}"
    else
        echo -e "${R}   ⚠️  ¡ENEMIGOS DETECTADOS! (Zombies/Bloqueados):${NC}"
        print_table_header
        while read -r p u s c m cmd; do print_table_row "$p" "$u" "$s" "$c" "$m" "$cmd"; done <<< "$raw_output"
        print_table_footer
    fi
}

function check_high_cpu() {
    echo -e "\n${Y}🔥 Buscando consumo de CPU CRÍTICO (>80%)...${NC}"
    
    # Filtramos la Whitelist aquí también
    local raw_output=$(ps -eo pid,user,state,%cpu,%mem,comm --sort=-%cpu | awk '$4 > 80.0 {print $0}' | grep -vE "$CRITICAL_PROCESSES" | head -n 5)

    if [ -z "$raw_output" ]; then
        echo -e "${G}   ✅ CPU estable. Sistema frío.${NC}"
    else
        echo -e "${R}   🔥 ¡PELIGRO! Alto consumo detectado:${NC}"
        print_table_header
        while read -r p u s c m cmd; do print_table_row "$p" "$u" "$s" "$c" "$m" "$cmd"; done <<< "$raw_output"
        print_table_footer
    fi
}

# --- LÓGICA DE ANIQUILACIÓN ---

function kill_process_logic() {
    local pid=$1
    local name=$2

    echo -e "\n${P}>>> ${C}OBJETIVO SELECCIONADO: ${W}$name ($pid)${NC}"

    # FASE 1
    echo -e "${Y}   [1/3] Enviando señal diplomática (SIGTERM)...${NC}"
    kill -15 "$pid" 2>/dev/null
    for i in {1..10}; do echo -ne "${P}•${NC}"; sleep 0.1; done; echo ""

    if ! ps -p "$pid" > /dev/null; then
        echo -e "${G}   ✅ Objetivo eliminado suavemente.${NC}"
        return
    fi

    # FASE 2
    echo -e "${R}   ❌ EL OBJETIVO SE RESISTE.${NC}"
    echo -ne "${Y}   ¿Aplicar FUERZA LETAL (SIGKILL)? [s/N]: ${NC}"
    read -r force
    
    if [[ "$force" =~ ^[sS]$ ]]; then
        kill -9 "$pid"
        sleep 0.5
        
        # FASE 3 (Zombie Hunter)
        if ps -p "$pid" > /dev/null; then
            echo -e "${R}   💀 ¡ALERTA! Es un ZOMBIE Inmortal.${NC}"
            local ppid=$(ps -o ppid= -p "$pid")
            echo -e "${P}   🔍 Solución: Eliminar al Creador (Padre PID: $ppid).${NC}"
            
            echo -ne "${R}   ¿Aniquilar al PADRE ($ppid)? [s/N]: ${NC}"
            read -r kill_parent
            if [[ "$kill_parent" =~ ^[sS]$ ]]; then
                 kill -9 "$ppid"
                 echo -e "${G}   💥 Padre eliminado. El zombie ha caído.${NC}"
            fi
        else
            echo -e "${G}   💀 👽 BLEXS WINS. Proceso aniquilado.${NC}"
        fi
    else
        echo -e "${P}   Operación cancelada.${NC}"
    fi
}

# --- MENÚ PRINCIPAL ---
draw_logo
check_stuck_processes
check_high_cpu

while true; do
    echo -e "\n${P}╔══ MENU BLEXS v3.2 ═════════════════════════╗${NC}"
    echo -e "${P}║ ${W}1.${NC} Ver procesos (TOP CPU)                   ${P}║${NC}"
    echo -e "${P}║ ${W}2.${NC} Matar proceso (Manual)                   ${P}║${NC}"
    echo -e "${P}║ ${W}3.${NC} Salir                                    ${P}║${NC}"
    echo -e "${P}╚════════════════════════════════════════════╝${NC}"
    echo -ne "${C}👽 Orden: ${NC}"
    read -r OPTION

    case $OPTION in
        1)
            echo -e "\n${C}--- 📊 TOP CONSUMO ---${NC}"
            print_table_header
            ps -u "$USER" -o pid,user,state,%cpu,%mem,comm --sort=-%cpu | head -n 11 | tail -n 10 | while read -r p u s c m cmd; do
                print_table_row "$p" "$u" "$s" "$c" "$m" "$cmd"
            done
            print_table_footer
            ;;
        2)
            echo -ne "\n${Y}🎯 Introduce PID: ${NC}"
            read -r TARGET_PID
            if [[ ! "$TARGET_PID" =~ ^[0-9]+$ ]]; then echo -e "${R}Error: Solo números.${NC}"; continue; fi
            PROC_NAME=$(ps -p "$TARGET_PID" -o comm=)
            
            if [ -z "$PROC_NAME" ]; then
                echo -e "${R}Proceso no encontrado.${NC}"
            elif echo "$PROC_NAME" | grep -qE "$CRITICAL_PROCESSES"; then
                echo -e "${R}🛑 ¡ALTO! '$PROC_NAME' está protegido por la Whitelist.${NC}"
            else
                kill_process_logic "$TARGET_PID" "$PROC_NAME"
            fi
            ;;
        3) echo -e "${G}👽 Cambio y fuera.${NC}"; exit 0 ;;
        *) echo -e "${R}Opción no válida.${NC}" ;;
    esac
done
