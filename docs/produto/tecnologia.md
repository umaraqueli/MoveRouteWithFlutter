# Constituição do MoveRoute — Tecnologia

## Plataforma

- Flutter e Dart, conforme o `pubspec.yaml` do projeto;
- Android, iOS e Web como alvos iniciais;
- interface em pt-BR;
- Material 3 customizado para o design dark esportivo do Stitch.

## Arquitetura

Usar separação estrita de responsabilidades, inspirada no `vendorflutter` e na skill local do projeto:

```text
lib/
├── data/
│   ├── models/
│   ├── repositories/
│   └── services/
├── domain/
│   ├── models/
│   └── use_cases/
└── ui/
    ├── core/
    └── features/
        └── [feature]/
            ├── view_models/
            └── views/
```

- **Views:** widgets focados em layout e interação visual;
- **ViewModels:** `ChangeNotifier`, estado da tela e comandos do usuário;
- **Services:** APIs, plugins de plataforma, localização e mapas;
- **Repositories:** fonte única de dados e conversão para modelos de domínio;
- **Use Cases:** apenas para regras complexas ou reutilizadas.

## Dependências preferenciais

- `provider` para injeção e observação de ViewModels;
- `dio` para HTTP, com cliente configurado centralmente;
- `geolocator` para localização;
- `url_launcher` ou integração equivalente para abrir o Google Maps;
- persistência local a definir quando o histórico de rotas for implementado.

As versões devem ser escolhidas e registradas no `pubspec.yaml` durante a fase correspondente, evitando dependências antecipadas.

## IA

A IA deve ser acessada por um Service isolado e por uma camada segura. O aplicativo não deve conter chaves privadas.

O contrato de geração deve retornar dados estruturados, no mínimo:

- descrição da rota;
- ponto intermediário;
- distância estimada;
- duração estimada;
- observações e limitações.

Respostas incompletas ou fora do formato devem gerar erro tratável, nunca uma rota parcialmente interpretada.

“Codex” representa o apoio de desenvolvimento e a futura integração definida pelo projeto; o mecanismo de produção deve ser especificado antes de ser implementado.

### Integração futura com OpenAI

Na primeira versão, a aplicação pode usar um Service local simulado para validar
fluxos e telas. Quando a geração real for ativada, a chave `OPENAI_API_KEY` não
deve ser incluída no Flutter. A opção preferencial é um backend no Firebase,
usando Cloud Functions ou Cloud Run, que recebe uma solicitação validada do
aplicativo, chama a OpenAI Responses API e devolve apenas a resposta estruturada
de rota. A chave deverá ficar em Secret Manager ou configuração segura do
backend.

## Dados geográficos e relevo

O planejamento futuro poderá combinar diferentes fontes, cada uma encapsulada
em seu próprio Service e normalizada pelo Repository:

- heat maps de atividade, incluindo avaliação de integração com Strava e
  provedores alternativos;
- dados de ruas e caminhos abertos ou licenciados;
- elevação e inclinação por pontos da rota;
- cálculo de ganho acumulado, maior inclinação e classificação do terreno.

Nenhuma fonte deve ser assumida como disponível ou autorizada antes de validar
API, licença, cobertura geográfica, limites de uso, custo e política de
privacidade. O domínio deve permitir ausência ou baixa qualidade de dados sem
impedir a geração de uma sugestão básica.

As preferências de terreno devem ser representadas como dados de domínio, por
exemplo `plano`, `ondulado`, `elevado` ou `indiferente`, e não como texto solto
no prompt. A seleção do usuário deve ser enviada ao serviço de planejamento e
também usada para validar a resposta recebida.

## Mapas e gravação de atividades

O mapa deve ser tratado como uma capacidade própria, não como responsabilidade
da View. Um futuro `MapService` deverá encapsular o provedor escolhido e
permitir renderizar posição, traçado, waypoints, relevo e pontos de interesse.

A gravação deve usar um `ActivityTrackingService` para coletar localização e um
Repository para persistir o resumo e o percurso. O domínio deve contemplar
estados de sessão, pontos GPS com timestamp e precisão, distância, duração em
movimento, ritmo/velocidade, elevação, pausas, retomadas, consentimento,
retenção e exclusão dos dados.

O rastreamento deve permanecer separado da interface para permitir que a tela
seja reconstruída sem perder a sessão. Dados de localização não devem ser
enviados a terceiros sem finalidade, consentimento e configuração documentados.

## Avaliação de rotas

Uma futura avaliação deve ser separada de uma garantia de segurança. O usuário
poderá registrar nota geral, aderência à distância, qualidade do terreno,
iluminação, conforto percebido, presença de subidas e observações livres. A
aplicação deve distinguir experiência do usuário, dados medidos e inferências
da IA.

Avaliações agregadas só devem influenciar novas sugestões quando houver dados
suficientes e consentimento para esse uso. O usuário deve poder editar ou
excluir sua avaliação.

## Design system

- fundo midnight próximo de `#0B1326`;
- azul/ciano para ações primárias, mapas e navegação;
- verde-lima para estados ativos e confirmação;
- laranja para alertas e segurança;
- tipografia principal Space Grotesk e corpo Lexend, caso as fontes sejam incorporadas;
- alvos de toque mínimos de 48–60 px;
- cards com superfícies tonais e cantos arredondados;
- ritmo de espaçamento baseado em 4/8 px.

## Qualidade e segurança

Todo incremento relevante deve passar por:

```bash
dart format .
flutter analyze
flutter test
```

Não registrar coordenadas precisas, tokens, chaves ou dados pessoais em logs versionados. Rotas geradas devem conter aviso de que são sugestões e exigem avaliação local.
