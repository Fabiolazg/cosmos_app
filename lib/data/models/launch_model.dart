class LaunchModel {
  final String name;
  final String serviceProvider;
  final String location;
  final String description;
  final String date;
  final String imageUrl;
  final String windowStart;

  LaunchModel({
    required this.name,
    required this.serviceProvider,
    required this.location,
    required this.description,
    required this.date,
    required this.imageUrl,
    required this.windowStart,
  });

  factory LaunchModel.fromJson(Map<String, dynamic> json) {
    // Tratamento seguro para evitar erros de nós nulos no JSON da API
    final provider = json['launch_service_provider'];
    final pad = json['pad'];
    final locationName = pad != null && pad['location'] != null
        ? pad['location']['name']
        : 'Local desconhecido';

    return LaunchModel(
      name: json['name'] ?? 'Missão Sem Nome',
      serviceProvider: provider != null ? provider['name'] : 'Agência Desconhecida',
      location: locationName,
      description: json['mission'] != null ? json['mission']['description'] ?? '' : 'Sem descrição disponível.',
      date: json['net'] ?? '',
      imageUrl: json['image'] ?? 'https://images.unsplash.com/photo-1517976487492-5750f3195933?q=80&w=600',
      windowStart: json['window_start'] ?? '',
    );
  }
}