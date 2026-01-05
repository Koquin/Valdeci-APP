import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/produto.dart';
import '../config/app_config.dart';

class ProdutoController {
  String get baseUrl => AppConfig.baseUrl;

  Future<List<Produto>> buscarTodosProdutos() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/produtos'));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Produto.fromJson(json)).toList();
      } else {
        throw Exception('Erro ao buscar produtos: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro ao conectar com o servidor: $e');
    }
  }

  Future<List<Produto>> buscarProdutosPorNome(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/produtos/search?q=$query'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Produto.fromJson(json)).toList();
      } else {
        throw Exception('Erro ao buscar produtos: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro ao conectar com o servidor: $e');
    }
  }

  Future<void> cadastrarProduto(Map<String, dynamic> produto) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/produtos'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(produto),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Erro ao cadastrar produto: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro ao conectar com o servidor: $e');
    }
  }

  Future<Produto?> buscarProdutoPorCodigo(String codigo) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/produtos/codigo/$codigo'),
      );

      if (response.statusCode == 200) {
        if (response.body.isEmpty || response.body == 'null') {
          return null; // Produto não encontrado
        }
        final data = json.decode(response.body);
        return Produto.fromJson(data);
      } else if (response.statusCode == 404) {
        return null; // Produto não encontrado
      } else {
        throw Exception('Erro interno do servidor');
      }
    } catch (e) {
      if (e.toString().contains('Erro interno do servidor')) {
        rethrow;
      }
      throw Exception('Erro ao conectar com o servidor: $e');
    }
  }

  Future<void> confirmarCompra(Map<String, dynamic> compra) async {
    try {
      print('\n' + '=' * 80);
      print('>>> [ProdutoController.confirmarCompra] INICIADO');
      print('>>> Dados da compra recebidos:');
      print(compra);

      final uri = Uri.parse('$baseUrl/compras');
      print('\n>>> DETALHES DA REQUISIÇÃO HTTP:');
      print('>>> URI completa: $uri');
      print('>>> Scheme: ${uri.scheme}');
      print('>>> Host: ${uri.host}');
      print('>>> Port: ${uri.port}');
      print('>>> Path: ${uri.path}');
      print('>>> URL completa: $baseUrl/compras');
      print('>>> Método HTTP: POST');
      print('>>> Headers: {"Content-Type": "application/json"}');

      final jsonBody = json.encode(compra);
      print('\n>>> BODY DA REQUISIÇÃO:');
      print('>>> Tipo: String (JSON)');
      print('>>> Tamanho: ${jsonBody.length} caracteres');
      print('>>> Conteúdo EXATO que será enviado:');
      print('┌' + '─' * 78 + '┐');
      print(jsonBody);
      print('└' + '─' * 78 + '┘');
      print('=' * 80);

      print('\n>>> Enviando requisição POST para ${uri.path}...');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonBody,
      );

      print('\n' + '-' * 80);
      print('>>> RESPOSTA DA API:');
      print('>>> Status Code: ${response.statusCode}');
      print('>>> Headers: ${response.headers}');
      print('>>> Body da resposta:');
      print(response.body);
      print('-' * 80 + '\n');

      if (response.statusCode != 201) {
        print('!' * 80);
        print('>>> ERRO: Status code diferente de 201');
        print('>>> Status recebido: ${response.statusCode}');
        print('>>> Body: ${response.body}');
        print('!' * 80 + '\n');
        throw Exception('Erro ao confirmar compra: ${response.statusCode}');
      }

      print('>>> [ProdutoController.confirmarCompra] SUCESSO!');
      print('=' * 80 + '\n');
    } catch (e) {
      print('\n' + '!' * 80);
      print('>>> [ProdutoController.confirmarCompra] EXCEÇÃO CAPTURADA:');
      print('>>> Tipo: ${e.runtimeType}');
      print('>>> Mensagem: $e');
      print('!' * 80 + '\n');
      throw Exception('Erro ao conectar com o servidor: $e');
    }
  }

  Future<void> confirmarDivida(Map<String, dynamic> divida) async {
    try {
      print('\n' + '=' * 80);
      print('>>> [ProdutoController.confirmarDivida] INICIADO');
      print('>>> Dados da dívida recebidos:');
      print(divida);

      final uri = Uri.parse('$baseUrl/dividas');
      print('\n>>> DETALHES DA REQUISIÇÃO HTTP:');
      print('>>> URI completa: $uri');
      print('>>> Scheme: ${uri.scheme}');
      print('>>> Host: ${uri.host}');
      print('>>> Port: ${uri.port}');
      print('>>> Path: ${uri.path}');
      print('>>> URL completa: $baseUrl/dividas');
      print('>>> Método HTTP: POST');
      print('>>> Headers: {"Content-Type": "application/json"}');

      final jsonBody = json.encode(divida);
      print('\n>>> BODY DA REQUISIÇÃO:');
      print('>>> Tipo: String (JSON)');
      print('>>> Tamanho: ${jsonBody.length} caracteres');
      print('>>> Conteúdo EXATO que será enviado:');
      print('┌' + '─' * 78 + '┐');
      print(jsonBody);
      print('└' + '─' * 78 + '┘');
      print('=' * 80);

      print('\n>>> Enviando requisição POST para ${uri.path}...');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonBody,
      );

      print('\n' + '-' * 80);
      print('>>> RESPOSTA DA API:');
      print('>>> Status Code: ${response.statusCode}');
      print('>>> Headers: ${response.headers}');
      print('>>> Body da resposta:');
      print(response.body);
      print('-' * 80 + '\n');

      if (response.statusCode != 201) {
        print('!' * 80);
        print('>>> ERRO: Status code diferente de 201');
        print('>>> Status recebido: ${response.statusCode}');
        print('>>> Body: ${response.body}');
        print('!' * 80 + '\n');
        throw Exception('Erro ao confirmar dívida: ${response.statusCode}');
      }

      print('>>> [ProdutoController.confirmarDivida] SUCESSO!');
      print('=' * 80 + '\n');
    } catch (e) {
      print('\n' + '!' * 80);
      print('>>> [ProdutoController.confirmarDivida] EXCEÇÃO CAPTURADA:');
      print('>>> Tipo: ${e.runtimeType}');
      print('>>> Mensagem: $e');
      print('!' * 80 + '\n');
      throw Exception('Erro ao conectar com o servidor: $e');
    }
  }

  Future<void> atualizarProduto(
    String idProduto,
    Map<String, dynamic> produto,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/produtos/$idProduto'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(produto),
      );

      if (response.statusCode != 200) {
        throw Exception('Erro ao atualizar produto: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro ao conectar com o servidor: $e');
    }
  }

  Future<void> excluirProduto(String idProduto) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/produtos/$idProduto'),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Erro ao excluir produto: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro ao conectar com o servidor: $e');
    }
  }
}
