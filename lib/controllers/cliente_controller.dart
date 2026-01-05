import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/cliente.dart';
import '../models/historico_item.dart';
import '../models/compra_detalhada.dart';
import '../config/app_config.dart';

class ClienteController {
  String get baseUrl => AppConfig.baseUrl;

  Future<List<Cliente>> buscarTodosClientes() async {
    try {
      print('>>> [ClienteController] Buscando todos os clientes...');
      final response = await http.get(Uri.parse('$baseUrl/clientes'));

      print('>>> [ClienteController] Status Code: ${response.statusCode}');
      print('>>> [ClienteController] Response Body (JSON BRUTO):');
      print(response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        print(
          '>>> [ClienteController] Número de clientes retornados: ${data.length}',
        );
        final clientes = data.map((json) => Cliente.fromJson(json)).toList();
        print('>>> [ClienteController] Clientes parseados:');
        for (var i = 0; i < clientes.length; i++) {
          print('  [$i] ${clientes[i].toJson()}');
        }
        return clientes;
      } else {
        throw Exception('Erro ao buscar clientes: ${response.statusCode}');
      }
    } catch (e) {
      print('>>> [ClienteController] ERRO ao buscar clientes: $e');
      throw Exception('Erro ao conectar com o servidor: $e');
    }
  }

  Future<List<Cliente>> buscarClientesPorNome(String query) async {
    try {
      print('>>> [ClienteController] Buscando clientes por nome: "$query"');
      final response = await http.get(
        Uri.parse('$baseUrl/clientes/search?q=$query'),
      );

      print('>>> [ClienteController] Status Code: ${response.statusCode}');
      print('>>> [ClienteController] Response Body (JSON BRUTO):');
      print(response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        print(
          '>>> [ClienteController] Número de clientes retornados: ${data.length}',
        );
        final clientes = data.map((json) => Cliente.fromJson(json)).toList();
        print('>>> [ClienteController] Clientes parseados:');
        for (var i = 0; i < clientes.length; i++) {
          print('  [$i] ${clientes[i].toJson()}');
        }
        return clientes;
      } else {
        throw Exception('Erro ao buscar clientes: ${response.statusCode}');
      }
    } catch (e) {
      print('>>> [ClienteController] ERRO ao buscar clientes: $e');
      throw Exception('Erro ao conectar com o servidor: $e');
    }
  }

  Future<void> cadastrarCliente(Map<String, dynamic> cliente) async {
    try {
      print('>>> [ClienteController] Cadastrando cliente...');
      print('>>> [ClienteController] Request Body (JSON):');
      print(json.encode(cliente));

      final response = await http.post(
        Uri.parse('$baseUrl/clientes'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(cliente),
      );

      print('>>> [ClienteController] Status Code: ${response.statusCode}');
      print('>>> [ClienteController] Response Body:');
      print(response.body);

      if (response.statusCode == 409) {
        // Cliente já existe (CPF ou Nome duplicado)
        throw Exception('CONFLICT_409');
      } else if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Erro ao cadastrar cliente: ${response.statusCode}');
      }
      print('>>> [ClienteController] Cliente cadastrado com sucesso!');
    } catch (e) {
      print('>>> [ClienteController] ERRO ao cadastrar cliente: $e');
      throw Exception('Erro ao conectar com o servidor: $e');
    }
  }

  Future<List<HistoricoItem>> getHistoricoCliente(String idCliente) async {
    try {
      print(
        '>>> [ClienteController] Buscando histórico do cliente: $idCliente',
      );
      final response = await http.get(
        Uri.parse('$baseUrl/historico/cliente/$idCliente'),
      );

      print('>>> [ClienteController] Status Code: ${response.statusCode}');
      print('>>> [ClienteController] Response Body (JSON BRUTO):');
      print(response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        print(
          '>>> [ClienteController] Número de itens no histórico: ${data.length}',
        );
        final historico = data
            .map((json) => HistoricoItem.fromJson(json))
            .toList();
        print('>>> [ClienteController] Histórico parseado:');
        for (var i = 0; i < historico.length; i++) {
          print('  [$i] ${historico[i].toJson()}');
        }
        return historico;
      } else {
        throw Exception('Erro ao buscar histórico: ${response.statusCode}');
      }
    } catch (e) {
      print('>>> [ClienteController] ERRO ao buscar histórico: $e');
      throw Exception('Erro ao conectar com o servidor: $e');
    }
  }

