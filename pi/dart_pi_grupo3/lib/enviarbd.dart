import 'package:mysql1/mysql1.dart';
import 'package:dart_pi_grupo3/dart_esp_realtime.dart';
import 'package:dart_pi_grupo3/database_connection.dart';

class Enviar {
  final DatabaseConnection db;

  Enviar(this.db);

  Future<void> enviarDia(LeituraSensor leitura, int maquina) async {
    try {
      final conn = db.connection;

      if (conn != null) {
        // verifica se já existe um registro desse dia
        var result = await conn.query(
          'SELECT idLogDia FROM logdia WHERE DataLog = ? AND Sensor_idSensor = ?',
          [leitura.dataleitura, maquina],
        );

        if (result.isNotEmpty) {
          // atualiza registro existente
          await conn.query(
            'UPDATE logdia SET Leitura = ?, Lote = ?, HoraLog = ? WHERE DataLog = ? AND Sensor_idSensor = ?',
            [leitura.leitura, leitura.lote, leitura.horaleitura, leitura.dataleitura, maquina],
          );
          print("Log do dia atualizado com sucesso!");
        } else {
          // insere novo registro
          await conn.query(
            'INSERT INTO logdia (Leitura, Lote, DataLog, HoraLog, Sensor_idSensor) VALUES (?,?,?,?,?)',
            [leitura.leitura, leitura.lote, leitura.dataleitura, leitura.horaleitura, maquina],
          );
          print("Log do dia inserido com sucesso!");
        }
      } else {
        print("Conexão com o banco não está ativa!");
      }
    } catch (e) {
      print("Erro ao inserir/atualizar a leitura: $e");
    }
  }

  Future<void> enviarHora(LeituraSensor leitura, int maquina) async {
    try {
      final conn = db.connection;
      if (conn == null) return;

      // pega a última entrada (por data/hora ou id) para este sensor
      var last = await conn.query(
        'SELECT Leitura FROM logdia WHERE Sensor_idSensor = ? AND DataLog = ?',
        [maquina, leitura.dataleitura],
      );

      int totalAnterior = 0;
      if (last.isNotEmpty) {
        totalAnterior = (last.first['Leitura'] as num).toInt();

        int totalAtual = leitura.leitura; // valor que veio do ESP (acumulado)
        int delta = totalAtual - totalAnterior;
        if (delta < 0) delta = 0; // proteção (ex.: reset no dispositivo)

        // insere novo log com a diferença e salva também o total atual
        await conn.query(
          'INSERT INTO LogsPHR (Leitura, Lote, DataLog, HoraLog, Sensor_idSensor) VALUES (?,?,?,?,?)',
          [delta, leitura.lote, leitura.dataleitura, leitura.horaleitura, maquina],
        );
      }
      else
      {
        await conn.query(
          'INSERT INTO LogsPHR (Leitura, Lote, DataLog, HoraLog, Sensor_idSensor) VALUES (?,?,?,?,?)',
          [leitura.leitura, leitura.lote, leitura.dataleitura, leitura.horaleitura, maquina],
        );
      }
      print("Log da hora inserido com sucesso!");

    } catch (e) {
      print("Erro ao inserir/atualizar a leitura: $e");
    }
  }


}
