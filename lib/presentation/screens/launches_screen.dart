import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../../core/theme/space_theme.dart';
import '../../data/models/launch_model.dart';

class LaunchesScreen extends StatefulWidget {
  const LaunchesScreen({Key? key}) : super(key: key);

  @override
  State<LaunchesScreen> createState() => _LaunchesScreenState();
}

class _LaunchesScreenState extends State<LaunchesScreen> {
  late Future<List<LaunchModel>> _launchesFuture;

  @override
  void initState() {
    super.initState();
    _launchesFuture = _fetchUpcomingLaunches();
  }

  Future<List<LaunchModel>> _fetchUpcomingLaunches() async {
    final response = await http.get(
      Uri.parse('https://ll.thespacedevs.com/2.2.0/launch/upcoming/?limit=10'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List results = data['results'] ?? [];
      return results.map((launchJson) => LaunchModel.fromJson(launchJson)).toList();
    } else {
      throw Exception('Erro ao buscar lançamentos');
    }
  }

  String _formatDate(String isoDate) {
    try {
      DateTime parsedDate = DateTime.parse(isoDate).toLocal();
      return DateFormat('dd/MM/yyyy HH:mm').format(parsedDate);
    } catch (e) {
      return 'Data indisponível';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Próximos Lançamentos')),
      body: FutureBuilder<List<LaunchModel>>(
        future: _launchesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: SpaceTheme.accentBlue));
          } else if (snapshot.hasError) {
            return const Center(child: Text('Erro ao conectar com a base de lançamentos.'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Nenhum lançamento agendado encontrado.'));
          }

          final launches = snapshot.data!;

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _launchesFuture = _fetchUpcomingLaunches();
              });
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: launches.length,
              itemBuilder: (context, index) {
                final launch = launches[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 20),
                  color: SpaceTheme.cardBackground,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.network(
                        launch.imageUrl,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(
                          height: 180,
                          color: Colors.grey[900],
                          child: const Icon(Icons.rocket_launch, size: 50, color: SpaceTheme.textSecondary),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(launch.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: SpaceTheme.textPrimary)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.rocket, size: 16, color: SpaceTheme.textSecondary),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '${launch.serviceProvider} • ${launch.location}',
                                    style: const TextStyle(color: SpaceTheme.textSecondary, fontSize: 13),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(launch.description, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: SpaceTheme.textSecondary, fontSize: 13)),
                            const SizedBox(height: 16),
                            Text(
                              'Data prevista: ${_formatDate(launch.windowStart)}',
                              style: const TextStyle(color: SpaceTheme.accentBlue, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}