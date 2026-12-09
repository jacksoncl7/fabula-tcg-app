# Chore 04: Modo Lado a Lado e Barra Superior

> Documentação do plano e entrega da alternância de layout da mesa entre o modo frente a frente (barra central) e o modo lado a lado (barra no topo da página).

## 1. Contexto e Motivação
Na disposição padrão da `HomeScreen`, os campos dos dois jogadores ficam posicionados frente a frente em uma `Column` (`Jogador 2` rotacionado em 180° no topo, barra de ferramentas no centro e `Jogador 1` na base), ideal para um único dispositivo apoiado no centro da mesa física.

Em telas horizontais (Web, tablets, monitores ou quando dois jogadores acompanham a partida pelo mesmo lado), esse arranjo dificulta a leitura do campo invertido e subaproveita a largura disponível. A inclusão de um botão de alternância na barra de ferramentas permite alternar instantaneamente para o modo lado a lado com controles centralizados no topo da página.

---

## 2. Requisitos e Comportamento Implementado

### 2.1. Botão de Alternância de Layout
- **Localização**: Barra de ferramentas da partida, ao lado do menu de acessibilidade.
- **Ícones e Tooltips**:
  - Modo atual **Frente a Frente** (`faceToFace`): exibe `Icons.view_column_outlined` com tooltip `'Modo Lado a Lado'`.
  - Modo atual **Lado a Lado** (`sideBySide`): exibe `Icons.view_agenda_outlined` com tooltip `'Modo Frente a Frente'`, com destaque na cor `FabulaColors.blue`.
- **Feedback**: Dispara `HapticFeedback.selectionClick()` ao alternar.

### 2.2. Disposição no Modo Lado a Lado (`TableLayoutMode.sideBySide`)
- **Barra no Topo**: A barra de ferramentas (`_MatchToolbar`) passa para o topo da página, com borda inferior (`Border(bottom: BorderSide(color: FabulaColors.border, width: 1))`).
- **Campos Lado a Lado**: Os dois painéis (`_PlayerDashboard`) são exibidos lado a lado em uma `Row` (`Jogador 1` à esquerda e `Jogador 2` à direita), separados por um `VerticalDivider(width: 1, thickness: 1, color: FabulaColors.border)`.
- **Orientação de Leitura**: Ambos os campos permanecem sem rotação (`isRotated: false` em `RotatablePlayerZone`).

### 2.3. Responsividade e Prevenção de Overflow
- O bloco central da barra (`TURNO X` + botão `Passar p/ J2` / `Passar p/ J1`) utiliza `Flexible` + `FittedBox(fit: BoxFit.scaleDown)` para acomodar os 5 itens da barra sem overflow em telas estreitas.
- Em `_PlayerDashboard`, o conteúdo é centralizado (`Center` + `SingleChildScrollView`) e os blocos de título, contador de recursos e controles (`-`, `Restaurar`, `+`) são envolvidos em `FittedBox(fit: BoxFit.scaleDown)` para escalar proporcionalmente em colunas lado a lado estreitas (ex.: mobile em retrato).

---

## 3. Arquitetura e Arquivos Alterados

### 3.1. Camada de Estado (`lib/presentation/state/`)
- **`ergonomics_provider.dart`**:
  - Adicionado o enum `TableLayoutMode { faceToFace, sideBySide }`.
  - Adicionado `final TableLayoutMode layoutMode` em `ErgonomicsState` (padrão `TableLayoutMode.faceToFace`), atualizado `copyWith` e implementados `operator ==` e `hashCode`.
  - Adicionados os métodos `setLayoutMode(TableLayoutMode mode)` e `toggleLayoutMode()` em `ErgonomicsNotifier`.

### 3.2. Camada de Apresentação (`lib/presentation/screens/`)
- **`home_screen.dart`**:
  - Extraído o widget privado `_MatchToolbar` e o helper `_buildPlayerZone(...)` para reutilização entre os dois modos de layout sem duplicação de código.
  - Renderização condicional no `build` da `HomeScreen` conforme `ergonomics.layoutMode`.

---

## 4. Testes e Critérios de Aceite

### 4.1. Testes Automatizados
1. **Provider (`test/presentation/ergonomics_provider_test.dart`)**:
   - Estado inicial com `TableLayoutMode.faceToFace`.
   - `setLayoutMode` e `toggleLayoutMode` alternando corretamente entre `faceToFace` e `sideBySide`.
2. **Widgets (`test/presentation/home_screen_turn_test.dart`)**:
   - Posição relativa da barra no modo inicial (`Jogador 2` acima da barra e `Jogador 1` abaixo) e rotação apenas em `Jogador 2`.
   - Alternância para o modo lado a lado: barra posicionada no topo, `Jogador 1` à esquerda de `Jogador 2` e nenhuma zona rotacionada.
   - Retorno ao modo frente a frente ao tocar novamente no botão.
   - Ausência de exceções de overflow (`tester.takeException() == null`) em viewports `390x844` (mobile) e `1280x800` (web/desktop).

### 4.2. Critérios de Aceite
- [x] Botão de alternância presente na barra de ferramentas da partida.
- [x] Modo frente a frente preservado como padrão inicial.
- [x] Modo lado a lado move a barra para o topo da página e exibe os campos lado a lado sem rotação de 180°.
- [x] Sem overflow horizontal em viewports mobile e desktop/web.
- [x] `flutter analyze` sem erros ou avisos e `flutter test` passando integralmente.
