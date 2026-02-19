# Scripts do projeto

## patch_api_client_g.dart

Depois de rodar `dart run build_runner build`, o arquivo `api_client.g.dart` pode conter código inválido gerado pelo Retrofit para retornos do tipo `Map<String, dynamic>` e `List<Map<String, dynamic>>`. Este script aplica os patches necessários.

### Uso

Na raiz do projeto:

```bash
dart run tool/patch_api_client_g.dart
```

### Quando rodar

Sempre que você rodar o build_runner e alterar o `api_client.dart`:

```bash
dart run build_runner build --delete-conflicting-outputs
dart run tool/patch_api_client_g.dart
```

No PowerShell (uma linha):

```powershell
dart run build_runner build --delete-conflicting-outputs; dart run tool/patch_api_client_g.dart
```

### O que o script corrige

1. **List&lt;Map&lt;String, dynamic&gt;&gt;** – troca `Map.fromJson`/`.toList()` por cast `(result.data as List<dynamic>).map((i) => i as Map<String, dynamic>).toList()`.
2. **Map&lt;String, dynamic&gt;** – troca `dynamic.fromJson` por `result.data ?? {}`.
3. **Response&lt;dynamic&gt;** (ex.: `getSupermarketActivity`) – troca `Response.fromJson` por `result as Response<dynamic>` e `fetch<dynamic>`.
