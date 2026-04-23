// lib/models/models.dart

// ─── Requisição ──────────────────────────────────────────────────────────────

class ItemRequisicao {
  final String codProduto;
  final double qtdeSolicitada;
  double qtdeEntregue;
  String? codigoBarras; // código lido na separação

  ItemRequisicao({
    required this.codProduto,
    required this.qtdeSolicitada,
    required this.qtdeEntregue,
    this.codigoBarras,
  });

  factory ItemRequisicao.fromJson(Map<String, dynamic> j) => ItemRequisicao(
        codProduto: j['cod_produto'],
        qtdeSolicitada: (j['qtde_solicitada'] as num).toDouble(),
        qtdeEntregue: (j['qtde_entregue'] as num).toDouble(),
        codigoBarras: j['codigo_barras'],
      );
}

class Requisicao {
  final String codRequisicao;
  final String codEmpresa;
  final String codUnidade;
  final String codUsuarioSolicitante;
  final DateTime dataSolicitacao;
  String status; // pendente | em_separacao | entregue | cancelado
  final String observacao;
  final List<ItemRequisicao> itens;

  // Liberação
  String? codUsuarioLiberacao;
  DateTime? dataLiberacao;

  Requisicao({
    required this.codRequisicao,
    required this.codEmpresa,
    required this.codUnidade,
    required this.codUsuarioSolicitante,
    required this.dataSolicitacao,
    required this.status,
    required this.observacao,
    required this.itens,
    this.codUsuarioLiberacao,
    this.dataLiberacao,
  });

  factory Requisicao.fromJson(Map<String, dynamic> j) => Requisicao(
        codRequisicao: j['cod_requisicao'],
        codEmpresa: j['cod_empresa'],
        codUnidade: j['cod_unidade'],
        codUsuarioSolicitante: j['cod_usuario_solicitante'],
        dataSolicitacao: DateTime.parse(j['data_solicitacao']),
        status: j['status'],
        observacao: j['observacao'] ?? '',
        itens: (j['itens'] as List)
            .map((i) => ItemRequisicao.fromJson(i))
            .toList(),
        codUsuarioLiberacao: j['cod_usuario_liberacao'],
        dataLiberacao: j['data_liberacao'] != null
            ? DateTime.parse(j['data_liberacao'])
            : null,
      );

  String get statusLabel {
    switch (status) {
      case 'pendente':
        return 'Pendente';
      case 'em_separacao':
        return 'Em Separação';
      case 'entregue':
        return 'Entregue';
      case 'cancelado':
        return 'Cancelado';
      default:
        return status;
    }
  }
}

// ─── Fornecedor ──────────────────────────────────────────────────────────────

class Fornecedor {
  final String codFornecedor;
  final String codEmpresa;
  final String nome;
  final String cnpj;
  final String contato;
  final String telefone;

  Fornecedor({
    required this.codFornecedor,
    required this.codEmpresa,
    required this.nome,
    required this.cnpj,
    required this.contato,
    required this.telefone,
  });

  factory Fornecedor.fromJson(Map<String, dynamic> j) => Fornecedor(
        codFornecedor: j['cod_fornecedor'],
        codEmpresa: j['cod_empresa'],
        nome: j['nome'],
        cnpj: j['cnpj'],
        contato: j['contato'],
        telefone: j['telefone'],
      );
}

// ─── Histórico de Preço ──────────────────────────────────────────────────────

class HistoricoPreco {
  final String codProduto;
  final String codFornecedor;
  final double preco;
  final DateTime dataCompra;
  final String codPedido;

  HistoricoPreco({
    required this.codProduto,
    required this.codFornecedor,
    required this.preco,
    required this.dataCompra,
    required this.codPedido,
  });

  factory HistoricoPreco.fromJson(Map<String, dynamic> j) => HistoricoPreco(
        codProduto: j['cod_produto'],
        codFornecedor: j['cod_fornecedor'],
        preco: (j['preco'] as num).toDouble(),
        dataCompra: DateTime.parse(j['data_compra']),
        codPedido: j['cod_pedido'],
      );
}

// ─── Pedido de Compra ─────────────────────────────────────────────────────────

class ItemPedidoCompra {
  final String codProduto;
  final double qtde;
  final double precoUnitario;
  double qtdeRecebida;

  ItemPedidoCompra({
    required this.codProduto,
    required this.qtde,
    required this.precoUnitario,
    this.qtdeRecebida = 0,
  });

  factory ItemPedidoCompra.fromJson(Map<String, dynamic> j) =>
      ItemPedidoCompra(
        codProduto: j['cod_produto'],
        qtde: (j['qtde'] as num).toDouble(),
        precoUnitario: (j['preco_unitario'] as num).toDouble(),
        qtdeRecebida: (j['qtde_recebida'] as num? ?? 0).toDouble(),
      );

