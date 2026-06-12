import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/endereco_model.dart';
import '../models/pokemon_model.dart';

class ApiService {
  // Busca CEP
  Future<EnderecoModel> buscarCep(String cep) async {
    final url = Uri.parse('https://viacep.com.br/ws/$cep/json/');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // O ViaCEP retorna 200 mesmo quando o CEP não existe, mas envia {"erro": "true"}
        if (data.containsKey('erro')) {
          throw Exception('CEP não encontrado.');
        }
        return EnderecoModel.fromJson(data);
      } else {
        throw Exception('Erro do servidor: Código ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Tempo limite de 10 segundos excedido (Timeout).');
    } on SocketException {
      throw Exception('Sem conexão com a internet (SocketException).');
    }
  }

  // Busca Pokémon
  Future<PokemonModel> buscarPokemon(String nome) async {
    final url = Uri.parse('https://pokeapi.co/api/v2/pokemon/${nome.toLowerCase()}');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return PokemonModel.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('Pokémon não encontrado.');
      } else {
        throw Exception('Erro do servidor: Código ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Tempo limite de 10 segundos excedido (Timeout).');
    } on SocketException {
      throw Exception('Sem conexão com a internet (SocketException).');
    }
  }
}