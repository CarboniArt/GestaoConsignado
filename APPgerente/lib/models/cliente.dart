import 'package:cloud_firestore/cloud_firestore.dart';

class Cliente {
  final String id;
  final String nome;
  final String telefone;
  final String vendedoraId;
  final String vendedoraNome;
  final String status;
  final String? observacao;
  final DateTime dataCriacao;
  final DateTime? dataFormalizacao;
  final bool notificacaoEnviada;

  Cliente({
    required this.id,
    required this.nome,
    required this.telefone,
    required this.vendedoraId,
    required this.vendedoraNome,
    required this.status,
    this.observacao,
    required this.dataCriacao,
    this.dataFormalizacao,
    this.notificacaoEnviada = false,
  });

  factory Cliente.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Cliente(
      id: doc.id,
      nome: data['nome'] ?? '',
      telefone: data['telefone'] ?? '',
      vendedoraId: data['vendedoraId'] ?? '',
      vendedoraNome: data['vendedoraNome'] ?? '',
      status: data['status'] ?? 'pendente',
      observacao: data['observacao'],
      dataCriacao: (data['dataCriacao'] as Timestamp).toDate(),
      dataFormalizacao: data['dataFormalizacao'] != null
          ? (data['dataFormalizacao'] as Timestamp).toDate()
          : null,
      notificacaoEnviada: data['notificacaoEnviada'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'telefone': telefone,
      'vendedoraId': vendedoraId,
      'vendedoraNome': vendedoraNome,
      'status': status,
      'observacao': observacao,
      'dataCriacao': Timestamp.fromDate(dataCriacao),
      'dataFormalizacao': dataFormalizacao != null
          ? Timestamp.fromDate(dataFormalizacao!)
          : null,
      'notificacaoEnviada': notificacaoEnviada,
    };
  }
}

class Usuario {
  final String id;
  final String nome;
  final String email;
  final String tipo;

  Usuario({
    required this.id,
    required this.nome,
    required this.email,
    required this.tipo,
  });

  factory Usuario.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Usuario(
      id: doc.id,
      nome: data['nome'] ?? '',
      email: data['email'] ?? '',
      tipo: data['tipo'] ?? 'vendedora',
    );
  }

  Map<String, dynamic> toMap() {
    return {'nome': nome, 'email': email, 'tipo': tipo};
  }
}
