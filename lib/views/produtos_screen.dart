import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/produto_controller.dart';
import '../models/produto.dart';

class ProdutosScreen extends StatefulWidget {
  final Function(Produto) onProdutoSelecionado;

  const ProdutosScreen({super.key, required this.onProdutoSelecionado});

  @override
  State<ProdutosScreen> createState() => _ProdutosScreenState();
}

class _ProdutosScreenState extends State<ProdutosScreen> {
  final ProdutoController _controller = ProdutoController();
  final TextEditingController _searchController = TextEditingController();
  List<Produto> _produtos = [];
  bool _isLoading = true;
  String _errorMessage = '';
  bool _isSearchActive = false;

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
      setState(() {
        _isSearchActive = false;
      });
      _carregarProdutos();
    } else {
      setState(() {
        _isSearchActive = true;
      });
      _buscarProdutos(query);
    }
  }

  Future<void> _carregarProdutos() async {
    print('>>> Carregando todos os produtos...');
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final produtos = await _controller.buscarTodosProdutos();
      setState(() {
        _produtos = produtos;
        _isLoading = false;
      });

      print('=== PRODUTOS CARREGADOS ===');
      print('Total de produtos encontrados: ${produtos.length}');
      for (var i = 0; i < produtos.length; i++) {
        final p = produtos[i];
        print(
          '  [$i] ${p.nome} - R\$ ${p.valor.toStringAsFixed(2)}${p.precoPorPeso ? "/kg" : ""} (ID: ${p.idProduto})',
        );
      }
      print('===========================');
    } catch (e) {
      print('>>> ERRO ao carregar produtos: $e');
      setState(() {
        _errorMessage = 'Erro interno do servidor ao carregar produtos';
        _isLoading = false;
      });
    }
  }

  Future<void> _buscarProdutos(String query) async {
    print('>>> Buscando produtos com termo: "$query"');
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final produtos = await _controller.buscarProdutosPorNome(query);
      setState(() {
        _produtos = produtos;
        _isLoading = false;
      });

      print('=== BUSCA DE PRODUTOS ===');
      print('Termo buscado: "$query"');
      print('Total de produtos encontrados: ${produtos.length}');
      for (var i = 0; i < produtos.length; i++) {
        final p = produtos[i];
        print(
          '  [$i] ${p.nome} - R\$ ${p.valor.toStringAsFixed(2)}${p.precoPorPeso ? "/kg" : ""} (ID: ${p.idProduto})',
        );
      }
      print('=========================');
    } catch (e) {
      print('>>> ERRO ao buscar produtos: $e');
      setState(() {
        _errorMessage = 'Erro interno do servidor ao carregar produtos';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Barra de pesquisa
        Padding(
          padding: const EdgeInsets.all(16),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.85,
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
                prefixIcon: const Icon(Icons.search, color: Colors.black),
                hintText: 'Procurar produto',
                hintStyle: GoogleFonts.jetBrainsMono(color: Colors.grey),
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
                    final preco = produto.precoPorPeso
                        ? 'R\$ ${produto.valor.toStringAsFixed(2)}/kg'
                        : 'R\$ ${produto.valor.toStringAsFixed(2)}';

                    return InkWell(
                      onTap: () {
                        print(
                          '>>> PRODUTO SELECIONADO: ${produto.nome} (ID: ${produto.idProduto})',
                        );
                        widget.onProdutoSelecionado(produto);
                        // Não chama mais a navegação de volta
                        // Permite continuar adicionando produtos
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(
                            color: const Color(0xFF1DE946),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                produto.nome,
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Text(
                              preco,
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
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
    );
  }
}
