import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/space_theme.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    // Se por algum motivo o usuário não estiver logado, avisa na tela
    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text(
            'Faça login para ver seus favoritos. 🔐',
            style: TextStyle(color: SpaceTheme.textSecondary, fontSize: 16),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Minha Galeria Espacial'),
        centerTitle: true,
      ),
      // 🔥 O StreamBuilder escuta o banco de dados em tempo real.
      // Se você deletar algo lá no console do Firebase, some da tela na hora!
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('favorites')
            .orderBy('savedAt', descending: true) // Mostra os mais recentes primeiro
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: SpaceTheme.accentBlue),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Erro ao carregar favoritos. 🛸',
                style: TextStyle(color: Colors.redAccent),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: SpaceTheme.textSecondary),
                  SizedBox(height: 16),
                  Text(
                    'Sua galeria está vazia.\nFavoreça fotos na tela APOD! ✨',
                    textAlign: TextAlign.justify,
                    style: TextStyle(color: SpaceTheme.textSecondary, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          final favoriteDocs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: favoriteDocs.length,
            itemBuilder: (context, index) {
              final data = favoriteDocs[index].data() as Map<String, dynamic>;
              final docId = favoriteDocs[index].id; // É a data da foto (usada como ID do documento)

              return Card(
                color: SpaceTheme.cardBackground,
                margin: const EdgeInsets.only(bottom: 16.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Imagem favoritada
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                      child: Image.network(
                        data['url'] ?? '',
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: 200,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 200,
                            color: Colors.black26,
                            child: const Center(
                              child: Icon(Icons.broken_image, color: SpaceTheme.textSecondary),
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Título e Data
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data['title'] ?? 'Sem título',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: SpaceTheme.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  data['date'] ?? '',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: SpaceTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Botão de lixeira para remover dos favoritos se quiser desfavoritar
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                            onPressed: () async {
                              await FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(user.uid)
                                  .collection('favorites')
                                  .doc(docId)
                                  .delete();

                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Removido dos favoritos! ☄️'),
                                    backgroundColor: Colors.black87,
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}