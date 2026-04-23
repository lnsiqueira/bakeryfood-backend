// lib/data/app_state.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import '../models/empresa.dart';
import '../models/estoque.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  // Auth
  Usuario? usuarioLogado;
  Empresa? empresaAtual;
  Unidade? unidadeAtual;

  // Dados
  List<Empresa> empresas = [];
  List<Unidade> unidades = [];
  List<Usuario> usuarios = [];
  List<Categoria> categorias = [];
  List<Produto> produtos = [];
  List<ItemEstoque> estoque = [];
  List<Fornecedor> fornecedores = [];
  List<Requisicao> requisicoes = [];
  List<PedidoCompra> pedidosCompra = [];
  List<HistoricoPreco> historicoPrecos = [];
  List<ProdutoVenda> produtosVenda = [];
  List<Venda> vendas = [];

  bool _carregado = false;
  bool get carregado => _carregado;

  Future<void> carregarDados() async {
    final empJson = await rootBundle.loadString('assets/json/empresa.json');
    final empData = json.decode(empJson);
    empresas = (empData['empresas'] as List).map((e) => Empresa.fromJson(e)).toList();
    unidades = (empData['unidades'] as List).map((e) => Unidade.fromJson(e)).toList();
    usuarios = (empData['usuarios'] as List).map((e) => Usuario.fromJson(e)).toList();

    final estJson = await rootBundle.loadString('assets/json/estoque.json');
    final estData = json.decode(estJson);
    categorias = (estData['categorias'] as List).map((e) => Categoria.fromJson(e)).toList();
    produtos = (estData['produtos'] as List).map((e) => Produto.fromJson(e)).toList();
    estoque = (estData['estoque'] as List).map((e) => ItemEstoque.fromJson(e)).toList();

    final cmpJson = await rootBundle.loadString('assets/json/compras.json');
    final cmpData = json.decode(cmpJson);
    fornecedores = (cmpData['fornecedores'] as List).map((e) => Fornecedor.fromJson(e)).toList();
    requisicoes = (cmpData['requisicoes'] as List).map((e) => Requisicao.fromJson(e)).toList();
    pedidosCompra = (cmpData['pedidos_compra'] as List).map((e) => PedidoCompra.fromJson(e)).toList();
    historicoPrecos = (cmpData['historico_precos'] as List? ?? [])
        .map((e) => HistoricoPreco.fromJson(e))
        .toList();

    final fisJson = await rootBundle.loadString('assets/json/fiscal.json');
    final fisData = json.decode(fisJson);
    produtosVenda = (fisData['produtos_venda'] as List).map((e) => ProdutoVenda.fromJson(e)).toList();
    vendas = (fisData['vendas'] as List).map((e) => Venda.fromJson(e)).toList();

    _carregado = true;
    notifyListeners();
  }

  // ── Auth ────────────────────────────────────────────────────────────────────

  bool login(String codUsuario, String senha) {
    final u = usuarios.firstWhere(
      (u) => u.codUsuario == codUsuario && u.senha == senha,
      orElse: () => Usuario(codUsuario: '', codEmpresa: '', codUnidade: '', nome: '', perfil: '', senha: ''),
    );
    if (u.codUsuario.isEmpty) return false;
    usuarioLogado = u;
    empresaAtual = empresas.firstWhere((e) => e.codEmpresa == u.codEmpresa);
    unidadeAtual = unidades.firstWhere((un) => un.codUnidade == u.codUnidade);
    notifyListeners();
    return true;
  }

  void logout() {
    usuarioLogado = null;
    empresaAtual = null;
    unidadeAtual = null;
    notifyListeners();
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  Produto? getProduto(String cod) {
    try { return produtos.firstWhere((p) => p.codProduto == cod); } catch (_) { return null; }
  }

  Produto? getProdutoPorBarras(String barras) {
    try { return produtos.firstWhere((p) => p.codigoBarras == barras); } catch (_) { return null; }
  }

  Fornecedor? getFornecedor(String cod) {
    try { return fornecedores.firstWhere((f) => f.codFornecedor == cod); } catch (_) { return null; }
  }

  String getNomeUsuario(String cod) {
    try { return usuarios.firstWhere((u) => u.codUsuario == cod).nome; } catch (_) { return cod; }
  }

  List<ItemEstoque> get estoqueUnidadeAtual =>
      estoque.where((e) => e.codUnidade == unidadeAtual?.codUnidade).toList();

  List<ItemEstoque> get itensAbaixoMinimo =>
      estoqueUnidadeAtual.where((e) => e.status != StatusEstoque.normal).toList();

  List<Requisicao> get requisicoesPendentes =>
      requisicoes.where((r) => r.codUnidade == unidadeAtual?.codUnidade && r.status == 'pendente').toList();

  List<PedidoCompra> get pedidosEmAberto =>
      pedidosCompra.where((p) => p.codUnidade == unidadeAtual?.codUnidade && p.status != 'recebido' && p.status != 'cancelado').toList();

  double get totalVendasHoje {
    final hoje = DateTime.now();
    return vendas
        .where((v) => v.codUnidade == unidadeAtual?.codUnidade &&
            v.dataVenda.year == hoje.year &&
            v.dataVenda.month == hoje.month &&
            v.dataVenda.day == hoje.day)
        .fold(0.0, (s, v) => s + v.total);
  }

  List<HistoricoPreco> getHistoricoPreco(String codProduto) {
    return historicoPrecos
        .where((h) => h.codProduto == codProduto)
        .toList()
      ..sort((a, b) => b.dataCompra.compareTo(a.dataCompra));
  }

  // ── Requisições ─────────────────────────────────────────────────────────────

  /// Confirma entrega parcial ou total de um item. Registra usuário/hora na liberação.
  void confirmarEntregaItem(
      String codRequisicao, String codProduto, double qtdeEntregue) {
    final req = requisicoes.firstWhere((r) => r.codRequisicao == codRequisicao);
    final item = req.itens.firstWhere((i) => i.codProduto == codProduto);
    item.qtdeEntregue = qtdeEntregue;

    // Baixa no estoque
    final est = estoqueUnidadeAtual.firstWhere(
      (e) => e.codProduto == codProduto,
      orElse: () => ItemEstoque(codEstoque: '', codProduto: '', codUnidade: '', qtdeAtual: 0, qtdeMinima: 0, qtdeMaxima: 0, custoMedio: 0),
    );
    if (est.codEstoque.isNotEmpty) {
      est.qtdeAtual = (est.qtdeAtual - qtdeEntregue).clamp(0, double.infinity);
    }

    // Verifica se todos foram atendidos (mesmo que parcialmente marcados como ok)
    final todosAtendidos = req.itens.every((i) => i.qtdeEntregue > 0);
    if (todosAtendidos) {
      req.status = 'entregue';
      req.codUsuarioLiberacao = usuarioLogado?.codUsuario;
      req.dataLiberacao = DateTime.now();
    }
    notifyListeners();
  }

  void liberarRequisicao(String codRequisicao) {
    final req = requisicoes.firstWhere((r) => r.codRequisicao == codRequisicao);
    req.status = 'entregue';
    req.codUsuarioLiberacao = usuarioLogado?.codUsuario;
    req.dataLiberacao = DateTime.now();
    notifyListeners();
  }

  void novaRequisicao(Requisicao req) {
    requisicoes.add(req);
    notifyListeners();
  }

  // ── Compras ─────────────────────────────────────────────────────────────────

  void novoPedidoCompra(PedidoCompra pedido) {
    pedidosCompra.add(pedido);
    notifyListeners();
  }

  /// Registra recebimento e opcionalmente dá entrada no estoque
  void receberPedido({
    required String codPedido,
    required Map<String, double> qtdesRecebidas, // codProduto -> qtde recebida
    required bool darEntradaEstoque,
    String? observacao,
  }) {
    final pedido = pedidosCompra.firstWhere((p) => p.codPedido == codPedido);
    pedido.status = 'recebido';
    pedido.codUsuarioRecebimento = usuarioLogado?.codUsuario;
    pedido.dataRecebimento = DateTime.now();
    pedido.observacaoRecebimento = observacao;

    for (final item in pedido.itens) {
      final qtdeRec = qtdesRecebidas[item.codProduto] ?? item.qtde;
      item.qtdeRecebida = qtdeRec;

      if (darEntradaEstoque) {
        // Atualiza estoque
        final estItem = estoqueUnidadeAtual.firstWhere(
          (e) => e.codProduto == item.codProduto,
          orElse: () => ItemEstoque(codEstoque: '', codProduto: '', codUnidade: '', qtdeAtual: 0, qtdeMinima: 0, qtdeMaxima: 0, custoMedio: 0),
        );
        if (estItem.codEstoque.isNotEmpty) {
          // Custo médio ponderado
          final totalAnterior = estItem.qtdeAtual * estItem.custoMedio;
          final totalNovo = qtdeRec * item.precoUnitario;
          final qtdeTotal = estItem.qtdeAtual + qtdeRec;
          estItem.qtdeAtual = qtdeTotal;
          estItem.custoMedio = qtdeTotal > 0 ? (totalAnterior + totalNovo) / qtdeTotal : item.precoUnitario;
        }

        // Atualiza último valor de compra no produto e grava histórico
        final idx = produtos.indexWhere((p) => p.codProduto == item.codProduto);
        if (idx >= 0) {
          produtos[idx] = produtos[idx].copyWith(ultimoValorCompra: item.precoUnitario);
        }

        historicoPrecos.add(HistoricoPreco(
          codProduto: item.codProduto,
          codFornecedor: pedido.codFornecedor,
          preco: item.precoUnitario,
          dataCompra: DateTime.now(),
          codPedido: codPedido,
        ));
      }
    }
    notifyListeners();
  }

  // ── Cadastros ────────────────────────────────────────────────────────────────

  void adicionarCategoria(String nome) {
    final cod = 'CAT${const Uuid().v4().substring(0, 6).toUpperCase()}';
    categorias.add(Categoria(codCategoria: cod, nome: nome));
    notifyListeners();
  }

  void adicionarProduto(Produto produto) {
    produtos.add(produto);
    // Cria item de estoque zerado para a unidade atual
    if (unidadeAtual != null) {
      estoque.add(ItemEstoque(
        codEstoque: 'EST${const Uuid().v4().substring(0, 6).toUpperCase()}',
        codProduto: produto.codProduto,
        codUnidade: unidadeAtual!.codUnidade,
        qtdeAtual: 0,
        qtdeMinima: 0,
        qtdeMaxima: 999,
        custoMedio: 0,
      ));
    }
    notifyListeners();
  }

  // ── Fiscal ──────────────────────────────────────────────────────────────────

  void novaVenda(Venda venda) {
    vendas.add(venda);
    notifyListeners();
  }

  // ── Estoque — margens por item ───────────────────────────────────────────────

  void atualizarMargensEstoque(String codEstoque, {required double pctCritico, required double pctAlerta}) {
    final item = estoque.firstWhere((e) => e.codEstoque == codEstoque);
    item.pctCritico = pctCritico.clamp(1, 99);
    item.pctAlerta  = pctAlerta.clamp(pctCritico + 1, 99);
    notifyListeners();
  }
}
