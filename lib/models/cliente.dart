class Cliente {
  final String idCliente;
  final String nome;
  final String cpf;
  final double divida;

  Cliente({
    required this.idCliente,
    required this.nome,
    required this.cpf,
    required this.divida,
  });

  factory Cliente.fromJson(Map<String, dynamic> json) {
    return Cliente(
      idCliente: json['id']?.toString() ?? '',
      nome: json['nome'] ?? '',
      cpf: json['cpf'] ?? '',
      divida: (json['divida_total'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_cliente': idCliente,
      'nome': nome,
      'cpf': cpf,
      'divida': divida,
    };
  }
}
