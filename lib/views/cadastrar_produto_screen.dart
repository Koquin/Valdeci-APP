import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/produto_controller.dart';
import 'lista_produtos_screen.dart';

class CadastrarProdutoScreen extends StatefulWidget {
  final Function(String) onTitleChange;

  const CadastrarProdutoScreen({super.key, required this.onTitleChange});

  @override
  State<CadastrarProdutoScreen> createState() => _CadastrarProdutoScreenState();
}

class _CadastrarProdutoScreenState extends State<CadastrarProdutoScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _codigoController = TextEditingController();
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _precoController = TextEditingController();
  final TextEditingController _descricaoController = TextEditingController();

  String _precoPor = 'unidade';
  bool _carregando = false;
  final ProdutoController _produtoController = ProdutoController();
  final TextEditingController _scannerController = TextEditingController();
  final FocusNode _scannerFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onTitleChange('CADASTRAR PRODUTO');
    });
  }

  @override
  void dispose() {
    _codigoController.dispose();
    _nomeController.dispose();
    _precoController.dispose();
    _descricaoController.dispose();
    _scannerController.dispose();
    _scannerFocusNode.dispose();
    super.dispose();
  }

  // Método público para simular scanner
  void simularScanner() {
    print('[CADASTRAR_PRODUTO] Simulando scanner...');
    _scannerController.text = '1234567890';
    // Simula a submissão do TextField
    _processarCodigoScanner(_scannerController.text);
  }

  void _processarCodigoScanner(String codigo) {
    print('[CADASTRAR_PRODUTO] Código recebido do scanner: $codigo');
    if (codigo.isNotEmpty) {
      setState(() {
        _codigoController.text = codigo;
      });
      _scannerController.clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Código de barras lido: $codigo'),
            backgroundColor: const Color(0xFF1DE946),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }

    // Retorna o foco para o scanner após um pequeno delay
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        _scannerFocusNode.requestFocus();
      }
    });
  }

  Future<void> _confirmar() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _carregando = true;
      });

      try {
        // Preparar dados do produto
        final preco = double.tryParse(
          _precoController.text.replaceAll(',', '.'),
        );
        if (preco == null) {
          throw Exception('Preço inválido');
        }

        final produto = {
          'nome': _nomeController.text.trim(),
          'valor': preco,
          'descricao': _descricaoController.text.trim().isEmpty
              ? null
              : _descricaoController.text.trim(),
          'codigo_barras': _codigoController.text.trim().isEmpty
              ? null
              : _codigoController.text.trim(),
          'preco_por_peso': _precoPor == 'peso',
        };

        await _produtoController.cadastrarProduto(produto);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Produto cadastrado com sucesso!'),
              backgroundColor: Color(0xFF1DE946),
            ),
          );

          // Limpar formulário
          _codigoController.clear();
          _nomeController.clear();
          _precoController.clear();
          _descricaoController.clear();
          setState(() {
            _precoPor = 'unidade';
          });
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erro ao cadastrar produto: $e'),
              backgroundColor: Colors.red,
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool required = true,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: GoogleFonts.jetBrainsMono(fontSize: 16),
            decoration: InputDecoration(
              hintText: hint,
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
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            validator: required
                ? (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Este campo é obrigatório';
                    }
                    return null;
                  }
                : null,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // TextField invisível para capturar entrada do scanner
        Positioned(
          left: -1000, // Posiciona fora da tela
          child: SizedBox(
            width: 1,
            height: 1,
            child: TextField(
              controller: _scannerController,
              focusNode: _scannerFocusNode,
              autofocus: true,
              onSubmitted: _processarCodigoScanner,
            ),
          ),
        ),
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 40, 20, 120),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Código do produto (opcional)
                  _buildTextField(
                    controller: _codigoController,
                    label: 'Código do Produto',
                    hint: 'Digite o código (opcional)',
                    required: false,
                  ),
                  const SizedBox(height: 20),

                  // Nome do produto
                  _buildTextField(
                    controller: _nomeController,
                    label: 'Nome do Produto',
                    hint: 'Digite o nome do produto',
                    required: true,
                  ),
                  const SizedBox(height: 20),

                  // Preço
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Preço',
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: TextFormField(
                                controller: _precoController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                style: GoogleFonts.jetBrainsMono(fontSize: 16),
                                decoration: InputDecoration(
                                  hintText: _precoPor == 'peso'
                                      ? 'R\$ 0.00 / KG'
                                      : 'R\$ 0.00',
                                  hintStyle: GoogleFonts.jetBrainsMono(
                                    color: Colors.grey,
                                    fontSize: 14,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFD9D9D9),
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFD9D9D9),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color(0xFF1DE946),
                                      width: 2,
                                    ),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Obrigatório';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Por',
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: DropdownButtonFormField<String>(
                                value: _precoPor,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFD9D9D9),
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFD9D9D9),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color(0xFF1DE946),
                                      width: 2,
                                    ),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 16,
                                  color: Colors.black,
                                ),
                                items: [
                                  DropdownMenuItem(
                                    value: 'unidade',
                                    child: Text(
                                      'Unidade',
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 'peso',
                                    child: Text(
                                      'Peso',
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() {
                                      _precoPor = value;
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Descrição (opcional)
                  _buildTextField(
                    controller: _descricaoController,
                    label: 'Descrição',
                    hint: 'Digite uma descrição (opcional)',
                    required: false,
                    maxLines: 4,
                  ),
                ],
              ),
            ),
          ),
        ),

        // Botão Confirmar (à esquerda do botão de lista)
        Positioned(
          bottom: 16,
          left: 16,
          right: 88,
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

        // Botão Lista (canto inferior direito)
        Positioned(
          bottom: 16,
          right: 16,
          child: FloatingActionButton(
            heroTag: 'cadastrar_produto_fab',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ListaProdutosScreen(),
                ),
              );
            },
            backgroundColor: const Color(0xFFD9D9D9),
            child: const Icon(Icons.list, color: Colors.black, size: 28),
          ),
        ),
      ],
    );
  }
}
