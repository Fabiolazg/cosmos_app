import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/space_theme.dart';
import '../../data/models/apod_model.dart';

class ApodScreen extends StatefulWidget {
  const ApodScreen({Key? key}) : super(key: key);

  @override
  State<ApodScreen> createState() => _ApodScreenState();
}

class _ApodScreenState extends State<ApodScreen> {
  late Future<ApodModel> _apodFuture;
  // 🔥 Variável de estado para controlar a cor do coração localmente
  bool _isFavorited = false;

  @override
  void initState() {
    super.initState();
    _apodFuture = _fetchApod();
    // Nota: Em uma implementação real, aqui faríamos uma checagem no Firestore
    // para ver se esta data específica já está favoritada pelo usuário.
  }

  Future<ApodModel> _fetchApod() async {
    // 🔥 Lembre-se de usar sua própria API Key gerada na NASA
    final response = await http.get(
      Uri.parse('https://api.nasa.gov/planetary/apod?api_key=RWcrxucgVByjhlAZLj409gbM2f1mFzbL9iNO3KGg'),
    );

    if (response.statusCode == 200) {
      return ApodModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Falha ao carregar a imagem do dia');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Imagem do Dia'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: FutureBuilder<ApodModel>(
        future: _apodFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: SpaceTheme.accentBlue),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.cloud_off, size: 64, color: SpaceTheme.textSecondary),
                    const SizedBox(height: 16),
                    const Text(
                      'Erro ao carregar dados do cosmos.',
                      style: TextStyle(color: SpaceTheme.textPrimary, fontSize: 16),
                      textAlign: TextAlign.justify,
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _apodFuture = _fetchApod();
                        });
                      },
                      child: const Text('Tentar Novamente'),
                    ),
                  ],
                ),
              ),
            );
          } else if (!snapshot.hasData) {
            return const Center(
              child: Text('Nenhuma imagem encontrada hoje.', style: TextStyle(color: SpaceTheme.textSecondary)),
            );
          }

          final apod = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.network(
                    apod.url,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: 350,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 350,
                        color: SpaceTheme.cardBackground,
                        child: const Center(
                          child: CircularProgressIndicator(color: SpaceTheme.accentBlue),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Image.network(
                        'https://images.unsplash.com/photo-1462331940025-496dfbfc7564?q=80&w=1000',
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: 350,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        apod.title,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: SpaceTheme.textPrimary),
                      ),
                    ),
                    IconButton(
                      // 🔥 Mudei o ícone e a cor para serem dinâmicos baseados no estado
                      icon: Icon(
                        _isFavorited ? Icons.favorite : Icons.favorite_border,
                        color: _isFavorited ? Colors.redAccent : SpaceTheme.textSecondary,
                      ),
                      onPressed: () async {
                        final user = FirebaseAuth.instance.currentUser;

                        if (user == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Faça login para salvar favoritos! 🔐'),
                              backgroundColor: Colors.orangeAccent,
                            ),
                          );
                          return;
                        }

                        try {
                          // Salva no Firestore
                          await FirebaseFirestore.instance
                              .collection('users')
                              .doc(user.uid)
                              .collection('favorites')
                              .doc(apod.date)
                              .set({
                            'title': apod.title,
                            'date': apod.date,
                            'url': apod.url,
                            'explanation': apod.explanation,
                            'savedAt': Timestamp.now(),
                          });

                          // 🔥 Atualiza o estado local para pintar o coração de vermelho
                          setState(() {
                            _isFavorited = true;
                          });

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Salvo na sua galeria espacial! ✨🛸'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Erro ao salvar: $e'),
                                backgroundColor: Colors.redAccent,
                              ),
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
                Text(
                  apod.date,
                  style: const TextStyle(color: SpaceTheme.textSecondary, fontSize: 14),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Descrição',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: SpaceTheme.textPrimary),
                ),
                const SizedBox(height: 8),
                Text(
                  apod.explanation,
                  style: const TextStyle(color: SpaceTheme.textSecondary, fontSize: 15, height: 1.4),
                  textAlign: TextAlign.justify,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}