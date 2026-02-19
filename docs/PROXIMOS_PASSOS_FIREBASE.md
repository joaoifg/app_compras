# Próximos passos – Firebase e app

Você já fez:
- App Android registrado no Firebase
- `google-services.json` em `android/app/`
- Plugin do Google Services no Gradle
- (Se já adicionou) SHA-1 no Firebase para Google Sign-In

---

## Passo 1: Gerar `firebase_options.dart` (FlutterFire) – opcional

O arquivo `lib/firebase_options.dart` já foi criado com os dados do seu projeto. Se quiser regenerar no futuro:

```powershell
# Na pasta do projeto (onde está o pubspec.yaml)
dart pub global activate flutterfire_cli

# No Windows, se "flutterfire" não for reconhecido, use:
dart pub global run flutterfire_cli:flutterfire configure
```

- Escolha o projeto **appcompras** (appcompras-62bc1).
- Opcional: adicione `C:\Users\<seu_usuario>\AppData\Local\Pub\Cache\bin` ao PATH para usar `flutterfire` direto.

---

## Passo 2: Ativar Firebase no `main.dart`

Depois que o `flutterfire configure` rodar, no código vamos:
- Importar Firebase e `firebase_options`.
- Descomentar `Firebase.initializeApp(...)` no `main.dart`.

(Isso será feito no próximo passo após você rodar o FlutterFire.)

---

## Passo 3: Conferir SHA-1 no Firebase

1. Firebase Console → Configurações do projeto (engrenagem) → **Seus apps**.
2. Abra o app **Android**.
3. Em **Impressões digitais do certificado SHA**, confira se está este SHA-1:
   ```text
   F9:05:F8:AB:E3:77:6C:ED:F5:A6:BD:5D:39:50:B4:2B:8F:C7:AA:5E
   ```
4. Se não estiver, adicione e salve.

---

## Passo 4: Rodar o app e testar

```powershell
flutter clean
flutter pub get
flutter run
```

- Teste **login com e-mail/senha** (Authentication no Firebase já deve estar ativo).
- Teste **login com Google** (só funciona se o SHA-1 estiver correto e o Google Sign-In ativado em Authentication → Sign-in method).

---

## Passo 5 (opcional): Analytics e AdMob

A tela que você viu (Analytics, “Vincular ao AdMob”, “Vincular ao Google Play”) é opcional:

- **Analytics**: começa a preencher quando o app estiver rodando com Firebase ativo e usuários usando o app.
- **AdMob**: só se quiser exibir anúncios.
- **Google Play**: só quando for publicar na Play Store.

Nada disso é obrigatório para o próximo passo; o foco agora é **FlutterFire + inicializar Firebase no app e testar login**.

---

## Resumo rápido

1. Rodar `flutterfire configure` e gerar `firebase_options.dart`.
2. Ativar Firebase no `main.dart` (descomentar `Firebase.initializeApp`).
3. Conferir SHA-1 no Firebase.
4. `flutter run` e testar login (e-mail e Google).

Quando terminar o **Passo 1** (`flutterfire configure`), avise e te digo exatamente o que alterar no `main.dart` (Passo 2).
