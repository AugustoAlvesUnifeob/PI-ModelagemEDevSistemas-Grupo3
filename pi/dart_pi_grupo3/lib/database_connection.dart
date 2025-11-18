import 'package:mysql1/mysql1.dart';
import 'package:dart_pi_grupo3/database_config.dart';

class DatabaseConnection {
  final DatabaseConfig config;
  MySqlConnection? _connection;

  DatabaseConnection(this.config);

  Future<bool> connect() async {
    try {
      _connection = await MySqlConnection.connect(ConnectionSettings(
        host: config.host,
        port: config.port,
        user: config.user,
        password: config.password,
        db: config.dbName,
      ));

      print("Conexão estabelecida com sucesso!");
      return true;
    } catch (e) {
      print("Falha na conexão!: $e");
      return false;
    }
  }

  Future<void> close() async {
    await _connection?.close();
    print("Conexão encerrada!");
  }

  MySqlConnection? get connection => _connection;
}
