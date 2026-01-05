# Sistema de Vendas Valdeci

Sistema mobile de gerenciamento de vendas e controle de dívidas desenvolvido em Flutter.

## Funcionalidades

- 📦 Cadastro e gestão de produtos (por unidade ou peso)
- 👥 Cadastro e gerenciamento de clientes
- 🛒 Registro de compras e vendas fiadas
- 💰 Controle de pagamentos e histórico de transações
- 📊 Visualização de dívidas e detalhes de compras
- ✏️ Assinatura digital para confirmação de pagamentos

## Requisitos

- Flutter SDK 3.0+
- Dart 3.0+
- Backend API rodando (configurar URL em `produto_controller.dart` e `cliente_controller.dart`)

## Instalação

```bash
# Clone o repositório
git clone [URL_DO_REPO]

# Entre na pasta do projeto
cd sistema_de_vendas_valdeci

# Instale as dependências
flutter pub get

# Execute o app
flutter run
```

## Configuração

Configure a URL do backend nos controllers:
- `lib/controllers/produto_controller.dart`
- `lib/controllers/cliente_controller.dart`

## Tecnologias

- Flutter & Dart
- HTTP package para requisições API
- Google Fonts (JetBrains Mono)
- Signature package para assinaturas digitais

