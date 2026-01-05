import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/cliente.dart';
import '../controllers/cliente_controller.dart';
import 'dividas_cliente_screen.dart';

class ClientesListScreen extends StatefulWidget {
  const ClientesListScreen({Key? key}) : super(key: key);

  @override
  State<ClientesListScreen> createState() => _ClientesListScreenState();
}

class _ClientesListScreenState extends State<ClientesListScreen> {
  int _lastReload = 0;
  @override
  void didUpdateWidget(covariant ClientesListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Garante que sempre que o widget for atualizado (ex: volta para aba), recarrega clientes
    // Usa um contador para evitar recarregamento em excesso
    _lastReload++;
    _carregarTodosClientes();
  }

  final ClienteController _clienteController = ClienteController();
  List<Cliente> _clientes = [];
  bool _carregando = true;
  // String _termoBusca = '';

  @override
  void initState() {
    super.initState();
    print('>>> [ClientesListScreen] initState');
    _carregarTodosClientes();
  }

  void recarregarClientes() {
    _carregarTodosClientes();
  }

  void refreshAndClear() {
    setState(() {
      _clientes.clear();
      _carregando = true;
    });
    _carregarTodosClientes();
  }

  Future<void> _carregarTodosClientes() async {
    print('>>> [ClientesListScreen] _carregarTodosClientes() iniciado');
    setState(() {
      _carregando = true;
    });

    try {
      final clientes = await _clienteController.buscarTodosClientes();
      print('>>> [ClientesListScreen] Clientes recebidos: ${clientes.length}');
      if (mounted) {
        setState(() {
          _clientes = clientes;
          _carregando = false;
        });
        print(
          '>>> [ClientesListScreen] Estado atualizado com ${clientes.length} clientes',
        );
      }
    } catch (e) {
      print('>>> [ClientesListScreen] ERRO ao carregar clientes: $e');
      if (mounted) {
        setState(() {
          _carregando = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erro ao carregar clientes'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _buscarClientes(String query) async {
    print('>>> [ClientesListScreen] _buscarClientes("$query") iniciado');
    if (query.isEmpty) {
      _carregarTodosClientes();
      return;
    }

    setState(() {
      _carregando = true;
    });

    try {
      final clientes = await _clienteController.buscarClientesPorNome(query);
      print('>>> [ClientesListScreen] Clientes recebidos: ${clientes.length}');
      if (mounted) {
        setState(() {
          _clientes = clientes;
          _carregando = false;
        });
        print(
          '>>> [ClientesListScreen] Estado atualizado com ${clientes.length} clientes',
        );
      }
    } catch (e) {
      print('>>> [ClientesListScreen] ERRO ao buscar clientes: $e');
      if (mounted) {
        setState(() {
          _carregando = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erro ao buscar clientes'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Campo de busca
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (value) {
                setState(() {});
                _buscarClientes(value);
              },
              decoration: InputDecoration(
                hintText: 'Buscar cliente por nome...',
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: Colors.black),
                filled: true,
                fillColor: const Color(0xFFD9D9D9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Header da lista
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFD9D9D9),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    'NOME',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'CPF',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'DÍVIDA',
                    textAlign: TextAlign.right,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Lista de clientes
          Expanded(
            child: _carregando
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.black),
                  )
                : _clientes.isEmpty
                ? Center(
                    child: Text(
                      'Nenhum cliente encontrado',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: _clientes.length,
                    itemBuilder: (context, index) {
                      final cliente = _clientes[index];
                      return InkWell(
                        onTap: () {
                          print('Cliente selecionado: ${cliente.nome}');
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  DividasClienteScreen(cliente: cliente),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: Colors.grey.shade300,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Text(
                                  cliente.nome.length > 15
                                      ? '${cliente.nome.substring(0, 17)}...'
                                      : cliente.nome,
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  cliente.cpf,
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  'R\$ ${cliente.divida.toStringAsFixed(2)}',
                                  textAlign: TextAlign.right,
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: cliente.divida > 0
                                        ? Colors.red
                                        : Colors.green,
                                  ),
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
