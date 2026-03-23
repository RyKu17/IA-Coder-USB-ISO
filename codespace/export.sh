#!/bin/bash
# ==============================================================================
# Script para exportar todo desde Codespaces
# Crea archivo descargable con modelos, configuraciones y la ISO
# ==============================================================================

EXPORT_DIR=~/export
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
PACKAGE_NAME="ia-coder-complete"

mkdir -p "$EXPORT_DIR"

echo "========================================"
echo "  EXPORTANDO SISTEMA IA CODER"
echo "========================================"
echo ""

# 1. Exportar modelos de Ollama
echo "[1/4] Exportando modelos de Ollama..."
if [ -d ~/.ollama/models ]; then
    tar czf "$EXPORT_DIR/ollama-models-$TIMESTAMP.tar.gz" -C ~/.ollama models
    echo "  ✓ Modelos exportados"
else
    echo "  ⚠ No hay modelos para exportar"
fi

# 2. Exportar configuraciones
echo "[2/4] Exportando configuraciones..."
if [ -d ~/ia-coder ]; then
    tar czf "$EXPORT_DIR/ia-coder-config-$TIMESTAMP.tar.gz" -C ~/ia-coder docker projects skills 2>/dev/null || true
    echo "  ✓ Configuraciones exportadas"
fi

# 3. Exportar ISO si existe
echo "[3/4] Verificando ISO..."
if [ -f ~/ia-coder/iso-output/*.iso ]; then
    cp ~/ia-coder/iso-output/*.iso "$EXPORT_DIR/"
    echo "  ✓ ISO copiada"
fi

# 4. Crear archivo completo
echo "[4/4] Creando paquete de distribución..."
cd "$EXPORT_DIR"

# Crear archivo único
tar czf "${PACKAGE_NAME}-${TIMESTAMP}.tar.gz" \
    ollama-models-*.tar.gz \
    ia-coder-config-*.tar.gz \
    *.iso 2>/dev/null

# Dividir en partes de 100MB para descarga reanudable
split -b 100M "${PACKAGE_NAME}-${TIMESTAMP}.tar.gz" "${PACKAGE_NAME}-part_"

# Crear hash para verificación
sha256sum "${PACKAGE_NAME}-${TIMESTAMP}.tar.gz" > "${PACKAGE_NAME}.sha256"

echo ""
echo "========================================"
echo "  EXPORTACIÓN COMPLETADA"
echo "========================================"
echo ""
echo "Archivos creados:"
ls -lh "$EXPORT_DIR"
echo ""
echo "Para descargar:"
echo "  1. En VS Code, abre el explorador de archivos"
echo "  2. Navega a: $EXPORT_DIR"
echo "  3. Descarga las partes: ${PACKAGE_NAME}-part_*"
echo ""
echo "Para unir las partes en tu PC:"
echo "  cat ${PACKAGE_NAME}-part_* > ${PACKAGE_NAME}.tar.gz"
echo "  tar xzf ${PACKAGE_NAME}.tar.gz"
echo ""
