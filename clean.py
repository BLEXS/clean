#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
👽 BLEXS NEON OVERDRIVE - v9.1 (Alignment Fix)
Autor: BLEXS
Descripción: Dashboard Cyberpunk con alineación de banner corregida.
"""

import sys
import subprocess
import os
import time

# --- AUTO-INSTALADOR ---
def install_dependencies():
    try:
        import psutil
        import rich
    except ImportError:
        print("\033[1;35m[!] 👽 BLEXS DETECTA FALTA DE POTENCIA: Instalando librerías neón...\033[0m")
        subprocess.check_call([sys.executable, '-m', 'pip', 'install', 'psutil', 'rich'], stdout=subprocess.DEVNULL)
        os.execv(sys.executable, ['python3'] + sys.argv)

install_dependencies()

# --- IMPORTS ---
import psutil
from rich.console import Console
from rich.table import Table
from rich.panel import Panel
from rich.progress import Progress, SpinnerColumn, BarColumn, TextColumn
from rich.align import Align
from rich import box
from rich.style import Style
from rich.columns import Columns

# --- PALETA CYBERPUNK ---
console = Console()
CYAN = "bold cyan"
MAGENTA = "bold magenta"
LIME = "bold bright_green"
YELLOW = "bold yellow"
RED = "bold red"
WHITE = "bold white"

# Whitelist
WHITELIST = ["systemd", "init", "kworker", "i915", "Xorg", "wayland", "bash", "zsh", "python"]

PROCESS_MAP = {}

def clear_screen():
    os.system('cls' if os.name == 'nt' else 'clear')

# --- COMPONENTES ---

def draw_header():
    """Banner BLEXS con alineación corregida"""
    # El logo sin espacios extra a la izquierda para que Align.center funcione perfecto
    logo = (
        "██████╗ ██╗     ███████╗██╗  ██╗███████╗\n"
        "██╔══██╗██║     ██╔════╝╚██╗██╔╝██╔════╝\n"
        "██████╔╝██║     █████╗   ╚███╔╝ ███████╗\n"
        "██╔══██╗██║     ██╔══╝   ██╔██╗ ╚════██║\n"
        "██████╔╝███████╗███████╗██╔╝ ██╗███████║\n"
        "╚═════╝ ╚══════╝╚══════╝╚═╝  ╚═╝╚══════╝"
    )
    
    # Combinamos el logo y el subtítulo en un solo bloque alineado
    header_content = f"[{LIME}]{logo}\n\n[bold white]👽 CONTROL DE SISTEMA CYBERPUNK 👽[/]"
    
    banner = Panel(
        Align.center(header_content),
        border_style=MAGENTA,
        box=box.DOUBLE_EDGE,
        padding=(1, 2)
    )
    console.print(banner)

def loading_sequence():
    """Secuencia de carga neón"""
    print()
    steps = [
        ("🚀 Inyectando código neón...", MAGENTA),
        ("🧠 Sincronizando redes neuronales...", CYAN),
        ("⚡ Cargando capacitores de flujo...", YELLOW),
        ("🛡️ Activando escudos BLEXS...", LIME)
    ]
    
    with Progress(
        SpinnerColumn(spinner_name="dots12", style=MAGENTA),
        TextColumn("[{task.fields[color]}]{task.description}"),
        BarColumn(bar_width=None, style="black", complete_style=LIME),
        TextColumn("[{task.fields[color]}]{task.percentage:>3.0f}%"),
        console=console,
        transient=True
    ) as progress:
        task = progress.add_task("", total=100, color=WHITE)
        
        curr = 0
        for desc, color in steps:
            progress.update(task, description=desc, color=color)
            target = curr + 25
            while curr < target:
                time.sleep(0.04)
                curr += 1
                progress.update(task, completed=curr)
    time.sleep(0.3)

def get_stats():
    """Dashboard de CPU y RAM"""
    cpu = psutil.cpu_percent()
    mem = psutil.virtual_memory().percent
    
    cpu_bar = "▇" * int(cpu/10) + " " * (10 - int(cpu/10))
    mem_bar = "▇" * int(mem/10) + " " * (10 - int(mem/10))

    cpu_panel = Panel(f"[{RED if cpu > 80 else LIME}]{cpu_bar} {cpu}%", title=f"[{WHITE}]🧠 CPU LOAD", border_style=CYAN)
    mem_panel = Panel(f"[{RED if mem > 80 else YELLOW}]{mem_bar} {mem}%", title=f"[{WHITE}]🔋 RAM USAGE", border_style=MAGENTA)
    
    return Columns([cpu_panel, mem_panel])

def get_table():
    """Tabla de procesos"""
    global PROCESS_MAP
    PROCESS_MAP = {}
    
    table = Table(
        box=box.HORIZONTALS, 
        border_style=MAGENTA, 
        header_style=f"italic {CYAN}", 
        expand=True,
        title=f"[{WHITE}]🛰️ RADAR DE PROCESOS ACTIVOS",
        title_justify="center"
    )
    
    table.add_column("🆔 NUM", justify="center")
    table.add_column("📟 PID", justify="right", style="dim green")
    table.add_column("👤 USER", style=WHITE)
    table.add_column("💻 COMMAND", style=LIME)
    table.add_column("🔥 CPU", justify="right", style=RED)
    table.add_column("💾 MEM", justify="right", style=YELLOW)
    table.add_column("🚦 STAT", justify="center")

    procs = []
    for p in psutil.process_iter(['pid', 'name', 'username', 'status', 'cpu_percent', 'memory_percent']):
        try:
            if any(w in p.info['name'].lower() for w in WHITELIST): continue
            procs.append(p)
        except: pass

    procs.sort(key=lambda x: x.info['cpu_percent'], reverse=True)

    for idx, p in enumerate(procs[:12], start=1):
        PROCESS_MAP[idx] = p
        stat = p.info['status']
        stat_icon = "💀" if stat == "zombie" else "💤" if "sleep" in stat else "⚡"
        
        table.add_row(
            f"[{MAGENTA}]{idx}[/]",
            str(p.info['pid']),
            str(p.info['username'])[:8],
            p.info['name'],
            f"{p.info['cpu_percent']}%",
            f"{p.info['memory_percent']:.1f}%",
            f"{stat_icon} {stat}"
        )
    return table

def kill_ui():
    """UI de eliminación"""
    console.print(f"\n[{YELLOW}]🎯 MODO TERMINATOR > [{WHITE}]Selecciona el [NUM] para eliminar (0 para abortar): ", end="")
    try:
        sel = input().strip()
        if not sel.isdigit(): return
        sel = int(sel)
    except: return

    if sel == 0 or sel not in PROCESS_MAP: return

    target = PROCESS_MAP[sel]
    console.print(Panel(f"🎯 OBJETIVO FIJADO: {target.name()} (PID: {target.pid})", border_style=RED, title="[BLINK RED]!!! WARNING !!!"))
    
    with console.status(f"[{RED}]Ejecutando protocolo de desconexión...", spinner="earth"):
        time.sleep(1.5)
        try:
            target.terminate()
            target.wait(timeout=2)
            console.print(f"[{LIME}]✅ OBJETIVO NEUTRALIZADO.")
        except:
            console.print(f"[{RED}]⚠️ EL PROCESO SE RESISTE. ¿USAR FUERZA BRUTA? [s/N]: ", end="")
            if input().lower() == 's':
                target.kill()
                console.print(f"[{LIME}]💥 ANIQUILACIÓN COMPLETADA.")
    time.sleep(1.5)

# --- LOOP PRINCIPAL ---
def main():
    try:
        clear_screen()
        draw_header()
        loading_sequence()
        
        while True:
            clear_screen()
            draw_header()
            console.print(get_stats())
            console.print(get_table())
            
            console.print(Panel(
                Align.center(f"[{WHITE}] 1️⃣  REFRESCAR    2️⃣  MATAR PROCESO    3️⃣  SALIR "),
                style=CYAN, title=f"[{LIME}]⌨️  CONTROL PANEL"
            ))
            
            cmd = console.input(f"[{MAGENTA}]👽 BLEXS_OS > ")
            
            if cmd == "1": continue
            elif cmd == "2": kill_ui()
            elif cmd == "3": 
                console.print(f"[{LIME}]👽 Cambio y fuera..."); break
    except KeyboardInterrupt: sys.exit()

if __name__ == "__main__":
    main()
