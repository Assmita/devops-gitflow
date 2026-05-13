#!/bin/bash
# ============================================
# verificar-permisos.sh — Auditoría de Seguridad
# Autor: Damian (Asmita)
# TP02 — Operaciones1
# ============================================

# Colores para la salida
VERDE='\033[0;32m'
ROJO='\033[0;31m'
NC='\033[0m' # No Color

echo -e "=== INICIANDO AUDITORÍA DE PERMISOS TP02 ===\n"

# 1. Verificar Usuario y Grupo
if id "devops-deploy" &>/dev/null; then
    echo -e "[${VERDE}OK${NC}] Usuario 'devops-deploy' existe."
else
    echo -e "[${ROJO}FAIL${NC}] Usuario 'devops-deploy' NO existe."
fi

if getent group "deploy-team" &>/dev/null; then
    echo -e "[${VERDE}OK${NC}] Grupo 'deploy-team' existe."
else
    echo -e "[${ROJO}FAIL${NC}] Grupo 'deploy-team' NO existe."
fi

# 2. Verificar Directorios y Permisos Numéricos
verificar_permiso() {
    local dir=$1
    local esperado=$2
    if [ -d "$dir" ]; then
        local actual=$(stat -c "%a" "$dir")
        if [ "$actual" == "$esperado" ]; then
            echo -e "[${VERDE}OK${NC}] $dir → $actual"
        else
            echo -e "[${ROJO}FAIL${NC}] $dir → esperado $esperado, actual $actual"
        fi
    else
        echo -e "[${ROJO}FAIL${NC}] $dir NO existe."
    fi
}

verificar_permiso "/opt/deploy-app/scripts" "750"
verificar_permiso "/opt/deploy-app/logs" "770"
verificar_permiso "/opt/deploy-app/config" "750"

# 3. Pruebas de Acceso (Simulando al usuario devops-deploy)
echo -e "\n--- Pruebas de Acceso como devops-deploy ---"

# Prueba Lectura Config (Debe poder leer)
if sudo -u devops-deploy test -r /opt/deploy-app/config; then
    echo -e "[${VERDE}OK${NC}] Puede LEER config."
else
    echo -e "[${ROJO}FAIL${NC}] NO puede leer config."
fi

# Prueba Escritura Config (NO debe poder escribir)
if ! sudo -u devops-deploy test -w /opt/deploy-app/config; then
    echo -e "[${VERDE}OK${NC}] No puede ESCRIBIR config (Correcto por seguridad)."
else
    echo -e "[${ROJO}FAIL${NC}] ¡ALERTA! Puede escribir en config."
fi

# Prueba Escritura Logs (Debe poder escribir)
if sudo -u devops-deploy test -w /opt/deploy-app/logs; then
    echo -e "[${VERDE}OK${NC}] Puede ESCRIBIR logs."
else
    echo -e "[${ROJO}FAIL${NC}] NO puede escribir logs."
fi

echo -e "\n=== FIN DE LA AUDITORÍA ==="
