import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../service/firebase_service.dart';
import '../models/cliente.dart';
import 'gestor_home.dart';
import 'vendedora_home.dart';

class HomeSelector extends StatelessWidget {
  const HomeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final FirebaseService firebaseService = FirebaseService();
    final user = FirebaseAuth.instance.currentUser!;

    return FutureBuilder<Usuario?>(
      future: firebaseService.getUsuario(user.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text('Erro ao carregar dados do usuário'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => FirebaseAuth.instance.signOut(),
                    child: const Text('Fazer Logout'),
                  ),
                ],
              ),
            ),
          );
        }

        final usuario = snapshot.data!;

        if (usuario.tipo == 'gestor') {
          return GestorHome(usuario: usuario);
        } else {
          return VendedoraHome(usuario: usuario);
        }
      },
    );
  }
}