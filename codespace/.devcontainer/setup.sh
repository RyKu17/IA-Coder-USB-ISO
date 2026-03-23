#!/bin/bash
# ==============================================================================
# SETUP PARA GITHUB CODESPACES
# Configura el entorno completo para crear la ISO IA Coder
# ==============================================================================

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m'

echo -e "${PURPLE}========================================${NC}"
echo -e "${PURPLE}  CONFIGURANDO ENTORNO CODESPACES${NC}"
echo -e "${PURPLE}========================================${NC}"

# Crear estructura de directorios
mkdir -p ~/ia-coder/{docker,projects,skills,iso-output}

# Configurar Docker
echo -e "${BLUE}Configurando Docker...${NC}"
sudo mkdir -p /etc/docker

sudo tee /etc/docker/daemon.json > /dev/null << 'EOF'
{
    "registry-mirrors": [
        "https://mirror.gcr.io",
        "https://docker.mirrors.ustc.edu.cn"
    ]
}
EOF

sudo systemctl restart docker || true

# Instalar Ollama
echo -e "${BLUE}Instalando Ollama...${NC}"
curl -fsSL https://ollama.com/install.sh | sh

# Iniciar Ollama en background
ollama serve &
sleep 5

# Descargar modelos pequeños para prueba
echo -e "${YELLOW}Descargando modelo de prueba (phi3:mini - ~2GB)...${NC}"
ollama pull phi3:mini || true

# Crear docker-compose básico para Codespaces
cat > ~/ia-coder/docker/docker-compose.yml << 'EOF'
services:
  ollama:
    image: ollama/ollama:latest
    container_name: ollama
    ports:
      - "11434:11434"
    volumes:
      - ollama-data:/root/.ollama
    environment:
      - OLLAMA_ORIGINS=*
    networks:
      - ai-network

  open-webui:
    image: ghcr.io/open-webui/open-webui:main
    container_name: open-webui
    ports:
      - "3000:8080"
    environment:
      - OLLAMA_BASE_URL=http://ollama:11434
    volumes:
      - open-webui-data:/app/backend/data
    depends_on:
      - ollama
    networks:
      - ai-network

  code-server:
    image: codercom/code-server:latest
    container_name: code-server
    ports:
      - "8443:8080"
    environment:
      - PASSWORD=coder123
    volumes:
      - projects-data:/home/coder/projects
    networks:
      - ai-network

networks:
  ai-network:
    driver: bridge

volumes:
  ollama-data:
  open-webui-data:
  projects-data:
EOF

# Crear script para descargar modelos grandes
cat > ~/ia-coder/download-models.sh << 'EOF'
#!/bin/bash
echo "Descargando modelos de IA para uso offline..."
echo "Esto puede tardar varios minutos."
echo ""

# Modelos para coding
ollama pull deepseek-coder-v2:latest &
ollama pull qwen2.5-coder:7b &
ollama pull codellama:7b &

wait
echo "¡Modelos descargados!"
ollama list
EOF
chmod +x ~/ia-coder/download-models.sh

# Crear script para exportar
cat > ~/ia-coder/export.sh << 'EOF'
#!/bin/bash
EXPORT_DIR=~/export
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

mkdir -p "$EXPORT_DIR"

echo "Exportando modelos de Ollama..."
tar czf "$EXPORT_DIR/ollama-models-$TIMESTAMP.tar.gz" -C ~/.ollama models 2>/dev/null || true

echo "Exportando configuración..."
tar czf "$EXPORT_DIR/ia-coder-config-$TIMESTAMP.tar.gz" -C ~/ia-coder docker projects skills 2>/dev/null || true

echo "Creando archivo de partes..."
cd "$EXPORT_DIR"
tar czf "ia-coder-complete-$TIMESTAMP.tar.gz" *.tar.gz

# Dividir en partes de 100MB
split -b 100M "ia-coder-complete-$TIMESTAMP.tar.gz" "ia-coder-part_"

echo ""
echo "Archivos creados:"
ls -lh "$EXPORT_DIR"
echo ""
echo "Descarga cada archivo .tar.gz o las partes ia-coder-part_*"
EOF
chmod +x ~/ia-coder/export.sh

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  ENTORNO LISTO${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "Servicios disponibles:"
echo "  - Open WebUI: puerto 3000"
echo "  - VS Code Server: puerto 8443"
echo ""
echo "Para descargar modelos:"
echo "  ~/ia-coder/download-models.sh"
echo ""
echo "Para exportar todo:"
echo "  ~/ia-coder/export.sh"
echo ""
echo "Para crear ISO:"
echo "  cd ~/ia-coder && sudo scripts/02-crear-iso-persistente.sh"
echo ""
