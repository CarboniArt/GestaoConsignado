import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/cliente.dart';
import '../service/firebase_service.dart';
import 'adicionar_cliente_page.dart';
import 'formalizacoes_page.dart';

class GestorHome extends StatefulWidget {
  final Usuario usuario;

  const GestorHome({super.key, required this.usuario});

  @override
  State<GestorHome> createState() => _GestorHomeState();
}

class _GestorHomeState extends State<GestorHome> {
  final FirebaseService _firebaseService = FirebaseService();
  final TextEditingController _metaController = TextEditingController();

  double meta = 0;
  final double valorPorCartao = 200.0;

  @override
  void initState() {
    super.initState();
    _loadMeta();
  }

  void _loadMeta() async {
    double metaAtual = await _firebaseService.getMeta();
    setState(() {
      meta = metaAtual;
    });
  }

  void _updateMeta() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Definir Meta'),
        content: TextField(
          controller: _metaController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: 'Digite a meta em reais',
            prefixText: 'R\$ ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              double novaMeta = double.tryParse(_metaController.text) ?? 0;
              await _firebaseService.updateMeta(novaMeta);
              setState(() {
                meta = novaMeta;
              });
              _metaController.clear();
              Navigator.pop(context);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  void _signOut() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Painel do Gestor - ${widget.usuario.nome}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.description),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FormalizacoesPage(),
                ),
              );
            },
            tooltip: 'Formalizações',
          ),
          IconButton(
            icon: const Icon(Icons.flag),
            onPressed: _updateMeta,
            tooltip: 'Definir Meta',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _signOut,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AdicionarClientePage(),
            ),
          );
        },
        label: const Text('Novo Cliente'),
        icon: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Cliente>>(
        stream: _firebaseService.getAllClientes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('Nenhum cliente cadastrado'),
            );
          }

          List<Cliente> clientes = snapshot.data!;
          int formalizados =
              clientes.where((c) => c.status == 'formalizado').length;
          int pendentes = clientes.where((c) => c.status == 'pendente').length;
          double receitaAtual = formalizados * valorPorCartao;
          double progressoMeta = meta > 0 ? (receitaAtual / meta) * 100 : 0;

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.blue.shade50,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            'Receita Atual',
                            'R\$ ${receitaAtual.toStringAsFixed(2)}',
                            Icons.attach_money,
                            Colors.green,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildStatCard(
                            'Meta',
                            'R\$ ${meta.toStringAsFixed(2)}',
                            Icons.flag,
                            Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            'Formalizados',
                            '$formalizados',
                            Icons.check_circle,
                            Colors.green,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildStatCard(
                            'Pendentes',
                            '$pendentes',
                            Icons.pending,
                            Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Progresso da Meta: ${progressoMeta.toStringAsFixed(1)}%',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: progressoMeta / 100,
                            minHeight: 10,
                            backgroundColor: Colors.grey.shade300,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              progressoMeta >= 100 ? Colors.green : Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: clientes.length,
                  itemBuilder: (context, index) {
                    Cliente cliente = clientes[index];
                    return _buildClienteCard(cliente);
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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClienteCard(Cliente cliente) {
    Color statusColor;
    IconData statusIcon;

    switch (cliente.status) {
      case 'formalizado':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case 'pendente':
        statusColor = Colors.orange;
        statusIcon = Icons.pending;
        break;
      default:
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
    }

    String dataFormatada =
        DateFormat('dd/MM/yyyy HH:mm').format(cliente.dataCriacao);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: statusColor.withOpacity(0.2),
          child: Icon(statusIcon, color: statusColor),
        ),
        title: Text(
          cliente.nome,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Vendedora: ${cliente.vendedoraNome}'),
            Text('Tel: ${cliente.telefone}'),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  'Cadastrado em: $dataFormatada',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            if (cliente.observacao != null && cliente.observacao!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Obs: ${cliente.observacao}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            if (cliente.status == 'pendente')
              const PopupMenuItem(
                value: 'formalizar',
                child: Row(
                  children: [
                    Icon(Icons.check, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Formalizar'),
                  ],
                ),
              ),
            const PopupMenuItem(
              value: 'editar',
              child: Row(
                children: [
                  Icon(Icons.edit, color: Colors.blue),
                  SizedBox(width: 8),
                  Text('Editar'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'excluir',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Excluir'),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 'formalizar') {
              _firebaseService.updateCliente(cliente.id, {
                'status': 'formalizado',
                'dataFormalizacao': DateTime.now(),
              });
            } else if (value == 'editar') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AdicionarClientePage(cliente: cliente),
                ),
              );
            } else if (value == 'excluir') {
              _showDeleteConfirmation(cliente);
            }
          },
        ),
      ),
    );
  }

  void _showDeleteConfirmation(Cliente cliente) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: Text('Deseja realmente excluir o cliente ${cliente.nome}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              _firebaseService.deleteCliente(cliente.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }
}
