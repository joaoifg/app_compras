// ignore_for_file: avoid_print
//
// Script que corrige o api_client.g.dart após o build_runner.
// O Retrofit gera código inválido para Map e List<Map>; este script aplica os patches.
//
// Uso (a partir da raiz do projeto):
//   dart run tool/patch_api_client_g.dart
//
// Após o build_runner:
//   dart run build_runner build --delete-conflicting-outputs
//   dart run tool/patch_api_client_g.dart
//
// Ou em uma linha (PowerShell):
//   dart run build_runner build --delete-conflicting-outputs; dart run tool/patch_api_client_g.dart

import 'dart:io';

void main() {
  final path = 'lib/data/datasources/remote/api_client.g.dart';
  final file = File(path);
  if (!file.existsSync()) {
    print('Arquivo não encontrado: $path');
    print('Execute a partir da raiz do projeto (onde está o pubspec.yaml).');
    exit(1);
  }

  String content = file.readAsStringSync();
  final before = content;

  // 1) List<Map<String, dynamic>>: corrige .map com Map.fromJson
  content = content.replaceAll(
    _listMapFromJsonBroken,
    _listMapFromJsonFixed,
  );

  // 2) Map<String, dynamic>: corrige .map com dynamic.fromJson
  content = content.replaceAll(
    _mapFromJsonBroken,
    _mapFromJsonFixed,
  );

  // 3) Response<dynamic> (getSupermarketActivity): fetch + fromJson
  content = content.replaceAll(
    _responseFromJsonBroken1,
    _responseFromJsonFixed1,
  );
  content = content.replaceAll(
    _responseFromJsonBroken2,
    _responseFromJsonFixed2,
  );

  if (content == before) {
    print('api_client.g.dart já está corrigido ou não precisa de patches.');
    exit(0);
  }

  file.writeAsStringSync(content);
  print('Patches aplicados em $path');
}

const _listMapFromJsonBroken = r'''      _value = _result.data!
          .map((dynamic i) =>
              Map<String, dynamic>.fromJson(i as Map<String, dynamic>))
          .toList();''';

const _listMapFromJsonFixed = r'''      _value = (_result.data as List<dynamic>)
          .map((dynamic i) => i as Map<String, dynamic>)
          .toList();''';

const _mapFromJsonBroken = r'''      _value = _result.data!.map((k, dynamic v) =>
          MapEntry(k, dynamic.fromJson(v as Map<String, dynamic>)));''';

const _mapFromJsonFixed = r'''      _value = _result.data ?? <String, dynamic>{};''';

const _responseFromJsonBroken1 = r'''    final _result = await _dio.fetch<Map<String, dynamic>>(_options);
    late Response<dynamic> _value;
    try {
      _value = Response<dynamic>.fromJson(_result.data!);''';

const _responseFromJsonFixed1 = r'''    final _result = await _dio.fetch<dynamic>(_options);
    late Response<dynamic> _value;
    try {
      _value = _result as Response<dynamic>;''';

const _responseFromJsonBroken2 = r'''      _value = Response<dynamic>.fromJson(_result.data!);''';

const _responseFromJsonFixed2 = r'''      _value = _result as Response<dynamic>;''';
