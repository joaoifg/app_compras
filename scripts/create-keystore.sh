#!/bin/bash

# Script para criar keystore do Android
# Uso: ./scripts/create-keystore.sh

set -e  # Para em caso de erro

echo "🔐 Criando keystore para assinatura do Android..."
echo ""
echo "⚠️  IMPORTANTE:"
echo "   - Guarde a senha do keystore com segurança!"
echo "   - Você precisará dela para todas as atualizações do app"
echo "   - O arquivo será criado em: android/upload-keystore.jks"
echo ""

cd android

# Verificar se já existe
if [ -f "upload-keystore.jks" ]; then
    echo "⚠️  ATENÇÃO: upload-keystore.jks já existe!"
    read -p "Deseja sobrescrever? (s/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Ss]$ ]]; then
        echo "❌ Operação cancelada."
        exit 1
    fi
    rm -f upload-keystore.jks
fi

# Criar keystore
keytool -genkey -v \
    -keystore upload-keystore.jks \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -alias upload

echo ""
echo "✅ Keystore criado com sucesso!"
echo ""
echo "📝 Próximos passos:"
echo "   1. Copie key.properties.example para key.properties:"
echo "      cp key.properties.example key.properties"
echo ""
echo "   2. Edite key.properties e preencha:"
echo "      - storePassword: senha do keystore"
echo "      - keyPassword: senha da chave"
echo "      - keyAlias: upload"
echo "      - storeFile: upload-keystore.jks"
echo ""
echo "   3. NÃO commite key.properties e upload-keystore.jks no Git!"
