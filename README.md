# ShakeNote 🐱

App de TODO List moderno com mascote gatinho, dark mode e shake para limpar.

## Funcionalidades

- ✅ **Tarefas normais e diárias** — tarefas diárias se renovam automaticamente a cada dia
- 📳 **Shake para limpar** — agite o celular para apagar todas as tarefas (com confirmação)
- 🌙 **Dark / Light mode** — alternância de tema
- 🎨 **Prioridades coloridas** — Alta (rosa), Média (laranja), Baixa (verde) com legenda
- 🔄 **Reset diário automático** — tarefas diárias voltam ao estado pendente todo dia
- 🔍 **Busca e filtros** — filtre por Todas / Ativas / Feitas / Diárias
- ↔️ **Swipe para deletar** — deslize o card para a esquerda

## Como rodar

```bash
flutter pub get
flutter run
```

## Estrutura

```
lib/
├── main.dart                        # Entry point + ThemeMode
├── theme/
│   └── app_theme.dart               # Dark & Light themes
├── models/
│   └── todo.dart                    # Modelo com suporte a tarefas diárias
├── providers/
│   └── todo_provider.dart           # Estado local + lógica de reset diário
├── screens/
│   └── home_screen.dart             # Tela principal + sensor de shake real
└── widgets/
    ├── cat_mascot.dart              # Gato animado (CustomPainter)
    ├── todo_card.dart               # Card com badge diária + swipe delete
    ├── add_todo_sheet.dart          # Modal de criar/editar tarefa
    ├── shake_overlay.dart           # Overlay de confirmação do shake
    ├── progress_header.dart         # Header com barra de progresso
    └── priority_legend.dart         # Legenda das cores de prioridade
```

## Dependências principais

| Pacote | Uso |
|--------|-----|
| `sensors_plus` | Acelerômetro para detecção de shake |
| `google_fonts` | Fonte DM Sans |
| `uuid` | IDs únicos para as tarefas |
| `flutter_animate` | Animações fluidas |
| `shared_preferences` | (pronto para persistência futura) |

## Tarefas diárias

Ao criar uma tarefa, ative o toggle **"Tarefa diária"** no modal.
A tarefa terá um badge roxo 🔄 e será automaticamente resetada
para o estado pendente no próximo dia em que o app for aberto.

## Sensor de shake

No dispositivo físico, o acelerômetro é detectado automaticamente via `sensors_plus`.
Para testar no emulador, use o botão 📳 na AppBar.