  double get total => qtde * precoUnitario;
}

class PedidoCompra {
  final String codPedido;
  final String codEmpresa;
  final String codUnidade;
  final String codFornecedor;
  final String codUsuario;       // quem criou
  final DateTime dataPedido;
  final DateTime dataPrevisao;
  String status; // rascunho | enviado | recebido | cancelado

  // Recebimento
  String? codUsuarioRecebimento;
  DateTime? dataRecebimento;
  String? observacaoRecebimento;

  final List<ItemPedidoCompra> itens;

  PedidoCompra({
    required this.codPedido,
    required this.codEmpresa,
    required this.codUnidade,
    required this.codFornecedor,
    required this.codUsuario,
    required this.dataPedido,
    required this.dataPrevisao,
    required this.status,
    required this.itens,
    this.codUsuarioRecebimento,
    this.dataRecebimento,
    this.observacaoRecebimento,
  });

  factory PedidoCompra.fromJson(Map<String, dynamic> j) => PedidoCompra(
        codPedido: j['cod_pedido'],
        codEmpresa: j['cod_empresa'],
        codUnidade: j['cod_unidade'],
        codFornecedor: j['cod_fornecedor'],
        codUsuario: j['cod_usuario'],
        dataPedido: DateTime.parse(j['data_pedido']),
        dataPrevisao: DateTime.parse(j['data_previsao']),
        status: j['status'],
        itens: (j['itens'] as List)
            .map((i) => ItemPedidoCompra.fromJson(i))
            .toList(),
        codUsuarioRecebimento: j['cod_usuario_recebimento'],
        dataRecebimento: j['data_recebimento'] != null
            ? DateTime.parse(j['data_recebimento'])
            : null,
        observacaoRecebimento: j['observacao_recebimento'],
      );

  double get valorTotal => itens.fold(0, (s, i) => s + i.total);

  String get statusLabel {
    switch (status) {
      case 'rascunho':
        return 'Rascunho';
      case 'enviado':
        return 'Enviado';
      case 'recebido':
        return 'Recebido';
      case 'cancelado':
        return 'Cancelado';
      default:
        return status;
    }
  }
}

// ─── Fiscal ──────────────────────────────────────────────────────────────────

class ProdutoVenda {
  final String codProdutoVenda;
  final String codEmpresa;
  final String nome;
  final double preco;
  final String categoria;
  final bool ativo;

  ProdutoVenda({
    required this.codProdutoVenda,
    required this.codEmpresa,
    required this.nome,
    required this.preco,
    required this.categoria,
    required this.ativo,
  });

  factory ProdutoVenda.fromJson(Map<String, dynamic> j) => ProdutoVenda(
        codProdutoVenda: j['cod_produto_venda'],
        codEmpresa: j['cod_empresa'],
        nome: j['nome'],
        preco: (j['preco'] as num).toDouble(),
        categoria: j['categoria'],
        ativo: j['ativo'],
      );
}

class ItemVenda {
  final String codProdutoVenda;
  final int qtde;
  final double precoUnitario;

  ItemVenda({
    required this.codProdutoVenda,
    required this.qtde,
    required this.precoUnitario,
  });

  factory ItemVenda.fromJson(Map<String, dynamic> j) => ItemVenda(
        codProdutoVenda: j['cod_produto_venda'],
        qtde: j['qtde'],
        precoUnitario: (j['preco_unitario'] as num).toDouble(),
      );

  double get subtotal => qtde * precoUnitario;
}

class Venda {
  final String codVenda;
  final String codEmpresa;
  final String codUnidade;
  final DateTime dataVenda;
  final String formaPagamento;
  final String status;
  final List<ItemVenda> itens;

  Venda({
    required this.codVenda,
    required this.codEmpresa,
    required this.codUnidade,
    required this.dataVenda,
    required this.formaPagamento,
    required this.status,
    required this.itens,
  });

  factory Venda.fromJson(Map<String, dynamic> j) => Venda(
        codVenda: j['cod_venda'],
        codEmpresa: j['cod_empresa'],
        codUnidade: j['cod_unidade'],
        dataVenda: DateTime.parse(j['data_venda']),
        formaPagamento: j['forma_pagamento'],
        status: j['status'],
        itens:
            (j['itens'] as List).map((i) => ItemVenda.fromJson(i)).toList(),
      );

  double get total => itens.fold(0, (s, i) => s + i.subtotal);

  String get formaPagamentoLabel {
    switch (formaPagamento) {
      case 'dinheiro':
        return 'Dinheiro';
      case 'cartao_credito':
        return 'Cartão Crédito';
      case 'cartao_debito':
        return 'Cartão Débito';
      case 'pix':
        return 'PIX';
      default:
        return formaPagamento;
    }
  }
}
