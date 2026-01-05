import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/produto_controller.dart';
import '../models/produto.dart';

class ListaProdutosScreen extends StatefulWidget {
  const ListaProdutosScreen({super.key});

  @override
  State<ListaProdutosScreen> createState() => _ListaProdutosScreenState();
}

class _ListaProdutosScreenState extends State<ListaProdutosScreen> {
  final ProdutoController _controller = ProdutoController();
  final TextEditingController _searchController = TextEditingController();
  List<Produto> _produtos = [];
  bool _isLoading = true;
  String _errorMessage = '';
  bool _isSearchActive = false;
  Produto? _produtoSelecionado;

  @override
  void initState() {
    super.initState();
    _carregarProdutos();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      if (mounted) {
        setState(() {
          _isSearchActive = false;
        });
      }
      _carregarProdutos();
    } else {
      if (mounted) {
        setState(() {
          _isSearchActive = true;
        });
      }
      _buscarProdutos(query);
    }
  }

  Future<void> _carregarProdutos() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });
    }

    try {
      final produtos = await _controller.buscarTodosProdutos();
      if (mounted) {
        setState(() {
          _produtos = produtos;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Erro interno do servidor ao carregar produtos';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _buscarProdutos(String query) async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });
    }

    try {
      final produtos = await _controller.buscarProdutosPorNome(query);
      if (mounted) {
        setState(() {
          _produtos = produtos;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Erro interno do servidor ao carregar produtos';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _excluirProduto() async {
    if (_produtoSelecionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione um produto para excluir'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Confirmar exclusão
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Confirmar exclusão',
          style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Tem certeza que deseja excluir o produto "${_produtoSelecionado!.nome}"?',
          style: GoogleFonts.jetBrainsMono(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancelar', style: GoogleFonts.jetBrainsMono()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(
              'Excluir',
              style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      try {
        await _controller.excluirProduto(_produtoSelecionado!.idProduto);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Produto excluído com sucesso!'),
              backgroundColor: Colors.green,
            ),
          );
          setState(() {
            _produtoSelecionado = null;
          });
        }
        _carregarProdutos();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erro ao excluir produto: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _editarProduto() async {
    if (_produtoSelecionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione um produto para editar'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final produto = _produtoSelecionado!;
    final nomeController = TextEditingController(text: produto.nome);
    final valorController = TextEditingController(
      text: produto.valor.toStringAsFixed(2),
    );
    final descricaoController = TextEditingController(
      text: produto.descricao ?? '',
    );
    final codigoBarrasController = TextEditingController(
      text: produto.codigoBarras ?? '',
    );
    String precoPor = produto.precoPorPeso ? 'peso' : 'unidade';

    final resultado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                'Editar Produto',
                style: GoogleFonts.jetBrainsMono(
                  fontWeight: FontWeight.bold,
                  fontSize: 32,
                  letterSpacing: 0.5,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nomeController,
                      decoration: InputDecoration(
                        labelText: 'Nome',
                        labelStyle: GoogleFonts.jetBrainsMono(),
                        border: const OutlineInputBorder(),
                      ),
                      style: GoogleFonts.jetBrainsMono(),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: valorController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Valor',
                        labelStyle: GoogleFonts.jetBrainsMono(),
                        border: const OutlineInputBorder(),
                        prefixText: 'R\$ ',
                      ),
                      style: GoogleFonts.jetBrainsMono(),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: precoPor,
                      decoration: InputDecoration(
                        labelText: 'Preço por',
                        labelStyle: GoogleFonts.jetBrainsMono(),
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'unidade',
                          child: Text(
                            'Unidade',
                            style: GoogleFonts.jetBrainsMono(),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'peso',
                          child: Text(
                            'Peso (kg)',
                            style: GoogleFonts.jetBrainsMono(),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            precoPor = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descricaoController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: 'Descrição (opcional)',
                        labelStyle: GoogleFonts.jetBrainsMono(),
                        border: const OutlineInputBorder(),
                      ),
                      style: GoogleFonts.jetBrainsMono(),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: codigoBarrasController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Código de Barras (opcional)',
                        labelStyle: GoogleFonts.jetBrainsMono(),
                        border: const OutlineInputBorder(),
                      ),
                      style: GoogleFonts.jetBrainsMono(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text('Cancelar', style: GoogleFonts.jetBrainsMono()),
                ),
                TextButton(
                  onPressed: () async {
                    final nome = nomeController.text.trim();
                    final valorText = valorController.text.trim();

                    if (nome.isEmpty || valorText.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Preencha todos os campos obrigatórios',
                          ),
                          backgroundColor: Colors.orange,
                        ),
                      );
                      return;
                    }

                    final valor = double.tryParse(
                      valorText.replaceAll(',', '.'),
                    );
                    if (valor == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Valor inválido'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    try {
                      await _controller.atualizarProduto(produto.idProduto, {
                        'nome': nome,
                        'valor': valor,
                        'preco_por_peso': precoPor == 'peso',
                        'descricao': descricaoController.text.trim().isEmpty
                            ? null
                            : descricaoController.text.trim(),
                        'codigo_barras':
                            codigoBarrasController.text.trim().isEmpty
                            ? null
                            : codigoBarrasController.text.trim(),
                      });
                      Navigator.pop(dialogContext, true);
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Erro ao atualizar: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFF1DE946),
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    'Salvar',
                    style: GoogleFonts.jetBrainsMono(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (resultado == true) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Produto atualizado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
        setState(() {
          _produtoSelecionado = null;
        });
      }
      _carregarProdutos();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'PRODUTOS',
          style: GoogleFonts.jetBrainsMono(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: const Color(0xFFD9D9D9),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Barra de pesquisa com botões
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Colors.black,
                        ),
                        hintText: 'Procurar produto',
                        hintStyle: GoogleFonts.jetBrainsMono(
                          color: Colors.grey,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 15,
                        ),
                      ),
                      style: GoogleFonts.jetBrainsMono(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Botão Editar
                IconButton(
                  onPressed: _editarProduto,
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.all(12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(
                        color: _produtoSelecionado != null
                            ? Colors.blue
                            : Colors.grey,
                        width: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Botão Excluir
                IconButton(
                  onPressed: _excluirProduto,
                  icon: const Icon(Icons.delete, color: Colors.red),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.all(12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(
                        color: _produtoSelecionado != null
                            ? Colors.red
                            : Colors.grey,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Linha divisória
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFAFA9A9),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
          // Lista de produtos
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage.isNotEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _errorMessage,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 16,
                              color: Colors.red,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _carregarProdutos,
                            child: const Text('Tentar novamente'),
                          ),
                        ],
                      ),
                    ),
                  )
                : _produtos.isEmpty
                ? Center(
                    child: Text(
                      _isSearchActive
                          ? 'Não foi encontrado nenhum produto com o termo "${_searchController.text}"'
                          : 'Não foi encontrado nenhum produto',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _produtos.length,
                    itemBuilder: (context, index) {
                      final produto = _produtos[index];
                      final isSelecionado =
                          _produtoSelecionado?.idProduto == produto.idProduto;
                      final preco = produto.precoPorPeso
                          ? 'R\$ ${produto.valor.toStringAsFixed(2)}/kg'
                          : 'R\$ ${produto.valor.toStringAsFixed(2)}';

                      return InkWell(
                        onTap: () {
                          setState(() {
                            if (isSelecionado) {
                              _produtoSelecionado = null;
                            } else {
                              _produtoSelecionado = produto;
                            }
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                              color: isSelecionado
                                  ? Colors.blue
                                  : const Color(0xFFD9D9D9),
                              width: isSelecionado ? 3 : 1,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: isSelecionado
                                ? [
                                    BoxShadow(
                                      color: Colors.blue.withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Nome e preço
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      produto.nome,
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    preco,
                                    style: GoogleFonts.jetBrainsMono(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF1DE946),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              // Descrição
                              if (produto.descricao != null &&
                                  produto.descricao!.isNotEmpty)
                                Text(
                                  produto.descricao!,
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 13,
                                    color: Colors.grey[700],
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              if (produto.descricao != null &&
                                  produto.descricao!.isNotEmpty)
                                const SizedBox(height: 8),
                              // Código de barras
                              if (produto.codigoBarras != null &&
                                  produto.codigoBarras!.isNotEmpty)
                                Text(
                                  'Código de Barras: ${produto.codigoBarras}',
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              if (produto.codigoBarras != null &&
                                  produto.codigoBarras!.isNotEmpty)
                                const SizedBox(height: 4),
                              Text(
                                'Tipo: ${produto.precoPorPeso ? "Por peso (kg)" : "Por unidade"}',
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
