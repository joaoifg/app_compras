# Captura Automática de Preços com OCR e Visão Computacional

## 📋 Visão Geral

Sistema que permite aos usuários capturar preços de produtos automaticamente apenas apontando a câmera do celular para as prateleiras dos supermercados. O app detecta produtos e preços usando **OCR (Optical Character Recognition)** e **visão computacional**, com validação colaborativa para garantir precisão.

---

## 🎯 Proposta de Valor

### Problema Atual
- Usuário precisa **digitar manualmente** cada produto e preço
- Processo lento e propenso a erros
- Atualização de preços depende de voluntários digitando

### Solução Proposta
- **Apenas filmar/pré-visualizar** as prateleiras com a câmera
- **Detecção automática** de produtos e preços via OCR
- **Validação colaborativa**: quando 3+ usuários confirmam o mesmo preço, ele vira o "preço oficial" do dia
- **Atualização contínua** e em tempo real dos preços de todos os mercados

---

## 🔧 Tecnologias Envolvidas

### 1. **OCR (Optical Character Recognition)**
- **Google ML Kit Text Recognition** (Flutter)
- **Tesseract OCR** (alternativa open-source)
- **AWS Textract** ou **Google Cloud Vision API** (cloud, mais preciso)

**O que faz:** Lê texto de imagens (nomes de produtos, preços, códigos de barras)

### 2. **Visão Computacional / Machine Learning**
- **TensorFlow Lite** ou **PyTorch Mobile**
- **Modelos pré-treinados:**
  - Detecção de objetos (produtos em prateleiras)
  - Classificação de produtos (identificar tipo: leite, arroz, etc.)
  - Detecção de etiquetas de preço

**O que faz:** Identifica produtos e localiza etiquetas de preço na imagem

### 3. **Processamento de Imagem**
- **OpenCV** (Flutter: `opencv_dart` ou backend Python)
- **Filtros e pré-processamento:**
  - Correção de perspectiva (retificar prateleira inclinada)
  - Melhoria de contraste e brilho
  - Redução de ruído
  - Detecção de bordas

**O que faz:** Melhora a qualidade da imagem antes do OCR

### 4. **Validação Colaborativa**
- **Backend:** Sistema de votação/confirmação de preços
- **Algoritmo de consenso:** 3+ confirmações = preço oficial
- **Reputação do usuário:** Usuários que confirmam preços corretos ganham "pontos de confiabilidade"

---

## 🏗️ Arquitetura Técnica

### Fluxo Completo

```
┌─────────────────────────────────────────────────────────────┐
│ 1. USUÁRIO FILMA/SCANEA PRATELEIRA                         │
│    └─> Câmera captura frame(s)                             │
└─────────────────────────────────────────────────────────────┘
                        ↓
┌─────────────────────────────────────────────────────────────┐
│ 2. PROCESSAMENTO LOCAL (Flutter)                            │
│    ├─> Pré-processamento (OpenCV)                           │
│    │   └─> Correção de perspectiva, contraste               │
│    ├─> Detecção de objetos (ML Kit / TensorFlow Lite)       │
│    │   └─> Identifica produtos e etiquetas de preço         │
│    └─> OCR (Google ML Kit Text Recognition)                 │
│        └─> Extrai texto: nome produto, preço, código         │
└─────────────────────────────────────────────────────────────┘
                        ↓
┌─────────────────────────────────────────────────────────────┐
│ 3. ENVIO PARA BACKEND                                        │
│    POST /api/v1/prices/submit                                │
│    {                                                          │
│      "image": "base64...",                                   │
│      "store_id": "extra-123",                                │
│      "location": { "lat": -23.5, "lng": -46.6 },            │
│      "detections": [                                         │
│        { "product_name": "Leite Integral",                  │
│          "price": 5.99,                                      │
│          "barcode": "7891234567890",                         │
│          "confidence": 0.92 }                                │
│      ]                                                       │
│    }                                                         │
└─────────────────────────────────────────────────────────────┘
                        ↓
┌─────────────────────────────────────────────────────────────┐
│ 4. VALIDAÇÃO NO BACKEND                                      │
│    ├─> Busca produto por código de barras ou nome           │
│    ├─> Compara com preços existentes                        │
│    ├─> Se já existe confirmação → adiciona voto             │
│    └─> Se 3+ votos → marca como "preço oficial do dia"      │
└─────────────────────────────────────────────────────────────┘
                        ↓
┌─────────────────────────────────────────────────────────────┐
│ 5. FEEDBACK PARA O USUÁRIO                                  │
│    ├─> "5 produtos detectados"                              │
│    ├─> "3 preços confirmados automaticamente"               │
│    └─> "2 precisam de confirmação (aguardando mais usuários)"│
└─────────────────────────────────────────────────────────────┘
```

