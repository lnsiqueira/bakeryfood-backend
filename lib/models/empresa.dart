// lib/models/empresa.dart

class Empresa {
  final String codEmpresa;
  final String nome;
  final String cnpj;

  Empresa({required this.codEmpresa, required this.nome, required this.cnpj});

  factory Empresa.fromJson(Map<String, dynamic> j) => Empresa(
        codEmpresa: j['cod_empresa'],
        nome: j['nome'],
        cnpj: j['cnpj'],
      );
}

class Unidade {
  final String codUnidade;
  final String codEmpresa;
  final String nome;
  final String endereco;

  Unidade({
    required this.codUnidade,
    required this.codEmpresa,
    required this.nome,
    required this.endereco,
  });

  factory Unidade.fromJson(Map<String, dynamic> j) => Unidade(
        codUnidade: j['cod_unidade'],
        codEmpresa: j['cod_empresa'],
        nome: j['nome'],
        endereco: j['endereco'],
      );
}

class Usuario {
  final String codUsuario;
  final String codEmpresa;
  final String codUnidade;
  final String nome;
  final String perfil;
  final String senha;

  Usuario({
    required this.codUsuario,
    required this.codEmpresa,
    required this.codUnidade,
    required this.nome,
    required this.perfil,
    required this.senha,
  });

  factory Usuario.fromJson(Map<String, dynamic> j) => Usuario(
        codUsuario: j['cod_usuario'],
        codEmpresa: j['cod_empresa'],
        codUnidade: j['cod_unidade'],
        nome: j['nome'],
        perfil: j['perfil'],
        senha: j['senha'],
      );

  String get perfilLabel {
    switch (perfil) {
      case 'gerente':
        return 'Gerente';
      case 'confeiteiro':
        return 'Confeiteiro';
      case 'estoquista':
        return 'Estoquista';
      case 'compras':
        return 'Compras';
      default:
        return perfil;
    }
  }
}