  Future<CompraDetalhada> getCompraDetalhes(String idDivida) async {
    try {
      print('\n' + '=' * 80);
      print('>>> [ClienteController.getCompraDetalhes] INICIADO');
      print('>>> [ClienteController] Parâmetro idDivida: $idDivida');
      print(
        '>>> [ClienteController] Tipo do idDivida: ${idDivida.runtimeType}',
      );
      print(
        '>>> [ClienteController] URL completa: $baseUrl/dividas/$idDivida/compra',
      );
      print('=' * 80);

      final response = await http.get(
        Uri.parse('$baseUrl/dividas/$idDivida/compra'),
      );

      print('\n' + '-' * 80);
      print('>>> [ClienteController] RESPOSTA DA API:');
      print('>>> [ClienteController] Status Code: ${response.statusCode}');
      print('>>> [ClienteController] Headers: ${response.headers}');
      print(
        '>>> [ClienteController] Content-Type: ${response.headers['content-type']}',
      );
      print(
        '>>> [ClienteController] Content-Length: ${response.headers['content-length']}',
      );
      print('-' * 80);
      print('>>> [ClienteController] Response Body (JSON BRUTO):');
      print(response.body);
      print('-' * 80 + '\n');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('>>> [ClienteController] JSON parseado com sucesso:');
        print('>>> [ClienteController] Estrutura do JSON: ${data.keys}');
        print('>>> [ClienteController] Criando CompraDetalhada...');

        final compra = CompraDetalhada.fromJson(data);

        print('>>> [ClienteController] CompraDetalhada criada:');
        print('>>> [ClienteController] - idCompra: ${compra.idCompra}');
        print('>>> [ClienteController] - idCliente: ${compra.idCliente}');
        print('>>> [ClienteController] - valorCompra: ${compra.valorCompra}');
        print('>>> [ClienteController] - dataCompra: ${compra.dataCompra}');
        print(
          '>>> [ClienteController] - quantidade de itens: ${compra.itens.length}',
        );
        print('=' * 80 + '\n');

        return compra;
      } else {
        print('!' * 80);
        print('>>> [ClienteController] ERRO: Status code diferente de 200');
        print(
          '>>> [ClienteController] Status recebido: ${response.statusCode}',
        );
        print('!' * 80 + '\n');
        throw Exception(
          'Erro ao buscar detalhes da compra: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('\n' + '!' * 80);
      print('>>> [ClienteController] EXCEÇÃO CAPTURADA:');
      print('>>> [ClienteController] Tipo: ${e.runtimeType}');
      print('>>> [ClienteController] Mensagem: $e');
      print('>>> [ClienteController] Stack trace:');
      print(StackTrace.current);
      print('!' * 80 + '\n');
      throw Exception('Erro ao conectar com o servidor: $e');
    }
  }

  Future<void> registrarPagamento(Map<String, dynamic> pagamento) async {
    try {
      print('>>> [ClienteController] Registrando pagamento...');
      print('>>> [ClienteController] Dados do pagamento: $pagamento');

      final response = await http.post(
        Uri.parse('$baseUrl/historico/pagamento'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(pagamento),
      );

      print('>>> [ClienteController] Status Code: ${response.statusCode}');
      print('>>> [ClienteController] Response Body: ${response.body}');

      if (response.statusCode == 201) {
        print('>>> [ClienteController] Pagamento registrado com sucesso!');
      } else {
        throw Exception('Erro ao registrar pagamento: ${response.statusCode}');
      }
    } catch (e) {
      print('>>> [ClienteController] ERRO ao registrar pagamento: $e');
      throw Exception('Erro ao conectar com o servidor: $e');
    }
  }

  Future<void> editarCliente(
    String idCliente,
    Map<String, dynamic> dados,
  ) async {
    try {
      print('>>> [ClienteController] Editando cliente: $idCliente');
      print('>>> [ClienteController] Dados: $dados');

      final response = await http.put(
        Uri.parse('$baseUrl/clientes/$idCliente'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(dados),
      );

      print('>>> [ClienteController] Status Code: ${response.statusCode}');
      print('>>> [ClienteController] Response Body: ${response.body}');

      if (response.statusCode == 409) {
        // Cliente já existe (CPF ou Nome duplicado)
        throw Exception('CONFLICT_409');
      } else if (response.statusCode != 200) {
        throw Exception('Erro ao editar cliente: ${response.statusCode}');
      }
      print('>>> [ClienteController] Cliente editado com sucesso!');
    } catch (e) {
      print('>>> [ClienteController] ERRO ao editar cliente: $e');
      if (e.toString().contains('CONFLICT_409')) {
        rethrow;
      }
      throw Exception('Erro ao conectar com o servidor: $e');
    }
  }

  Future<void> deletarCliente(String idCliente) async {
    try {
      print('>>> [ClienteController] Deletando cliente: $idCliente');

      final response = await http.delete(
        Uri.parse('$baseUrl/clientes/$idCliente'),
      );

      print('>>> [ClienteController] Status Code: ${response.statusCode}');
      print('>>> [ClienteController] Response Body: ${response.body}');

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Erro ao deletar cliente: ${response.statusCode}');
      }
      print('>>> [ClienteController] Cliente deletado com sucesso!');
    } catch (e) {
      print('>>> [ClienteController] ERRO ao deletar cliente: $e');
      throw Exception('Erro ao conectar com o servidor: $e');
    }
  }
}