---

## 📱 Implementação no App Flutter

### Dependências Necessárias

```yaml
dependencies:
  # Câmera
  camera: ^0.11.0+2
  
  # OCR e ML
  google_mlkit_text_recognition: ^0.12.0
  google_mlkit_barcode_scanning: ^0.12.0
  google_mlkit_image_labeling: ^0.12.0
  
  # Processamento de imagem
  image: ^4.2.0  # Manipulação de imagens
  
  # Geolocalização
  geolocator: ^13.0.1
  
  # Upload de imagens
  http: ^1.2.0
```

### Exemplo de Código: Captura e OCR

```dart
import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';

class PriceScannerService {
  final TextRecognizer _textRecognizer = TextRecognizer();
  final BarcodeScanner _barcodeScanner = BarcodeScanner(formats: [BarcodeFormat.all]);
  
  Future<List<ProductDetection>> scanShelf(CameraImage image) async {
    // 1. Converter CameraImage para InputImage
    final inputImage = _cameraImageToInputImage(image);
    
    // 2. OCR: Extrair texto (nomes e preços)
    final RecognizedText recognizedText = 
        await _textRecognizer.processImage(inputImage);
    
    // 3. Detectar códigos de barras
    final List<Barcode> barcodes = 
        await _barcodeScanner.processImage(inputImage);
    
    // 4. Processar resultados
    List<ProductDetection> detections = [];
    
    // Extrair preços do texto (ex: "R$ 5,99" ou "5.99")
    final pricePattern = RegExp(r'R\$\s*(\d+[.,]\d{2})|(\d+[.,]\d{2})');
    
    for (var block in recognizedText.blocks) {
      for (var line in block.lines) {
        final text = line.text;
        
        // Tentar extrair preço
        final priceMatch = pricePattern.firstMatch(text);
        if (priceMatch != null) {
          final price = double.parse(
            priceMatch.group(1) ?? priceMatch.group(2) ?? '0'
              .replaceAll(',', '.')
          );
          
          // Tentar associar com código de barras próximo
          final nearbyBarcode = _findNearbyBarcode(
            barcodes, 
            line.boundingBox
          );
          
          detections.add(ProductDetection(
            productName: _extractProductName(text),
            price: price,
            barcode: nearbyBarcode?.rawValue,
            confidence: line.confidence ?? 0.8,
            boundingBox: line.boundingBox,
          ));
        }
      }
    }
    
    return detections;
  }
  
  String? _extractProductName(String text) {
    // Remover preço e extrair nome do produto
    final cleaned = text.replaceAll(RegExp(r'R\$\s*\d+[.,]\d{2}'), '').trim();
    return cleaned.isNotEmpty ? cleaned : null;
  }
  
  Barcode? _findNearbyBarcode(List<Barcode> barcodes, Rect textBox) {
    // Encontrar código de barras mais próximo do texto do preço
    for (var barcode in barcodes) {
      final distance = _calculateDistance(barcode.boundingBox, textBox);
      if (distance < 100) { // 100 pixels de tolerância
        return barcode;
      }
    }
    return null;
  }
}
```

---

## 🗄️ Estrutura de Dados no Backend

### Tabela: `price_submissions`

```sql
CREATE TABLE price_submissions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id),
    store_id UUID REFERENCES stores(id),
    product_id UUID REFERENCES products(id),
    
    -- Dados da captura
    image_url TEXT,  -- URL da imagem salva (S3/Cloud Storage)
    detected_price DECIMAL(10,2),
    detected_product_name TEXT,
    barcode TEXT,
    
    -- Metadados
    confidence_score DECIMAL(3,2),  -- 0.00 a 1.00
    location_lat DECIMAL(10,8),
    location_lng DECIMAL(11,8),
    submitted_at TIMESTAMP DEFAULT NOW(),
    
    -- Status de validação
    status VARCHAR(20) DEFAULT 'pending',  -- pending, confirmed, rejected
    confirmation_count INTEGER DEFAULT 1,  -- quantos usuários confirmaram
    confirmed_at TIMESTAMP,
    
    -- Reputação
    user_reputation_score INTEGER DEFAULT 0  -- pontos do usuário
);
```

