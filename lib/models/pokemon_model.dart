class PokemonModel {
  final String nome;
  final String imageUrl;

  PokemonModel({
    required this.nome,
    required this.imageUrl,
  });

  factory PokemonModel.fromJson(Map<String, dynamic> json) {
    return PokemonModel(
      nome: json['name'] ?? 'Desconhecido',
      imageUrl: json['sprites']['front_default'] ?? '',
    );
  }
}