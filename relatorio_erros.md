# Relatório de Tratamento de Erros - Aplicativo Flutter (HTTP e APIs REST)

Este documento detalha as decisões técnicas adotadas no tratamento de erros de rede durante o desenvolvimento do aplicativo de consumo das APIs ViaCEP e PokeAPI.

## 1. Erros Tratados e sua Importância em Aplicações Reais

Durante as requisições HTTP, foram mapeadas e tratadas três exceções críticas através de blocos `try-catch`:

* **SocketException (Falta de Internet):** Capturado pelo pacote `dart:io`. É vital porque aplicativos mobile operam em ambientes de conectividade altamente variáveis (transição entre Wi-Fi e 4G, áreas de sombra, modo avião). Tratar esse erro evita que o aplicativo feche abruptamente e melhora a experiência do usuário.
* **TimeoutException (Tempo Esgotado):** Implementado com um limite de 10 segundos utilizando o pacote `dart:async` e o método `.timeout()`. Em uma aplicação real, servidores podem enfrentar gargalos ou rotas de rede podem ficar lentas. Sem o timeout, o aplicativo poderia ficar com a tela de carregamento presa indefinidamente, travando a interface.
* **Status HTTP diferente de 200 (Erros de Servidor):** Validado inspecionando o `response.statusCode`. Tratar status como 404 (Não Encontrado) ou 500 (Erro Interno) é essencial para distinguir um erro de rede do usuário de uma falha na própria regra de negócio ou banco de dados da API. 

## 2. Feedback e Comunicação com o Usuário

O sistema de feedback visual foi centralizado utilizando componentes nativos do Material Design do Flutter:

* **Carregamento:** Durante qualquer requisição, um `CircularProgressIndicator` é ativado na tela, garantindo que o usuário entenda que uma operação assíncrona está em andamento.
* **Mensagens de Erro (SnackBar):** Quando um erro é capturado no bloco `catch`, o usuário é alertado na mesma hora através de um `ScaffoldMessenger.of(context).showSnackBar()`. A mensagem exibida no SnackBar foi configurada para ser didática, traduzindo o erro técnico para uma linguagem acessível (ex: "Sem conexão com a internet" ou "Pokémon não encontrado"). A cor de fundo do SnackBar foi definida como vermelha para denotar um aviso de falha.
* **Comportamento de Tela:** Em caso de erro na busca do CEP, os campos de endereço são limpos previamente para não exibir dados inconsistentes da busca anterior.

## 3. Cenários de Ocorrência Real

* **SocketException:** Ocorre instantaneamente se o usuário tentar fazer uma pesquisa de CEP enquanto estiver dentro de um túnel ou se ligar o modo avião para economizar bateria e esquecer de desligar.
* **TimeoutException:** Pode ocorrer se o usuário estiver em uma rede 3G extremamente fraca ou instável, onde o sinal existe (logo, não é SocketException), mas os pacotes de dados demoram muito para chegar ao servidor e retornar.
* **Erro de Status (ex: 404):** Ocorre se o usuário digitar o nome de um Pokémon que não existe na base de dados da PokeAPI (ex: buscar por "Agumon", que é de outra franquia).

## 4. Análise do Comportamento sem o Tratamento de Erros

Se esses tratamentos não fossem implementados, o comportamento do aplicativo seria falho e não profissional:

1.  **Sem tratar SocketException:** Ao buscar sem internet, o Dart dispararia uma exceção fatal não tratada. No ambiente de desenvolvimento, isso encheria o console de rastreios vermelhos; em produção (no celular do usuário real), o app poderia apresentar um travamento ("crash" silencioso) ou, na melhor das hipóteses, o carregamento infinito não seria interrompido.
2.  **Sem tratar TimeoutException:** Se a API ficasse fora do ar ou sobrecarregada, a requisição HTTP aguardaria o retorno do servidor indefinidamente. O `CircularProgressIndicator` giraria na tela para sempre, obrigando o usuário a forçar o fechamento do aplicativo pelo gerenciador de tarefas do sistema operacional.
3.  **Sem tratar o Status Code:** Ao digitar um Pokémon inexistente (retorno 404 do servidor), o pacote HTTP ainda consideraria a requisição concluída, pois ele recebeu uma resposta. O código tentaria executar o `jsonDecode()` na resposta de erro (que muitas vezes é um HTML ou um JSON num formato diferente do esperado) e falharia tentando acessar chaves inexistentes, gerando uma `TypeError` de mapeamento e quebrando a tela.