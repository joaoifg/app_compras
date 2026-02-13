# 📋 Especificação Técnica - EconomizaBR

Este documento contém especificações técnicas detalhadas para implementação de todas as funcionalidades pendentes do projeto EconomizaBR.

**Nota:** Este documento não contém prazos ou estimativas de tempo. Use como referência técnica para implementação.

---

## 📑 Índice

1. [Shopping Lists - Sistema Completo](#1-shopping-lists---sistema-completo)
2. [Integração Completa do Scanner](#2-integração-completa-do-scanner)
3. [Histórico de Preços com Gráficos](#3-histórico-de-preços-com-gráficos)
4. [Comparação de Preços - UI Completa](#4-comparação-de-preços---ui-completa)
5. [Dark Mode](#5-dark-mode)
6. [Google Sign-In / Apple Sign-In](#6-google-sign-in--apple-sign-in)
7. [Sistema de Gamificação](#7-sistema-de-gamificação)
8. [Notificações Push](#8-notificações-push)
9. [Testes Automatizados](#9-testes-automatizados)

---

## 1. Shopping Lists - Sistema Completo

### 1.1 Backend - Endpoints

#### 1.1.1 Schema Pydantic

**Arquivo:** `backend/app/schemas/shopping_list.py`

```python
from pydantic import BaseModel, Field
from typing import List, Optional
from datetime import datetime
from uuid import uuid4

class ShoppingListItemCreate(BaseModel):
    product_id: str
    quantity: float = Field(default=1.0, ge=0.1)
    price: Optional[float] = None

class ShoppingListItemResponse(BaseModel):
    id: str
    product_id: str
    product_name: str
    quantity: float
    is_checked: bool
    price: Optional[float] = None

class ShoppingListCreate(BaseModel):
    name: str = Field(..., min_length=1, max_length=100)
    items: List[ShoppingListItemCreate] = Field(default_factory=list)

class ShoppingListUpdate(BaseModel):
    name: Optional[str] = Field(None, min_length=1, max_length=100)
    items: Optional[List[ShoppingListItemCreate]] = None

class ShoppingListResponse(BaseModel):
    id: str
    user_id: str
    name: str
    items: List[ShoppingListItemResponse]
    created_at: datetime
    updated_at: datetime
```

#### 1.1.2 Endpoints da API

**Arquivo:** `backend/app/api/routes/shopping_lists.py`

**Estrutura base:**
```python
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List
from uuid import uuid4

from ...database import get_db
from ...schemas.shopping_list import (
    ShoppingListCreate, 
    ShoppingListUpdate, 
    ShoppingListResponse,
    ShoppingListItemCreate,
    ShoppingListItemResponse
)
from ...models.shopping_list import ShoppingList, shopping_list_items
from ...models.product import Product
from ..deps import get_current_user_id

router = APIRouter(prefix="/shopping-lists")
```

**Endpoints a implementar:**

1. **POST `/api/v1/shopping-lists`**
   - Criar nova lista de compras
   - Body: `ShoppingListCreate`
   - Response: `ShoppingListResponse`
   - Auth: Requerida
   - Lógica:
     - Validar que user_id existe
     - Criar ShoppingList com items
     - Para cada item, buscar Product por product_id
     - Criar registros em shopping_list_items
     - Retornar lista completa com product_name de cada item

2. **GET `/api/v1/shopping-lists`**
   - Listar todas as listas do usuário atual
   - Query params: `limit` (opcional, default=50)
   - Response: `List[ShoppingListResponse]`
   - Auth: Requerida
   - Lógica:
     - Filtrar por user_id
     - Ordenar por updated_at DESC
     - Incluir items com product_name

3. **GET `/api/v1/shopping-lists/{list_id}`**
   - Obter lista específica
   - Response: `ShoppingListResponse`
   - Auth: Requerida
   - Validação: Verificar se lista pertence ao usuário
   - Lógica:
     - Buscar lista com items
     - Verificar ownership
     - Retornar 404 se não encontrada ou não autorizada

4. **PUT `/api/v1/shopping-lists/{list_id}`**
   - Atualizar lista
   - Body: `ShoppingListUpdate`
   - Response: `ShoppingListResponse`
   - Auth: Requerida
   - Validação: Verificar ownership
   - Lógica:
     - Atualizar name se fornecido
     - Se items fornecido, substituir todos os items
     - Atualizar updated_at
     - Retornar lista atualizada

5. **DELETE `/api/v1/shopping-lists/{list_id}`**
   - Deletar lista
   - Response: 204 No Content
   - Auth: Requerida
   - Validação: Verificar ownership
   - Lógica:
     - Deletar lista (CASCADE deleta items automaticamente)

6. **POST `/api/v1/shopping-lists/{list_id}/items`**
   - Adicionar item à lista
   - Body: `ShoppingListItemCreate`
   - Response: `ShoppingListItemResponse`
   - Auth: Requerida
   - Validação: Verificar ownership da lista
   - Lógica:
     - Verificar se produto existe
     - Verificar se item já existe (product_id)
     - Se existe, atualizar quantity
     - Se não existe, criar novo item
     - Retornar item com product_name

7. **PUT `/api/v1/shopping-lists/{list_id}/items/{item_id}`**
   - Atualizar item da lista
   - Body: `ShoppingListItemCreate` (parcial)
   - Response: `ShoppingListItemResponse`
   - Auth: Requerida
   - Validação: Verificar ownership
   - Lógica:
     - Atualizar quantity, is_checked, price
     - Retornar item atualizado

8. **DELETE `/api/v1/shopping-lists/{list_id}/items/{item_id}`**
   - Remover item da lista
   - Response: 204 No Content
   - Auth: Requerida
   - Validação: Verificar ownership
   - Lógica:
     - Deletar item da tabela shopping_list_items

9. **POST `/api/v1/shopping-lists/{list_id}/toggle-item/{item_id}`**
   - Alternar checked/unchecked de item
   - Response: `ShoppingListItemResponse`
   - Auth: Requerida
   - Lógica:
     - Inverter is_checked
     - Retornar item atualizado

#### 1.1.3 Queries SQL Necessárias

- JOIN entre ShoppingList, shopping_list_items e Product
- Agregação de items por lista
- Ordenação por updated_at DESC
- Filtros por user_id

### 1.2 Flutter - Data Layer

#### 1.2.1 Repository Interface

**Arquivo:** `lib/domain/repositories/shopping_list_repository.dart`

```dart
import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/shopping_list.dart';

abstract class ShoppingListRepository {
  Future<Either<Failure, ShoppingList>> createShoppingList({
    required String name,
    List<ShoppingListItem>? items,
  });

  Future<Either<Failure, List<ShoppingList>>> getShoppingLists();

  Future<Either<Failure, ShoppingList>> getShoppingList(String id);

  Future<Either<Failure, ShoppingList>> updateShoppingList({
    required String id,
    String? name,
    List<ShoppingListItem>? items,
  });

  Future<Either<Failure, void>> deleteShoppingList(String id);

  Future<Either<Failure, ShoppingListItem>> addItem({
    required String listId,
    required String productId,
    required double quantity,
    double? price,
  });

  Future<Either<Failure, ShoppingListItem>> updateItem({
    required String listId,
    required String itemId,
    double? quantity,
    bool? isChecked,
    double? price,
  });

  Future<Either<Failure, void>> deleteItem({
    required String listId,
    required String itemId,
  });

  Future<Either<Failure, ShoppingListItem>> toggleItem({
    required String listId,
    required String itemId,
  });
}
```

#### 1.2.2 Repository Implementation

**Arquivo:** `lib/data/repositories/shopping_list_repository_impl.dart`

- Implementar todas as funções da interface
- Usar ApiClient para chamadas HTTP
- Usar ShoppingListLocalDataSource para cache
- Converter models para entities
- Tratar erros e retornar Either<Failure, Success>

#### 1.2.3 API Client Methods

**Arquivo:** `lib/data/datasources/remote/api_client.dart`

Adicionar métodos Retrofit:

```dart
@POST('/shopping-lists')
Future<ShoppingListModel> createShoppingList(@Body() Map<String, dynamic> data);

@GET('/shopping-lists')
Future<List<ShoppingListModel>> getShoppingLists(@Query('limit') int? limit);

@GET('/shopping-lists/{id}')
Future<ShoppingListModel> getShoppingList(@Path('id') String id);

@PUT('/shopping-lists/{id}')
Future<ShoppingListModel> updateShoppingList(
  @Path('id') String id,
  @Body() Map<String, dynamic> data,
);

@DELETE('/shopping-lists/{id}')
Future<void> deleteShoppingList(@Path('id') String id);

@POST('/shopping-lists/{id}/items')
Future<ShoppingListItemModel> addItem(
  @Path('id') String listId,
  @Body() Map<String, dynamic> data,
);

@PUT('/shopping-lists/{id}/items/{itemId}')
Future<ShoppingListItemModel> updateItem(
  @Path('id') String listId,
  @Path('itemId') String itemId,
  @Body() Map<String, dynamic> data,
);

@DELETE('/shopping-lists/{id}/items/{itemId}')
Future<void> deleteItem(
  @Path('id') String listId,
  @Path('itemId') String itemId,
);

@POST('/shopping-lists/{id}/toggle-item/{itemId}')
Future<ShoppingListItemModel> toggleItem(
  @Path('id') String listId,
  @Path('itemId') String itemId,
);
```

### 1.3 Flutter - Presentation Layer

#### 1.3.1 Providers

**Arquivo:** `lib/presentation/providers/shopping_list_providers.dart`

```dart
// Repository Provider
final shoppingListRepositoryProvider = Provider<ShoppingListRepository>((ref) {
  return ShoppingListRepositoryImpl(
    ref.read(apiClientProvider),
    ref.read(shoppingListLocalDataSourceProvider),
  );
});

// State Notifier para lista de listas
class ShoppingListsNotifier extends StateNotifier<AsyncValue<List<ShoppingList>>> {
  final ShoppingListRepository _repository;
  
  ShoppingListsNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadLists();
  }
  
  Future<void> loadLists() async {
    state = const AsyncValue.loading();
    final result = await _repository.getShoppingLists();
    result.fold(
      (failure) => state = AsyncValue.error(failure, StackTrace.current),
      (lists) => state = AsyncValue.data(lists),
    );
  }
  
  Future<void> createList(String name) async {
    final result = await _repository.createShoppingList(name: name);
    result.fold(
      (failure) => null, // Handle error
      (_) => loadLists(), // Reload
    );
  }
  
  Future<void> deleteList(String id) async {
    final result = await _repository.deleteShoppingList(id);
    result.fold(
      (failure) => null,
      (_) => loadLists(),
    );
  }
}

final shoppingListsNotifierProvider = 
    StateNotifierProvider<ShoppingListsNotifier, AsyncValue<List<ShoppingList>>>((ref) {
  return ShoppingListsNotifier(ref.read(shoppingListRepositoryProvider));
});

// State Notifier para lista individual
class ShoppingListNotifier extends StateNotifier<AsyncValue<ShoppingList?>> {
  final ShoppingListRepository _repository;
  final String listId;
  
  ShoppingListNotifier(this._repository, this.listId) 
      : super(const AsyncValue.loading()) {
    loadList();
  }
  
  Future<void> loadList() async {
    state = const AsyncValue.loading();
    final result = await _repository.getShoppingList(listId);
    result.fold(
      (failure) => state = AsyncValue.error(failure, StackTrace.current),
      (list) => state = AsyncValue.data(list),
    );
  }
  
  Future<void> toggleItem(String itemId) async {
    final result = await _repository.toggleItem(listId: listId, itemId: itemId);
    result.fold(
      (failure) => null,
      (_) => loadList(),
    );
  }
  
  Future<void> addItem(String productId, double quantity) async {
    final result = await _repository.addItem(
      listId: listId,
      productId: productId,
      quantity: quantity,
    );
    result.fold(
      (failure) => null,
      (_) => loadList(),
    );
  }
  
  Future<void> deleteItem(String itemId) async {
    final result = await _repository.deleteItem(listId: listId, itemId: itemId);
    result.fold(
      (failure) => null,
      (_) => loadList(),
    );
  }
}

final shoppingListNotifierProvider = 
    StateNotifierProvider.family<ShoppingListNotifier, AsyncValue<ShoppingList?>, String>(
  (ref, listId) => ShoppingListNotifier(
    ref.read(shoppingListRepositoryProvider),
    listId,
  ),
);
```

#### 1.3.2 Telas

**1. ShoppingListsPage** - `lib/presentation/pages/shopping_list/shopping_lists_page.dart`

- Lista todas as listas do usuário
- Card para cada lista mostrando:
  - Nome
  - Quantidade de items
  - Items checked/total
  - Data de atualização
- FAB para criar nova lista
- Swipe para deletar
- Navegação para detalhes ao tocar

**2. ShoppingListDetailPage** - `lib/presentation/pages/shopping_list/shopping_list_detail_page.dart`

- Header com nome da lista (editável)
- Lista de items com:
  - Checkbox para toggle
  - Nome do produto
  - Quantidade
  - Preço (se disponível)
- Botão para adicionar item
- Botão para deletar lista
- Estatísticas (total, checked, estimativa de preço)

**3. CreateShoppingListPage** - `lib/presentation/pages/shopping_list/create_shopping_list_page.dart`

- Campo de texto para nome
- Botão "Criar Lista"
- Validação de nome obrigatório

**4. AddItemToShoppingListPage** - `lib/presentation/pages/shopping_list/add_item_to_shopping_list_page.dart`

- Busca de produtos
- Lista de produtos encontrados
- Ao selecionar produto:
  - Dialog para quantidade
  - Opcional: preço
  - Adicionar à lista

### 1.4 Router Updates

**Arquivo:** `lib/core/router/app_router.dart`

Adicionar rotas:
- `/shopping-lists` → ShoppingListsPage
- `/shopping-lists/:id` → ShoppingListDetailPage
- `/shopping-lists/create` → CreateShoppingListPage
- `/shopping-lists/:id/add-item` → AddItemToShoppingListPage

---

## 2. Integração Completa do Scanner

### 2.1 Fluxo de Integração

1. Usuário escaneia código de barras
2. Buscar produto na API por barcode
3. Se encontrado:
   - Mostrar informações do produto
   - Opções: Ver histórico, Adicionar preço, Adicionar à lista
4. Se não encontrado:
   - Dialog para criar produto
   - Campos: nome, marca, categoria
   - Após criar, seguir fluxo de produto encontrado

### 2.2 Modificações no ScannerPage

**Arquivo:** `lib/presentation/pages/scanner/scanner_page.dart`

**Mudanças necessárias:**

1. Adicionar providers:
```dart
final productRepository = ref.read(productRepositoryProvider);
final priceRepository = ref.read(priceRepositoryProvider);
```

2. Modificar `_onBarcodeDetected`:
```dart
Future<void> _onBarcodeDetected(BarcodeCapture capture) async {
  if (_isProcessing) return;
  
  final barcode = capture.barcodes.first;
  if (barcode.rawValue == null) return;
  
  setState(() => _isProcessing = true);
  
  // Buscar produto
  final productResult = await productRepository.getProductByBarcode(barcode.rawValue!);
  
  productResult.fold(
    (failure) {
      // Produto não encontrado
      _showProductNotFoundDialog(barcode.rawValue!);
    },
    (product) {
      // Produto encontrado
      _showProductFoundDialog(product);
    },
  );
  
  setState(() => _isProcessing = false);
}
```

3. Criar `_showProductFoundDialog`:
- Mostrar nome, marca, categoria
- Botões:
  - "Ver Histórico" → navegar para PriceHistoryPage
  - "Adicionar Preço" → mostrar dialog de adicionar preço
  - "Adicionar à Lista" → mostrar dialog de selecionar lista
  - "Fechar"

4. Criar `_showProductNotFoundDialog`:
- Mostrar código de barras
- Botão "Criar Produto"
- Ao criar, mostrar formulário:
  - Nome (obrigatório)
  - Marca (opcional)
  - Categoria (opcional)
  - Botão "Criar"
- Após criar, mostrar dialog de produto encontrado

5. Criar `_showAddPriceDialog`:
- Campo de preço (numérico)
- Dropdown de supermercados (buscar por cidade do usuário)
- Botão "Salvar"
- Ao salvar, chamar `priceRepository.createPrice()`

6. Criar `_showAddToListDialog`:
- Lista de shopping lists do usuário
- Ao selecionar, adicionar produto à lista
- Opção de criar nova lista

### 2.3 Histórico de Escaneamentos

**Arquivo:** `lib/data/datasources/local/scanner_local_datasource.dart` (novo)

```dart
class ScannerLocalDataSource {
  static const String _key = 'scanner_history';
  
  Future<void> saveScan(String barcode, String productId) async {
    // Salvar no SharedPreferences ou Hive
    // Formato: List<Map> com timestamp
  }
  
  Future<List<Map<String, dynamic>>> getHistory() async {
    // Retornar últimos 20 escaneamentos
  }
}
```

**UI:** Adicionar botão "Histórico" no ScannerPage mostrando últimos escaneamentos.

---

## 3. Histórico de Preços com Gráficos

### 3.1 Dependências

**Arquivo:** `pubspec.yaml`

Adicionar:
```yaml
dependencies:
  fl_chart: ^0.68.0
```

### 3.2 Schema de Dados

O endpoint `/api/v1/prices/product/{id}/history` já retorna `List[PriceResponse]`.

Cada PriceResponse contém:
- price: float
- date: datetime
- supermarket_id: str

### 3.3 PriceHistoryPage

**Arquivo:** `lib/presentation/pages/history/price_history_page.dart`

**Estrutura:**

1. **Header:**
   - Nome do produto
   - Botão voltar

2. **Filtros:**
   - Dropdown de período: 7 dias, 30 dias, 3 meses, 1 ano
   - Dropdown de supermercado (opcional, "Todos")

3. **Gráfico (fl_chart):**
   - Gráfico de linha
   - Eixo X: datas
   - Eixo Y: preços
   - Múltiplas linhas se múltiplos supermercados
   - Cores diferentes por supermercado
   - Tooltip ao tocar

4. **Estatísticas:**
   - Média de preço
   - Menor preço (com data e supermercado)
   - Maior preço (com data e supermercado)
   - Tendência (subindo/descendo/estável)

5. **Lista de preços:**
   - Lista abaixo do gráfico
   - Mostrar: data, preço, supermercado
   - Ordenar por data DESC

**Implementação do gráfico:**

```dart
LineChart(
  LineChartData(
    gridData: FlGridData(show: true),
    titlesData: FlTitlesData(show: true),
    borderData: FlBorderData(show: true),
    lineBarsData: [
      LineChartBarData(
        spots: priceSpots, // List<FlSpot>
        isCurved: true,
        colors: [AppTheme.primaryColor],
        barWidth: 3,
        dotData: FlDotData(show: true),
      ),
    ],
  ),
)
```

### 3.4 Providers

**Arquivo:** `lib/presentation/providers/price_providers.dart` (novo)

```dart
final priceHistoryProvider = FutureProvider.family<List<Price>, String>(
  (ref, productId) async {
    final repository = ref.read(priceRepositoryProvider);
    final user = await ref.read(userProvider.future);
    if (user == null) return [];
    
    final result = await repository.getPriceHistory(
      productId: productId,
      city: user.city,
      days: 30,
    );
    
    return result.fold(
      (failure) => [],
      (prices) => prices,
    );
  },
);
```

### 3.5 Router

Adicionar rota: `/products/:id/history` → PriceHistoryPage

---

## 4. Comparação de Preços - UI Completa

### 4.1 PriceComparisonPage

**Arquivo:** `lib/presentation/pages/comparison/price_comparison_page.dart`

**Estrutura:**

1. **Header:**
   - Título "Comparar Preços"
   - Campo de busca de produto

2. **Filtros:**
   - Categoria (dropdown)
   - Supermercado (multiselect)
   - Distância (slider: 1km, 5km, 10km, 20km, todos)

3. **Lista de produtos:**
   - Card para cada produto mostrando:
     - Nome, marca, categoria
     - Lista de preços por supermercado
     - Destacar menor preço em verde
     - Mostrar diferença percentual
     - Botão "Ver no mapa"
     - Botão "Ver histórico"

4. **Ordenação:**
   - Dropdown: Preço (menor), Distância, Avaliação

5. **Mapa (opcional):**
   - Botão toggle para mostrar/ocultar mapa
   - Mostrar localização dos supermercados
   - Pins coloridos por preço

### 4.2 Schema de Dados

O endpoint `/api/v1/prices/product/{id}/compare` retorna:
```json
[
  {
    "supermarket": {
      "id": "...",
      "name": "...",
      "city": "..."
    },
    "price": 10.50,
    "date": "2026-02-11T..."
  }
]
```

### 4.3 Providers

```dart
final priceComparisonProvider = FutureProvider.family<List<Map<String, dynamic>>, String>(
  (ref, productId) async {
    final repository = ref.read(priceRepositoryProvider);
    final user = await ref.read(userProvider.future);
    if (user == null) return [];
    
    final result = await repository.comparePrices(
      productId: productId,
      city: user.city,
    );
    
    return result.fold(
      (failure) => [],
      (comparison) => comparison,
    );
  },
);
```

### 4.4 Router

Adicionar rota: `/products/:id/compare` → PriceComparisonPage

---

## 5. Dark Mode

### 5.1 Theme

**Arquivo:** `lib/core/theme/app_theme.dart`

Adicionar:
```dart
static ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  primaryColor: primaryColor,
  // ... outras cores adaptadas para dark
  scaffoldBackgroundColor: const Color(0xFF121212),
  // ...
);
```

### 5.2 Provider de Tema

**Arquivo:** `lib/presentation/providers/theme_provider.dart` (novo)

```dart
final themeModeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<ThemeMode> {
  ThemeNotifier() : super(ThemeMode.system) {
    _loadTheme();
  }
  
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('is_dark_mode') ?? false;
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }
  
  Future<void> toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final newMode = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    state = newMode;
    await prefs.setBool('is_dark_mode', newMode == ThemeMode.dark);
  }
}
```

### 5.3 UI Toggle

Adicionar switch no ProfilePage para alternar tema.

### 5.4 Main App

**Arquivo:** `lib/main.dart`

Modificar MaterialApp:
```dart
themeMode: ref.watch(themeModeProvider),
theme: AppTheme.lightTheme,
darkTheme: AppTheme.darkTheme,
```

---

## 6. Google Sign-In / Apple Sign-In

### 6.1 Dependências

**Arquivo:** `pubspec.yaml`

```yaml
dependencies:
  google_sign_in: ^6.2.1
  sign_in_with_apple: ^6.1.0
```

### 6.2 Firebase Configuration

1. Habilitar Google Sign-In no Firebase Console
2. Habilitar Apple Sign-In no Firebase Console
3. Configurar OAuth credentials

### 6.3 Auth Repository Updates

**Arquivo:** `lib/domain/repositories/auth_repository.dart`

Adicionar métodos:
```dart
Future<Either<Failure, User>> signInWithGoogle();
Future<Either<Failure, User>> signInWithApple();
```

### 6.4 Implementation

**Arquivo:** `lib/data/repositories/auth_repository_impl.dart`

```dart
@override
Future<Either<Failure, User>> signInWithGoogle() async {
  try {
    final googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) {
      return Left(CancelledByUserFailure());
    }
    
    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    
    final userCredential = await _firebaseAuth.signInWithCredential(credential);
    // ... resto do fluxo igual ao signUpWithEmail
  } catch (e) {
    return Left(ServerFailure(message: e.toString()));
  }
}
```

### 6.5 UI

Adicionar botões no LoginPage:
- "Continuar com Google"
- "Continuar com Apple" (apenas iOS)

---

## 7. Sistema de Gamificação

### 7.1 Backend - Model

**Arquivo:** `backend/app/models/user_score.py` (novo)

```python
class UserScore(Base):
    __tablename__ = "user_scores"
    
    user_id = Column(String, ForeignKey("users.id"), primary_key=True)
    total_points = Column(Integer, default=0)
    level = Column(Integer, default=1)
    prices_submitted = Column(Integer, default=0)
    products_scanned = Column(Integer, default=0)
    lists_created = Column(Integer, default=0)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
```

### 7.2 Backend - Endpoints

**Arquivo:** `backend/app/api/routes/scores.py` (novo)

- `GET /api/v1/scores/me` - Obter score do usuário
- `GET /api/v1/scores/leaderboard` - Ranking geral
- `POST /api/v1/scores/add-points` - Adicionar pontos (interno)

### 7.3 Pontuação

- Submeter preço: +10 pontos
- Escanear produto: +5 pontos
- Criar lista: +15 pontos
- Completar lista: +20 pontos

### 7.4 Níveis

- Nível 1: 0-100 pontos
- Nível 2: 101-300 pontos
- Nível 3: 301-600 pontos
- etc.

### 7.5 Badges

**Arquivo:** `backend/app/models/badge.py` (novo)

```python
class Badge(Base):
    __tablename__ = "badges"
    
    id = Column(String, primary_key=True)
    name = Column(String)
    description = Column(String)
    icon = Column(String)  # URL ou nome do ícone
```

**Arquivo:** `backend/app/models/user_badge.py` (novo)

```python
class UserBadge(Base):
    __tablename__ = "user_badges"
    
    id = Column(String, primary_key=True)
    user_id = Column(String, ForeignKey("users.id"))
    badge_id = Column(String, ForeignKey("badges.id"))
    earned_at = Column(DateTime, default=datetime.utcnow)
```

### 7.6 Flutter - UI

Adicionar seção no ProfilePage:
- Pontos totais
- Nível atual
- Progresso para próximo nível
- Lista de badges conquistados
- Ranking (opcional)

---

## 8. Notificações Push

### 8.1 Firebase Cloud Messaging

1. Configurar FCM no Firebase Console
2. Adicionar dependências no Flutter

**Arquivo:** `pubspec.yaml`

```yaml
dependencies:
  firebase_messaging: ^15.1.3
  flutter_local_notifications: ^18.0.1
```

### 8.2 Backend - Endpoint

**Arquivo:** `backend/app/api/routes/notifications.py` (novo)

- `POST /api/v1/notifications/register-token` - Registrar FCM token
- `POST /api/v1/notifications/send` - Enviar notificação (admin)

### 8.3 Flutter - Setup

**Arquivo:** `lib/core/services/notification_service.dart` (novo)

```dart
class NotificationService {
  static Future<void> initialize() async {
    // Request permissions
    // Configure FCM
    // Handle messages
  }
  
  static Future<String?> getToken() async {
    return await FirebaseMessaging.instance.getToken();
  }
  
  static void onMessage() {
    // Handle foreground messages
  }
  
  static void onBackgroundMessage() {
    // Handle background messages
  }
}
```

### 8.4 Tipos de Notificações

- Preço baixo detectado
- Novo produto na sua lista
- Lembrete de lista de compras
- Conquista desbloqueada

---

## 9. Testes Automatizados

### 9.1 Backend - Testes

**Estrutura:** `backend/tests/`

```
tests/
├── conftest.py          # Fixtures
├── test_auth.py
├── test_products.py
├── test_prices.py
├── test_supermarkets.py
└── test_shopping_lists.py
```

**Exemplo:** `backend/tests/test_auth.py`

```python
import pytest
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

def test_register_user():
    response = client.post(
        "/api/v1/auth/register",
        json={
            "email": "test@example.com",
            "name": "Test User",
            "city": "São Paulo"
        },
        headers={"Authorization": "Bearer fake_token"}
    )
    assert response.status_code == 201
    assert response.json()["email"] == "test@example.com"
```

### 9.2 Flutter - Testes

**Estrutura:** `test/`

```
test/
├── unit/
│   ├── repositories/
│   ├── usecases/
│   └── models/
├── widget/
│   └── pages/
└── integration/
```

**Exemplo:** `test/unit/repositories/auth_repository_test.dart`

```dart
void main() {
  group('AuthRepository', () {
    test('should return User when sign in is successful', () async {
      // Arrange
      // Act
      // Assert
    });
  });
}
```

---

## 📝 Notas de Implementação

### Ordem Recomendada

1. Shopping Lists (mais complexo, mas core)
2. Integração do Scanner (melhora UX imediata)
3. Histórico de Preços (visualização de dados)
4. Comparação de Preços (funcionalidade core)
5. Dark Mode (melhoria rápida)
6. Sign-In Social (facilita onboarding)
7. Gamificação (engajamento)
8. Notificações (engajamento)
9. Testes (qualidade)

### Padrões a Seguir

- Sempre usar Either<Failure, Success> para error handling
- Sempre converter Models para Entities no repository
- Sempre usar Riverpod para state management
- Sempre seguir Clean Architecture
- Sempre validar dados no backend
- Sempre tratar erros no frontend

### Convenções

- Nomes de arquivos: snake_case
- Nomes de classes: PascalCase
- Nomes de variáveis: camelCase
- Endpoints: kebab-case
- Database: snake_case

---

**Última atualização:** Fevereiro 2026  
**Versão:** 1.0
