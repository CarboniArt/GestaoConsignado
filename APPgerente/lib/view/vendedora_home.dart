import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/cliente.dart';
import '../service/firebase_service.dart';

class VendedoraHome extends StatefulWidget {
  final Usuario usuario;

  const VendedoraHome({super.key, required this.usuario});

  @override
  State<VendedoraHome> createState() => _VendedoraHomeState();
}

class _VendedoraHomeState extends State<VendedoraHome> {
  final FirebaseService _firebaseService = FirebaseService();
  final double valorPorCartao = 200.0;

  void _signOut() async {
    await FirebaseAuth.instance.signOut();
  }

  Future<void> _abrirWhatsApp(String telefone, String nomeCliente) async {
    String phoneNumber = telefone.replaceAll(RegExp(r'[^\d]'), '');

    if (!phoneNumber.startsWith('55')) {
      phoneNumber = '55$phoneNumber';
    }

    String mensagem = Uri.encodeComponent(
      'Olá $nomeCliente me chamo Beatriz falo do banco BMG , como Ja tinhamos conversado por telefone sobre o cartão que o senhor tem liberado junto ao banco , esta pendente a formalização do seu contrato , ficou alguma duvida ?',
    );

    final Uri whatsappAppUri = Uri.parse(
      'whatsapp://send?phone=$phoneNumber&text=$mensagem',
    );
    final Uri whatsappWebUri = Uri.parse(
      'https://wa.me/$phoneNumber?text=$mensagem',
    );

    try {
      bool canLaunchApp = await canLaunchUrl(whatsappAppUri);

      if (canLaunchApp) {
        await launchUrl(whatsappAppUri, mode: LaunchMode.externalApplication);
      } else {
        bool canLaunchWeb = await canLaunchUrl(whatsappWebUri);

        if (canLaunchWeb) {
          await launchUrl(whatsappWebUri, mode: LaunchMode.externalApplication);
        } else {
          if (mounted) {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('WhatsApp não encontrado'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Telefone: $phoneNumber'),
                    const SizedBox(height: 8),
                    const Text('Opções:'),
                    const Text('1. Instale o WhatsApp'),
                    const Text('2. Ou ligue diretamente'),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Fechar'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      final Uri telUri = Uri.parse('tel:$phoneNumber');
                      if (await canLaunchUrl(telUri)) {
                        await launchUrl(telUri);
                      }
                      Navigator.pop(context);
                    },
                    child: const Text('Ligar'),
                  ),
                ],
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Erro'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Não foi possível abrir o WhatsApp'),
                const SizedBox(height: 8),
                Text('Telefone: $phoneNumber'),
                const SizedBox(height: 8),
                Text('Erro: $e', style: const TextStyle(fontSize: 12)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Olá, ${widget.usuario.nome}'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.pending), text: 'Pendentes'),
              Tab(icon: Icon(Icons.check_circle), text: 'Formalizados'),
              Tab(icon: Icon(Icons.list), text: 'Todos'),
            ],
          ),
          actions: [
            IconButton(icon: const Icon(Icons.logout), onPressed: _signOut),
          ],
        ),
        body: StreamBuilder<List<Cliente>>(
          stream: _firebaseService.getClientesByVendedora(widget.usuario.id),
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
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {});
                      },
                      child: const Text('Tentar Novamente'),
                    ),
                  ],
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.folder_open, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'Nenhum cliente cadastrado',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            List<Cliente> clientes = snapshot.data!;
            List<Cliente> pendentes = clientes
                .where((c) => c.status == 'pendente')
                .toList();
            List<Cliente> formalizados = clientes
                .where((c) => c.status == 'formalizado')
                .toList();

            double minhaReceita = formalizados.length * valorPorCartao;

            return Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  color: Colors.blue.shade50,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatColumn(
                            'Minha Receita',
                            'R\$ ${minhaReceita.toStringAsFixed(2)}',
                            Icons.attach_money,
                            Colors.green,
                          ),
                          _buildStatColumn(
                            'Formalizados',
                            '${formalizados.length}',
                            Icons.check_circle,
                            Colors.green,
                          ),
                          _buildStatColumn(
                            'Pendentes',
                            '${pendentes.length}',
                            Icons.pending,
                            Colors.orange,
                          ),
                        ],
                      ),
                      if (pendentes.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.notifications_active,
                                color: Colors.orange,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Você tem ${pendentes.length} cliente(s) pendente(s)! Entre em contato.',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildClientesList(pendentes, mostrarBotaoWhatsApp: true),
                      _buildClientesList(formalizados),
                      _buildClientesList(clientes),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatColumn(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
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

  Widget _buildClientesList(
    List<Cliente> clientes, {
    bool mostrarBotaoWhatsApp = false,
  }) {
    if (clientes.isEmpty) {
      return const Center(child: Text('Nenhum cliente nesta categoria'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: clientes.length,
      itemBuilder: (context, index) {
        Cliente cliente = clientes[index];
        return _buildClienteCard(cliente, mostrarBotaoWhatsApp);
      },
    );
  }

  Widget _buildClienteCard(Cliente cliente, bool mostrarBotaoWhatsApp) {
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

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: statusColor.withOpacity(0.2),
                  child: Icon(statusIcon, color: statusColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cliente.nome,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        cliente.telefone,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    cliente.status.toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            if (cliente.observacao != null && cliente.observacao!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          cliente.observacao!,
                          style: TextStyle(color: Colors.grey[700]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (mostrarBotaoWhatsApp && cliente.status == 'pendente')
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        _abrirWhatsApp(cliente.telefone, cliente.nome),
                    icon: const Icon(Icons.message, size: 18),
                    label: const Text('Contatar via WhatsApp'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
