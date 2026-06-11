# Relatório de Tratamento de Erros

## 1. Introdução

O aplicativo desenvolvido em Flutter tem como objetivo realizar consultas a duas APIs públicas: a API ViaCEP, utilizada para buscar informações de endereço a partir de um CEP informado pelo usuário, e a PokeAPI, utilizada para consultar informações de Pokémon por meio do nome informado.

Como o funcionamento do aplicativo depende de serviços externos e de conexão com a internet, foi necessário implementar mecanismos de tratamento de erros para garantir uma melhor experiência ao usuário e evitar falhas inesperadas durante a execução. Este relatório apresenta os principais erros tratados, sua importância e os impactos que poderiam ocorrer caso não fossem tratados adequadamente.

---

## 2. Erros Tratados

### 2.1 TimeoutException (Tempo limite excedido)

#### Importância

Esse erro ocorre quando uma requisição demora mais tempo do que o esperado para ser concluída. No aplicativo, foi definido um tempo máximo de 10 segundos para cada consulta às APIs.

Em aplicações reais, serviços externos podem apresentar lentidão devido a sobrecarga de servidores, problemas de rede ou indisponibilidade temporária. Sem um limite de tempo, o aplicativo poderia permanecer aguardando indefinidamente uma resposta.

#### Como o usuário é informado

Quando ocorre um timeout, o aplicativo exibe a seguinte mensagem:

```
Tempo de conexão excedido.
```

Além disso, o indicador de carregamento é encerrado para que o usuário possa realizar uma nova tentativa.

#### Situação real

Um usuário realiza uma consulta de CEP enquanto está utilizando uma conexão móvel instável. A requisição leva mais de 10 segundos para receber resposta da API ViaCEP.

#### Comportamento sem tratamento

Sem o tratamento de timeout, a aplicação poderia permanecer em estado de carregamento indefinidamente, transmitindo a impressão de travamento e prejudicando a experiência do usuário.

---

### 2.2 SocketException (Sem conexão com a internet)

#### Importância

Esse erro ocorre quando o dispositivo não possui acesso à internet ou quando há falha na comunicação com a rede.

Como as consultas dependem totalmente de APIs externas, a conexão com a internet é um requisito fundamental para o funcionamento do aplicativo.

#### Como o usuário é informado

Quando uma falha de conexão é detectada, a aplicação exibe a mensagem:

```
Sem conexão com a internet.
```

O indicador de carregamento é removido e o usuário pode tentar novamente após restabelecer a conexão.

#### Situação real

O usuário desativa o Wi-Fi ou entra em uma área sem cobertura de rede móvel antes de realizar uma consulta.

#### Comportamento sem tratamento

Sem esse tratamento, o aplicativo poderia encerrar inesperadamente, apresentar mensagens técnicas incompreensíveis ou simplesmente não fornecer nenhuma informação sobre a causa do problema.

---

### 2.3 Erros de Status HTTP

#### Importância

Uma requisição pode ser concluída com sucesso do ponto de vista da comunicação, mas o servidor pode retornar um código de erro HTTP, indicando que não foi possível processar a solicitação.

O aplicativo verifica se o código de resposta recebido é diferente de 200 (OK), identificando situações de erro retornadas pelo servidor.

#### Como o usuário é informado

Quando o servidor retorna um código de erro, uma mensagem apropriada é exibida ao usuário.

Exemplos:

```
Erro do servidor: 404
```

ou

```
Pokémon não encontrado
```

#### Situação real

O usuário digita um nome de Pokémon inexistente, como:

```
pikachu123abc
```

Nesse caso, a PokeAPI retorna o código HTTP 404 (Not Found).

#### Comportamento sem tratamento

Sem a verificação do código de status, a aplicação poderia tentar processar dados inexistentes, gerando exceções durante a conversão do JSON e possivelmente causando falhas na interface.

---

### 2.4 CEP Não Encontrado

#### Importância

A API ViaCEP possui um comportamento específico: quando um CEP não existe, ela retorna uma resposta válida contendo o campo:

```json
{
  "erro": true
}
```

Mesmo recebendo um status HTTP 200, é necessário verificar essa informação para identificar CEPs inválidos.

#### Como o usuário é informado

O aplicativo exibe a mensagem:

```
CEP não encontrado
```

#### Situação real

O usuário informa um CEP inexistente, como:

```
00000000
```

A API responde normalmente, porém indicando que o CEP não foi localizado.

#### Comportamento sem tratamento

Sem essa validação, o aplicativo tentaria preencher os campos de endereço com dados vazios ou inconsistentes, gerando informações incorretas para o usuário.

---

## 3. Feedback Visual ao Usuário

Durante todas as consultas, o aplicativo exibe um componente `CircularProgressIndicator`, indicando que uma operação está em andamento.

Esse comportamento é importante porque:

* Informa que a aplicação está processando a solicitação;
* Evita a impressão de travamento;
* Melhora a experiência de uso;
* Permite que o usuário compreenda que a consulta ainda não foi concluída.

Quando a requisição termina, seja com sucesso ou erro, o indicador de carregamento é removido automaticamente.

---

## 4. Conclusão

O tratamento de erros é uma etapa essencial no desenvolvimento de aplicações que dependem de APIs externas. No aplicativo desenvolvido foram tratados erros de timeout, ausência de conexão com a internet, respostas HTTP inválidas e dados não encontrados pelas APIs.

Esses tratamentos tornam a aplicação mais robusta, melhoram a experiência do usuário e evitam comportamentos inesperados, como travamentos, telas em carregamento infinito ou falhas durante a execução. Além disso, o uso de mensagens claras permite que o usuário compreenda a causa do problema e saiba como proceder para realizar uma nova tentativa.
