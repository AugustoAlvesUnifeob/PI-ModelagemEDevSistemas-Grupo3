import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:dart_pi_grupo3/dart_esp_realtime.dart';

class FirebaseService {
  final String baseUrl = "https://esp32-ta-2608augusto-default-rtdb.firebaseio.com";
  final String authToken;

  FirebaseService(this.authToken);

  Future<LeituraSensor?> lerDadosRaiz() async
  {
    final url = Uri.parse('$baseUrl/.json?auth=$authToken');
    final response = await http.get(url);

    if(response.statusCode == 200 && response.body != 'null')
    {
      try
      {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if(data.containsKey('leitura') && data.containsKey('lote') && data.containsKey('dataleitura') && data.containsKey('horaleitura'))
        {
          return LeituraSensor.fromJson(data);
        }
      }
      catch(e)
      {
        print("Erro ao interpretar os dados: $e");
      }
    }
    return null;
  }
}