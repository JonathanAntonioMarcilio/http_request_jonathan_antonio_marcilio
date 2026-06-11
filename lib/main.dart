import 'dart:async'; // permite utilizar o TimeoutException
import 'dart:convert'; // permite converter JSON para objetos Dart através do jsonDecode()
import 'dart:io'; // permite utilizar SocketException para detectar falta de internet

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // realiza requisições HTTP para as APIs

void main() {
  runApp(const MyApp());
}
// ========================================================================================================================================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'APIs Públicas',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}
// Classe modelo de endereço ============================================================================================================== 
// Representa os dados retornados pela API ViaCEP========================================================================================================================================
class Endereco {
  final String logradouro;
  final String bairro;
  final String cidade;
  final String uf;

  Endereco({
    required this.logradouro,
    required this.bairro,
    required this.cidade,
    required this.uf,
  });
  // Transforma o JSON recebido da API em um objeto Dart ==================================================================================
  factory Endereco.fromJson(Map<String, dynamic> json) {
    return Endereco(
      logradouro: json['logradouro'] ?? '',
      bairro: json['bairro'] ?? '',
      cidade: json['localidade'] ?? '',
      uf: json['uf'] ?? '',
    );
  }
}
// Classe modelo de pokémon ========================================================================================================================================
// Representa os dados retornados pela API PokeAPI
class Pokemon {
  final String nome;
  final int altura;
  final int peso;
  final String imagem;

  Pokemon({
    required this.nome,
    required this.altura,
    required this.peso,
    required this.imagem,
  });
  // Transforma o JSON recebido da API em um objeto Dart ==================================================================================
  factory Pokemon.fromJson(Map<String, dynamic> json) {
    return Pokemon(
      nome: json['name'],
      altura: json['height'],
      peso: json['weight'],
      imagem: json['sprites']['front_default'] ?? '',
    );
  }
}

// ========================================================================================================================================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

// ========================================================================================================================================
class _HomePageState extends State<HomePage> {
  final cepController = TextEditingController();
  final pokemonController = TextEditingController();

  Endereco? endereco;
  Pokemon? pokemon;

  bool carregandoCep = false;
  bool carregandoPokemon = false;

  String mensagemCep = '';
  String mensagemPokemon = '';

  // Método para buscar CEP ========================================================================================================================================
  Future<void> buscarCep() async {
    // Atualiza a interface para mostrar o carregamento
    setState(() {
      carregandoCep = true;
      mensagemCep = '';
      endereco = null;
    });

    try {
      // Criação da URL
      final uri = Uri.parse(
        'https://viacep.com.br/ws/${cepController.text}/json/',
      );
      // Requisição HTTP para chamar a API
      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 10));
      // Verificação do Status HTTP
      if (response.statusCode != 200) {
        throw Exception(
          'Erro do servidor: ${response.statusCode}',
        );
      }
      // Transforma os dados em um map do Dart
      final dados = jsonDecode(response.body);

      // Verifica se o CEP não existe
      if (dados['erro'] == true) {
        throw Exception('CEP não encontrado');
      }
      // Verificação de possiveis problemas durante a requisição da API
      setState(() {
        endereco = Endereco.fromJson(dados);
      });
      // Timeout se a API demorar 10 segundos sem responder
    } on TimeoutException {
      setState(() {
        mensagemCep = 'Tempo de conexão excedido.';
      });
      // Erro quando não existe conexão com a internet
    } on SocketException {
      setState(() {
        mensagemCep = 'Sem conexão com a internet.';
      });
    } catch (e) {
      setState(() {
        mensagemCep = e.toString();
      });
    } finally {
      setState(() {
        carregandoCep = false;
      });
    }
  }

  // Método pra  buscar Pokémon ========================================================================================================================================
  Future<void> buscarPokemon() async {
    // Atualiza a interface para mostrar o carregamento
    setState(() {
      carregandoPokemon = true;
      mensagemPokemon = '';
      pokemon = null;
    });

    try {
      final nome = pokemonController.text.trim().toLowerCase();
      // Criação da URL
      final uri = Uri.parse(
        'https://pokeapi.co/api/v2/pokemon/$nome',
      );
      // Requisição HTTP para chamar a API
      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 10));
      // Verificação do Status HTTP
      if (response.statusCode != 200) {
        throw Exception('Pokémon não encontrado');
      }

      // Transforma o JSON em um map do Dart
      final dados = jsonDecode(response.body);

      // Verificação de possiveis problemas durante a requisição da API
      setState(() {
        pokemon = Pokemon.fromJson(dados);
      });
      // Timeout se a API demorar 10 segundos sem responder
    } on TimeoutException {
      setState(() {
        mensagemPokemon = 'Tempo de conexão excedido.';
      });
      // Erro quando não existe conexão com a internet
    } on SocketException {
      setState(() {
        mensagemPokemon = 'Sem conexão com a internet.';
      });
    } catch (e) {
      setState(() {
        mensagemPokemon = e.toString();
      });
    } finally {
      setState(() {
        carregandoPokemon = false;
      });
    }
  }
  // Estilização da caixa do CEP ==========================================================================================================
  Widget secaoCep() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Consulta de CEP',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: cepController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Digite o CEP',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: buscarCep,
              child: const Text('Buscar CEP'),
            ),

            const SizedBox(height: 10),

            if (carregandoCep)
              const CircularProgressIndicator(),

            if (mensagemCep.isNotEmpty)
              Text(
                mensagemCep,
                style: const TextStyle(color: Colors.red),
              ),

            if (endereco != null)
              Column(
                children: [
                  ListTile(
                    title: const Text('Logradouro'),
                    subtitle: Text(endereco!.logradouro),
                  ),
                  ListTile(
                    title: const Text('Bairro'),
                    subtitle: Text(endereco!.bairro),
                  ),
                  ListTile(
                    title: const Text('Cidade'),
                    subtitle: Text(endereco!.cidade),
                  ),
                  ListTile(
                    title: const Text('UF'),
                    subtitle: Text(endereco!.uf),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
  // Estilização da caixa do Pokémon =======================================================================================================
  Widget secaoPokemon() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Consulta Pokémon',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: pokemonController,
              decoration: const InputDecoration(
                labelText: 'Nome do Pokémon',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: buscarPokemon,
              child: const Text('Buscar Pokémon'),
            ),

            const SizedBox(height: 10),

            if (carregandoPokemon)
              const CircularProgressIndicator(),

            if (mensagemPokemon.isNotEmpty)
              Text(
                mensagemPokemon,
                style: const TextStyle(color: Colors.red),
              ),

            if (pokemon != null)
              Column(
                children: [
                  if (pokemon!.imagem.isNotEmpty)
                    Image.network(
                      pokemon!.imagem,
                      height: 120,
                    ),

                  ListTile(
                    title: const Text('Nome'),
                    subtitle: Text(
                      pokemon!.nome.toUpperCase(),
                    ),
                  ),

                  ListTile(
                    title: const Text('Altura'),
                    subtitle: Text(
                      pokemon!.altura.toString(),
                    ),
                  ),

                  ListTile(
                    title: const Text('Peso'),
                    subtitle: Text(
                      pokemon!.peso.toString(),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
  // Dispose para evitar overload de memória ==============================================================================================
  @override
  void dispose() {
    cepController.dispose();
    pokemonController.dispose();
    super.dispose();
  }
  // Estrutura da interface
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consumo de APIs Públicas'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            secaoCep(),
            const SizedBox(height: 20),
            secaoPokemon(),
          ],
        ),
      ),
    );
  }
}