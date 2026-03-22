import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../service/firebase_service.dart';

class AdicionarFormalizacaoPage extends StatefulWidget {
  final Map<String, dynamic>? formalizacao;

  const AdicionarFormalizacaoPage({super.key, this.formalizacao});

  @override
  State<AdicionarFormalizacaoPage> createState() =>
      _AdicionarFormalizacaoPageState();
}

class _AdicionarFormalizacaoPageState extends State<AdicionarFormalizacaoPage> {
  final FirebaseService _firebaseService = FirebaseService();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _cpfController = TextEditingController();
  final TextEditingController _linkController = TextEditingController();
  final TextEditingController _observacaoController = TextEditingController();

  bool _carregando = false;

  @override
  void initState() {
    super.initState();

    if (widget.formalizacao != null) {
      _nomeController.text = widget.formalizacao!['nomeCliente'] ?? '';
      _cpfController.text = _formatarCPF(widget.formalizacao!['cpf'] ?? '');
      _linkController.text = widget.formalizacao!['linkFormalizacao'] ?? '';
      _observacaoController.text = widget.formalizacao!['observacao'] ?? '';
    }
  }

  String _formatarCPF(String cpf) {
    cpf = cpf.replaceAll(RegExp(r'[^\d]'), '');
    if (cpf.length == 11) {
      return '${cpf.substring(0, 3)}.${cpf.substring(3, 6)}.${cpf.substring(6, 9)}-${cpf.substring(9, 11)}';
    }
    return cpf;
  }

  String _limparCPF(String cpf) {
    return cpf.replaceAll(RegExp(r'[^\d]'), '');
  }

  bool _validarCPF(String cpf) {
    cpf = _limparCPF(cpf);
    return cpf.length == 11;
  }

  bool _validarLink(String link) {
    return link.startsWith('http://') || link.startsWith('https://');
  }

  void _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    String cpfLimpo = _limparCPF(_cpfController.text);

    if (!_validarCPF(cpfLimpo)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('CPF inválido. Digite 11 dígitos.')),
      );
      return;
    }

    if (!_validarLink(_linkController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Link deve começar com http:// ou https://')),
      );
      return;
    }

    setState(() {
      _carregando = true;
    });

    try {
      Map<String, dynamic> dados = {
        'nomeCliente': _nomeController.text.trim(),
        'cpf': cpfLimpo,
        'linkFormalizacao': _linkController.text.trim(),
        'observacao': _observacaoController.text.trim(),
        'formalizado': false,
      };

      if (widget.formalizacao == null) {

        dados['dataCriacao'] = DateTime.now();
        await _firebaseService.createFormalizacao(dados);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Formalização cadastrada com sucesso!')),
          );
          Navigator.pop(context);
        }
      } else {
        await _firebaseService.updateFormalizacao(
          widget.formalizacao!['id'],
          dados,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Formalização atualizada com sucesso!')),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao salvar: $e')),
        );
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
        title: Text(widget.formalizacao == null
            ? 'Nova Formalização'
            : 'Editar Formalização'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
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
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.blue.shade700),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'O cliente usará o CPF para acessar o link de formalização no app.',
                              style: TextStyle(color: Colors.blue.shade900),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    TextFormField(
                      controller: _nomeController,
                      decoration: InputDecoration(
                        labelText: 'Nome do Cliente *',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.person),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Digite o nome do cliente';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _cpfController,
                      decoration: InputDecoration(
                        labelText: 'CPF *',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.badge),
                        hintText: '000.000.000-00',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(11),
                        _CPFInputFormatter(),
                      ],
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Digite o CPF';
                        }
                        if (_limparCPF(value).length != 11) {
                          return 'CPF deve ter 11 dígitos';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _linkController,
                      decoration: InputDecoration(
                        labelText: 'Link de Formalização *',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.link),
                        hintText:
                            'https://www.bancobmg.com.br/formalizacao/...',
                      ),
                      keyboardType: TextInputType.url,
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Digite o link de formalização';
                        }
                        if (!value.startsWith('http')) {
                          return 'Link deve começar com http:// ou https://';
                        }
                        return null;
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
                          widget.formalizacao == null
                              ? 'Cadastrar Formalização'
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
    _cpfController.dispose();
    _linkController.dispose();
    _observacaoController.dispose();
    super.dispose();
  }
}

class _CPFInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(RegExp(r'[^\d]'), '');

    if (text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    String formatted = '';
    for (int i = 0; i < text.length && i < 11; i++) {
      if (i == 3 || i == 6) {
        formatted += '.';
      } else if (i == 9) {
        formatted += '-';
      }
      formatted += text[i];
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
