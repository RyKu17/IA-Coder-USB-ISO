#!/bin/bash
# ==============================================================================
# Script para descargar modelos en Codespaces
# ==============================================================================

echo "========================================"
echo "  DESCARGA DE MODELOS PARA IA CODER"
echo "========================================"
echo ""

# Verificar que Ollama está corriendo
if ! curl -s http://localhost:11434/api/tags > /dev/null 2>&1; then
    echo "Iniciando Ollama..."
    ollama serve &
    sleep 10
fi

echo "Modelos a descargar:"
echo "  1. phi3:mini (2GB) - Ultraligero, ideal para pruebas"
echo "  2. qwen2.5-coder:7b (5GB) - Excelente para código"
echo "  3. deepseek-coder-v2 (9GB) - Mejor modelo para código"
echo ""

read -p "¿Descargar todos? (s/n): " -n 1 -r
echo

if [[ $REPLY =~ ^[Ss]$ ]]; then
    echo "Descargando modelos..."
    
    echo "Descargando phi3:mini..."
    ollama pull phi3:mini &
    
    echo "Descargando qwen2.5-coder:7b..."
    ollama pull qwen2.5-coder:7b &
    
    echo "Descargando deepseek-coder-v2..."
    ollama pull deepseek-coder-v2 &
    
    wait
    echo "¡Todos los modelos descargados!"
else
    echo ""
    echo "Descarga individual:"
    echo "  ollama pull phi3:mini"
    echo "  ollama pull qwen2.5-coder:7b"
    echo "  ollama pull deepseek-coder-v2"
fi

echo ""
echo "Modelos disponibles:"
ollama list
