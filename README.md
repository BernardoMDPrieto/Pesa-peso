<div align="center">

# 🏋️ Pesa Peso

**Registro de treinos de musculação para Android: monte suas rotinas, anote cada série e acompanhe a evolução das suas cargas.**

Funciona sem internet, sem conta e sem anúncios. Seus dados ficam só no seu celular.

[![Baixar APK](https://img.shields.io/badge/Baixar_APK-Android-FF7A1A?style=for-the-badge&logo=android&logoColor=white)](https://github.com/BernardoMDPrieto/Pesa-peso/releases/latest)

![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?style=flat-square&logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?style=flat-square&logo=dart)
![Android](https://img.shields.io/badge/Android-7.0%2B-3DDC84?style=flat-square&logo=android&logoColor=white)
[![Licença](https://img.shields.io/badge/Licen%C3%A7a-MIT-blue?style=flat-square)](LICENSE)

</div>

---

## ✨ Funcionalidades

### 📚 Biblioteca de exercícios
- **1.324 exercícios** prontos, com GIF da execução e músculos trabalhados (nomes em inglês).
- Busca por nome e tela de detalhes de cada exercício.
- **Exercícios próprios** com nome, ativação, descrição e, opcionalmente, foto, GIF ou vídeo da execução. Arquivos grandes são reduzidos para não lotar a memória do aparelho.
- **Mapa do corpo**: marque os músculos de cada exercício tocando no desenho do corpo humano.

### 📝 Treinos
- Monte treinos escolhendo exercícios da biblioteca, na ordem em que você faz.
- Edite ou exclua quando quiser. Excluir um treino não apaga o histórico.

### ⏱️ Treino em andamento
- Quantas séries quiser por exercício, com **carga (kg) e repetições**.
- As séries já vêm preenchidas com o que você fez **da última vez**.
- Marque cada série com ✓; só as concluídas são salvas.
- Cronômetro e **mapa de músculos treinados**, que se pinta a cada série concluída.
- Botão 📈 para ver a evolução do exercício sem sair do treino.

### 📈 Evolução de carga
- Recorde de carga, último treino e quantas vezes o exercício foi feito.
- Gráfico por data com quatro métricas: **carga máxima**, **1RM estimado** (Epley), **volume** e **repetições**.
- Filtro de período (1 mês a tudo) e histórico com todas as séries.

### 📅 Calendário
- Semana com os dias treinados, navegação pelas semanas anteriores e detalhes de cada sessão.

---

## 📲 Instalação

Baixe o APK na página de [Releases](https://github.com/BernardoMDPrieto/Pesa-peso/releases/latest):

| Arquivo | Para quem |
|---|---|
| `app-arm64-v8a-release.apk` | **A maioria dos celulares atuais.** Na dúvida, use este. |
| `app-armeabi-v7a-release.apk` | Celulares Android mais antigos (32 bits) |
| `app-x86_64-release.apk` | Emuladores e alguns tablets |

**Requisitos:** Android 7.0 ou superior e cerca de 160 MB livres. Como o app não vem da Play Store, o Android pode pedir permissão para instalar apps desta fonte.

---

## 🛠️ Desenvolvimento

### Pré-requisitos
- [Flutter](https://docs.flutter.dev/get-started/install) 3.50 ou superior (Dart 3.14)
- Android Studio ou VS Code com o plugin do Flutter
- Um celular Android com depuração USB ou um emulador

### Rodando o projeto
```bash
flutter pub get
flutter run
```

### Testes e análise
```bash
flutter analyze
flutter test
```

### Banco de dados (Drift)
As tabelas ficam em `lib/data/database/app_database.dart`. Depois de alterá-las, gere o código de novo:
```bash
dart run build_runner build
```

### Catálogo de exercícios
O catálogo em `assets/exercises/` é gerado a partir da pasta `exercises-dataset-main/`, que fica fora do git. Para gerar de novo, coloque essa pasta na raiz do projeto e rode:
```bash
dart run tool/build_exercise_catalog.dart
```

### Gerando o APK
```bash
flutter build apk --release --split-per-abi
```
Os arquivos ficam em `build/app/outputs/flutter-apk/`.

### Estrutura
```
lib/
├── app/           # Tema do app
├── data/          # Repositórios, catálogo e banco (Drift)
├── domain/        # Modelos: exercício, treino, sessão, músculos, evolução
├── media/         # Seleção e compressão de fotos, GIFs e vídeos
└── screens/       # Telas: treinos, exercícios, sessão, calendário
tool/              # Gerador do catálogo de exercícios
test/              # Testes de unidade e de widget
espec.md           # Especificação funcional do app
```

---

## 📦 Bibliotecas utilizadas

| Biblioteca | Uso no app | Licença |
|---|---|---|
| [muscle_selector](https://pub.dev/packages/muscle_selector) ([repositório](https://github.com/EmilCes/muscle_selector)) | Mapa interativo do corpo humano para marcar e mostrar os músculos trabalhados | MIT |
| [drift](https://pub.dev/packages/drift) e [drift_flutter](https://pub.dev/packages/drift_flutter) | Banco de dados SQLite local (treinos, exercícios e sessões) | MIT |
| [sqlite3](https://pub.dev/packages/sqlite3) | Motor SQLite usado pelo Drift | MIT |
| [material_ui](https://pub.dev/packages/material_ui) | Componentes Material Design | BSD-3-Clause |
| [image_picker](https://pub.dev/packages/image_picker) | Escolher foto, GIF ou vídeo da galeria ou da câmera | Apache-2.0 / BSD-3-Clause |
| [video_player](https://pub.dev/packages/video_player) | Reproduzir os vídeos de execução | BSD-3-Clause |
| [image](https://pub.dev/packages/image) | Reduzir e comprimir as imagens enviadas | MIT |
| [path_provider](https://pub.dev/packages/path_provider) e [path](https://pub.dev/packages/path) | Pastas do app para o banco e as mídias | BSD-3-Clause |

Ferramentas de desenvolvimento: [drift_dev](https://pub.dev/packages/drift_dev), [build_runner](https://pub.dev/packages/build_runner) e [flutter_lints](https://pub.dev/packages/flutter_lints).

## 🧮 Fórmula do 1RM estimado
O 1RM estimado usa a fórmula de **Epley** (1985): `1RM = carga × (1 + repetições / 30)`.

---

## 📄 Licença

O código deste projeto está sob a licença [MIT](LICENSE), © 2026 Bernardo Prieto.
