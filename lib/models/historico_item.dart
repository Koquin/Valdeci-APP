class HistoricoItem {
  final String idHistorico;
  final String tipo; // "compra_fiada" ou "pagamento"
  final String dataHistorico;
  final double valor;
  final String? assinatura; // base64 string, pode ser null para pagamentos
  final String? idDivida; // para navegação

  HistoricoItem({
    required this.idHistorico,
    required this.tipo,
    required this.dataHistorico,
    required this.valor,
    this.assinatura,
    this.idDivida,
  });

  factory HistoricoItem.fromJson(Map<String, dynamic> json) {
    return HistoricoItem(
      idHistorico: json['id']?.toString() ?? '',
      tipo: json['tipo'] ?? '',
      dataHistorico:
          json['data']?.toString() ?? json['data_historico']?.toString() ?? '',
      valor: (json['valor'] ?? 0).toDouble(),
      assinatura: json['assinatura'],
      idDivida: json['id_divida']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': idHistorico,
      'tipo': tipo,
      'data_historico': dataHistorico,
      'valor': valor,
      'assinatura': assinatura,
      'id_divida': idDivida,
    };
  }
}
