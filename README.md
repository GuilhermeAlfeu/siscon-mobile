# SISCON Mobile

[![Testes](https://github.com/GuilhermeAlfeu/siscon-mobile/actions/workflows/testes.yml/badge.svg)](https://github.com/GuilhermeAlfeu/siscon-mobile/actions/workflows/testes.yml)

**[▶ Testar a demonstração online](https://guilhermealfeu.github.io/siscon-mobile/)**: roda no navegador, com dados fictícios.

Aplicativo de gestão de condomínios para moradores, portaria e síndico, feito em **Flutter**.

É a versão mobile do [SISCON](https://github.com/yanpablo-dev/SISCON), feita em parceria com [Yan Pablo](https://github.com/yanpablo-dev): eu desenvolvi o app e ele, o sistema web.

## Telas

| Início | Finanças | Reservas | Serviços |
|---|---|---|---|
| <img src="docs/telas/inicio.png" width="200" alt="Início"> | <img src="docs/telas/financas.png" width="200" alt="Finanças"> | <img src="docs/telas/reservas.png" width="200" alt="Reservas"> | <img src="docs/telas/servicos.png" width="200" alt="Serviços"> |

## Funcionalidades

- Áreas separadas para morador, portaria e síndico
- Central da Portaria e Entrega Segura (registro de entregas)
- Perfil com foto
- Dados salvos no próprio aparelho
- Testes automatizados

## Como rodar

```bash
flutter pub get
flutter run
```

## Testes

```bash
flutter analyze
flutter test
```

Esta versão é demonstrativa: não há backend nem login. Os dados ficam salvos só no aparelho, e os perfis de Portaria e Síndico são escolhidos em Mais apenas para demonstração.
