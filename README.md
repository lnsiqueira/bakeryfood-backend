# 🥐 PadariaSys — Sistema de Gestão de Padarias (Flutter Web)

Sistema modular de gestão para redes de padarias, com suporte multi-empresa e multi-unidade.

---

## 🏗️ Estrutura do Projeto

```
padaria_sys/
├── assets/
│   └── json/                  # Dados simulados (substituir por APIs)
│       ├── empresa.json        # Empresas, unidades, usuários
│       ├── estoque.json        # Categorias, produtos, estoque
│       ├── compras.json        # Fornecedores, requisições, pedidos
│       └── fiscal.json         # Produtos de venda, vendas, caixa
│
├── lib/
│   ├── main.dart               # Entry point
│   ├── data/
│   │   └── app_state.dart      # Provider global (estado + lógica)
│   ├── models/
│   │   ├── empresa.dart        # Empresa, Unidade, Usuario
│   │   ├── estoque.dart        # Categoria, Produto, ItemEstoque
│   │   └── models.dart         # Requisicao, Compras, Fiscal
│   ├── theme/
│   │   └── app_theme.dart      # Tema dark premium (âmbar dourado)
│   ├── widgets/
│   │   └── shared_widgets.dart # KpiCard, StatusBadge, EmptyState...
│   └── screens/
│       ├── login_screen.dart
│       ├── main_scaffold.dart  # Sidebar + navegação
│       ├── dashboard/          # KPIs, alertas estoque, últimas vendas
│       ├── estoque/            # Tabela estoque + indicadores de nível
│       ├── requisicoes/        # Fluxo confeiteiro → estoquista
│       ├── compras/            # Pedidos de compra + fornecedores
│       ├── fiscal/             # Vendas + breakdown por pagamento
│       └── cadastros/          # Produtos, usuários, unidades, empresas
```

---

## 🚀 Como Executar

### Pré-requisitos
- Flutter SDK ≥ 3.0.0
- Chrome ou outro navegador moderno

### Passos

```bash
# 1. Instalar dependências
flutter pub get

# 2. Rodar em modo web (desenvolvimento)
flutter run -d chrome

# 3. Build para produção
flutter build web --release
```

---

## 👥 Usuários de Teste

| Código | Nome | Perfil | Senha |
|--------|------|--------|-------|
| USR001 | Carlos Confeiteiro | confeiteiro | 1234 |
| USR002 | Ana Estoquista | estoquista | 1234 |
| USR003 | Roberto Gerente | gerente | 1234 |
| USR004 | Julia Compras | compras | 1234 |

---

## 🧩 Módulos

### 1. Dashboard
- KPIs: vendas do dia, alertas de estoque, requisições pendentes, pedidos em aberto
- **Painel de alertas** com itens abaixo do estoque mínimo (normal / alerta / crítico)
- Últimas vendas

### 2. Estoque
- Visualização completa do estoque da unidade
- Filtro por status (Normal / Alerta / Crítico)
- Barra de nível visual por item (qtde_atual / qtde_maxima)
- Destaque automático para itens abaixo do mínimo

### 3. Requisições
- **Confeiteiro**: cria requisição com lista de produtos e quantidades
- **Estoquista**: visualiza requisições pendentes, confirma entrega item a item (simula "bipagem")
- Controle automático: baixa no estoque ao confirmar entrega
- Status: Pendente → Em Separação → Entregue

### 4. Compras
- Criação de pedidos de compra por fornecedor
- Visualização detalhada com valor total
- Cadastro de fornecedores da rede
- Orçamentos por fornecedor (estrutura no JSON)

### 5. Fiscal / Vendas
- PDV simplificado: carrinho de produtos com seletor de forma de pagamento
- Histórico de vendas com filtro por unidade
- KPIs diários (total, nº vendas, ticket médio, maior venda)
- Breakdown por forma de pagamento com barras de percentual

### 6. Cadastros
- Produtos (estoque), Usuários, Unidades, Empresas
- Tabelas paginadas por empresa/unidade

---

## 🏢 Modelo Multi-Empresa / Multi-Unidade

Todos os dados carregam com `cod_empresa` e `cod_unidade`, permitindo:
- Uma empresa com N unidades (lojas)
- Dados completamente isolados por unidade
- Dashboards e relatórios filtrados automaticamente pelo contexto do usuário logado
- Fácil substituição do JSON por chamadas de API REST

---

## 🔄 Substituição dos JSONs por APIs

O `AppState` (`lib/data/app_state.dart`) centraliza todo o carregamento.  
Para migrar para APIs REST:

```dart
// ANTES (JSON local)
final json = await rootBundle.loadString('assets/json/estoque.json');

// DEPOIS (API REST)
final response = await http.get(
  Uri.parse('https://api.padariasys.com.br/v1/estoque?cod_unidade=$codUnidade'),
  headers: {'Authorization': 'Bearer $token'},
);
```

Basta substituir cada bloco de `rootBundle.loadString` pelo `http.get` equivalente.

---

## 🗺️ Próximos Módulos Sugeridos

| Módulo | Descrição |
|--------|-----------|
| **Produção / Fichas Técnicas** | Receitas com lista de ingredientes e custo de produção |
| **CMV (Custo Merc. Vendida)** | Controle de margem por produto |
| **Relatórios Gerenciais** | Exportação PDF/Excel por período |
| **NF-e / SAT** | Integração fiscal com emissão de cupom |
| **RH / Escala** | Controle de jornada e escala de funcionários |
| **Manutenção** | Checklist de equipamentos (forno, câmara fria) |
| **App Mobile** | Versão iOS/Android para o confeiteiro fazer requisições |

---

## 🎨 Design

Tema dark premium com paleta âmbar-dourada:
- Background: `#0F1117`
- Surface: `#1A1D27`
- Primary (âmbar): `#E8A838`
- Fontes: Playfair Display (títulos) + Poppins (corpo)
