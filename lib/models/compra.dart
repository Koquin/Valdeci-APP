import 'item_compra.dart';

class Compra {
  List<ItemCompra> itens;
  double valorCompra;
  DateTime dataCompra;

  Compra({
    required this.itens,
    required this.valorCompra,
    required this.dataCompra,
  });

  Map<String, dynamic> toJson() {
    print('\n>>> [Compra.toJson] Convertendo compra para JSON...');
    print('>>> Quantidade de itens: ${itens.length}');
    print('>>> Valor total: R\$ ${valorCompra.toStringAsFixed(2)}');
    print('>>> Data: $dataCompra');
    print('>>> Data ISO8601: ${dataCompra.toIso8601String()}');

    final itensJson = itens.map((item) {
      print('  >>> Convertendo item: ${item.idProduto}');
      return item.toJson();
    }).toList();

    print('>>> Itens convertidos: ${itensJson.length}');

    final json = {
      'itens': itensJson,
      'valor_compra': valorCompra,
      'data_compra': dataCompra.toIso8601String(),
    };

    print('>>> JSON final gerado:');
    print(json);
    print('>>> [Compra.toJson] CONCLUÍDO\n');

    return json;
  }

  void adicionarItem(ItemCompra item) {
    print('>>> Compra.adicionarItem chamado');
    print(
      '>>> Item a adicionar: ID=${item.idProduto}, Nome=${item.nomeProduto}',
    );
    print('>>> Tamanho da lista ANTES: ${itens.length}');
    itens.add(item);
    print('>>> Tamanho da lista DEPOIS: ${itens.length}');
    recalcularValorTotal();
    print('>>> Valor total recalculado: $valorCompra');
  }

  void removerItem(int index) {
    if (index >= 0 && index < itens.length) {
      itens.removeAt(index);
      recalcularValorTotal();
    }
  }

  void atualizarQuantidade(
    int index,
    int novaQuantidade,
    double valorUnitario,
  ) {
    if (index >= 0 && index < itens.length && novaQuantidade > 0) {
      itens[index].quantidade = novaQuantidade;
      itens[index].valorTotal = novaQuantidade * valorUnitario;
      recalcularValorTotal();
    }
  }

  void recalcularValorTotal() {
    valorCompra = itens.fold(0, (sum, item) => sum + item.valorTotal);
  }
}
