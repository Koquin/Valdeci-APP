import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'nova_compra_screen.dart';
import 'produtos_screen.dart';
import 'cadastrar_produto_screen.dart';
import 'clientes_list_screen.dart';
import '../models/produto.dart';
import '../utils/app_state.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  String _currentTitle = 'NOVA COMPRA';

  NovaCompraScreen? _novaCompraScreen;
  CadastrarProdutoScreen? _cadastrarProdutoScreen;
  List<Widget>? _screens;
  Function(Produto)? _adicionarProdutoCallback;

  // Controla a key do ClientesListScreen
  // Quando mudamos este valor, o Flutter destrói e recria o widget
  int _clientesKey = 0;

  // Keys para acessar os states das telas
  final GlobalKey<State<NovaCompraScreen>> _novaCompraKey = GlobalKey();
  final GlobalKey<State<CadastrarProdutoScreen>> _cadastrarProdutoKey =
      GlobalKey();

  @override
  void initState() {
    super.initState();
    _novaCompraScreen = NovaCompraScreen(
      key: _novaCompraKey,
      onTitleChange: _updateTitle,
      onNavigateToProdutos: _navegarParaProdutos,
      onRegisterCallback: (callback) {
        _adicionarProdutoCallback = callback;
      },
    );

    _cadastrarProdutoScreen = CadastrarProdutoScreen(
      key: _cadastrarProdutoKey,
      onTitleChange: _updateTitle,
    );

    // Lista de telas que serão mantidas sempre montadas
    _screens = [
      _novaCompraScreen!,
      ClientesListScreen(key: ValueKey(_clientesKey)),
      _cadastrarProdutoScreen!,
    ];

    // Registra a função de refresh no singleton
    // Agora qualquer tela pode chamar AppState.instance.refreshClientes()
    AppState.instance.registerRefreshClientes(_refreshClientesScreen);
  }

  void _updateTitle(String newTitle) {
    print('>>> _updateTitle chamado: "$_currentTitle" -> "$newTitle"');
    setState(() {
      _currentTitle = newTitle;
    });
    print('>>> setState do _updateTitle executado');
  }

  // Método que recria o ClientesListScreen mudando sua key
  void _refreshClientesScreen() {
    print('>>> _refreshClientesScreen chamado!');
    setState(() {
      // Incrementa a key, forçando o Flutter a recriar o widget
      _clientesKey++;
      // Atualiza a lista de telas com a nova key
      _screens = [
        _novaCompraScreen!,
        ClientesListScreen(key: ValueKey(_clientesKey)),
        _cadastrarProdutoScreen!,
      ];
    });
    print('>>> ClientesListScreen será recriado com key: $_clientesKey');
  }

  void _navegarParaProdutos() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.white,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFD9D9D9),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                centerTitle: true,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () {
                    try {
                      print('>>> Botão voltar pressionado na tela de PRODUTOS');
                      print('>>> Chamando Navigator.pop()...');
                      Navigator.of(context).pop();
                      print('>>> Navigator.pop() retornou');

                      // Agenda um callback para imprimir após o frame
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        print(
                          '>>> PostFrameCallback: após voltar da tela de PRODUTOS',
                        );
                      });
                    } catch (e, stackTrace) {
                      print('!!!!! ERRO ao voltar da tela de PRODUTOS !!!!!');
                      print('Erro: $e');
                      print('StackTrace: $stackTrace');
                      print('!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!');

                      // Tenta voltar mesmo assim
                      Navigator.of(context).pop();
                    }
                  },
                ),
                title: Text(
                  'PRODUTOS',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
          body: ProdutosScreen(
            onProdutoSelecionado: (produto) {
              try {
                print('>>> Produto selecionado: ${produto.nome}');
                // Adiciona o produto sem voltar da tela
                if (_adicionarProdutoCallback != null) {
                  print('>>> Callback encontrado, adicionando produto...');
                  _adicionarProdutoCallback!(produto);
                  print('>>> Produto adicionado via callback');
                } else {
                  print('>>> AVISO: Callback não está definido!');
                }
              } catch (e, stackTrace) {
                print('!!!!! ERRO ao adicionar produto selecionado !!!!!');
                print('Erro: $e');
                print('StackTrace: $stackTrace');
                print('!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!');

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Erro ao adicionar produto: $e'),
                    backgroundColor: Colors.red,
                    duration: const Duration(seconds: 5),
                  ),
                );
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _getCurrentScreen() {
    // IndexedStack mantém todas as telas montadas ao mesmo tempo
    return IndexedStack(index: _currentIndex, children: _screens ?? []);
  }

  @override
  Widget build(BuildContext context) {
    print('>>> BUILD da MainScreen INICIADO');
    print('>>> Título atual: $_currentTitle');
    print('>>> Índice atual: $_currentIndex');

    print('>>> Construindo Scaffold da MainScreen...');
    final scaffold = Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFD9D9D9),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            title: Text(
              _currentTitle,
              style: GoogleFonts.jetBrainsMono(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        ),
      ),
      body: _getCurrentScreen(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFD9D9D9),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavButton(0, Icons.shopping_bag),
                _buildNavButton(1, Icons.people),
                _buildNavButton(2, Icons.add_circle),
              ],
            ),
          ),
        ),
      ),
    );

    print('>>> BUILD da MainScreen FINALIZADO');
    return scaffold;
  }

  Widget _buildNavButton(int index, IconData icon) {
    final bool isSelected = _currentIndex == index;

    return InkWell(
      onTap: () {
        setState(() {
          _currentIndex = index;
          // Atualiza o título de acordo com a tela
          switch (index) {
            case 0:
              _currentTitle = 'NOVA COMPRA';
              break;
            case 1:
              _currentTitle = 'CLIENTES';
              // Recria a tela de clientes toda vez que a aba for selecionada
              _refreshClientesScreen();
              break;
            case 2:
              _currentTitle = 'CADASTRAR PRODUTO';
              break;
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1DE946) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Icon(
          icon,
          color: isSelected ? Colors.black : Colors.black54,
          size: 28,
        ),
      ),
    );
  }
}
