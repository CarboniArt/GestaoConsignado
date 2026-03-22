import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cliente.dart';
import '../service/firebase_service.dart';

class AdicionarClientePage extends StatefulWidget {
  final Cliente? cliente;

  const AdicionarClientePage({super.key, this.cliente});

  @override
  State<AdicionarClientePage> createState() => _AdicionarClientePageState();
}

class _AdicionarClientePageState extends State<AdicionarClientePage> {
  final FirebaseService _firebaseService = FirebaseService();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _telefoneController = TextEditingController();
  final TextEditingController _observacaoController = TextEditingController();

  String? _vendedoraSelecionadaId;
  String? _vendedoraSelecionadaNome;
  String _statusSelecionado = 'pendente';

  List<Usuario> vendedoras = [];
  bool _carregando = false;

  @override
  void initState() {
    super.initState();
    _loadVendedoras();

    if (widget.cliente != null) {
      _nomeController.text = widget.cliente!.nome;
      _telefoneController.text = widget.cliente!.telefone;
      _observacaoController.text = widget.cliente!.observacao ?? '';
      _vendedoraSelecionadaId = widget.cliente!.vendedoraId;
      _vendedoraSelecionadaNome = widget.cliente!.vendedoraNome;
      _statusSelecionado = widget.cliente!.status;
    }
  }

  void _loadVendedoras() async {
    _firebaseService.getVendedoras().listen((lista) {
      setState(() {
        vendedoras = lista;
      });
    });
  }

  void _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    if (_vendedoraSelecionadaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecione uma vendedora')),
      );
      return;
    }

    setState(() {
      _carregando = true;
    });

    try {
      if (widget.cliente == null) {
        // Criar novo cliente
        Cliente novoCliente = Cliente(
          id: '',
          nome: _nomeController.text.trim(),
          telefone: _telefoneController.text.trim(),
          vendedoraId: _vendedoraSelecionadaId!,
          vendedoraNome: _vendedoraSelecionadaNome!,
          status: _statusSelecionado,
          observacao: _observacaoController.text.trim(),
          dataCriacao: DateTime.now(),
          dataFormalizacao: _statusSelecionado == 'formalizado'
              ? DateTime.now()
              : null,
        );

        await _firebaseService.createCliente(novoCliente);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cliente cadastrado com sucesso!')),
          );
          Navigator.pop(context);
        }
      } else {
        // Atualizar cliente existente
        Map<String, dynamic> dadosAtualizados = {
          'nome': _nomeController.text.trim(),
          'telefone': _telefoneController.text.trim(),
          'vendedoraId': _vendedoraSelecionadaId!,
          'vendedoraNome': _vendedoraSelecionadaNome!,
          'status': _statusSelecionado,
          'observacao': _observacaoController.text.trim(),
        };

        if (_statusSelecionado == 'formalizado' &&
            widget.cliente!.status != 'formalizado') {
          dadosAtualizados['dataFormalizacao'] = Timestamp.now();
        }

        await _firebaseService.updateCliente(
          widget.cliente!.id,
          dadosAtualizados,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cliente atualizado com sucesso!')),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro ao salvar: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _carregando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.cliente == null ? 'Novo Cliente' : 'Editar Cliente'),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _nomeController,
                      decoration: InputDecoration(
                        labelText: 'Nome do Cliente',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.person),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Por favor, digite o nome';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _telefoneController,
                      decoration: InputDecoration(
                        labelText: 'Telefone',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.phone),
                        hintText: '(00) 00000-0000',
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Por favor, digite o telefone';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _vendedoraSelecionadaId,
                      decoration: InputDecoration(
                        labelText: 'Vendedora',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                      items: vendedoras.map((vendedora) {
                        return DropdownMenuItem<String>(
                          value: vendedora.id,
                          child: Text(vendedora.nome),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _vendedoraSelecionadaId = value;
                          _vendedoraSelecionadaNome = vendedoras
                              .firstWhere((v) => v.id == value)
                              .nome;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Por favor, selecione uma vendedora';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _statusSelecionado,
                      decoration: InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.flag),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'pendente',
                          child: Text('Pendente'),
                        ),
                        DropdownMenuItem(
                          value: 'formalizado',
                          child: Text('Formalizado'),
                        ),
                        DropdownMenuItem(
                          value: 'cancelado',
                          child: Text('Cancelado'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _statusSelecionado = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _observacaoController,
                      decoration: InputDecoration(
                        labelText: 'Observação (opcional)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.note),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _salvar,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          widget.cliente == null
                              ? 'Cadastrar Cliente'
                              : 'Salvar Alterações',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _telefoneController.dispose();
    _observacaoController.dispose();
    super.dispose();
  }
}
