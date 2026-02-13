#!/bin/bash

# Script para build do Android em modo release
# Uso: ./scripts/build-android-release.sh

set -e  # Para em caso de erro

echo "🚀 Iniciando build do Android para release..."

# Verificar se key.properties existe
if [ ! -f "android/key.properties" ]; then
    echo "❌ Erro: android/key.properties não encontrado!"
    echo "📝 Crie o arquivo copiando de android/key.properties.example"
    echo "   cp android/key.properties.example android/key.properties"
    exit 1
fi

# Verificar se keystore existe
if [ ! -f "android/upload-keystore.jks" ]; then
    echo "❌ Erro: android/upload-keystore.jks não encontrado!"
    echo "📝 Crie o keystore com:"
    echo "   cd android"
    echo "   keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload"
    exit 1
fi

# Limpar builds anteriores
echo "🧹 Limpando builds anteriores..."
flutter clean

# Obter dependências
echo "📦 Obtendo dependências..."
flutter pub get

# Gerar código (Freezed, Retrofit, etc)
echo "🔨 Gerando código..."
flutter pub run build_runner build --delete-conflicting-outputs

# Build do AAB
echo "🏗️  Construindo Android App Bundle (AAB)..."
flutter build appbundle --release

# Verificar se o arquivo foi criado
AAB_PATH="build/app/outputs/bundle/release/app-release.aab"
if [ -f "$AAB_PATH" ]; then
    echo "✅ Build concluído com sucesso!"
    echo "📦 Arquivo gerado: $AAB_PATH"
    echo ""
    echo "📤 Próximos passos:"
    echo "   1. Acesse Google Play Console: https://play.google.com/console"
    echo "   2. Crie uma nova release"
    echo "   3. Faça upload do arquivo: $AAB_PATH"
else
    echo "❌ Erro: Arquivo AAB não foi gerado!"
    exit 1
fi
