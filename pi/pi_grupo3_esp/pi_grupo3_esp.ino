#include <WiFi.h>
#include <HTTPClient.h>
#include <LiquidCrystal.h>
#include <ArduinoJson.h>
#include <NTPClient.h>
#include <WiFiUdp.h>

// LCD
LiquidCrystal lcd(21, 22, 19, 18, 4, 23);

// Wi-Fi (preencha sua senha se necessário)
const char* ssid = "WIFI UNIFEOB";
const char* password = "";

// Pinos e variáveis do sensor/contador
const byte pinoFototransistor = 34;
int referencia = 600;
int contador = 0;
int lote = 0;
bool estadoAnterior = false;

// NTP
WiFiUDP ntpUDP;
NTPClient timeClient(ntpUDP, "pool.ntp.org", -10800, 60000);

// protótipos (opcional)
String getDataHoraCompleta();
void atualizaStatusPatch(int cont, int lot, String data, String hora);
void getDateAndTimeStrings(time_t epochTime, String &dateOut, String &timeOut);

void setup() {
  Serial.begin(115200);
  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid, password);

  int tentativas = 0;
  while (WiFi.status() != WL_CONNECTED && tentativas < 20) {
    delay(1000);
    Serial.print(".");
    tentativas++;
  }

  Serial.println();
  if (WiFi.status() == WL_CONNECTED) {
    Serial.println("Conectado!");
    Serial.print("IP: "); Serial.println(WiFi.localIP());
  } else {
    Serial.println("Falha ao conectar WiFi.");
  }

  lcd.begin(16,2);
  lcd.setCursor(0,0); lcd.print("Contador: 0");
  lcd.setCursor(0,1); lcd.print("Lote(s): 0");

  timeClient.begin();
}

void loop() {
  timeClient.update();

  // leitura do sensor
  int leituraSensor = analogRead(pinoFototransistor);

  if (leituraSensor > referencia) {
    if (!estadoAnterior) {
      contador++;
      estadoAnterior = true;

      // Atualiza display
      if (contador >= 50) {
        contador = 0;
        lote++;
        lcd.clear();
        lcd.setCursor(0,0); lcd.print("Contador: 0");
        lcd.setCursor(0,1); lcd.print("Lote(s): ");
        lcd.setCursor(9,1); lcd.print(lote);
      } else {
        lcd.setCursor(10,0); lcd.print("   ");
        lcd.setCursor(10,0); lcd.print(contador);
      }

      // Pega epoch uma vez e gera data e hora separadas,
      // data no formato YYYY-MM-DD e hora HH:MM:SS
      time_t epochTime = timeClient.getEpochTime();
      String dataFormatada, horaFormatada;
      getDateAndTimeStrings(epochTime, dataFormatada, horaFormatada);

      // Atualiza somente os campos dentro de /statusAtual (PATCH)
      atualizaStatusPatch(contador, lote, dataFormatada, horaFormatada);

      // Debounce / evitar múltiplos envios muito rápidos
      delay(200);
    }
  } else {
    estadoAnterior = false;
  }

  // pequena pausa para reduzir leituras muito frequentes
  delay(50);
}

// --- Função auxiliar: preenche dataOut="YYYY-MM-DD" e timeOut="HH:MM:SS"
void getDateAndTimeStrings(time_t epochTime, String &dateOut, String &timeOut) {
  struct tm *ptm = gmtime((time_t *)&epochTime);

  int dia = ptm->tm_mday;
  int mes = ptm->tm_mon + 1;
  int ano = ptm->tm_year + 1900;
  int hora = ptm->tm_hour;
  int min = ptm->tm_min;
  int seg = ptm->tm_sec;

  char bufDate[11]; // "YYYY-MM-DD" + '\0'
  char bufTime[9];  // "HH:MM:SS" + '\0'
  sprintf(bufDate, "%04d-%02d-%02d", ano, mes, dia);
  sprintf(bufTime, "%02d:%02d:%02d", hora, min, seg);

  dateOut = String(bufDate);
  timeOut = String(bufTime);
}

// Usa PATCH em /statusAtual.json para atualizar apenas os campos enviados
void atualizaStatusPatch(int cont, int lot, String data, String hora) {
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("WiFi desconectado! (status patch)");
    return;
  }

  HTTPClient http;
  StaticJsonDocument<256> jsonDoc;
  jsonDoc["dataleitura"] = data;     // YYYY-MM-DD
  jsonDoc["horaleitura"] = hora;     // HH:MM:SS
  jsonDoc["leitura"] = cont;
  jsonDoc["lote"] = lot;

  String jsonString;
  serializeJson(jsonDoc, jsonString);

  http.begin("https://esp32-ta-2608augusto-default-rtdb.firebaseio.com/.json");
  http.addHeader("Content-Type", "application/json");

  // sendRequest("PATCH", body) -> envia PATCH
  int httpResponseCode = http.sendRequest("PATCH", jsonString);

  if (httpResponseCode > 0) {
    Serial.print("Status (PATCH) atualizado! Código: ");
    Serial.println(httpResponseCode);
  } else {
    Serial.print("Erro status (PATCH): ");
    Serial.println(http.errorToString(httpResponseCode).c_str());
  }

  http.end();
}
