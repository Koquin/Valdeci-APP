import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:signature/signature.dart';
import '../models/cliente.dart';
import '../models/compra.dart';
import '../controllers/produto_controller.dart';
import '../controllers/cliente_controller.dart';
import '../utils/app_state.dart';

class AssinaturaScreen extends StatefulWidget {
  final Cliente cliente;
  final Compra? compra;
  final double? valorPagamento;
  final double? dividaRestante;
  final bool isPagamento;

  const AssinaturaScreen({
    super.key,
    required this.cliente,
    this.compra,
    this.valorPagamento,
    this.dividaRestante,
    this.isPagamento = false,
  });

  @override
  State<AssinaturaScreen> createState() => _AssinaturaScreenState();
}

class _AssinaturaScreenState extends State<AssinaturaScreen> {
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );
  final ProdutoController _produtoController = ProdutoController();
  final ClienteController _clienteController = ClienteController();
  bool _carregando = false;

  @override
  void dispose() {
    _signatureController.dispose();
    super.dispose();
  }

  Future<void> _mostrarDialogConfirmacao() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            widget.isPagamento ? 'Confirmar pagamento' : 'Confirmar compra',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          content: Text(
            widget.isPagamento
                ? 'Tem certeza que deseja confirmar o pagamento?'
                : 'Tem certeza que deseja confirmar a compra?',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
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
                if (widget.isPagamento) {
                  _confirmarPagamento();
                } else {
                  _confirmarDivida();
                }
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

  Future<void> _confirmarPagamento() async {
    print('>>> [AssinaturaScreen] _confirmarPagamento() iniciado');

    if (_signatureController.isEmpty) {
      print('>>> [AssinaturaScreen] Assinatura vazia!');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, faça sua assinatura'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    // Valida se o valor do pagamento é maior que a dívida restante
    if (widget.dividaRestante != null &&
        widget.valorPagamento! > widget.dividaRestante!) {
      print(
        '>>> [AssinaturaScreen] Valor do pagamento (${widget.valorPagamento}) é maior que dívida restante (${widget.dividaRestante})',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'O valor do pagamento (R\$ ${widget.valorPagamento!.toStringAsFixed(2)}) não pode ser maior que a dívida restante (R\$ ${widget.dividaRestante!.toStringAsFixed(2)})',
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
      return;
    }

    setState(() {
      _carregando = true;
    });

    try {
      print('>>> [AssinaturaScreen] Convertendo assinatura para base64...');
      final Uint8List? signatureBytes = await _signatureController.toPngBytes();
      if (signatureBytes == null) {
        throw Exception('Erro ao capturar assinatura');
      }
      final String assinaturaBase64 = base64Encode(signatureBytes);

      final pagamento = {
        'id_cliente': widget.cliente.idCliente,
        'valor': widget.valorPagamento!,
        'assinatura': assinaturaBase64,
      };

      print('>>> [AssinaturaScreen] Enviando pagamento para o backend...');
      await _clienteController.registrarPagamento(pagamento);

      print('>>> [AssinaturaScreen] Pagamento confirmado com sucesso!');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pagamento registrado com sucesso!'),
            backgroundColor: Color(0xFF1DE946),
            duration: Duration(seconds: 3),
          ),
        );

        // Atualiza a lista de clientes na tela principal
        print(
          '>>> [AssinaturaScreen] Chamando refresh da lista de clientes...',
        );
        AppState.instance.refreshClientes();

        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      print('>>> [AssinaturaScreen] ERRO ao confirmar pagamento: $e');
      if (mounted) {
        setState(() {
          _carregando = false;
        });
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

  Future<void> _confirmarDivida() async {
    print('>>> [AssinaturaScreen] _confirmarDivida() iniciado');
    // Verificar se há assinatura
    if (_signatureController.isEmpty) {
      print('>>> [AssinaturaScreen] Assinatura vazia!');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, faça sua assinatura'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    setState(() {
      _carregando = true;
    });

    try {
      print('>>> [AssinaturaScreen] Convertendo assinatura para base64...');
      // Converter assinatura para base64
      final Uint8List? signatureBytes = await _signatureController.toPngBytes();
      if (signatureBytes == null) {
        throw Exception('Erro ao capturar assinatura');
      }
      final String assinaturaBase64 = base64Encode(signatureBytes);
      print(
        '>>> [AssinaturaScreen] Assinatura convertida (primeiros 50 chars): ${assinaturaBase64.substring(0, 50)}...',
      );

      // Preparar dados da dívida
      final divida = {
        'id_cliente': widget.cliente.idCliente,
        'compra': {
          'itens': widget.compra!.itens.map((item) => item.toJson()).toList(),
          'valor_compra': widget.compra!.valorCompra,
          'data_compra': widget.compra!.dataCompra.toIso8601String(),
        },
        'assinatura': assinaturaBase64,
      };

      print('>>> [AssinaturaScreen] Dados da dívida preparados:');
      print('>>> [AssinaturaScreen] Cliente ID: ${divida['id_cliente']}');
      final compraData = divida['compra'] as Map<String, dynamic>;
      print(
        '>>> [AssinaturaScreen] Valor compra: ${compraData['valor_compra']}',
      );
      print(
        '>>> [AssinaturaScreen] Número de itens: ${(compraData['itens'] as List).length}',
      );
      print('>>> [AssinaturaScreen] Data compra: ${compraData['data_compra']}');

      await _produtoController.confirmarDivida(divida);

      print('>>> [AssinaturaScreen] Dívida confirmada com sucesso!');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Compra fiada confirmada com sucesso!'),
            backgroundColor: Color(0xFF1DE946),
            duration: Duration(seconds: 3),
          ),
        );

        // Atualiza a lista de clientes na tela principal
        print(
          '>>> [AssinaturaScreen] Chamando refresh da lista de clientes...',
        );
        AppState.instance.refreshClientes();

        // Volta para a tela principal e limpa a pilha de navegação
        print('>>> [AssinaturaScreen] Voltando para tela principal...');
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      print('>>> [AssinaturaScreen] ERRO ao confirmar dívida: $e');
      if (mounted) {
        setState(() {
          _carregando = false;
        });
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
              'ASSINATURA',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Texto explicativo
            Text(
              widget.isPagamento
                  ? 'Confirmação de Pagamento\n\nSua assinatura digital confirma a realização e o reconhecimento desse PAGAMENTO NO VALOR de R\$ ${widget.valorPagamento!.toStringAsFixed(2)}. Esta assinatura será vinculada ao seu registro e servirá como prova legal de pagamento.'
                  : 'Confirmação de Dívida\n\nSua assinatura digital confirma a realização e o reconhecimento desta nova compra a prazo (fiado) no valor de R\$ ${widget.compra!.valorCompra.toStringAsFixed(2)}. Esta assinatura será vinculada ao seu registro e servirá como prova legal do débito.',
              textAlign: TextAlign.center,
              style: GoogleFonts.aboreto(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 20),

            // Linha separadora
            Container(
              height: 1,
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
            ),
            const SizedBox(height: 20),

            // Texto "FAÇA SUA ASSINATURA"
            Text(
              'FAÇA SUA ASSINATURA',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),

            // Canvas de assinatura
            Container(
              height: 450,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Signature(
                      controller: _signatureController,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  // Botão de limpar no canto inferior direito
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.black),
                      onPressed: () {
                        _signatureController.clear();
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFFD9D9D9),
                        padding: const EdgeInsets.all(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Botão CONFIRMAR
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _carregando ? null : _mostrarDialogConfirmacao,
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
    );
  }
}
