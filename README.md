# Catálogo de Receitas

Aplicativo Flutter para gerenciamento de receitas culinárias com autenticação de usuários e persistência local em SQLite.

---

## 1. Descrição do App

O **Catálogo de Receitas** é um aplicativo mobile voltado para entusiastas da culinária que desejam organizar suas receitas de forma prática e segura. O app permite que cada usuário crie sua própria conta e gerencie seu acervo pessoal de receitas, mantendo os dados isolados por usuário.

O sistema gerencia dois tipos de dados principais:

- **Usuários**: nome, e-mail e senha (armazenada com hash SHA-256), garantindo que apenas o titular da conta tenha acesso às suas receitas.
- **Receitas**: título, ingredientes, modo de preparo, categoria (Café da manhã, Almoço, Jantar, Sobremesa, Lanche, Bebida, Entrada, Salada) e tempo de preparo em minutos. Cada receita é vinculada ao usuário que a criou.

O app oferece operações completas de CRUD (criar, listar, editar e excluir) sobre as receitas, com interface intuitiva seguindo o Material Design 3.

---

## 2. Funcionalidades Aplicadas ao Tema

O tema **Catálogo de Receitas** foi enriquecido com as seguintes funcionalidades específicas:

### Filtro por Categoria

Na tela inicial, o usuário pode filtrar suas receitas por categoria utilizando chips de filtro interativos. Cada chip exibe o nome da categoria e a contagem de receitas correspondente, funcionando como um mini-dashboard visual. As categorias disponíveis incluem Café da manhã, Almoço, Jantar, Sobremesa, Lanche, Bebida, Entrada e Salada.

### Resumo e Contador

Um card de resumo no topo da tela inicial exibe dinamicamente:

- "Total de receitas: X" quando nenhum filtro está ativo
- "Receitas em \"categoria\": Y de X" quando um filtro de categoria é aplicado

### Ícones por Categoria

Cada receita na lista exibe um ícone específico de acordo com sua categoria (ex.: xícara para Café da manhã, sorvete para Sobremesa, folha para Salada), facilitando a identificação visual.

---

## 3. Passo a Passo para Clonar e Rodar o Projeto

### Pré-requisitos

- **Flutter SDK** versão **3.22** ou superior
- **Dart SDK** versão **3.4** ou superior
- Dispositivo Android/iOS (físico ou emulador) ou navegador Chrome para execução web

### Banco de Dados

- **SQLite** via pacote `sqflite` no mobile (Android/iOS)
- Armazenamento **em memória** (Map) no web (Chromium)

### Passos

```bash
# 1. Clonar o repositório
git clone https://github.com/PauloAlbqrq/catalogo-receitas-mobile-2026.git
cd cd catalogo-receitas-mobile-2026

# 2. Instalar as dependências
flutter pub get

# 3. (opção 1) Executar no dispositivo móvel (Android/iOS)
flutter run

# 4. (opção 2) Executar no navegador (Chrome)
flutter run -d chrome
```

### Dependências Principais

| Pacote     | Versão | Finalidade                            |
| ---------- | ------ | ------------------------------------- |
| `sqflite`  | ^2.3.2 | Banco SQLite nativo (mobile)          |
| `provider` | ^6.1.2 | Gerência de estado com ChangeNotifier |
| `crypto`   | ^3.0.3 | Hash SHA-256 para senhas              |
| `path`     | ^1.9.0 | Manipulação de caminhos de arquivo    |

### Estrutura do Projeto

```
lib/
  main.dart                           # Entry point e MaterialApp
  models/
    usuario.dart                      # Modelo de Usuario
    receita.dart                      # Modelo de Receita
  database/
    database_helper.dart              # Export condicional (android/web)
    database_helper_native.dart       # Implementação sqflite (android)
    database_helper_web.dart          # Implementação em memória (web)
  providers/
    receita_provider.dart
  screens/
    login_screen.dart                 # Tela de login
    cadastro_screen.dart              # Tela de cadastro
    home_screen.dart                  # Tela inicial com lista e filtros
    receita_form_screen.dart          # Formulário de criação/edição
    receita_detalhes_screen.dart      # Tela de detalhes da receita
```
