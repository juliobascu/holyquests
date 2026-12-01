import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Inicializa SQLite según plataforma (web usa WASM).
Future<void> initDatabaseFactory() async {
  if (kIsWeb) {
    // Sin SharedWorker: solo requiere web/sqlite3.wasm (mas simple para MVP).
    databaseFactory = databaseFactoryFfiWebNoWebWorker;
  }
}