### Tabela: `price_confirmations`

```sql
CREATE TABLE price_confirmations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    submission_id UUID REFERENCES price_submissions(id),
    user_id UUID REFERENCES users(id),
    confirmed_price DECIMAL(10,2),
    confirmed_at TIMESTAMP DEFAULT NOW(),
    
    UNIQUE(submission_id, user_id)  -- Um usuário só pode confirmar uma vez
);
```

### Tabela: `official_prices` (Preços Oficiais do Dia)

```sql
CREATE TABLE official_prices (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id UUID REFERENCES products(id),
    store_id UUID REFERENCES stores(id),
    
    price DECIMAL(10,2) NOT NULL,
    date DATE NOT NULL,  -- Data do preço
    
    -- Origem
    source_submission_id UUID REFERENCES price_submissions(id),
    confirmation_count INTEGER DEFAULT 3,  -- Quantas confirmações teve
    
    created_at TIMESTAMP DEFAULT NOW(),
    
    UNIQUE(product_id, store_id, date)  -- Um preço por produto/loja/dia
);
```

---

## 🔄 Algoritmo de Validação Colaborativa

### Fluxo de Consenso

```python
# backend/app/services/price_validation.py

async def submit_price_detection(
    user_id: str,
    store_id: str,
    product_id: str,
    detected_price: float,
    confidence: float,
    image_url: str
):
    # 1. Buscar preços similares recentes (últimas 24h)
    similar_submissions = await db.query("""
        SELECT * FROM price_submissions
        WHERE product_id = :product_id
          AND store_id = :store_id
          AND submitted_at > NOW() - INTERVAL '24 hours'
          AND ABS(detected_price - :price) < 0.10  -- Diferença < R$ 0,10
        ORDER BY submitted_at DESC
    """, {
        "product_id": product_id,
        "store_id": store_id,
        "price": detected_price
    })
    
    # 2. Se já existe preço confirmado hoje → apenas adicionar confirmação
    existing_confirmed = next(
        (s for s in similar_submissions if s.status == 'confirmed'),
        None
    )
    
    if existing_confirmed:
        # Usuário confirma preço existente
        await add_confirmation(existing_confirmed.id, user_id, detected_price)
        
        # Verificar se atingiu 3 confirmações
        confirmation_count = await get_confirmation_count(existing_confirmed.id)
        if confirmation_count >= 3 and not existing_confirmed.confirmed_at:
            await mark_as_official_price(existing_confirmed)
            return {"status": "confirmed", "message": "Preço confirmado!"}
    
    # 3. Criar nova submissão
    submission = await create_submission(
        user_id=user_id,
        store_id=store_id,
        product_id=product_id,
        detected_price=detected_price,
        confidence=confidence,
        image_url=image_url
    )
    
    # 4. Verificar se já tem 2 outras submissões similares
    similar_count = len(similar_submissions)
    if similar_count >= 2:
        # Auto-confirmar (3 usuários independentes reportaram o mesmo preço)
        await mark_as_official_price(submission)
        return {
            "status": "auto_confirmed",
            "message": "Preço confirmado automaticamente!"
        }
    
    return {
        "status": "pending",
        "message": f"Aguardando mais {3 - similar_count - 1} confirmações"
    }

async def mark_as_official_price(submission: PriceSubmission):
    """Marca preço como oficial e atualiza tabela official_prices"""
    today = datetime.now().date()
    
    # Criar ou atualizar preço oficial do dia
    await db.execute("""
        INSERT INTO official_prices 
            (product_id, store_id, price, date, source_submission_id, confirmation_count)
        VALUES (:product_id, :store_id, :price, :date, :submission_id, :count)
        ON CONFLICT (product_id, store_id, date)
        DO UPDATE SET 
            price = :price,
            source_submission_id = :submission_id,
            confirmation_count = :count,
            created_at = NOW()
    """, {
        "product_id": submission.product_id,
        "store_id": submission.store_id,
        "price": submission.detected_price,
        "date": today,
        "submission_id": submission.id,
        "count": submission.confirmation_count
    })
    
    # Marcar submissão como confirmada
    submission.status = 'confirmed'
    submission.confirmed_at = datetime.now()
    await db.commit()
```

---

## 🎨 Interface do Usuário

### Tela: Scanner de Preços

