# Quickstart: validar a Tela Explorar

## Pré-requisitos

- Flutter instalado (`flutter doctor` sem erros para o alvo usado).
- Na raiz do projeto: `flutter pub get`.
- Sem `GEMINI_API_KEY`: o app usa o serviço de sugestão simulado.

## Verificação automática

```bash
dart format .
flutter analyze
flutter test
```

Testes esperados:

| Arquivo | Cobre |
|---------|-------|
| `test/domain/models/activity_profile_test.dart` | faixas, presets dentro da faixa, `clamp` e passo de 0,5 km |
| `test/domain/use_cases/calculate_explore_estimates_test.dart` | valores por modalidade, unidade de ritmo, preferência `poucoTransito`, distâncias nos limites |
| `test/ui/core/formatters_test.dart` | `6:40 /km`, `18 km/h`, `45 min`, `1 h 05 min` |
| `test/data/repositories/route_repository_test.dart` | sucesso, resposta inválida, timeout com duração curta |
| `test/ui/features/explore/view_models/explore_view_model_test.dart` | ajuste ao trocar modalidade, sugestão some ao mudar escolha, controles ignorados em loading, sem ponto de partida, erro genérico |

Ver regras em [data-model.md](data-model.md) e contratos em [contracts/](contracts/).

## Roteiro manual (`flutter run` ou `flutter run -d chrome`)

1. Abrir a tela: caminhada e 5 km selecionados; tempo, ritmo, elevação e calorias visíveis e
   identificados como estimativas.
2. Trocar para corrida e bicicleta: indicadores mudam na hora; bicicleta mostra km/h.
3. Em corrida, ir a 30 km e trocar para caminhada: distância vira 15 km.
4. Tocar nos presets de cada modalidade: slider acompanha.
5. Marcar/desmarcar preferências.
6. Usar modo demonstração e gerar sugestão: durante o carregamento, controles desabilitados;
   ao terminar, cartão com descrição, ponto de retorno, distância e aviso de rota não validada.
7. Mudar a distância: o cartão de sugestão some.
8. Sem ponto de partida, pedir sugestão: aparece a orientação para definir localização,
   endereço ou modo demo.
