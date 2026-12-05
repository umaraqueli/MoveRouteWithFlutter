# MoveRoute

Aplicativo Flutter para sugerir percursos próximos para caminhada, corrida e bicicleta a partir da localização atual do usuário.

Esta é a reimplementação Flutter do aplicativo acadêmico original, criado em Expo/React Native em `/Users/raqueli/Documents/react/MoveRoute`.

## Status

O projeto já possui o shell inicial e o onboarding de localização da Fase 1. As funcionalidades abaixo ainda estão planejadas:

- solicitação e leitura da localização (em implementação inicial);
- escolha do esporte e da distância;
- geração de sugestão de rota por IA;
- abertura do percurso no Google Maps;
- integração da aplicação com o Codex por meio de um serviço seguro de IA.

## IA em produção

O app usa atualmente uma implementação simulada para validar a experiência.
Quando a IA real for ativada, a integração deverá passar por um backend Firebase
(Cloud Functions ou Cloud Run). A chave da OpenAI API não será armazenada no
Flutter nem em arquivos versionados.

## Objetivo do MVP

1. Solicitar permissão de localização em primeiro plano.
2. Obter latitude e longitude do dispositivo.
3. Permitir escolher caminhada, corrida ou bicicleta.
4. Gerar uma sugestão de percurso de ida e volta próxima ao usuário.
5. Exibir a descrição, o ponto intermediário e a distância aproximada.
6. Abrir a rota no Google Maps.

As rotas devem ser apresentadas como sugestões. O aplicativo não deve afirmar que um percurso foi validado, seguro ou adequado às condições reais da via.

## Arquitetura planejada

A organização seguirá as ideias utilizadas no `vendorflutter`, mantendo as responsabilidades separadas:

```text
lib/
├── main.dart                 Entrada da aplicação
├── models/                   Dados de localização e rota
├── services/                 Localização, IA e Google Maps
├── repositories/             Persistência local, se necessária
├── providers/                Estado da tela e da rota
├── pages/                    Telas da aplicação
├── widgets/                 Componentes reutilizáveis
└── utils/                   Constantes, tema e formatadores
```

Quando uma API for adicionada, as credenciais não devem ficar no código Flutter nem em arquivos versionados. A integração deve passar por um serviço intermediário ou por configuração segura do ambiente.

## Tecnologias

- Flutter;
- Dart 3.8 ou superior, conforme `pubspec.yaml`;
- arquitetura por camadas inspirada no `vendorflutter`;
- gerenciamento de estado a definir, preferencialmente Provider;
- cliente HTTP a definir, preferencialmente Dio;
- serviço de localização e abertura de mapas a definir durante a implementação.

## Como executar

Na raiz do projeto:

```bash
flutter pub get
flutter run
```

Para executar no navegador:

```bash
flutter run -d chrome
```

## Gateway local de desenvolvimento

O gateway (`tool/dev_gateway.mjs`) gera as rotas com o **Codex CLI** da sua
máquina, usando o login do ChatGPT, sem chave de API. Pré-requisito: o Codex
instalado e logado (`codex login`).

```bash
./tool/run_gateway.sh
```

Ele ficará disponível em `http://127.0.0.1:8788` (no `.env`,
`ROUTE_GATEWAY_URL=http://127.0.0.1:8788`):

```bash
curl -X POST http://127.0.0.1:8788/api/routes \
  -H 'Content-Type: application/json' \
  -d '{"activity":"corrida","distanceKm":5,"manualAddress":"Parque Ibirapuera"}'
```

Cada rota leva de 10 a 40 segundos. Variáveis opcionais:

| Variável | Padrão | Para quê |
|---|---|---|
| `ROUTE_GATEWAY_MODE` | `codex` | `stub` devolve uma rota fixa, sem IA |
| `ROUTE_GATEWAY_PORT` | `8788` | Porta (a 8787 fica livre para o claude-openai) |
| `ROUTE_GATEWAY_HOST` | `127.0.0.1` | `0.0.0.0` para testar no celular pela rede (no app, `http://<IP do Mac>:8788`) |
| `CODEX_MODEL` | padrão do Codex | Modelo (os disponíveis aparecem no `/model` do Codex) |
| `CODEX_EFFORT` | `low` | Esforço de raciocínio |
| `CODEX_TIMEOUT_MS` | `120000` | Tempo máximo por rota |
| `CODEX_MAX_CONCURRENT` | `2` | Rotas geradas ao mesmo tempo (acima disso, 429) |
| `CODEX_BIN` | `codex` | Caminho do binário |

Exemplo: `ROUTE_GATEWAY_HOST=0.0.0.0 ./tool/run_gateway.sh`.

O Codex roda sem acesso a arquivos (`--sandbox read-only`), numa pasta
temporária, sem gravar sessão e sem ler o seu `~/.codex/config.toml`.

### Contrato, prompt e validação

| Arquivo | O quê |
|---|---|
| `tool/route_contract.mjs` | Contrato: entrada (`parseRouteRequest`), saída (`ROUTE_SCHEMA`) e validação local (`validateRoute`) |
| `tool/route_prompt_builder.mjs` | PromptBuilder: monta o prompt |
| `tool/dev_gateway.mjs` | Recebe o pedido, chama o Codex, valida e responde |

A saída tem `routeType` (`ida_e_volta`), `waypointDistanceKm` (distância até o
retorno, cerca da metade do total) e os campos do `RouteSuggestion` do app.

O prompt tem uma seção por técnica:

| Seção | Técnica |
|---|---|
| `PAPEL` | Role prompting (treinador de corrida e ciclismo) |
| `REGRAS` | Instruções explícitas: total de ida e volta, retorno em `retornoKm` (metade), sem afirmar segurança, texto simples |
| `VALIDAÇÕES INTERNAS` | O modelo confere distância, tempo e limitações e retorna somente o JSON final (sem pedir o raciocínio) |
| `EXEMPLOS` | Few-shot: dois pares entrada → saída com lugares fictícios, ensinando que 5 km de ida e volta = retorno a 2,5 km |
| `CORREÇÃO` | Só na regeneração: os motivos da recusa anterior |
| `DADOS` | O pedido, com coordenadas arredondadas (~100 m), conforme a constituição (IV) |

Fluxo no gateway:

```
Gerar rota (Codex) → validação local → aprovada: responde
                                     → recusada: gera de novo uma vez, com os motivos
                                                  → recusada de novo: erro 502
```

A validação local recusa: campo obrigatório vazio, valores menores ou iguais a
zero, `limitations` vazia, total longe do pedido (±20%), retorno longe da metade
(±25%), duração incoerente com a velocidade da atividade (±30%), frases que
apresentam a rota como segura ou validada e links ou markdown.

```bash
node tool/route_prompt_builder.mjs   # mostra um prompt de exemplo
node --test tool/*.test.mjs          # testes do contrato e do PromptBuilder
```

Este gateway é só para desenvolvimento: consome a cota da sua assinatura do
ChatGPT e roda na sua máquina. Para uso por outras pessoas, publique um backend
controlado pelo projeto, com chave de API, autenticação e limites de uso.

## Verificações

Antes de considerar uma alteração concluída:

```bash
dart format .
flutter analyze
flutter test
```

## Referências

- Implementação original: `/Users/raqueli/Documents/react/MoveRoute`;
- Padrões Flutter: `/Users/raqueli/Teorema/vendorflutter`;
- Documentação de arquitetura do `vendorflutter`: `docs/architecture/`.
