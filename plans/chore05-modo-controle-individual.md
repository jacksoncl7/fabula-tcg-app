# Chore 05: Modo de Controle Individual (1 Jogador)

> Documentação da implementação do botão de alternância para controle individual da partida, com validação por diálogo modal e reset completo da máquina de estado para o Turno 1 ao alternar em qualquer sentido.

## 1. Contexto e Motivação
Na configuração padrão do aplicativo, os painéis de `Jogador 1` e `Jogador 2` são exibidos simultaneamente para uso compartilhado na mesa física. Quando apenas um jogador utiliza o aplicativo para controlar sua própria partida (enquanto o oponente controla seu lado separadamente), o segundo painel ocupa metade da tela e o ciclo de turno exige passar pela vez do oponente.

A inclusão de um modo de controle individual na barra central/superior permite dedicar toda a tela ao `Jogador 1`, com avanço direto de turnos e retorno seguro ao modo de dois jogadores.

---

## 2. Requisitos e Comportamento Implementado

### 2.1. Botão de Alternância na Barra
- **Localização**: Barra de ferramentas da partida, ao lado dos controles de layout e acessibilidade.
- **Ícones e Tooltips**:
  - No modo **2 Jogadores** (`MatchControlMode.twoPlayers`): exibe `Icons.person_outline` com tooltip `'Modo 1 Jogador'`.
  - No modo **1 Jogador** (`MatchControlMode.singlePlayer`): exibe `Icons.group_outlined` com tooltip `'Modo 2 Jogadores'`, destacado em `FabulaColors.blue`.

### 2.2. Mensagem de Validação Obrigatória
- Antes de efetivar a mudança em **qualquer sentido** (`2J → 1J` ou `1J → 2J`), um `AlertDialog` solicita confirmação explícita:
  - **2J → 1J** (`Modo de Controle Individual`): *"Ao mudar para o modo de 1 jogador, a partida voltará ao Turno 1 e todos os recursos e bases serão zerados. Deseja continuar?"*
  - **1J → 2J** (`Modo de 2 Jogadores`): *"Ao voltar para o modo de 2 jogadores, a partida voltará ao Turno 1 e todos os recursos e bases serão zerados. Deseja continuar?"*
- **Cancelar**: mantém o modo e todo o estado atual da partida intactos.
- **Confirmar**: alterna o modo e zera completamente a máquina de estado para o Turno 1.

### 2.3. Máquina de Estado e UI no Modo Individual
- **Reset completo**: `MatchNotifier.toggleControlMode` invoca `resetMatch`, restaurando `turnNumber = 1`, `activePlayer = player_1`, recursos de ambos os jogadores para `2/2` (Turno 1) e todas as bases intactas com controladores originais.
- **Progressão de Turno**: `MatchNotifier.advanceTurn` em `singlePlayer` incrementa `turnNumber` diretamente (`Turno 1 → Turno 2 → ...`) e avança os recursos do `Jogador 1` (`+2` máximo até o teto de `10`, restaurado).
- **Layout**: a barra permanece fixada no topo da página com `'TURNO X'` e botão `'Próximo Turno'`; o botão de layout `Frente a Frente / Lado a Lado` é ocultado enquanto apenas 1 jogador estiver ativo, e somente `Jogador 1` (sem rotação) é renderizado.

---

## 3. Arquitetura e Arquivos Alterados

- **Domínio (`lib/domain/`)**:
  - `entities/match_state.dart`: adicionado `enum MatchControlMode { twoPlayers, singlePlayer }` e campo `controlMode` em `MatchState`.
  - `rules/match_rules.dart`: atualizado `advanceTurn` e `resetMatch`; adicionado `toggleControlMode`.
- **Apresentação (`lib/presentation/`)**:
  - `screens/home_screen.dart`: extraído `_confirmDestructiveMatchAction`, adicionado `_showToggleControlModeConfirmDialog`, atualizado `_MatchToolbar` e `HomeScreen.build`.
- **Testes (`test/`)**:
  - `domain/rules/match_rules_test.dart`: cobertura de `singlePlayer` em `advanceTurn`, `resetMatch` e `toggleControlMode` nos dois sentidos.
  - `presentation/home_screen_turn_test.dart`: testes de diálogo, cancelamento, confirmação, reset de estado nos dois sentidos e ausência de overflow em `360x800`.

---

## 4. Critérios de Aceite
- [x] Botão na barra alterna entre modo de 1 jogador e modo de 2 jogadores.
- [x] Diálogo de validação exibido antes da mudança em ambos os sentidos.
- [x] Cancelamento preserva modo, turno, recursos e bases atuais.
- [x] Confirmação retorna ao Turno 1 e zera completamente a máquina de estado (recursos, turnos e bases).
- [x] `flutter analyze` sem avisos ou erros e `flutter test` passando integralmente.
