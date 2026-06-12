import 'package:flutter/material.dart';
import 'services/api_service.dart';
import 'models/pokemon_model.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Atividade HTTP e APIs REST',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();

  // Controllers ViaCEP
  final _cepController = TextEditingController();
  final _logradouroController = TextEditingController();
  final _bairroController = TextEditingController();
  final _cidadeController = TextEditingController();
  final _ufController = TextEditingController();
  bool _isLoadingCep = false;

  // Controllers PokeAPI
  final _pokemonController = TextEditingController();
  PokemonModel? _pokemon;
  bool _isLoadingPokemon = false;

  // Função ViaCEP
  Future<void> _buscarCep() async {
    final cep = _cepController.text.trim();
    
    // Validação de 8 dígitos numéricos
    if (cep.length != 8 || int.tryParse(cep) == null) {
      _mostrarErro('O CEP deve conter exatamente 8 dígitos numéricos.');
      return;
    }

    setState(() {
      _isLoadingCep = true;
      _limparCamposEndereco(); // Limpa antes de nova busca
    });

    try {
      final endereco = await _apiService.buscarCep(cep);
      setState(() {
        _logradouroController.text = endereco.logradouro;
        _bairroController.text = endereco.bairro;
        _cidadeController.text = endereco.localidade;
        _ufController.text = endereco.uf;
      });
    } catch (e) {
      _mostrarErro(e.toString().replaceAll('Exception: ', ''));
    } finally {
      setState(() {
        _isLoadingCep = false;
      });
    }
  }

  void _limparCamposEndereco() {
    _logradouroController.clear();
    _bairroController.clear();
    _cidadeController.clear();
    _ufController.clear();
  }

  // Função PokeAPI
  Future<void> _buscarPokemon() async {
    final nome = _pokemonController.text.trim();
    if (nome.isEmpty) return;

    setState(() {
      _isLoadingPokemon = true;
      _pokemon = null; // Reseta a imagem
    });

    try {
      final pokemon = await _apiService.buscarPokemon(nome);
      setState(() {
        _pokemon = pokemon;
      });
    } catch (e) {
      _mostrarErro(e.toString().replaceAll('Exception: ', ''));
    } finally {
      setState(() {
        _isLoadingPokemon = false;
      });
    }
  }

  void _mostrarErro(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Consumo de APIs REST'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.location_on), text: 'ViaCEP'),
              Tab(icon: Icon(Icons.catching_pokemon), text: 'PokeAPI'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // ABA 1: ViaCEP
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: _cepController,
                      keyboardType: TextInputType.number,
                      maxLength: 8,
                      decoration: const InputDecoration(
                        labelText: 'Digite o CEP (apenas números)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: _isLoadingCep ? null : _buscarCep,
                      child: const Text('Buscar CEP'),
                    ),
                    const SizedBox(height: 20),
                    if (_isLoadingCep)
                      const CircularProgressIndicator()
                    else ...[
                      TextField(
                        controller: _logradouroController,
                        decoration: const InputDecoration(labelText: 'Logradouro'),
                        readOnly: true, // Campo preenchido automaticamente
                      ),
                      TextField(
                        controller: _bairroController,
                        decoration: const InputDecoration(labelText: 'Bairro'),
                        readOnly: true,
                      ),
                      TextField(
                        controller: _cidadeController,
                        decoration: const InputDecoration(labelText: 'Cidade'),
                        readOnly: true,
                      ),
                      TextField(
                        controller: _ufController,
                        decoration: const InputDecoration(labelText: 'UF'),
                        readOnly: true,
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // ABA 2: PokeAPI
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    controller: _pokemonController,
                    decoration: const InputDecoration(
                      labelText: 'Nome ou ID do Pokémon',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _isLoadingPokemon ? null : _buscarPokemon,
                    child: const Text('Buscar Pokémon'),
                  ),
                  const SizedBox(height: 20),
                  if (_isLoadingPokemon)
                    const CircularProgressIndicator()
                  else if (_pokemon != null) ...[
                    Text(
                      _pokemon!.nome.toUpperCase(),
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    if (_pokemon!.imageUrl.isNotEmpty)
                      Image.network(_pokemon!.imageUrl, scale: 0.5),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}