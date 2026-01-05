import 'package:flutter/material.dart';
import '../models/compra.dart';

/// Singleton que gerencia o estado global do app
/// Permite que qualquer tela possa solicitar o refresh da lista de clientes
/// e guardar dados temporários como a compra atual
class AppState {
  // === PARTE 1: CONSTRUTOR PRIVADO ===
  // O construtor é privado (tem _ na frente)
  // Isso impede que alguém faça: AppState() para criar uma nova instância
  AppState._();

  // === PARTE 2: INSTÂNCIA ÚNICA ===
  // Esta é a ÚNICA instância que existirá em toda a aplicação
  // static = pertence à classe, não a objetos
  // final = não pode ser mudada depois de criada
  static final AppState _instance = AppState._();

  // === PARTE 3: GETTER DA INSTÂNCIA ===
  // Quando você faz AppState.instance, você sempre recebe a mesma instância
  // É como se fosse um "ponto de acesso global" para o singleton
  static AppState get instance => _instance;

  // === PARTE 4: CALLBACK DE REFRESH ===
  // Esta variável guarda uma função que será definida pela MainScreen
  // Inicialmente é null porque a MainScreen ainda não registrou a função
  VoidCallback? _refreshClientesCallback;

  // === PARTE 5: COMPRA ATUAL ===
  // Guarda a compra que está sendo processada (para compra fiada)
  // Permite que os dados não sejam perdidos ao navegar entre telas
  Compra? _compraAtual;

  // === MÉTODO PARA REGISTRAR A FUNÇÃO ===
  // A MainScreen vai chamar este método para "registrar" como fazer o refresh
  void registerRefreshClientes(VoidCallback callback) {
    _refreshClientesCallback = callback;
  }

  // === MÉTODO PARA EXECUTAR O REFRESH ===
  // Qualquer tela (como AssinaturaScreen) pode chamar este método
  // Ele vai executar a função que a MainScreen registrou
  void refreshClientes() {
    if (_refreshClientesCallback != null) {
      _refreshClientesCallback!();
    }
  }

  // === MÉTODOS PARA GERENCIAR A COMPRA ATUAL ===

  // Salva a compra atual (chamado pela NovaCompraScreen ao clicar em FIADA)
  void setCompraAtual(Compra compra) {
    _compraAtual = compra;
    print(
      '>>> [AppState] Compra salva: ${compra.itens.length} itens, R\$ ${compra.valorCompra}',
    );
  }

  // Busca a compra atual (usado pela AssinaturaScreen)
  Compra? getCompraAtual() {
    print(
      '>>> [AppState] Compra recuperada: ${_compraAtual?.itens.length ?? 0} itens',
    );
    return _compraAtual;
  }

  // Limpa a compra atual (chamado após confirmar ou cancelar)
  void limparCompraAtual() {
    print('>>> [AppState] Compra limpa');
    _compraAtual = null;
  }
}
