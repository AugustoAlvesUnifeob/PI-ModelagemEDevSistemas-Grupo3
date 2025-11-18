import 'dart:async';
import 'dart:io';

import 'package:dart_pi_grupo3/auth_service.dart';
import 'package:dart_pi_grupo3/firebase_service.dart';
import 'package:dart_pi_grupo3/dart_esp_realtime.dart';
import 'package:dart_pi_grupo3/database_config.dart';
import 'package:dart_pi_grupo3/database_connection.dart';
import 'package:dart_pi_grupo3/enviarbd.dart';

void main() async
{
  AuthService authService = AuthService();
  String? token = await authService.autenticarAnonimamente();

  final config = DatabaseConfig(
    host: 'localhost',
    port: 3306,
    user: 'root',
    password: 'senha',
    dbName: 'pibd',
    );

  final db = DatabaseConnection(config);

  bool conectado = await db.connect();
  
  if(conectado)
  {
    print("DB Conectado");
  }
  else
  {
    print('Não foi possível iniciar o sistema por erro de conexão');
  }

  if(token == null)
  {
    print('Não foi possivel autenticar');
    return;
  }

  stdout.write("Digite o número da maquina em que está operando: ");
  int maquina = int.parse(stdin.readLineSync()!);
  if(maquina == 1 || maquina == 2 || maquina == 3 || maquina == 4 || maquina == 5)
  {
    print("Selecionada Maquina de número $maquina");

    FirebaseService firebase = FirebaseService(token);

    print('iniciando leitura em tempo real do firebase... \n');
    
    final enviar = Enviar(db);

    Timer.periodic(Duration(seconds: 30), (timer) async {
      LeituraSensor? leitura = await firebase.lerDadosRaiz();
      if(leitura != null)
      {
        print(leitura);
        await enviar.enviarHora(leitura, maquina);
        await enviar.enviarDia(leitura, maquina);
      }
      else
      {
        print('Dados não encontrados ou invalidos');
      }

    });

  }
  else
  {
    print("Numero de máquina digitado incorreto ou inexistente");
  }
}