---
name: move-route-flutter
description: Desenvolver e manter o MoveRoute em Flutter seguindo separação estrita de responsabilidades, MVVM, Repository e os padrões de camadas usados no vendorflutter.
metadata:
  short-description: Padrões de desenvolvimento do MoveRoute
---

# MoveRoute Flutter

Use esta skill para implementar ou revisar funcionalidades no projeto
`/Users/raqueli/Documents/flutter/move_route`. O objetivo é manter o app de
rotas recreativas simples, testável e preparado para localização, IA e mapas.

## Princípios obrigatórios

- Não misture construção de UI, regra de negócio e acesso a dados.
- Views devem ser widgets enxutos, responsáveis por layout, estados visuais e interações específicas da interface.
- ViewModels devem estender `ChangeNotifier` (ou implementar `Listenable`), receber dependências pelo construtor e expor estado observável para a View.
- Services devem ser stateless e encapsular APIs externas, plugins de plataforma ou armazenamento; não devem conter estado de tela.
- Repositories são a fonte única de dados para os ViewModels. Eles consomem Services, transformam modelos externos em modelos de domínio e concentram cache, retry e sincronização quando necessários.
- Crie Use Cases somente quando houver regra de negócio complexa, composição de fontes ou reutilização entre ViewModels. Para operações simples, o ViewModel pode chamar o Repository diretamente.
- Não coloque chaves de IA, tokens ou dados sensíveis no código Flutter nem em arquivos versionados.
- Textos visíveis ao usuário devem ser pt-BR; nomes de código devem ser descritivos e consistentes com Dart.
- Rotas geradas por IA são sugestões: nunca afirmar que foram validadas, seguras ou adequadas às condições reais das vias.

## Estrutura preferencial

Use uma organização híbrida: dados e domínio agrupados por tipo, interface agrupada por funcionalidade.

```text
lib/
├── data/
│   ├── models/          # modelos de API e persistência
│   ├── repositories/    # implementações dos repositories
│   └── services/        # HTTP, localização, mapas e plugins
├── domain/
│   ├── models/          # modelos imutáveis da aplicação
│   └── use_cases/       # somente regras complexas ou reutilizadas
└── ui/
    ├── core/            # tema, widgets e componentes compartilhados
    └── features/
        └── [feature]/
            ├── view_models/
            └── views/
```

Se a estrutura existente divergir, preserve o que já funciona e faça a transição incremental. Não mova arquivos em massa apenas para satisfazer a estrutura ideal.

## Fluxo para uma nova funcionalidade

1. Defina modelos de domínio imutáveis e seus estados de carregamento, sucesso e erro.
2. Implemente ou reutilize um Service para a API, plugin ou armazenamento.
3. Implemente o Repository e faça nele a transformação para o domínio.
4. Extraia um Use Case se a regra não couber claramente no Repository ou no ViewModel.
5. Crie o ViewModel com dependências injetadas e comandos explícitos.
6. Crie a View usando `ListenableBuilder` ou `AnimatedBuilder`; a View não deve buscar dados diretamente.
7. Registre as dependências no mecanismo adotado pelo projeto, preferindo Provider, em linha com o vendorflutter.
8. Adicione testes unitários para Repository, Use Case quando existir e ViewModel; depois execute análise e testes Flutter.

## Convenções do projeto

- Use `snake_case` para arquivos e pastas e `PascalCase` para classes.
- Prefira `Dio` para HTTP quando a camada de rede for introduzida, com uma instância configurada centralmente.
- Para localização, mantenha permissões, leitura de coordenadas e tratamento de erros no Service; o ViewModel decide como isso aparece na tela.
- Para IA, valide a resposta estruturada antes de convertê-la em modelo de domínio. Rejeite respostas sem coordenadas ou descrição utilizável.
- Para Google Maps, o Service deve montar a integração externa; a View apenas dispara o comando exposto pelo ViewModel.
- Nunca edite arquivos gerados manualmente. Altere a origem e regenere quando o projeto adotar geração de código.

## Verificação

Após alterações relevantes, execute:

```bash
dart format .
flutter analyze
flutter test
```

Se uma verificação não puder ser executada, informe exatamente o comando e o motivo. Não declare a funcionalidade concluída apenas porque a compilação não foi testada.

## Referências

- Padrões gerais e decisões do projeto: `/Users/raqueli/Teorema/vendorflutter`.
- App React original: `/Users/raqueli/Documents/react/MoveRoute`.
- Arquitetura de camadas usada como base: texto arquitetural fornecido pelo operador nesta tarefa.
