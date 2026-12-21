# Calculadora de Juros (`juros_app`)

Aplicativo **Flutter** (Web, Android, iOS e Desktop) para cálculo de juros proporcionais sobre múltiplos lançamentos com datas diferentes e geração de cronograma de parcelamento com amortização por período.

Ideal para uso diário no navegador (incluindo como PWA no **iPhone / Safari**) com compartilhamento rápido do resumo.

---

## Funcionalidades

- **Múltiplos lançamentos com datas individuais**: cadastre valores com descrição opcional e data de origem, atualizados automaticamente até a **Data Base** escolhida.
- **Parâmetros totalmente flexíveis**:
  - Data base / data da 1ª parcela
  - Taxa de juros ao mês (`%`) com cálculo automático de taxa diária (`mês / 30`) e taxa por período
  - Intervalo entre parcelas em dias (com atalhos rápidos para **7**, **15** e **30 dias**)
  - Valor fixo das parcelas (`R$`)
- **Cronograma completo de parcelas**: exibe data de vencimento, saldo anterior, valor da parcela, saldo após pagamento, juros do próximo período e identificação automática da parcela de quitação.
- **Proteção contra parcela insuficiente**: alerta automaticamente caso o valor da parcela não cubra os juros do período.
- **Compartilhamento rápido**: exporte o resumo completo de lançamentos e parcelas em texto formatado (pronto para WhatsApp, e-mail, etc.).
- **Pronto para iPhone (PWA)**: configurado com metadados `apple-mobile-web-app` e `manifest.json` para adicionar à Tela de Início pelo Safari.

---

## Como o cálculo funciona

1. **Atualização até a Data Base**
   - Taxa diária: `taxa_mensal / 30`
   - Dias corridos: `data_base - data_origem`
   - Valor atualizado: `valor_original × (1 + dias × taxa_diaria / 100)`
2. **Amortização e Cronograma de Parcelas**
   - A partir da data base, a cada `N` dias:
     - Abate a parcela do saldo devedor (`saldo_após = saldo_atual - parcela`)
     - Aplica os juros do período sobre o saldo restante (`juros = saldo_após × (N × taxa_diaria / 100)`)
     - Repete até a quitação total do saldo.

---

## Tecnologias & Arquitetura

- **Flutter** (`3.50+`) & **Dart** (`^3.14.0`)
- **Gerenciamento de Estado**: `flutter_riverpod` + `riverpod_annotation` + `riverpod_generator`
- **Navegação Tipada**: `go_router` + `go_router_builder`
- **Design System & Utilitários**: [`lm_core`](https://github.com/LucasConstantino92/lm_core) (`AppText`, `AppTextField`, `AppButton`, `AppDialog`, `AppToastMessages`, `AppShare`, `CenterMaxWidth`, `AppDimens`)

```text
lib/
├── main.dart
├── core/
│   ├── router/
│   │   ├── app_router.dart          # Rotas tipadas (Home, EntryForm, Schedule)
│   │   └── app_router.g.dart
│   └── utils/
│       └── formatters.dart          # Formatação e parse BRL, %, datas
└── features/
    └── interest/
        ├── domain/
        │   ├── interest_calculator.dart
        │   └── models/
        │       ├── debt_entry.dart
        │       ├── interest_config.dart
        │       └── calculation_result.dart
        └── presentation/
            ├── controllers/
            │   ├── interest_controller.dart
            │   └── interest_controller.g.dart
            └── pages/
                ├── home_page.dart
                ├── entry_form_page.dart
                └── schedule_page.dart
```

---

## Como rodar localmente

### Pré-requisitos
- Flutter SDK (`stable`, Dart `^3.14.0`)
- Acesso autenticado ao repositório privado `LucasConstantino92/lm_core`

### Passos
```bash
# 1. Instalar dependências
flutter pub get

# 2. Gerar arquivos do Riverpod e GoRouter (caso altere rotas ou providers)
dart run build_runner build

# 3. Rodar o app (ex.: Chrome)
flutter run -d chrome
```

### Testes e análise estática
```bash
flutter analyze
flutter test
```

---

## Deploy na Vercel (Flutter Web)

O projeto já inclui `vercel.json` e `vercel_build.sh` configurados para build automático na Vercel:

1. Importe o repositório na Vercel com **Framework Preset: Other**.
2. Em **Environment Variables**, configure uma das opções abaixo para acesso ao `lm_core`:
   - `SSH_PRIVATE_KEY`: chave privada (em Base64 ou PEM) correspondente à **Deploy Key** cadastrada no repositório `lm_core`; **ou**
   - `GITHUB_TOKEN`: Personal Access Token com permissão de leitura no `lm_core`.
3. Faça o **Deploy** — o script instala o Flutter `stable`, resolve o `lm_core`, gera `build/web` e configura rewrites SPA para o `go_router`.

---

## Licença

Projeto privado de uso pessoal (`publish_to: 'none'`).
