class Produto {
  final String idProduto;
  final String nome;
  final double valor;
  final bool precoPorPeso;
  final String? descricao;
  final String? codigoBarras;

  Produto({
    required this.idProduto,
    required this.nome,
    required this.valor,
    required this.precoPorPeso,
    this.descricao,
    this.codigoBarras,
  });

  factory Produto.fromJson(Map<String, dynamic> json) {
    print('>>> Produto.fromJson - JSON completo: $json');

    final produto = Produto(
      idProduto:
          json['id']?.toString() ??
          json['_id']?.toString() ??
          json['id_produto']?.toString() ??
          '',
      nome: json['nome'] ?? '',
      valor: (json['valor'] ?? 0).toDouble(),
      precoPorPeso: json['preco_por_peso'] ?? false,
      descricao: json['descricao'],
      codigoBarras: json['codigo_barras'],
    );

    print(
      '>>> Produto.fromJson: ID=${produto.idProduto}, Nome=${produto.nome}, Valor=${produto.valor}, CodigoBarras=${produto.codigoBarras}',
    );

    return produto;
  }

  Map<String, dynamic> toJson() {
    return {
      'id_produto': idProduto,
      'nome': nome,
      'valor': valor,
      'preco_por_peso': precoPorPeso,
      'descricao': descricao,
      'codigo_barras': codigoBarras,
    };
  }
}
