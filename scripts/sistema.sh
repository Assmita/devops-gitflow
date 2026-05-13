#!/bin/bash
# ============================================
# sistema.sh — Automatización de 3 tareas
# Autor: Damian (Asmita)
# TP01 — Operaciones1
# ============================================

# set -e: detiene el script si un comando falla
# set -u: falla si se usa una variable no definida
# set -o pipefail: el pipeline falla si cualquier comando del mismo falla
set -euo pipefail

# Variables de entorno y rutas
FECHA=$(date +"%Y-%m-%d_%H-%M-%S")
DIR_BASE="$(cd "$(dirname "$0")/.." && pwd)"
DIR_LOGS="$DIR_BASE/logs"
DIR_BACKUPS="$DIR_BASE/backups"

# Parámetros de entrada
# $1: Directorio a respaldar (default es DIR_BASE)
# $2: Días de retención de backups (default es 7)
DIR_ORIGEN="${1:-$DIR_BASE}"
DIAS_RETENTION="${2:-7}"

# Función para registrar logs
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$DIR_LOGS/sistema.log"
}

# ── TAREA 1: Backup con timestamp ────────────────────────
tarea_backup() {
    log "=== TAREA 1: Iniciando backup ==="
    local destino="$DIR_BACKUPS/backup_$FECHA"
    
    mkdir -p "$destino"
    
    # Copiamos solo los archivos .sh al destino
    log "Copiando archivos .sh desde $DIR_ORIGEN..."
    cp "$DIR_ORIGEN"/*.sh "$destino/" 2>/dev/null || true
    
    local cantidad=$(ls "$destino" 2>/dev/null | wc -l)
    log "Backup completado en: $destino ($cantidad archivos copiados)"
}

# ── TAREA 2: Limpieza de archivos viejos ──────────────────
tarea_limpieza() {
    log "=== TAREA 2: Limpieza de archivos mayores a $DIAS_RETENTION días ==="
    local eliminados=0
    
    # Busca y elimina archivos en la carpeta de backups con más de N días
    while IFS= read -r -d '' archivo; do
        rm -f "$archivo"
        log "Eliminado por antigüedad: $archivo"
        ((eliminados++))
    done < <(find "$DIR_BACKUPS" -type f -mtime +"$DIAS_RETENTION" -print0 2>/dev/null)
    
    log "Limpieza completa. Archivos eliminados: $eliminados"
}

# ── TAREA 3: Reporte de salud del sistema ────────────────
tarea_reporte() {
    log "=== TAREA 3: Reporte de salud del sistema ==="
    local reporte="$DIR_LOGS/reporte_$FECHA.txt"
    
    {
        echo "=========================================="
        echo "  REPORTE DE SALUD — $FECHA"
        echo "=========================================="
        echo ""
        echo "--- CPU ---"
        # Intenta usar top, si falla (por entorno) da un aviso
        top -bn1 | grep "Cpu(s)" | awk '{print "Uso CPU: " $2 "%"}' || echo "CPU info no disponible"
        echo ""
        echo "--- MEMORIA ---"
        if command -v free &> /dev/null; then
            free -h | awk '/^Mem:/ {printf "Total: %s | Usado: %s | Libre: %s\n", $2, $3, $4}'
        else
            echo "Comando 'free' no disponible."
        fi
        echo ""
        echo "--- DISCO ---"
        df -h / | awk 'NR==2 {printf "Total: %s | Usado: %s | Libre: %s | Uso: %s\n", $2, $3, $4, $5}'
        echo ""
        echo "--- PROCESOS TOP 5 (por CPU) ---"
        ps aux --sort=-%cpu | head -6 | awk 'NR>1 {printf "%-20s CPU: %s%%\n", $11, $3}'
        echo ""
        echo "--- UPTIME ---"
        uptime
    } > "$reporte"
    
    log "Reporte guardado en: $reporte"
    echo "------------------------------------------"
    cat "$reporte"
    echo "------------------------------------------"
}

# ── FUNCIÓN PRINCIPAL ────────────────────────────────────
main() {
    # Asegurar que existan las carpetas necesarias
    mkdir -p "$DIR_LOGS" "$DIR_BACKUPS"

    log "============================================"
    log "Iniciando script de automatización del sistema"
    log "Directorio base: $DIR_BASE"
    log "============================================"
    
    tarea_backup
    tarea_limpieza
    tarea_reporte
    
    log "============================================"
    log "Todas las tareas completadas exitosamente"
    log "============================================"
}

# Ejecutar el script
main "$@"