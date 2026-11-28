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
