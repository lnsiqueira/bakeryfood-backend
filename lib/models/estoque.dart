// lib/models/estoque.dart

class Categoria {
  final String codCategoria;
  final String nome;

  Categoria({required this.codCategoria, required this.nome});

  factory Categoria.fromJson(Map<String, dynamic> j) =>
      Categoria(codCategoria: j['cod_categoria'], nome: j['nome']);
}

// Tipos de unidade de medida disponíveis
const List<String> tiposUnidade = [
  'kg', 'g', 'L', 'ml', 'un', 'dz', 'cx', 'pct', 'saco', 'lata'
];

class Produto {
  final String codProduto;
  final String codEmpresa;
  final String nome;
  final String unidade;
  final String codCategoria;
  final String codFornecedor;
  final String? codigoBarras;
  final double? ultimoValorCompra;

  Produto({
    required this.codProduto,
    required this.codEmpresa,
    required this.nome,
    required this.unidade,
    required this.codCategoria,
    required this.codFornecedor,
    this.codigoBarras,
    this.ultimoValorCompra,
  });

  factory Produto.fromJson(Map<String, dynamic> j) => Produto(
        codProduto: j['cod_produto'],
        codEmpresa: j['cod_empresa'],
        nome: j['nome'],
        unidade: j['unidade'],
        codCategoria: j['cod_categoria'],
        codFornecedor: j['cod_fornecedor'],
        codigoBarras: j['codigo_barras'],
        ultimoValorCompra: j['ultimo_valor_compra'] != null
            ? (j['ultimo_valor_compra'] as num).toDouble()
            : null,
      );

  Produto copyWith({double? ultimoValorCompra, String? codFornecedor}) => Produto(
        codProduto: codProduto,
        codEmpresa: codEmpresa,
        nome: nome,
        unidade: unidade,
        codCategoria: codCategoria,
        codFornecedor: codFornecedor ?? this.codFornecedor,
        codigoBarras: codigoBarras,
        ultimoValorCompra: ultimoValorCompra ?? this.ultimoValorCompra,
      );
}

enum StatusEstoque { normal, alerta, critico }

/// Cada item de estoque possui margens percentuais individuais que definem as faixas de status.
///
/// A lógica é baseada no percentual de ocupação: qtdeAtual / qtdeMaxima.
///
///   ┌──────────────────────────────────────────────────────┐
///   │  0%           pctCritico       pctAlerta         100%│
///   │  [  CRÍTICO  ][    ALERTA     ][      NORMAL       ] │
///   └──────────────────────────────────────────────────────┘
///
/// Exemplo padrão: pctCritico = 10%, pctAlerta = 30%
///   • qtde ≤ 10% da máxima  → CRÍTICO  (vermelho)
///   • qtde ≤ 30% da máxima  → ALERTA   (âmbar)
///   • qtde >  30% da máxima → NORMAL   (verde)
class ItemEstoque {
  final String codEstoque;
  final String codProduto;
  final String codUnidade;
  double qtdeAtual;
  final double qtdeMinima;  // mantido para referência absoluta
  final double qtdeMaxima;
  double custoMedio;

  /// Percentual da qtde_maxima abaixo do qual o status vira CRÍTICO (0–100).
  double pctCritico;

  /// Percentual da qtde_maxima abaixo do qual o status vira ALERTA (0–100).
  /// Deve ser >= pctCritico.
  double pctAlerta;

  ItemEstoque({
    required this.codEstoque,
    required this.codProduto,
    required this.codUnidade,
    required this.qtdeAtual,
    required this.qtdeMinima,
    required this.qtdeMaxima,
    required this.custoMedio,
    this.pctCritico = 10.0,
    this.pctAlerta = 30.0,
  });

  factory ItemEstoque.fromJson(Map<String, dynamic> j) => ItemEstoque(
        codEstoque: j['cod_estoque'],
        codProduto: j['cod_produto'],
        codUnidade: j['cod_unidade'],
        qtdeAtual: (j['qtde_atual'] as num).toDouble(),
        qtdeMinima: (j['qtde_minima'] as num).toDouble(),
        qtdeMaxima: (j['qtde_maxima'] as num).toDouble(),
        custoMedio: (j['custo_medio'] as num).toDouble(),
        pctCritico: (j['pct_critico'] as num? ?? 10).toDouble(),
        pctAlerta: (j['pct_alerta'] as num? ?? 30).toDouble(),
      );

  /// 0.0 → 1.0 baseado em qtdeAtual / qtdeMaxima
  double get percentual =>
      qtdeMaxima > 0 ? (qtdeAtual / qtdeMaxima).clamp(0.0, 1.0) : 0.0;

  /// Percentual como 0–100 para comparação com as margens
  double get percentualPct => percentual * 100;

  /// Qtde limite para crítico (valor absoluto)
  double get limCritico => qtdeMaxima * pctCritico / 100;

  /// Qtde limite para alerta (valor absoluto)
  double get limAlerta => qtdeMaxima * pctAlerta / 100;

  StatusEstoque get status {
    if (qtdeMaxima <= 0) return StatusEstoque.normal;
    if (percentualPct <= pctCritico) return StatusEstoque.critico;
    if (percentualPct <= pctAlerta) return StatusEstoque.alerta;
    return StatusEstoque.normal;
  }

  String get statusLabel {
    switch (status) {
      case StatusEstoque.critico: return 'Crítico';
      case StatusEstoque.alerta:  return 'Alerta';
      case StatusEstoque.normal:  return 'Normal';
    }
  }
}