```
┌─────────────────────────────────────────┐
│  [←]  Escanear Preços    [⚙️]          │
├─────────────────────────────────────────┤
│                                         │
│         ┌───────────────┐               │
│         │               │               │
│         │   PREVIEW     │               │
│         │   DA CÂMERA   │               │
│         │               │               │
│         └───────────────┘               │
│                                         │
│  📍 Extra, Av. Paulista, 123            │
│                                         │
│  ┌─────────────────────────────────┐  │
│  │ 🎯 5 produtos detectados         │  │
│  │ ✅ 3 preços confirmados          │  │
│  │ ⏳ 2 aguardando confirmação      │  │
│  └─────────────────────────────────┘  │
│                                         │
│  ┌─────────────────────────────────┐  │
│  │ Leite Integral    R$ 5,99 ✅    │  │
│  │ Arroz 5kg         R$ 18,90 ✅   │  │
│  │ Açúcar 1kg        R$ 4,50 ⏳    │  │
│  │ Óleo 900ml        R$ 7,20 ✅    │  │
│  │ Feijão 1kg        R$ 8,50 ⏳    │  │
│  └─────────────────────────────────┘  │
│                                         │
│  [📸 Capturar]  [✅ Enviar]            │
└─────────────────────────────────────────┘
```

### Fluxo de Uso

1. **Usuário abre app** → Tela "Escanear Preços"
2. **Aponta câmera** para prateleira
3. **App detecta automaticamente** produtos e preços (em tempo real)
4. **Usuário revisa** lista de detecções
5. **Pode editar** preços incorretos manualmente
6. **Toca "Enviar"** → Dados vão para backend
7. **Backend valida** e confirma se já tem 3+ confirmações
8. **Usuário ganha pontos** de reputação por contribuir

---

## 🚀 Roadmap de Implementação

### Fase 1: MVP (2-3 meses)
- ✅ Integrar Google ML Kit Text Recognition no Flutter
- ✅ Captura básica de texto (preços) da câmera
- ✅ Envio de detecções para backend
- ✅ Sistema básico de confirmação (1 usuário = 1 voto)
- ✅ Tela de scanner simples

### Fase 2: Melhorias de OCR (1-2 meses)
- ✅ Detecção de códigos de barras
- ✅ Associação preço ↔ produto via código de barras
- ✅ Pré-processamento de imagem (correção de perspectiva)
- ✅ Melhoria de precisão do OCR (filtros, contraste)

### Fase 3: ML Avançado (2-3 meses)
- ✅ Modelo customizado de detecção de produtos
- ✅ Classificação automática de produtos (leite, arroz, etc.)
- ✅ Detecção de etiquetas de preço (localização precisa)
- ✅ Validação automática de formato de preço

### Fase 4: Validação Colaborativa (1 mês)
- ✅ Sistema de votação/confirmação
- ✅ Algoritmo de consenso (3+ confirmações)
- ✅ Preços oficiais do dia
- ✅ Reputação de usuários

### Fase 5: Otimizações (contínuo)
- ✅ Processamento em lote (vários produtos de uma vez)
- ✅ Cache de detecções (evitar re-processar mesma imagem)
- ✅ Modo offline (salvar detecções e enviar depois)
- ✅ Gamificação (ranking de contribuidores)

---

## 💡 Benefícios para o Usuário

### Antes (Manual)
- ⏱️ **5-10 minutos** para adicionar 10 produtos
- ❌ **Erros de digitação** frequentes
- 📝 **Precisa digitar** nome e preço de cada item

### Depois (Automático)
- ⚡ **10-30 segundos** para escanear 10 produtos
- ✅ **Precisão alta** (OCR + validação colaborativa)
- 📸 **Apenas filmar** a prateleira

### Impacto no App
- 📈 **Mais dados** de preços (usuários contribuem mais)
- 🔄 **Atualização contínua** (preços sempre atualizados)
- 🎯 **Maior precisão** (validação por múltiplos usuários)
- 🌟 **Engajamento** (gamificação, ranking)

---

## 🔒 Segurança e Privacidade

### Proteções Necessárias

1. **Validação de Imagens**
   - Verificar se imagem contém realmente prateleira de supermercado
   - Rejeitar imagens genéricas ou off-topic
   - Rate limiting: máximo de X submissões por hora por usuário

2. **Prevenção de Spam/Fraude**
   - Reputação de usuários (banir usuários com muitas rejeições)
   - Análise de padrões suspeitos (preços muito diferentes da média)
   - Verificação de localização (GPS deve estar próximo da loja)

