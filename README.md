# Atividade Prática: HTTP e Consumo de APIs REST

Este projeto é um aplicativo desenvolvido em Flutter para a disciplina de Desenvolvimento Mobile (Análise e Desenvolvimento de Sistemas). O objetivo principal é demonstrar o consumo de APIs REST públicas reais, aplicando conceitos de requisições HTTP assíncronas, serialização de dados em objetos (JSON parsing), validações customizadas e um tratamento robusto de exceções de rede.

## 🚀 Funcionalidades

O aplicativo está estruturado em abas (`TabBar`), separando de forma clara as duas integrações exigidas:

### 1. Consulta de CEP (ViaCEP API)
* **Preenchimento Automático:** O usuário digita o CEP e, ao confirmar, os campos de endereço (Logradouro, Bairro, Cidade e UF) são preenchidos automaticamente.
* **Validação Local:** Validação prévia de entrada para garantir que o CEP possua exatamente 8 dígitos numéricos antes de disparar a requisição, economizando recursos de rede.
* **Campos Protegidos:** Os campos de exibição de endereço são configurados como `readOnly`, servindo estritamente para visualização dos dados retornados.

### 2. Consulta de Pokémon (PokeAPI)
* **Busca Dinâmica:** Permite buscar dados detalhados de um Pokémon a partir de seu nome ou ID numérico.
* **Exibição de Mídia:** Retorna o nome oficial do Pokémon formatado em caixa alta e renderiza a imagem oficial correspondente (`front_default`) diretamente da rede.

---

## 🛠️ Requisitos Técnicos Implementados

* **Pacote HTTP:** Utilização do pacote oficial `http` para gerenciamento e disparo das requisições assíncronas (`GET`).
* **Modelagem de Dados (Camada Model):** Criação das classes `EnderecoModel` e `PokemonModel` contendo métodos construtores do tipo `factory deFromJson` utilizando o conversor nativo `dart:convert`.
* **Gerenciamento de Estado:** Arquitetura limpa utilizando o estado nativo do Flutter (`setState`) para garantir reatividade direta e legibilidade do código.
* **Indicadores de Fluxo (UX):** Uso do componente `CircularProgressIndicator` para bloquear ações repetidas e sinalizar visualmente que uma operação de rede está em execução.

---

## 🛡️ Tratamento de Erros e Resiliência

Para assegurar o comportamento profissional da aplicação em cenários instáveis do mundo real, a camada de serviço (`ApiService`) encapsula as chamadas de rede em blocos `try-catch`, tratando de forma isolada:

1. **`SocketException` (Sem Conexão):** Identifica se o dispositivo está sem acesso à internet (Modo Avião ou sinal offline) e alerta o usuário imediatamente através de um componente visual instrutivo (`SnackBar` na cor vermelha).
2. **`TimeoutException` (Tempo Limite Excedido):** Foi definido um limite rígido de **10 segundos** por requisição utilizando `.timeout()`. Caso o servidor demore mais do que o esperado para responder, a operação é interrompida com segurança, evitando telas travadas.
3. **Status HTTP Diferente de 200 (Erros de Servidor):** Validação dos códigos de retorno. Caso o servidor retorne erros como `404 Not Found` (ex: Pokémon inexistente) ou falhas internas `500`, a aplicação captura a resposta de erro e trata sem sofrer quebras (*crashes*).

---

## 📁 Estrutura do Projeto

A organização de pastas do projeto segue as boas práticas de separação de conceitos:

```text
lib/
 ┣ models/
 ┃ ┣ endereco_model.dart       # Modelagem e conversão JSON para dados do ViaCEP
 ┃ ┗ pokemon_model.dart        # Modelagem e conversão JSON para dados da PokeAPI
 ┣ services/
 ┃ ┗ api_service.dart          # Camada de requisições HTTP, Timeouts e Try-Catch
 ┗ main.dart                   # Inicialização do app, Interfaces de Usuário (UI) e Abas