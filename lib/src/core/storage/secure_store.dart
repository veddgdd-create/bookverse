import 'local_store.dart';

class SecureStore {
  SecureStore(this._store);

  final LocalStore _store;

  Future<void> write({required String key, required String value}) {
    return _store.setSetting('secure:$key', value);
  }

  String? read(String key) => _store.setting<String?>('secure:$key', null);

  Future<void> delete({required String key}) {
    return _store.settingsBox.delete('secure:$key');
  }
}
