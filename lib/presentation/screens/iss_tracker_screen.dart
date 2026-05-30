import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../core/theme/space_theme.dart';

class IssTrackerScreen extends StatefulWidget {
  const IssTrackerScreen({Key? key}) : super(key: key);

  @override
  State<IssTrackerScreen> createState() => _IssTrackerScreenState();
}

class _IssTrackerScreenState extends State<IssTrackerScreen> {
  String _latitude = "Carregando...";
  String _longitude = "Carregando...";
  List<Map<String, String>> _crewList = [];
  Timer? _timer;
  bool _isLoadingCrew = true;

  @override
  void initState() {
    super.initState();
    _fetchLocation();
    _fetchCrew();
    // Atualiza a posição da ISS a cada 5 segundos automaticamente em tempo real!
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) => _fetchLocation());
  }

  @override
  void dispose() {
    _timer?.cancel(); // Cancela o timer ao sair da tela para não gastar memória
    super.dispose();
  }

  // API 1: Posição da ISS
  Future<void> _fetchLocation() async {
    try {
      final response = await http.get(Uri.parse('http://api.open-notify.org/iss-now.json'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _latitude = double.parse(data['iss_position']['latitude']).toStringAsFixed(4) + "°";
          _longitude = double.parse(data['iss_position']['longitude']).toStringAsFixed(4) + "°";
        });
      }
    } catch (e) {
      // Trata erros de conexão silenciosamente para não quebrar o loop
    }
  }

  // API 2: Astronautas atualmente na ISS
  Future<void> _fetchCrew() async {
    try {
      final response = await http.get(Uri.parse('http://api.open-notify.org/astros.json'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List people = data['people'] ?? [];

        // Filtra apenas quem está de fato na ISS
        final issCrew = people.where((p) => p['craft'] == 'ISS').map((p) {
          String name = p['name'] ?? 'Desconhecido';
          List<String> nameParts = name.split(' ');
          String initials = nameParts.length > 1
              ? '${nameParts.first[0]}${nameParts.last[0]}'
              : name[0];

          return {
            'name': name,
            'craft': 'ISS',
            'initials': initials.toUpperCase()
          };
        }).toList();

        setState(() {
          _crewList = issCrew;
          _isLoadingCrew = false;
        });
      }
    } catch (e) {
      setState(() { _isLoadingCrew = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rastreador ISS')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Container da Terra / Mapa visual
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: SpaceTheme.cardBackground,
                borderRadius: BorderRadius.circular(16),
                image: const DecorationImage(
                  image: NetworkImage('https://images.unsplash.com/photo-1614730321146-b6fa6a46bcb4?q=80&w=1000'),
                  fit: BoxFit.cover,
                ),
              ),
              child: const Center(
                child: Icon(Icons.satellite_alt, color: SpaceTheme.accentBlue, size: 48),
              ),
            ),
            const SizedBox(height: 16),

            // Grid de Coordenadas em Tempo Real
            Row(
              children: [
                Expanded(child: _buildTelemetryBlock('Latitude', _latitude)),
                const SizedBox(width: 12),
                Expanded(child: _buildTelemetryBlock('Longitude', _longitude)),
              ],
            ),
            const SizedBox(height: 12),

            // Métricas físicas fixas da órbita padrão da ISS
            Row(
              children: [
                _buildMetricCard(Icons.public, 'Altitude', '408.0 km'),
                const SizedBox(width: 8),
                _buildMetricCard(Icons.speed, 'Velocidade', '27.6K km/h'),
                const SizedBox(width: 8),
                _buildMetricCard(Icons.timelapse, 'Período', '92.9m'),
              ],
            ),
            const SizedBox(height: 24),

            // Seção Dinâmica da Tripulação
            Text(
                'Tripulação Atual na ISS (${_crewList.length})',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: SpaceTheme.textPrimary)
            ),
            const SizedBox(height: 12),

            _isLoadingCrew
                ? const Center(child: CircularProgressIndicator(color: SpaceTheme.accentBlue))
                : _crewList.isEmpty
                ? const Text('Nenhum astronauta listado no momento.', style: TextStyle(color: SpaceTheme.textSecondary))
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _crewList.length,
              itemBuilder: (context, index) {
                final astronaut = _crewList[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: SpaceTheme.cardBackground,
                    child: Text(astronaut['initials']!, style: const TextStyle(color: SpaceTheme.accentBlue, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(astronaut['name']!, style: const TextStyle(color: SpaceTheme.textPrimary, fontWeight: FontWeight.w600)),
                  subtitle: const Text('Estação Espacial Internacional', style: TextStyle(color: SpaceTheme.textSecondary, fontSize: 12)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTelemetryBlock(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: SpaceTheme.cardBackground, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: SpaceTheme.textSecondary, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: SpaceTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildMetricCard(IconData icon, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(color: SpaceTheme.cardBackground, borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Icon(icon, color: SpaceTheme.accentBlue, size: 20),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(color: SpaceTheme.textSecondary, fontSize: 11)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(color: SpaceTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}