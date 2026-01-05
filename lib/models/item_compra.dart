class ItemCompra {
  final String idProduto;
  int quantidade;
  double valorTotal;
  String? nomeProduto;
  double? peso; // Em kg, para produtos vendidos por peso

  ItemCompra({
    required this.idProduto,
    required this.quantidade,
    required this.valorTotal,
    this.nomeProduto,
    this.peso,
  });

  Map<String, dynamic> toJson() {
    print(
      '    >>> [ItemCompra.toJson] ID: $idProduto, Qtd: $quantidade, Valor: R\$ ${valorTotal.toStringAsFixed(2)}, Peso: ${peso ?? "N/A"}',
    );

    final json = <String, dynamic>{
      'id_produto': idProduto,
      'quantidade': quantidade,
      'valor_total': valorTotal,
    };
    if (peso != null) {
      json['peso'] = peso;
      print('    >>> Peso adicionado ao JSON: $peso kg');
    }

    print('    >>> JSON do item: $json');
    return json;
  }
}
