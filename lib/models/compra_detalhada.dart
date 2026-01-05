class ItemCompraDetalhada {
  final String idProduto;
  final double quantidade;
  final double valorTotal;
  final String? nomeProduto;
  final String? descricaoProduto;
  final double? peso;

  ItemCompraDetalhada({
    required this.idProduto,
    required this.quantidade,
    required this.valorTotal,
    this.nomeProduto,
    this.descricaoProduto,
    this.peso,
  });

  factory ItemCompraDetalhada.fromJson(Map<String, dynamic> json) {
    print('  >>> [ItemCompraDetalhada.fromJson] Parseando item...');
    print('  >>> JSON do item: $json');

    // Extrai dados do objeto produto aninhado, se existir
    final produto = json['produto'] as Map<String, dynamic>?;
    print('  >>> Produto aninhado: $produto');

    final item = ItemCompraDetalhada(
      idProduto: json['id_produto']?.toString() ?? '',
      quantidade: (json['quantidade'] ?? 0).toDouble(),
      valorTotal: (json['valor_total'] ?? 0).toDouble(),
      nomeProduto:
          produto?['nome']?.toString() ?? json['nome_produto']?.toString(),
      descricaoProduto:
          produto?['descricao']?.toString() ??
          json['descricao_produto']?.toString(),
      peso: json['peso'] != null ? (json['peso'] as num).toDouble() : null,
    );

    print(
      '  >>> Item parseado: idProduto=${item.idProduto}, nome=${item.nomeProduto}, qtd=${item.quantidade}, peso=${item.peso}, valor=${item.valorTotal}',
    );
    return item;
  }
}

class CompraDetalhada {
  final String idCompra;
  final String? idCliente;
  final List<ItemCompraDetalhada> itens;
  final double valorCompra;
  final String dataCompra;
  final String createdAt;

  CompraDetalhada({
    required this.idCompra,
    this.idCliente,
    required this.itens,
    required this.valorCompra,
    required this.dataCompra,
    required this.createdAt,
  });

  factory CompraDetalhada.fromJson(Map<String, dynamic> json) {
    print('\n' + '=' * 80);
    print('>>> [CompraDetalhada.fromJson] Parseando JSON completo...');
    print('>>> JSON recebido: $json');
    print('>>> Chaves do JSON: ${json.keys}');
    print('=' * 80);

    final idCompra = json['id']?.toString() ?? '';
    final idCliente = json['id_cliente']?.toString();
    final valorCompra = (json['valor_compra'] ?? 0).toDouble();
    final dataCompra = json['data_compra'] ?? '';
    final createdAt = json['created_at'] ?? '';
    final itensJson = json['itens'] as List?;

    print('>>> Valores extraídos:');
    print('  - idCompra: $idCompra');
    print('  - idCliente: $idCliente');
    print('  - valorCompra: $valorCompra');
    print('  - dataCompra: $dataCompra');
    print('  - createdAt: $createdAt');
    print('  - Quantidade de itens no JSON: ${itensJson?.length ?? 0}');

    final itens =
        itensJson?.map((item) {
          print('\n>>> Processando item individual:');
          return ItemCompraDetalhada.fromJson(item);
        }).toList() ??
        [];

    final compra = CompraDetalhada(
      idCompra: idCompra,
      idCliente: idCliente,
      itens: itens,
      valorCompra: valorCompra,
      dataCompra: dataCompra,
      createdAt: createdAt,
    );

    print('\n>>> [CompraDetalhada.fromJson] Compra parseada com SUCESSO!');
    print('>>> Total de itens processados: ${compra.itens.length}');
    print('=' * 80 + '\n');

    return compra;
  }
}
