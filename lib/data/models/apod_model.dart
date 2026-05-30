class ApodModel {
  final String date;
  final String explanation;
  final String url;
  final String title;

  ApodModel({
    required this.date,
    required this.explanation,
    required this.url,
    required this.title,
  });

  factory ApodModel.fromJson(Map<String, dynamic> json) {
    // Garante que o app use 'url' caso 'hdurl' não esteja disponível no dia
    final imageUrl = json['hdurl'] ?? json['url'] ?? 'https://images.unsplash.com/photo-1462331940025-496dfbfc7564?q=80&w=1000';

    return ApodModel(
      date: json['date'] ?? '',
      explanation: json['explanation'] ?? '',
      url: imageUrl,
      title: json['title'] ?? 'Sem título',
    );
  }
}