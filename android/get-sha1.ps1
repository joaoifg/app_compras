# Script para obter SHA-1 usando Java compatível
# Use este script se você tiver Java 17/21 instalado em outro local

# Configurar JAVA_HOME para Java 17 ou 21 (ajuste o caminho)
# Descomente e ajuste o caminho se necessário:
# $env:JAVA_HOME = "C:\Program Files\Eclipse Adoptium\jdk-17.x.x-hotspot"
# $env:PATH = "$env:JAVA_HOME\bin;$env:PATH"

Write-Host "Verificando versão do Java..." -ForegroundColor Yellow
java -version

Write-Host "`nExecutando signingReport..." -ForegroundColor Yellow
.\gradlew signingReport

Write-Host "`n✅ SHA-1 obtido! Procure por 'SHA1:' na saída acima." -ForegroundColor Green
