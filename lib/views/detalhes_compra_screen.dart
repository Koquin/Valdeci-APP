import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/compra_detalhada.dart';
import '../controllers/cliente_controller.dart';

class DetalhesCompraScreen extends StatefulWidget {
  final String idDivida;

  const DetalhesCompraScreen({super.key, required this.idDivida});

  @override
  State<DetalhesCompraScreen> createState() => _DetalhesCompraScreenState();
}

class _DetalhesCompraScreenState extends State<DetalhesCompraScreen> {
  final ClienteController _clienteController = ClienteController();
  CompraDetalhada? _compra;
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    print('=' * 80);
    print('>>> [DetalhesCompraScreen] initState INICIADO');
    print('>>> [DetalhesCompraScreen] idDivida recebido: ${widget.idDivida}');
    print(
      '>>> [DetalhesCompraScreen] Tipo do idDivida: ${widget.idDivida.runtimeType}',
    );
    print('=' * 80);
    _carregarDetalhes();
  }

  Future<void> _carregarDetalhes() async {
    print('\n' + '=' * 80);
    print('>>> [DetalhesCompraScreen] _carregarDetalhes() INICIADO');
    print('>>> [DetalhesCompraScreen] Estado _carregando ANTES: $_carregando');

    setState(() {
      _carregando = true;
    });

    print('>>> [DetalhesCompraScreen] Estado _carregando DEPOIS: $_carregando');
    print(
      '>>> [DetalhesCompraScreen] Chamando API com idDivida: ${widget.idDivida}',
    );

    try {
      final compra = await _clienteController.getCompraDetalhes(
        widget.idDivida,
      );

      print('\n' + '-' * 80);
      print('>>> [DetalhesCompraScreen] COMPRA RECEBIDA DA API:');
      print('>>> [DetalhesCompraScreen] - ID da Compra: ${compra.idCompra}');
      print('>>> [DetalhesCompraScreen] - ID do Cliente: ${compra.idCliente}');
      print(
        '>>> [DetalhesCompraScreen] - Data da Compra: ${compra.dataCompra}',
      );
      print(
        '>>> [DetalhesCompraScreen] - Valor Total: R\$ ${compra.valorCompra.toStringAsFixed(2)}',
      );
      print(
        '>>> [DetalhesCompraScreen] - Quantidade de Itens: ${compra.itens.length}',
      );

      for (int i = 0; i < compra.itens.length; i++) {
        final item = compra.itens[i];
        print('>>> [DetalhesCompraScreen] - Item $i:');
        print('    * ID Produto: ${item.idProduto}');
        print('    * Nome: ${item.nomeProduto ?? "N/A"}');
        print('    * Descrição: ${item.descricaoProduto ?? "N/A"}');
        print('    * Quantidade: ${item.quantidade}');
        print('    * Valor Total: R\$ ${item.valorTotal.toStringAsFixed(2)}');
      }
      print('-' * 80 + '\n');

      if (mounted) {
        print(
          '>>> [DetalhesCompraScreen] Widget montado, atualizando estado...',
        );
        setState(() {
          _compra = compra;
          _carregando = false;
        });
        print(
          '>>> [DetalhesCompraScreen] Estado atualizado: _carregando = $_carregando',
        );
        print(
          '>>> [DetalhesCompraScreen] _compra definida: ${_compra != null}',
        );
      } else {
        print(
          '>>> [DetalhesCompraScreen] Widget NÃO montado, ignorando atualização',
        );
      }
    } catch (e) {
      print('\n' + '!' * 80);
      print('>>> [DetalhesCompraScreen] ERRO ao carregar detalhes:');
      print('>>> [DetalhesCompraScreen] Tipo do erro: ${e.runtimeType}');
      print('>>> [DetalhesCompraScreen] Mensagem: $e');
      print('!' * 80 + '\n');

      if (mounted) {
        setState(() {
          _carregando = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erro ao carregar detalhes da compra'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }

    print('>>> [DetalhesCompraScreen] _carregarDetalhes() FINALIZADO');
    print('=' * 80 + '\n');
  }

  String _formatarData(String dataString) {
    try {
      final data = DateTime.parse(dataString);
      return '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';
    } catch (e) {
      return dataString;
    }
  }

  String _formatarHora(String dataString) {
    try {
      final data = DateTime.parse(dataString);
      return '${data.hour.toString().padLeft(2, '0')}:${data.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return '';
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
              'DETALHES DA COMPRA',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        ),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : _compra == null
          ? Center(
              child: Text(
                'Erro ao carregar compra',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 16,
                  color: Colors.red,
                ),
              ),
            )
          : Column(
              children: [
                // Informações da compra - Data e Hora
                Container(
                  padding: const EdgeInsets.all(16),
                  color: const Color(0xFFD9D9D9),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatarData(_compra!.dataCompra),
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        _formatarHora(_compra!.dataCompra),
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),

                // Header da lista de itens
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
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
                          'PRODUTO',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          'QTD',
                          textAlign: TextAlign.center,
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
                    ],
                  ),
                ),

                // Lista de itens
                Expanded(
                  child: _compra!.itens.isEmpty
                      ? Center(
                          child: Text(
                            'Nenhum item na compra',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _compra!.itens.length,
                          itemBuilder: (context, index) {
                            final item = _compra!.itens[index];
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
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
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.nomeProduto ?? item.idProduto,
                                          style: GoogleFonts.jetBrainsMono(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.black,
                                          ),
                                        ),
                                        if (item.descricaoProduto != null &&
                                            item.descricaoProduto!.isNotEmpty)
                                          Text(
                                            item.descricaoProduto!,
                                            style: GoogleFonts.jetBrainsMono(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w400,
                                              color: Colors.grey[700],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Text(
                                      item.peso != null
                                          ? '${item.peso!.toStringAsFixed(2)} kg'
                                          : item.quantidade.toStringAsFixed(0),
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: item.peso != null ? 13 : 14,
                                        fontWeight: FontWeight.w400,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'R\$ ${item.valorTotal.toStringAsFixed(2)}',
                                      textAlign: TextAlign.right,
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ],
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

                // Valor Total
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  color: Colors.white,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Valor Total',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        'R\$ ${_compra!.valorCompra.toStringAsFixed(2)}',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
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

                // Espaçamento para não ser coberto pela navegação
                const SizedBox(height: 50),
              ],
            ),
    );
  }
}