3. **Privacidade**
   - Imagens não devem conter pessoas ou informações pessoais
   - Opção de blur automático de rostos
   - Imagens podem ser deletadas após processamento (ou armazenadas anonimamente)

---

## 📊 Métricas de Sucesso

### KPIs Principais

- **Taxa de detecção:** % de produtos corretamente identificados
- **Taxa de precisão de preço:** % de preços corretos (vs. validação manual)
- **Tempo médio de captura:** segundos para escanear 10 produtos
- **Taxa de confirmação:** % de preços que atingem 3+ confirmações
- **Engajamento:** número de usuários que escaneiam por semana

### Metas (6 meses)

- ✅ **90%+** taxa de detecção
- ✅ **95%+** precisão de preços
- ✅ **< 30 segundos** para 10 produtos
- ✅ **70%+** dos preços confirmados automaticamente
- ✅ **1000+** usuários ativos escaneando por semana

---

## 🛠️ Tecnologias Específicas Recomendadas

### Flutter (Mobile)

| Tecnologia | Uso | Alternativa |
|------------|-----|-------------|
| **Google ML Kit Text Recognition** | OCR principal | Tesseract OCR |
| **Google ML Kit Barcode Scanning** | Códigos de barras | ZXing |
| **Camera** | Captura de vídeo/fotos | camera_avfoundation |
| **Image** | Processamento de imagem | image_picker |
| **Geolocator** | Localização GPS | location |

### Backend (Python/FastAPI)

| Tecnologia | Uso | Alternativa |
|------------|-----|-------------|
| **OpenCV** | Processamento avançado de imagem | PIL/Pillow |
| **EasyOCR** ou **PaddleOCR** | OCR server-side (backup) | Tesseract |
| **TensorFlow/PyTorch** | Modelos customizados de detecção | ONNX Runtime |
| **PostgreSQL** | Banco de dados | MongoDB (NoSQL) |
| **Redis** | Cache de detecções | Memcached |

### Cloud (Opcional)

| Serviço | Uso |
|---------|-----|
| **AWS Textract** ou **Google Cloud Vision** | OCR de alta precisão |
| **AWS S3** ou **Google Cloud Storage** | Armazenamento de imagens |
| **AWS Rekognition** | Detecção de produtos (futuro) |

---

## 🎓 Referências e Recursos

### Documentação Oficial
- [Google ML Kit - Text Recognition](https://developers.google.com/ml-kit/vision/text-recognition)
- [Google ML Kit - Barcode Scanning](https://developers.google.com/ml-kit/vision/barcode-scanning)
- [OpenCV para Flutter](https://pub.dev/packages/opencv_dart)
- [FastAPI - Computer Vision](https://fastapi.tiangolo.com/)

### Artigos e Tutoriais
- "Building an OCR App with Flutter and ML Kit" - Medium
- "Real-time Price Detection using Mobile Vision" - Towards Data Science
- "Collaborative Price Validation Systems" - Research papers

### Modelos Pré-treinados
- [TensorFlow Hub - Object Detection](https://tfhub.dev/s?module-type=image-object-detection)
- [COCO Dataset](https://cocodataset.org/) - Para treinar detecção de produtos
- [Product Recognition Models](https://github.com/topics/product-recognition)

---

## 💰 Estimativa de Custo

### Desenvolvimento
- **Desenvolvedor Flutter:** 2-3 meses (Fase 1-2)
- **Desenvolvedor Backend:** 1-2 meses (validação colaborativa)
- **Especialista ML:** 1-2 meses (modelos customizados, Fase 3)

### Infraestrutura (Mensal)
- **Google ML Kit:** Gratuito até 1000 requisições/dia, depois ~$0.0015/requisição
- **Armazenamento de imagens:** ~$0.023/GB (AWS S3)
- **Processamento backend:** ~$20-50/mês (servidor básico)

### Total Estimado (MVP)
- **Desenvolvimento:** R$ 30.000 - R$ 50.000
- **Infraestrutura (primeiro ano):** R$ 2.000 - R$ 5.000

---

## ✅ Conclusão

A captura automática de preços com OCR e visão computacional **transforma a experiência do usuário**, eliminando a necessidade de digitação manual e acelerando a atualização de preços no app.

Com **validação colaborativa**, o sistema garante precisão e confiabilidade, criando um **ecossistema de dados atualizados** mantido pela comunidade de usuários.

**Próximo passo:** Começar pela Fase 1 (MVP) integrando Google ML Kit no Flutter e criando o fluxo básico de captura → OCR → envio para backend.
