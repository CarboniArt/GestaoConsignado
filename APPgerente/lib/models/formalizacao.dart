import 'package:cloud_firestore/cloud_firestore.dart';

class Formalizacao {
  final String id;
  final String cpf;
  final String linkFormalizacao;
  final String nomeCliente;
  final DateTime dataCriacao;
  final bool formalizado;
  final DateTime? dataFormalizacao;
  final String? observacao;

  Formalizacao({
    required this.id,
    required this.cpf,
    required this.linkFormalizacao,
    required this.nomeCliente,
    required this.dataCriacao,
    this.formalizado = false,
    this.dataFormalizacao,
    this.observacao,
  });

  factory Formalizacao.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Formalizacao(
      id: doc.id,
      cpf: data['cpf'] ?? '',
      linkFormalizacao: data['linkFormalizacao'] ?? '',
      nomeCliente: data['nomeCliente'] ?? '',
      dataCriacao: (data['dataCriacao'] as Timestamp).toDate(),
      formalizado: data['formalizado'] ?? false,
      dataFormalizacao: data['dataFormalizacao'] != null
          ? (data['dataFormalizacao'] as Timestamp).toDate()
          : null,
      observacao: data['observacao'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'cpf': cpf,
      'linkFormalizacao': linkFormalizacao,
      'nomeCliente': nomeCliente,
      'dataCriacao': Timestamp.fromDate(dataCriacao),
      'formalizado': formalizado,
      'dataFormalizacao': dataFormalizacao != null
          ? Timestamp.fromDate(dataFormalizacao!)
          : null,
      'observacao': observacao,
    };
  }

  String get cpfFormatado {
    if (cpf.length != 11) return cpf;
    return '${cpf.substring(0, 3)}.${cpf.substring(3, 6)}.${cpf.substring(6, 9)}-${cpf.substring(9, 11)}';
  }
}
