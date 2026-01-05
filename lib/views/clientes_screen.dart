import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/cliente_controller.dart';
import '../models/cliente.dart';

class ClientesScreen extends StatefulWidget {
  final Function(Cliente) onClienteSelecionado;

  const ClientesScreen({super.key, required this.onClienteSelecionado});

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  final TextEditingController _buscaController = TextEditingController();
  final ClienteController _clienteController = ClienteController();
  List<Cliente> _clientes = [];
  bool _carregando = false;

  @override
  void initState() {
    super.initState();
    _carregarTodosClientes();
  }

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  Future<void> _carregarTodosClientes() async {
    print('>>> [ClientesScreen] _carregarTodosClientes() iniciado');
    setState(() {
      _carregando = true;
    });

    try {
      print(
        '>>> [ClientesScreen] Chamando controller.buscarTodosClientes()...',
      );
      final clientes = await _clienteController.buscarTodosClientes();
      print('>>> [ClientesScreen] Clientes recebidos: ${clientes.length}');
      if (mounted) {
        setState(() {
          _clientes = clientes;
          _carregando = false;
        });
        print(
          '>>> [ClientesScreen] Estado atualizado com ${_clientes.length} clientes',
        );
      }
    } catch (e) {
      print('>>> [ClientesScreen] ERRO ao carregar clientes: $e');
      if (mounted) {
        setState(() {
          _carregando = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao carregar clientes: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _buscarClientes(String query) async {
    print('>>> [ClientesScreen] _buscarClientes() chamado com query: "$query"');
    if (query.isEmpty) {
      print(
        '>>> [ClientesScreen] Query vazia, carregando todos os clientes...',
      );
      _carregarTodosClientes();
      return;
    }

    setState(() {
      _carregando = true;
    });

    try {
      print(
        '>>> [ClientesScreen] Chamando controller.buscarClientesPorNome("$query")...',
      );
      final clientes = await _clienteController.buscarClientesPorNome(query);
      print('>>> [ClientesScreen] Clientes recebidos: ${clientes.length}');
      if (mounted) {
        setState(() {
          _clientes = clientes;
          _carregando = false;
        });
        print(
          '>>> [ClientesScreen] Estado atualizado com ${_clientes.length} clientes',
        );
      }
    } catch (e) {
      print('>>> [ClientesScreen] ERRO ao buscar clientes: $e');
      if (mounted) {
        setState(() {
          _carregando = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao buscar clientes: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
            iconTheme: const IconThemeData(color: Colors.black),
            title: Text(
              'IDENTIFICAÇÃO',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Barra de busca
          Container(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _buscaController,
              style: GoogleFonts.jetBrainsMono(fontSize: 16),
              decoration: InputDecoration(
                hintText: 'Buscar cliente...',
                hintStyle: GoogleFonts.jetBrainsMono(
                  color: Colors.grey,
                  fontSize: 14,
                ),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFD9D9D9)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFD9D9D9)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF1DE946),
                    width: 2,
                  ),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (value) {
                _buscarClientes(value);
              },
            ),
          ),

          // Linha separadora com cabeçalho
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    'NOME',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'CPF',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'DÍVIDA',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),

          // Lista de clientes
          Expanded(
            child: _carregando
                ? const Center(child: CircularProgressIndicator())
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
                    padding: const EdgeInsets.all(16),
                    itemCount: _clientes.length,
                    itemBuilder: (context, index) {
                      final cliente = _clientes[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          elevation: 2,
                          child: InkWell(
                            onTap: () {
                              widget.onClienteSelecionado(cliente);
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      cliente.nome,
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      cliente.cpf,
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 14,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'R\$ ${cliente.divida.toStringAsFixed(2)}',
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: cliente.divida > 0
                                            ? Colors.red
                                            : Colors.green,
                                      ),
                                      textAlign: TextAlign.end,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'clientes_fab',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CadastrarClienteScreen(),
            ),
          ).then((_) => _carregarTodosClientes());
        },
        backgroundColor: const Color(0xFF1DE946),
        child: const Icon(Icons.person_add, color: Colors.white),
      ),
    );
  }
}

class CadastrarClienteScreen extends StatefulWidget {
  const CadastrarClienteScreen({super.key});

  @override
  State<CadastrarClienteScreen> createState() => _CadastrarClienteScreenState();
}

class _CadastrarClienteScreenState extends State<CadastrarClienteScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _cpfController = TextEditingController();
  final ClienteController _clienteController = ClienteController();
  bool _carregando = false;

  @override
  void initState() {
    super.initState();
    // Listener para validar CPF em tempo real
    _cpfController.addListener(_validarCpfEmTempoReal);
  }

  void _validarCpfEmTempoReal() {
    final text = _cpfController.text;
    final apenasNumeros = text.replaceAll(RegExp(r'[^0-9]'), '');

    // Se havia caracteres não numéricos, remove e mostra aviso
    if (text != apenasNumeros) {
      _cpfController.value = TextEditingValue(
        text: apenasNumeros,
        selection: TextSelection.collapsed(offset: apenasNumeros.length),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Somente números são permitidos no CPF',
            style: GoogleFonts.jetBrainsMono(),
          ),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  void dispose() {
    _cpfController.removeListener(_validarCpfEmTempoReal);
    _nomeController.dispose();
    _cpfController.dispose();
    super.dispose();
  }

  Future<void> _confirmar() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _carregando = true;
      });

      try {
        final cliente = {
          'nome': _nomeController.text.trim(),
          'cpf': _cpfController.text.trim(),
        };

        await _clienteController.cadastrarCliente(cliente);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cliente cadastrado com sucesso!'),
              backgroundColor: Color(0xFF1DE946),
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          // Verifica se é erro de conflito (409)
          final mensagem = e.toString().contains('CONFLICT_409')
              ? 'Já existe um cliente cadastrado com esse CPF ou Nome'
              : 'Erro ao cadastrar cliente: $e';

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(mensagem),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _carregando = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
            iconTheme: const IconThemeData(color: Colors.black),
            title: Text(
              'CADASTRAR CLIENTE',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Nome',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nomeController,
                style: GoogleFonts.jetBrainsMono(fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Recomendado abreviar nomes compostos',
                  hintStyle: GoogleFonts.jetBrainsMono(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFD9D9D9)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFD9D9D9)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF1DE946),
                      width: 2,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Este campo é obrigatório';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Text(
                'CPF',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _cpfController,
                keyboardType: TextInputType.number,
                maxLength: 11,
                style: GoogleFonts.jetBrainsMono(fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Precisa de 11 caracteres numéricos',
                  counterText: '',
                  hintStyle: GoogleFonts.jetBrainsMono(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFD9D9D9)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFD9D9D9)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF1DE946),
                      width: 2,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Este campo é obrigatório';
                  }
                  if (value.length != 11) {
                    return 'CPF precisa ter exatamente 11 caracteres';
                  }
                  if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
                    return 'CPF deve conter apenas números';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _carregando ? null : _confirmar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1DE946),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 4,
                    disabledBackgroundColor: Colors.grey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _carregando
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'CONFIRMAR',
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
      ),
    );
  }
}
