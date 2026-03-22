import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cliente.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createUsuario(
      String uid, String nome, String email, String tipo) {
    return _firestore.collection('usuarios').doc(uid).set({
      'nome': nome,
      'email': email,
      'tipo': tipo,
      'dataCriacao': Timestamp.now(),
    });
  }

  Future<Usuario?> getUsuario(String uid) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('usuarios').doc(uid).get();
      if (doc.exists) {
        return Usuario.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Erro ao buscar usuário: $e');
      return null;
    }
  }

  Stream<List<Usuario>> getVendedoras() {
    return _firestore
        .collection('usuarios')
        .where('tipo', isEqualTo: 'vendedora')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Usuario.fromFirestore(doc)).toList());
  }

  Future<void> createCliente(Cliente cliente) {
    return _firestore.collection('clientes').add(cliente.toMap());
  }

  Future<void> updateCliente(String clienteId, Map<String, dynamic> data) {
    return _firestore.collection('clientes').doc(clienteId).update(data);
  }

  Future<void> deleteCliente(String clienteId) {
    return _firestore.collection('clientes').doc(clienteId).delete();
  }

  Stream<List<Cliente>> getAllClientes() {
    return _firestore.collection('clientes').snapshots().map((snapshot) {
      List<Cliente> clientes =
          snapshot.docs.map((doc) => Cliente.fromFirestore(doc)).toList();
      clientes.sort((a, b) => b.dataCriacao.compareTo(a.dataCriacao));
      return clientes;
    });
  }


  Stream<List<Cliente>> getClientesByVendedora(String vendedoraId) {
    return _firestore
        .collection('clientes')
        .where('vendedoraId', isEqualTo: vendedoraId)
        .snapshots()
        .map((snapshot) {
      List<Cliente> clientes =
          snapshot.docs.map((doc) => Cliente.fromFirestore(doc)).toList();
      clientes.sort((a, b) => b.dataCriacao.compareTo(a.dataCriacao));
      return clientes;
    });
  }


  Stream<List<Cliente>> getClientesPendentes(String vendedoraId) {
    return _firestore
        .collection('clientes')
        .where('vendedoraId', isEqualTo: vendedoraId)
        .where('status', isEqualTo: 'pendente')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Cliente.fromFirestore(doc)).toList());
  }

  Future<int> countClientesFormalizados({String? vendedoraId}) async {
    Query query = _firestore
        .collection('clientes')
        .where('status', isEqualTo: 'formalizado');

    if (vendedoraId != null) {
      query = query.where('vendedoraId', isEqualTo: vendedoraId);
    }

    QuerySnapshot snapshot = await query.get();
    return snapshot.docs.length;
  }

  Future<void> marcarNotificacaoEnviada(String clienteId) {
    return _firestore.collection('clientes').doc(clienteId).update({
      'notificacaoEnviada': true,
    });
  }


  Future<void> createFormalizacao(Map<String, dynamic> dados) {
    dados['status'] = STATUS_NAO_INICIADO;
    dados['dataCriacao'] = Timestamp.now();
    dados['primeiroAcesso'] = false;
    return _firestore.collection('formalizacoes').add(dados);
  }

  Future<void> updateFormalizacao(
      String formalizacaoId, Map<String, dynamic> data) {
    return _firestore
        .collection('formalizacoes')
        .doc(formalizacaoId)
        .update(data);
  }

  Future<void> deleteFormalizacao(String formalizacaoId) {
    return _firestore.collection('formalizacoes').doc(formalizacaoId).delete();
  }


  Stream<List<dynamic>> getAllFormalizacoes() {
    return _firestore.collection('formalizacoes').snapshots().map((snapshot) {
      List<dynamic> formalizacoes = snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
      formalizacoes.sort((a, b) => (b['dataCriacao'] as Timestamp)
          .compareTo(a['dataCriacao'] as Timestamp));
      return formalizacoes;
    });
  }

  Future<Map<String, dynamic>?> getFormalizacaoByCPF(String cpf) async {
    try {
      String cpfLimpo = cpf.replaceAll(RegExp(r'[^\d]'), '');

      QuerySnapshot snapshot = await _firestore
          .collection('formalizacoes')
          .where('cpf', isEqualTo: cpfLimpo)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        Map<String, dynamic> data =
            snapshot.docs.first.data() as Map<String, dynamic>;
        data['id'] = snapshot.docs.first.id;
        return data;
      }
      return null;
    } catch (e) {
      print('Erro ao buscar formalização: $e');
      return null;
    }
  }

 
  Future<void> alternarStatusFormalizacao(
      String formalizacaoId, bool formalizado) {
    Map<String, dynamic> updateData = {
      'formalizado': formalizado,
    };

    if (formalizado) {
      updateData['dataFormalizacao'] = Timestamp.now();
    } else {

      updateData['dataFormalizacao'] = FieldValue.delete();
    }

    return _firestore
        .collection('formalizacoes')
        .doc(formalizacaoId)
        .update(updateData);
  }

  Future<void> updateMeta(double valorMeta) {
    return _firestore.collection('configuracoes').doc('meta').set({
      'valor': valorMeta,
      'dataAtualizacao': Timestamp.now(),
    });
  }

  Future<double> getMeta() async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('configuracoes').doc('meta').get();
      if (doc.exists) {
        return (doc.data() as Map<String, dynamic>)['valor']?.toDouble() ?? 0;
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }


  static const String STATUS_NAO_INICIADO = 'nao_iniciado';
  static const String STATUS_PENDENTE = 'pendente';
  static const String STATUS_CONCLUIDO = 'concluido';
  static const String STATUS_BENEFICIO_BLOQUEADO = 'beneficio_bloqueado';
  static const String STATUS_DOCUMENTO_ILEGIVEL = 'documento_ilegivel';
  static const String STATUS_POLITICA_INTERNA = 'politica_interna';

  Future<void> alterarStatus(String formalizacaoId, String novoStatus) {
    Map<String, dynamic> updateData = {
      'status': novoStatus,
      'dataUltimaAtualizacao': Timestamp.now(),
    };


    if (novoStatus == STATUS_CONCLUIDO) {
      updateData['dataFormalizacao'] = Timestamp.now();
    }

    return _firestore
        .collection('formalizacoes')
        .doc(formalizacaoId)
        .update(updateData);
  }
}
