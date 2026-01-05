import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/compra.dart';
import '../models/item_compra.dart';
import '../models/produto.dart';
import '../models/cliente.dart';
import '../controllers/produto_controller.dart';
import '../utils/app_state.dart';
import 'clientes_screen.dart';
import 'assinatura_screen.dart';

class NovaCompraScreen extends StatefulWidget {
  final Function(String) onTitleChange;
  final VoidCallback onNavigateToProdutos;
  final Function(Function(Produto)) onRegisterCallback;

  const NovaCompraScreen({
    super.key,
    required this.onTitleChange,
    required this.onNavigateToProdutos,
    required this.onRegisterCallback,
  });

  @override
  State<NovaCompraScreen> createState() => _NovaCompraScreenState();
}

class _NovaCompraScreenState extends State<NovaCompraScreen>
    with AutomaticKeepAliveClientMixin {
  late Compra _compra;
  Map<String, Produto> _produtosCache = {};
  final ProdutoController _produtoController = ProdutoController();
  final TextEditingController _scannerController = TextEditingController();
  final FocusNode _scannerFocusNode = FocusNode();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _compra = Compra(itens: [], valorCompra: 0.0, dataCompra: DateTime.now());

    print('=== NOVA COMPRA INICIADA ===');
    print('Tela carregada, carrinho vazio');
    print('============================');

    // Registra o callback para adicionar produto
    widget.onRegisterCallback(_adicionarProduto);

    // Atualiza o título após o build estar completo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onTitleChange('NOVA COMPRA');
    });
  }

  @override
  void dispose() {
    // Limpa o callback para evitar memory leak
    widget.onRegisterCallback((_) {
      // Callback vazio - não faz nada se chamado após dispose
    });
    _scannerController.dispose();
    _scannerFocusNode.dispose();
    super.dispose();
  }

  void adicionarProdutoExterno(Produto produto) {
    print('>>> adicionarProdutoExterno chamado com produto: ${produto.nome}');
    _adicionarProduto(produto);
  }

  Future<void> _buscarProdutoPorCodigo(String codigo) async {
    print('>>> Buscando produto com código: $codigo');

    try {
      final produto = await _produtoController.buscarProdutoPorCodigo(codigo);

      if (produto == null) {
        // Produto não encontrado
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Produto não encontrado no banco de dados'),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      } else {
        // Produto encontrado, adicionar ao carrinho
        print('>>> Produto encontrado: ${produto.nome}');
        _adicionarProduto(produto);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${produto.nome} adicionado!'),
              backgroundColor: const Color(0xFF1DE946),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      print('>>> Erro ao buscar produto: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro interno do servidor'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _adicionarProduto(Produto produto) {
    try {
      print('>>> _adicionarProduto chamado');
      print('>>> Produto recebido: ${produto.nome} (ID: ${produto.idProduto})');
      print('>>> mounted: $mounted');

      // Verifica se o widget ainda está montado antes de chamar setState
      if (!mounted) {
        print('>>> WIDGET NÃO ESTÁ MOUNTED! Abortando...');
        return;
      }

      // Se o produto é vendido por peso, mostra dialog
      if (produto.precoPorPeso) {
        _mostrarDialogPeso(produto);
        return;
      }

      print(
        '>>> ANTES DO setState - Total de itens no carrinho: ${_compra.itens.length}',
      );
      for (var i = 0; i < _compra.itens.length; i++) {
        final item = _compra.itens[i];
        print(
          '    [$i] ID: ${item.idProduto} | ${item.nomeProduto} | Qtd: ${item.quantidade}',
        );
      }

      setState(() {
        // Verifica se o produto já existe
        int index = _compra.itens.indexWhere(
          (item) => item.idProduto == produto.idProduto,
        );

        print('>>> Index encontrado: $index');

        if (index >= 0) {
          // Incrementa quantidade
          print('>>> Incrementando quantidade do produto existente');
          _compra.atualizarQuantidade(
            index,
            _compra.itens[index].quantidade + 1,
            produto.valor,
          );
        } else {
          // Adiciona novo item
          print('>>> Adicionando novo item ao carrinho');
          final novoItem = ItemCompra(
            idProduto: produto.idProduto,
            quantidade: 1,
            valorTotal: produto.valor,
            nomeProduto: produto.nome,
          );
          print(
            '>>> ItemCompra criado - ID: ${novoItem.idProduto}, Nome: ${novoItem.nomeProduto}',
          );
          _compra.adicionarItem(novoItem);
          _produtosCache[produto.idProduto] = produto;
          print('>>> Item adicionado à compra');
        }
      });

      print(
        '>>> DEPOIS DO setState - Total de itens no carrinho: ${_compra.itens.length}',
      );

      // Print dos itens do carrinho
      print('=== CARRINHO ATUALIZADO ===');
      print('Objeto _compra:');
      print('  - Objeto: ${_compra}');
      print('  - Lista itens: ${_compra.itens.hashCode}');
      print('  - Tamanho da lista: ${_compra.itens.length}');
      print(
        '  - Valor total da compra: R\$ ${_compra.valorCompra.toStringAsFixed(2)}',
      );
      print('  - Data da compra: ${_compra.dataCompra}');
      print('Total de itens: ${_compra.itens.length}');
      print('Estrutura completa do carrinho:');
      for (var i = 0; i < _compra.itens.length; i++) {
        final item = _compra.itens[i];
        print(
          '  [$i] ID: ${item.idProduto} | ${item.nomeProduto} - Qtd: ${item.quantidade} - R\$ ${item.valorTotal.toStringAsFixed(2)}',
        );
      }
      print('Produtos em cache: ${_produtosCache.length}');
      _produtosCache.forEach((key, value) {
        print('  Cache[$key]: ${value.nome}');
      });
      print('===========================');
    } catch (e, stackTrace) {
      print('!!!!! ERRO NO _adicionarProduto !!!!!');
      print('Erro: $e');
      print('StackTrace: $stackTrace');
      print('!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!');

      // Exibe um snackbar para o usuário
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao adicionar produto: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> _mostrarDialogPeso(Produto produto) async {
    final TextEditingController pesoController = TextEditingController();

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(
            'Peso comprado',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'O valor por kg desse produto é R\$ ${produto.valor.toStringAsFixed(2)}, quantos KG o cliente comprou?',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: pesoController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Peso (kg)',
                  hintText: 'Ex: 1.5',
                  border: OutlineInputBorder(),
                  suffixText: 'kg',
                ),
                autofocus: true,
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFD9D9D9),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: Text(
                'Cancelar',
                style: GoogleFonts.jetBrainsMono(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                final pesoText = pesoController.text.trim();
                if (pesoText.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Por favor, informe o peso'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  return;
                }

                final peso = double.tryParse(pesoText);
                if (peso == null || peso <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Peso inválido'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                Navigator.of(dialogContext).pop();

                // Adiciona o produto por peso ao carrinho
                setState(() {
                  final valorTotal = peso * produto.valor;
                  final novoItem = ItemCompra(
                    idProduto: produto.idProduto,
                    quantidade: 1, // Quantidade sempre 1 para produtos por peso
                    valorTotal: valorTotal,
                    nomeProduto: produto.nome,
                    peso: peso,
                  );
                  _compra.adicionarItem(novoItem);
                  _produtosCache[produto.idProduto] = produto;
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${produto.nome} adicionado!'),
                    backgroundColor: const Color(0xFF1DE946),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFF1DE946),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: Text(
                'Adicionar',
                style: GoogleFonts.jetBrainsMono(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _navegarParaProdutos() {
    widget.onNavigateToProdutos();
  }

  Future<void> _mostrarDialogConfirmacao() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Confirmar compra',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          content: const Text(
            'Tem certeza que deseja confirmar a compra?',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFD9D9D9),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Voltar',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: Colors.red,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _confirmarCompra();
              },
              style: TextButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Confirmar',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmarCompra() async {
    try {
      print('\n' + '=' * 80);
      print('>>> [NovaCompraScreen._confirmarCompra] INICIADO');
      print('>>> Estado da compra ANTES de confirmar:');
      print('  - Quantidade de itens: ${_compra.itens.length}');
      print('  - Valor total: R\$ ${_compra.valorCompra.toStringAsFixed(2)}');
      print('  - Data: ${_compra.dataCompra}');
      print('=' * 80);

      print('\n>>> Listando TODOS os itens da compra:');
      for (int i = 0; i < _compra.itens.length; i++) {
        final item = _compra.itens[i];
        print('  Item $i:');
        print('    * ID Produto: ${item.idProduto}');
        print('    * Nome: ${item.nomeProduto ?? "N/A"}');
        print('    * Quantidade: ${item.quantidade}');
        print('    * Peso: ${item.peso ?? "N/A"} kg');
        print('    * Valor Total: R\$ ${item.valorTotal.toStringAsFixed(2)}');
      }

      final compraJson = _compra.toJson();
      print('\n>>> JSON gerado para enviar à API:');
      print(compraJson);
      print('>>> JSON stringificado:');
      print(json.encode(compraJson));
      print('=' * 80);

      print('\n>>> Chamando ProdutoController.confirmarCompra()...');
      await _produtoController.confirmarCompra(compraJson);
      print('>>> ProdutoController.confirmarCompra() retornou com SUCESSO!');

      if (mounted) {
        print('>>> Widget montado, exibindo SnackBar de sucesso');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Compra confirmada com sucesso!'),
            backgroundColor: Color(0xFF1DE946),
            duration: Duration(seconds: 3),
          ),
        );

        print('>>> Limpando carrinho...');
        // Limpar o carrinho
        setState(() {
          _compra = Compra(
            itens: [],
            valorCompra: 0.0,
            dataCompra: DateTime.now(),
          );
          _produtosCache.clear();
        });
        print('>>> Carrinho limpo: ${_compra.itens.length} itens');
      } else {
        print('>>> Widget NÃO montado, ignorando UI');
      }

      print('>>> [NovaCompraScreen._confirmarCompra] FINALIZADO COM SUCESSO');
      print('=' * 80 + '\n');
    } catch (e) {
      print('\n' + '!' * 80);
      print('>>> [NovaCompraScreen._confirmarCompra] ERRO CAPTURADO:');
      print('>>> Tipo do erro: ${e.runtimeType}');
      print('>>> Mensagem: $e');
      print('>>> Stack trace:');
      print(StackTrace.current);
      print('!' * 80 + '\n');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erro interno do servidor'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _incrementarQuantidade(int index) {
    if (!mounted) return;

    final item = _compra.itens[index];
    final produto = _produtosCache[item.idProduto];
    if (produto != null) {
      setState(() {
        _compra.atualizarQuantidade(index, item.quantidade + 1, produto.valor);
      });
    }
  }

  void _decrementarQuantidade(int index) {
    if (!mounted) return;

    final item = _compra.itens[index];
    if (item.quantidade > 1) {
      final produto = _produtosCache[item.idProduto];
      if (produto != null) {
        setState(() {
          _compra.atualizarQuantidade(
            index,
            item.quantidade - 1,
            produto.valor,
          );
        });
      }
    } else {
      setState(() {
        _compra.removerItem(index);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    print('>>> BUILD da NovaCompraScreen INICIADO');
    super.build(
      context,
    ); // IMPORTANTE: necessário para AutomaticKeepAliveClientMixin

    print('>>> BUILD da NovaCompraScreen após super.build');

    print('>>> Verificando compraVazia...');
    bool compraVazia = _compra.itens.isEmpty;
    print('>>> compraVazia: $compraVazia');

    print('>>> Imprimindo dados da compra...');
    print('>>> Objeto _compra no build:');
    print('    - Objeto: ${_compra.toJson()}');
    print('    - Lista itens: ${_compra.itens.hashCode}');
    print('    - Tamanho: ${_compra.itens.length}');
    print('>>> Total de itens no build: ${_compra.itens.length}');
    for (var i = 0; i < _compra.itens.length; i++) {
      final item = _compra.itens[i];
      print('    [$i] ${item.nomeProduto} - Qtd: ${item.quantidade}');
    }

    print('>>> Construindo widget Stack...');
    return Stack(
      children: [
        // TextField invisível para capturar entrada do scanner
        Positioned(
          left: -1000,
          child: SizedBox(
            width: 1,
            height: 1,
            child: TextField(
              controller: _scannerController,
              focusNode: _scannerFocusNode,
              autofocus: true,
              onSubmitted: (value) {
                if (value.isNotEmpty) {
                  print('>>> Scanner detectou código: $value');
                  _buscarProdutoPorCodigo(value);
                  _scannerController.clear();
                  // Retorna o foco para continuar escutando
                  Future.delayed(const Duration(milliseconds: 100), () {
                    if (mounted) {
                      _scannerFocusNode.requestFocus();
                    }
                  });
                }
              },
            ),
          ),
        ),
        if (compraVazia)
          Center(
            child: ElevatedButton(
              onPressed: _navegarParaProdutos,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD9D9D9),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: Colors.black, width: 2),
                ),
                elevation: 4,
              ),
              child: Text(
                'Adicionar Produto',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          )
        else
          Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _compra.itens.length,
                  itemBuilder: (context, index) {
                    final item = _compra.itens[index];
                    String nomeExibido = item.nomeProduto ?? '';
                    if (nomeExibido.length > 20) {
                      nomeExibido = '${nomeExibido.substring(0, 20)}...';
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Nome do produto
                          Expanded(
                            flex: 2,
                            child: Text(
                              nomeExibido,
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          // Peso ou controles de quantidade
                          if (item.peso != null)
                            // Produto por peso - mostra só o peso
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFF4CAF50),
                                ),
                              ),
                              child: Text(
                                '${item.peso!.toStringAsFixed(3)} kg',
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF2E7D32),
                                ),
                              ),
                            )
                          else
                            // Produto normal - controles de quantidade
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove, size: 18),
                                    onPressed: () =>
                                        _decrementarQuantidade(index),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 32,
                                      minHeight: 32,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    child: Text(
                                      '${item.quantidade}',
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add, size: 18),
                                    onPressed: () =>
                                        _incrementarQuantidade(index),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 32,
                                      minHeight: 32,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(width: 12),
                          // Valor total
                          Text(
                            'R\$ ${item.valorTotal.toStringAsFixed(2)}',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              // Botões NORMAL e FIADO
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _compra.itens.isEmpty
                            ? null
                            : _mostrarDialogConfirmacao,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1DE946),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'NORMAL',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _compra.itens.isEmpty
                            ? null
                            : () {
                                // Salva a compra no AppState antes de navegar
                                AppState.instance.setCompraAtual(_compra);

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ClientesScreen(
                                      onClienteSelecionado: (cliente) {
                                        print(
                                          'Cliente selecionado: ${cliente.nome}',
                                        );

                                        // Recupera a compra do AppState
                                        final compraAtual = AppState.instance
                                            .getCompraAtual();

                                        if (compraAtual == null) {
                                          print(
                                            '>>> ERRO: Compra não encontrada no AppState!',
                                          );
                                          return;
                                        }

                                        // Navegar para tela de assinatura
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                AssinaturaScreen(
                                                  cliente: cliente,
                                                  compra: compraAtual,
                                                ),
                                          ),
                                        ).then((_) {
                                          // Após confirmar, limpar carrinho e compra do AppState
                                          if (mounted) {
                                            setState(() {
                                              _compra = Compra(
                                                itens: [],
                                                valorCompra: 0.0,
                                                dataCompra: DateTime.now(),
                                              );
                                              _produtosCache.clear();
                                            });
                                            AppState.instance
                                                .limparCompraAtual();
                                          }
                                        });
                                      },
                                    ),
                                  ),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE9791D),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'FIADO',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        // Botão flutuante quando há produtos
        if (!compraVazia)
          Positioned(
            right: 16,
            bottom: 100,
            child: FloatingActionButton(
              heroTag: 'nova_compra_fab',
              onPressed: _navegarParaProdutos,
              backgroundColor: const Color(0xFFD9D9D9),
              child: const Icon(Icons.add_shopping_cart, color: Colors.black),
            ),
          ),
      ],
    );
    print('>>> BUILD da NovaCompraScreen FINALIZADO');
  }
}
