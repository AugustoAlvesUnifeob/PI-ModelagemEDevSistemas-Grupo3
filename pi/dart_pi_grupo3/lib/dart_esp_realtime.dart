class LeituraSensor {
  int leitura;
  int lote;
  String dataleitura;
  String horaleitura;

  //Criar o metodo construtor, atributos serão obrigatorios
  LeituraSensor({
    required this.leitura,
    required this.lote,
    required this.dataleitura,
    required this.horaleitura
  });

  //metádo para ler os dados do firebase
  factory LeituraSensor.fromJson(Map<String, dynamic> json){
    return LeituraSensor(
      leitura: (json['leitura'] as num).toInt(), 
      lote: (json['lote'] as num).toInt(), 
      dataleitura: json['dataleitura'] as String,
      horaleitura: json['horaleitura'] as String 
    );
  }

@override
  String toString(){
    return "Leitura: ${leitura} | Lote: ${lote} | Data: $dataleitura | Hora: $horaleitura";
  }

}