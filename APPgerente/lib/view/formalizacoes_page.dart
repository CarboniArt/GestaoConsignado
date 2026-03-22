import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../service/firebase_service.dart';
import 'adicionar_formalizacao_page.dart';

class FormalizacoesPage extends StatefulWidget {
  const FormalizacoesPage({super.key});

  @override
  State<FormalizacoesPage> createState() => _FormalizacoesPageState();
}

class _FormalizacoesPageState extends State<FormalizacoesPage> {
  final FirebaseService _firebaseService = FirebaseService();

  Map<String, Map<String, dynamic>> getStatusConfig() {
    return {
      FirebaseService.STATUS_NAO_INICIADO: {
        'label': 'Não Iniciado',
        'cor': Colors.grey,
        'icone': Icons.hourglass_empty,
      },
      FirebaseService.STATUS_PENDENTE: {
        'label': 'Pendente',
        'cor': Colors.orange,
        'icone': Icons.pending,
      },
      FirebaseService.STATUS_CONCLUIDO: {
        'label': 'Concluído',
        'cor': Colors.green,
        'icone': Icons.check_circle,
      },
      FirebaseService.STATUS_BENEFICIO_BLOQUEADO: {
        'label': 'Benefício Bloqueado',
        'cor': Colors.red,
        'icone': Icons.block,
      },
      FirebaseService.STATUS_DOCUMENTO_ILEGIVEL: {
        'label': 'Documento Ilegível',
        'cor': Colors.red,
        'icone': Icons.document_scanner,
      },
      FirebaseService.STATUS_POLITICA_INTERNA: {
        'label': 'Política Interna',
        'cor': Colors.red,
        'icone': Icons.policy,
      },
    };
  }

  String _formatarCPF(String cpf) {
    if (cpf.length == 11) {
      return '${cpf.substring(0, 3)}.${cpf.substring(3, 6)}.${cpf.substring(6, 9)}-${cpf.substring(9, 11)}';
    }
    return cpf;
  }

  void _showDeleteConfirmation(Map<String, dynamic> formalizacao) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: Text(
          'Deseja realmente excluir a formalização de ${formalizacao['nomeCliente']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              _firebaseService.deleteFormalizacao(formalizacao['id']);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Formalização excluída')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  void _showStatusDialog(Map<String, dynamic> formalizacao) {
    String statusAtual =
        formalizacao['status'] ?? FirebaseService.STATUS_NAO_INICIADO;
    String? statusSelecionado = statusAtual;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Alterar Status'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Cliente: ${formalizacao['nomeCliente']}'),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  value: statusSelecionado,
                  decoration: const InputDecoration(
                    labelText: 'Novo Status',
                    border: OutlineInputBorder(),
                  ),
                  items: getStatusConfig().entries.map((entry) {
                    return DropdownMenuItem(
                      value: entry.key,
                      child: Row(
                        children: [
                          Icon(
                            entry.value['icone'],
                            color: entry.value['cor'],
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(entry.value['label']),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setStateDialog(() {
                      statusSelecionado = value;
                    });
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (statusSelecionado != null &&
                      statusSelecionado != statusAtual) {
                    try {
                      await _firebaseService.alterarStatus(
                        formalizacao['id'],
                        statusSelecionado!,
                      );
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Status atualizado!')),
                      );
                    } catch (e) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Erro: $e')),
                      );
                    }
                  } else {
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                child: const Text('Salvar'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Formalizações'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AdicionarFormalizacaoPage(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Nova Formalização'),
        backgroundColor: Colors.blue,
      ),
      body: StreamBuilder<List<dynamic>>(
        stream: _firebaseService.getAllFormalizacoes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Erro: ${snapshot.error}'),
                ],
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.description_outlined,
                      size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'Nenhuma formalização cadastrada',
                    style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          }

          List<dynamic> formalizacoes = snapshot.data!;
          Map<String, int> contagemStatus = {};

          for (var f in formalizacoes) {
            String status = f['status'] ?? FirebaseService.STATUS_NAO_INICIADO;
            contagemStatus[status] = (contagemStatus[status] ?? 0) + 1;
          }

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: Colors.blue.shade50,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatCard('Total', '${formalizacoes.length}',
                        Icons.description, Colors.blue),
                    _buildStatCard(
                        'Concluídas',
                        '${contagemStatus[FirebaseService.STATUS_CONCLUIDO] ?? 0}',
                        Icons.check_circle,
                        Colors.green),
                    _buildStatCard(
                        'Pendentes',
                        '${contagemStatus[FirebaseService.STATUS_PENDENTE] ?? 0}',
                        Icons.pending,
                        Colors.orange),
                  ],
                ),
              ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: formalizacoes.length,
                  itemBuilder: (context, index) {
                    Map<String, dynamic> formalizacao = formalizacoes[index];
                    String status = formalizacao['status'] ??
                        FirebaseService.STATUS_NAO_INICIADO;
                    Map<String, dynamic> statusConfig =
                        getStatusConfig()[status]!;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 6),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      (statusConfig['cor'] as Color)
                                          .withOpacity(0.2),
                                  child: Icon(
                                    statusConfig['icone'],
                                    color: statusConfig['cor'],
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        formalizacao['nomeCliente'] ??
                                            'Sem nome',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      Text(
                                        'CPF: ${_formatarCPF(formalizacao['cpf'] ?? '')}',
                                        style: TextStyle(
                                            color: Colors.grey.shade700),
                                      ),
                                    ],
                                  ),
                                ),
                                InkWell(
                                  onTap: () => _showStatusDialog(formalizacao),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: (statusConfig['cor'] as Color)
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: (statusConfig['cor'] as Color)
                                            .withOpacity(0.3),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          statusConfig['label']
                                              .toString()
                                              .toUpperCase(),
                                          style: TextStyle(
                                            color: statusConfig['cor'],
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Icon(
                                          Icons.edit,
                                          size: 14,
                                          color: statusConfig['cor'],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.link,
                                      size: 16, color: Colors.grey.shade600),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      formalizacao['linkFormalizacao'] ?? '',
                                      style: TextStyle(
                                        color: Colors.blue.shade700,
                                        fontSize: 12,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            AdicionarFormalizacaoPage(
                                                formalizacao: formalizacao),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.edit, size: 18),
                                  label: const Text('Editar'),
                                ),
                                TextButton.icon(
                                  onPressed: () =>
                                      _showDeleteConfirmation(formalizacao),
                                  icon: const Icon(Icons.delete,
                                      size: 18, color: Colors.red),
                                  label: const Text('Excluir',
                                      style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
