#!/bin/bash

# --- ARCHIVOS NECESARIOS ---
MOD_PIEEPROM="pieeprom.bin"
MOD_RECOVERY="recovery.bin"

# --- DIRECTORIO OBJETIVO ---
TARGET_DIR="/usr/lib/firmware/raspberrypi/bootloader-2712/default"

echo "=== FIX BOOTLOADER AUTOMATIZADO ==="

# 1. Verificar archivos modificados
if [[ ! -f "$MOD_PIEEPROM" ]]; then
    echo "ERROR: No se encontró $MOD_PIEEPROM"
    exit 1
fi

echo "[OK] pieeprom modificado encontrado."

# 2. Desactivar actualizaciones automáticas
echo "Desactivando rpi-eeprom-update..."
sudo systemctl mask rpi-eeprom-update 2>/dev/null
sudo systemctl mask rpi-eeprom-update.timer 2>/dev/null
echo "[OK] Auto-updates bloqueados."

# 3. Detectar nombre oficial de pieeprom
ORIG_NAME=$(ls $TARGET_DIR | grep -E "^pieeprom-.*\.bin$" | head -n1)

if [[ -z "$ORIG_NAME" ]]; then
    echo "ERROR: No se encontró pieeprom-XXXX.bin"
    exit 1
fi

echo "[OK] Detectado bootloader oficial: $ORIG_NAME"

# 5. Copiar modificados
sudo cp "$MOD_PIEEPROM" "$TARGET_DIR/$ORIG_NAME"
echo "[OK] pieeprom modificado instalado."

sudo cp "$MOD_RECOVERY" "$TARGET_DIR/recovery.bin"
echo "[OK] recovery modificado instalado."

# 6. Crear archivo boot.conf temporal con CONFIGURACIÓN PREDETERMINADA
echo "Generando archivo boot.conf..."
CONF_FILE="/tmp/boot.conf"

cat <<EOF | sudo tee $CONF_FILE >/dev/null
[all]
BOOT_UART=1
BOOT_ORDER=0xf146
POWER_OFF_ON_HALT=0
PSU_MAX_CURRENT=5000
FREEZE_VERSION=1
EOF

echo "[OK] boot.conf creado."

# 7. Aplicar configuración al bootloader modificado
echo "Aplicando configuración al bootloader..."
sudo rpi-eeprom-config --apply $CONF_FILE

echo "=== FINALIZADO ==="
echo "Reinicia la Raspberry:"

