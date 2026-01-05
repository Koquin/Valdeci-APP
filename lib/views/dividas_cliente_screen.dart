import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gal/gal.dart';
import '../models/cliente.dart';
import '../models/historico_item.dart';
import '../controllers/cliente_controller.dart';
import '../utils/app_state.dart';
import 'detalhes_compra_screen.dart';
import 'assinatura_screen.dart';

class DividasClienteScreen extends StatefulWidget {
  final Cliente cliente;

  const DividasClienteScreen({super.key, required this.cliente});

  @override
  State<DividasClienteScreen> createState() => _DividasClienteScreenState();
}

class _DividasClienteScreenState extends State<DividasClienteScreen> {
  final ClienteController _clienteController = ClienteController();
  List<HistoricoItem> _historico = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    print(
      '>>> [DividasClienteScreen] initState para cliente: ${widget.cliente.nome}',
    );
    _carregarHistorico();
  }

  Future<void> _carregarHistorico() async {
    print('>>> [DividasClienteScreen] _carregarHistorico() iniciado');
    setState(() {
      _carregando = true;
    });

    try {
      final historico = await _clienteController.getHistoricoCliente(
        widget.cliente.idCliente,
      );
      print('>>> [DividasClienteScreen] JSON retornado do histórico:');
      print(historico.map((item) => item.toJson()).toList());
      print(
        '>>> [DividasClienteScreen] Histórico recebido: ${historico.length} itens',
      );
      if (mounted) {
        setState(() {
          _historico = historico;
          _carregando = false;
        });
      }
    } catch (e) {
      print('>>> [DividasClienteScreen] ERRO ao carregar histórico: $e');
      if (mounted) {
        setState(() {
          _carregando = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erro ao carregar histórico'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _exibirAssinatura(String assinaturaBase64) {
    try {
      print('>>> [DividasClienteScreen] Exibindo assinatura');
      final Uint8List bytes = base64Decode(assinaturaBase64);

      showDialog(
        context: context,
        builder: (context) => Dialog(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                title: const Text('Assinatura'),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.download),
                    onPressed: () async {
                      try {
                        // Salvar a imagem na galeria usando Gal
                        await Gal.putImageBytes(
                          Uint8List.fromList(bytes),
                          album: 'Assinaturas',
                        );

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Assinatura salva na galeria!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } catch (e) {
                        print(
                          '>>> [DividasClienteScreen] ERRO ao salvar assinatura: $e',
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Erro ao salvar assinatura'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Image.memory(bytes, fit: BoxFit.contain),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      print('>>> [DividasClienteScreen] ERRO ao exibir assinatura: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erro ao carregar assinatura'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Color _getCorFundo(String tipo) {
    if (tipo == 'compra_fiada') {
      return const Color(0xFFC05555);
    } else if (tipo == 'pagamento') {
      return const Color(0xFF33A735);
    }
    return Colors.grey;
  }

  String _formatarData(String dataString) {
    try {
      print('>>> [DividasClienteScreen] Tentando formatar data: "$dataString"');

      // Verifica se a string está vazia
      if (dataString.isEmpty) {
        print('>>> [DividasClienteScreen] Data vazia!');
        return 'Data inválida';
      }

      // Remove 'datetime.datetime(' e ')' se existir
      String cleanData = dataString;
      if (dataString.contains('datetime.datetime(')) {
        cleanData = dataString
            .replaceAll('datetime.datetime(', '')
            .replaceAll(')', '')
            .trim();
        print('>>> [DividasClienteScreen] Data limpa: "$cleanData"');
        // Parse os valores (ano, mês, dia, ...)
        final partes = cleanData.split(',').map((e) => e.trim()).toList();
        print('>>> [DividasClienteScreen] Partes da data: $partes');
        if (partes.length >= 3) {
          final ano = int.parse(partes[0]);
          final mes = int.parse(partes[1]);
          final dia = int.parse(partes[2]);
          final resultado =
              '${dia.toString().padLeft(2, '0')}/${mes.toString().padLeft(2, '0')}/$ano';
          print('>>> [DividasClienteScreen] Data formatada: $resultado');
          return resultado;
        }
      }
      // Tenta parse normal se não for o formato datetime
      final data = DateTime.parse(dataString);
      return '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';
    } catch (e) {
      print(
        '>>> [DividasClienteScreen] ERRO ao formatar data: "$dataString" - $e',
      );
      return 'Data inválida';
    }
  }

  double _calcularDividaRestante() {
    double totalDividas = 0;
    double totalPagamentos = 0;

    for (var item in _historico) {
      if (item.tipo == 'compra_fiada') {
        totalDividas += item.valor;
      } else if (item.tipo == 'pagamento') {
        totalPagamentos += item.valor;
      }
    }

    // Arredonda para 2 casas decimais para evitar problemas de precisão de ponto flutuante
    final resultado = double.parse(
      (totalDividas - totalPagamentos).toStringAsFixed(2),
    );

    // Se o resultado for muito próximo de zero (ex: -0.00 ou 0.00), retorna 0.0 absoluto
    return resultado.abs() < 0.01 ? 0.0 : resultado;
  }

  Future<void> _mostrarDialogPagamento() async {
    final TextEditingController valorController = TextEditingController();

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Digite o valor do pagamento',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: TextField(
            controller: valorController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              hintText: 'R\$ 0,00',
              labelText: 'Valor do pagamento',
              labelStyle: GoogleFonts.jetBrainsMono(),
              hintStyle: GoogleFonts.jetBrainsMono(color: Colors.grey),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color(0xFF1DE946),
                  width: 2,
                ),
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: Text(
                'Voltar',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.red,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final valorStr = valorController.text.replaceAll(',', '.');
                final valor = double.tryParse(valorStr);

                if (valor == null || valor <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Digite um valor válido'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  return;
                }

                final dividaRestante = _calcularDividaRestante();
                Navigator.of(context).pop();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AssinaturaScreen(
                      cliente: widget.cliente,
                      valorPagamento: valor,
                      dividaRestante: dividaRestante,
                      isPagamento: true,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Confirmar',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 16,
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

  Future<void> _editarCliente() async {
    final nomeController = TextEditingController(text: widget.cliente.nome);
    final cpfController = TextEditingController(text: widget.cliente.cpf);

    // Listener para validar CPF em tempo real
    void validarCpfEmTempoReal() {
      final text = cpfController.text;
      final apenasNumeros = text.replaceAll(RegExp(r'[^0-9]'), '');

      if (text != apenasNumeros && cpfController.text.isNotEmpty) {
        cpfController.value = TextEditingValue(
          text: apenasNumeros,
          selection: TextSelection.collapsed(offset: apenasNumeros.length),
        );
      }
    }

    cpfController.addListener(validarCpfEmTempoReal);

    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Editar Cliente',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nomeController,
                decoration: InputDecoration(
                  labelText: 'Nome',
                  hintText: 'Recomendado abreviar nomes compostos',
                  hintStyle: GoogleFonts.jetBrainsMono(fontSize: 12),
                  labelStyle: GoogleFonts.jetBrainsMono(),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: cpfController,
                keyboardType: TextInputType.number,
                maxLength: 11,
                decoration: InputDecoration(
                  labelText: 'CPF',
                  hintText: 'Precisa de 11 caracteres numéricos',
                  hintStyle: GoogleFonts.jetBrainsMono(fontSize: 12),
                  labelStyle: GoogleFonts.jetBrainsMono(),
                  counterText: '',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                cpfController.removeListener(validarCpfEmTempoReal);
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancelar',
                style: GoogleFonts.jetBrainsMono(
                  color: Colors.red,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final nome = nomeController.text.trim();
                final cpf = cpfController.text.trim();

                if (nome.isEmpty || cpf.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Nome e CPF são obrigatórios',
                        style: GoogleFonts.jetBrainsMono(),
                      ),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  return;
                }

                if (cpf.length != 11) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'CPF precisa ter exatamente 11 caracteres',
                        style: GoogleFonts.jetBrainsMono(),
                      ),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  return;
                }

                if (!RegExp(r'^[0-9]+$').hasMatch(cpf)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'CPF deve conter apenas números',
                        style: GoogleFonts.jetBrainsMono(),
                      ),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  return;
                }

                try {
                  cpfController.removeListener(validarCpfEmTempoReal);
                  await _clienteController.editarCliente(
                    widget.cliente.idCliente,
                    {'nome': nome, 'cpf': cpf},
                  );

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Cliente editado com sucesso!'),
                        backgroundColor: Color(0xFF1DE946),
                      ),
                    );

                    // Atualiza a lista de clientes na tela principal
                    AppState.instance.refreshClientes();

                    Navigator.of(context).pop();
                    Navigator.of(context).pop(); // Volta para lista de clientes
                  }
                } catch (e) {
                  if (mounted) {
                    final mensagem = e.toString().contains('CONFLICT_409')
                        ? 'Já existe um cliente cadastrado com esse CPF ou Nome'
                        : 'Erro ao editar cliente: $e';

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(mensagem),
                        backgroundColor: Colors.red,
                        duration: const Duration(seconds: 4),
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: Text(
                'Salvar',
                style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deletarCliente() async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Deletar Cliente',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'Tem certeza que deseja deletar o cliente "${widget.cliente.nome}"?\n\nEsta ação não pode ser desfeita.',
            style: GoogleFonts.jetBrainsMono(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancelar',
                style: GoogleFonts.jetBrainsMono(
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await _clienteController.deletarCliente(
                    widget.cliente.idCliente,
                  );

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Cliente deletado com sucesso!'),
                        backgroundColor: Color(0xFF1DE946),
                      ),
                    );

                    // Atualiza a lista de clientes na tela principal
                    AppState.instance.refreshClientes();

                    Navigator.of(context).pop(); // Fecha dialog
                    Navigator.of(context).pop(); // Volta para lista de clientes
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Erro ao deletar cliente: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text(
                'Deletar',
                style: GoogleFonts.jetBrainsMono(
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
              'DÍVIDAS',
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
          // Informações do cliente
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFFD9D9D9),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.cliente.nome,
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        tooltip: 'Editar cliente',
                        onPressed: _editarCliente,
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        tooltip: 'Deletar cliente',
                        onPressed: _deletarCliente,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  'CPF: ${widget.cliente.cpf}',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Colors.black,
                  ),
                ),
              ],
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
                  flex: 2,
                  child: Text(
                    'TIPO',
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
                    'DATA',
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
                    'VALOR',
                    textAlign: TextAlign.right,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(width: 50), // Espaço para o ícone
              ],
            ),
          ),

          // Lista de histórico
          Expanded(
            child: _carregando
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.black),
                  )
                : _historico.isEmpty
                ? Center(
                    child: Text(
                      'Nenhum registro encontrado',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _historico.length,
                    itemBuilder: (context, index) {
                      final item = _historico[index];
                      final corFundo = _getCorFundo(item.tipo);

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: InkWell(
                          onTap: () {
                            if (item.tipo == 'compra_fiada' &&
                                item.idDivida != null) {
                              print(
                                '>>> [DividasClienteScreen] Navegando para detalhes da compra: ${item.idDivida}',
                              );
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DetalhesCompraScreen(
                                    idDivida: item.idDivida!,
                                  ),
                                ),
                              );
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: corFundo,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    item.tipo == 'compra_fiada'
                                        ? 'Divida'
                                        : 'Pagamento',
                                    style: GoogleFonts.jetBrainsMono(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    _formatarData(item.dataHistorico),
                                    style: GoogleFonts.jetBrainsMono(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    'R\$ ${item.valor.toStringAsFixed(2)}',
                                    textAlign: TextAlign.right,
                                    style: GoogleFonts.jetBrainsMono(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Ícone de assinatura
                                if (item.assinatura != null)
                                  IconButton(
                                    icon: const Icon(
                                      Icons.image,
                                      color: Colors.black,
                                    ),
                                    onPressed: () {
                                      _exibirAssinatura(item.assinatura!);
                                    },
                                  )
                                else
                                  const SizedBox(width: 48),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // Linha superior d9d9d9 com sombra
          Container(
            height: 2,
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
          ),

          // Dívida restante
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dívida restante',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                Text(
                  'R\$ ${_calcularDividaRestante().abs().toStringAsFixed(2)}',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _calcularDividaRestante() > 0
                        ? Colors.red
                        : Colors.green,
                  ),
                ),
              ],
            ),
          ),

          // Linha inferior d9d9d9 com sombra
          Container(
            height: 2,
            decoration: BoxDecoration(
              color: const Color(0xFFD9D9D9),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),

          // Botão PAGAR
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _mostrarDialogPagamento,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1DE946),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                  shadowColor: Colors.black.withOpacity(0.3),
                ),
                child: Text(
                  'PAGAR',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
