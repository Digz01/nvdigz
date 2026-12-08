# NvDigz

Customizações pessoais sobre o core oficial do [NvChad](https://github.com/NvChad/NvChad) **v2.5**.
O core **não é versionado** neste repositório: o `install.sh` clona o repo oficial
em `lua/nvchad/` (ignorado pelo Git) e aplica as customizações do NvDigz por cima.
Sem o core local, o `init.lua` usa o plugin oficial `NvChad/NvChad` como fallback.

## Requisitos

- Neovim **0.11+** (testado com 0.12.7)
- `git`, `curl`, `wget`, `unzip`, `ripgrep`, `fd`
- `gcc`/`g++`/`make` (compilação dos parsers do treesitter)
- `tree-sitter-cli` **>= 0.26.1** (exigência do `nvim-treesitter` main)
- `node`/`npm` (alguns language servers usam Node)
- `python3` + `venv`/`pip` (Mason, debugpy e PlatformIO)
- [PlatformIO Core](https://docs.platformio.org/en/latest/core/installation/index.html) (`pio`)
- Opcional: .NET SDK para C# (`sudo pacman -S dotnet-sdk` no Arch)
- Fonte com Nerd Font (a config usa JetBrainsMono Nerd Font no Neovide)

## Instalação automatizada (Arch Linux)

O `install.sh` prepara uma máquina **Arch Linux**, clona o core oficial do
**NvChad v2.5** e aplica as customizações do NvDigz por cima.

> **Somente Arch Linux é suportado.** Debian/Ubuntu e outras distros abortam
> antes de qualquer instalação.

```sh
git clone <url-deste-repositorio> ~/projects/nvdigz
cd ~/projects/nvdigz
./install.sh
```

O script executa, em ordem:

1. Confirma que a distro é **Arch Linux**.
2. Instala os pacotes Arch listados abaixo.
3. Garante **Neovim >= 0.11** — usa o `neovim` dos repositórios; se estiver
   antigo/ausente, baixa o binário oficial em `~/.local/opt/nvim`.
4. Garante **tree-sitter-cli >= 0.26.1** — usa o pacote Arch; se estiver
   antigo/ausente, baixa o binário oficial mais recente.
5. Instala a fonte **JetBrainsMono Nerd Font** (variante sem “Mono”).
6. Instala o **PlatformIO Core** em um venv isolado (`~/.local/share/platformio/venv`).
7. Faz backup da config atual e instala as customizações em `~/.config/nvim`
   (symlink por padrão, com `--copy` para copiar os arquivos).
8. Clona o core oficial do **NvChad v2.5** em `~/.config/nvim/lua/nvchad`
   (diretório ignorado pelo Git).
9. Roda `:Lazy install` + `:Lazy restore`, instala os pacotes do **Mason** e os
   parsers do **treesitter**.
10. Adiciona `~/.local/bin` ao `PATH` dos seus shells, se necessário.

Opções:

| Opção | Efeito |
|---|---|
| `--dry-run` | mostra tudo que seria feito, sem alterar nada |
| `--repo URL` | clona as customizações de uma URL em vez de usar o diretório local |
| `--copy` | copia os arquivos para `~/.config/nvim` em vez de symlink |
| `--no-font` | não instala a Nerd Font |
| `--no-platformio` | não instala o PlatformIO |
| `--no-plugins` | não roda Lazy/Mason/treesitter (só prepara a config) |
| `--no-mason` | não instala os language servers via Mason |
| `--no-system` | não instala pacotes do sistema (avançado/teste) |
| `--help` | mostra a ajuda |

### Dependências exatas — Arch Linux

| Pacote | Para quê |
|---|---|
| `base-devel` | `gcc`, `make` e ferramentas de build |
| `git`, `curl`, `wget`, `unzip`, `tar`, `gzip`, `ca-certificates` | downloads, lazy.nvim e Mason |
| `neovim` | versão atual (0.12.7 nos repos `extra` em dez/2026) |
| `ripgrep`, `fd` | Telescope |
| `nodejs`, `npm` | language servers baseados em Node |
| `python`, `python-pip` | pyright, ruff, debugpy e PlatformIO |
| `tree-sitter-cli` | 0.26.9 nos repos, acima do mínimo 0.26.1 |
| `xclip`, `wl-clipboard` | clipboard em X11 e Wayland |
| `fontconfig`, `cmake` | fontes e toolchains |
| `ttf-jetbrains-mono-nerd` | Nerd Font 3.5.1 (opcional) |

> O **PlatformIO não está nos repositórios oficiais do Arch**; o script instala
> em um venv dedicado para evitar conflito com o Python do sistema.
>
> Para C#: `sudo pacman -S dotnet-sdk`.
>
> Em qualquer outra distro, o script aborta com mensagem de erro antes de
> instalar qualquer coisa.

### Instalação manual

Se preferir fazer tudo à mão:

```sh
# backup da config atual
mv ~/.config/nvim ~/.config/nvim.bak

# ativa este repositório (customizações)
ln -s ~/projects/nvdigz ~/.config/nvim

# clona o core oficial do NvChad v2.5 dentro das customizações
tmp="$(mktemp -d)"
git clone --depth 1 --branch v2.5 https://github.com/NvChad/NvChad.git "$tmp/NvChad"
mkdir -p ~/.config/nvim/lua
cp -a "$tmp/NvChad/lua/nvchad" ~/.config/nvim/lua/nvchad
rm -rf "$tmp"

# primeira execução: instala plugins (lazy.nvim) e servidores (Mason)
nvim
```

O diretório `lua/nvchad/` é ignorado pelo Git, então o core não entra no
repositório. Se você **não** clonar o core, o `init.lua` usa o plugin oficial
`NvChad/NvChad` como fallback.

Na primeira abertura, aguarde o `lazy.nvim` instalar os plugins e o Mason instalar os
language servers. O comando `:Lazy` mostra o progresso e o `:Mason` lista os pacotes.

## Estrutura

```
install.sh                instalador Arch Linux
init.lua                  bootstrap do lazy.nvim, PATH do Mason e tema
lua/nvchad/               core oficial clonado pelo install.sh (ignorado pelo Git)
lua/chadrc.lua            tema/base46 e configuração da UI do NvChad
lua/options.lua           opções do editor
lua/autocmds.lua          virtualenv automática, terminais etc.
lua/configs/
  lazy.lua                configuração do lazy.nvim
  lsp.lua                 servidores LSP e keymaps por buffer
  conform.lua             formatadores por filetype
  dap.lua                 adaptadores e configurações do debugger
  platformio.lua          configuração do nvim-platformio.lua
  neovide.lua             ajustes do Neovide
  statusline.lua          módulos extras da statusline (porcentagem e relógio)
lua/mappings/
  init.lua                carrega NvChad + módulos abaixo
  core.lua                edição, janelas, runner rápido
  dap.lua                 atalhos de debug
  platformio.lua          atalhos do PlatformIO
lua/plugins/
  init.lua                importa os módulos abaixo
  core.lua                treesitter, neo-tree, notify, neoscroll...
  lsp.lua                 Mason, nvim-lspconfig, SchemaStore, fidget
  formatting.lua          conform.nvim
  dap.lua                 nvim-dap, dap-ui, dap-python
  platformio.lua          nvim-platformio.lua
```

## LSP

Configurado no estilo nativo do Neovim 0.11+ (`vim.lsp.config` + `vim.lsp.enable`),
com capabilities do **blink.cmp**.

| Linguagem | Servidor |
|---|---|
| C / C++ | `clangd` (com `--query-driver=**` para toolchains do PlatformIO) |
| Python | `pyright` + `ruff` (lint/format; regras de estilo `EXE`, `I001`, `TRY201`, `TRY203` e `BLE001` desativadas) |
| JSON | `jsonls` + schemas do SchemaStore |
| YAML | `yamlls` |
| Markdown | `marksman` |
| Bash | `bashls` |
| HTML / CSS | `html` / `cssls` |
| Lua | `lua_ls` (config do NvChad) |
| C# | `omnisharp` (somente se `dotnet` estiver no PATH) |

Formatação ao salvar via `conform.nvim`: `ruff` (Python), `clang-format` (C/C++),
`prettier` (JSON/YAML/Markdown/HTML/CSS), `stylua` (Lua) e `shfmt` (Bash).
Quando não há formatador dedicado, cai no formatador do LSP.

Keymaps de LSP (por buffer):

| Tecla | Ação |
|---|---|
| `gd` / `gD` | definição / declaração |
| `K` | hover |
| `<leader>ca` | code action |
| `<leader>cr` / `<leader>ra` | renomear símbolo |
| `<leader>cf` | formatar buffer |
| `[d` / `]d` | diagnóstico anterior / próximo |
| `<leader>cd` / `<leader>f` | diagnóstico flutuante |
| `<leader>ds` | diagnósticos na location list |

## Debug em Python (DAP) — manual rápido

O debug Python já vem pronto com `nvim-dap`, `nvim-dap-ui`, `nvim-dap-python` e
o `debugpy` instalado pelo Mason. Nada precisa ser instalado à mão.

### Começando em 30 segundos

1. Abra um arquivo `.py`.
2. Coloque um breakpoint na linha desejada com `<leader>db` (aparece um marcador na margem).
3. Pressione `<F4>` para iniciar. Como ainda não há sessão, o Neovim abre um seletor de configuração.
4. Escolha **`file`** para rodar o arquivo atual (ou `file:args` se precisar de argumentos).
5. O programa inicia e para no breakpoint; a interface do DAP abre automaticamente.
6. Navegue com `<F4>` (continuar), `<F5>` (step over), `<F6>` (step into) e `<F7>` (step out).
7. `<leader>dt` encerra a sessão. `<leader>du` mostra/esconde a UI.

> `<F4>` inicia uma sessão nova quando não existe nenhuma ativa. Com uma sessão
> rodando, ele apenas continua a execução.

### Atalhos

| Tecla | Ação |
|---|---|
| `<F4>` | iniciar / continuar |
| `<F5>` | step over (pular linha) |
| `<F6>` | step into (entrar na função) |
| `<F7>` | step out (sair da função) |
| `<leader>db` | adicionar/remover breakpoint na linha |
| `<leader>dt` | terminar a sessão |
| `<leader>du` | mostrar/esconder a interface do DAP |

> Esses atalhos são diferentes dos defaults do `nvim-dap` (F5/F10/F11/F12),
> seguindo o padrão que já era usado na sua config.

### Interface (nvim-dap-ui)

- **Esquerda**: `scopes` (variáveis locais/globais), `breakpoints`, `stacks` (call stack) e `watches`.
- **Embaixo**: `repl` e `console` do debugger.
- **Barra de controles** no topo dos painéis: play/pause, step into/over/out, stop etc.
- A saída do programa (`print`) aparece no terminal integrado, em um split separado.

### Configurações de execução

Ao iniciar sem sessão, o seletor mostra:

| Configuração | Uso |
|---|---|
| `file` | roda o arquivo atual |
| `file:args` | roda o arquivo atual perguntando os argumentos |
| `attach` | conecta em um processo Python já rodando (host/porta) |
| `file:doctest` | roda os doctests do arquivo atual |

Para reexecutar a última configuração sem escolher de novo:

```vim
:lua require("dap").run_last()
```

### Debugando testes

| Tecla | Ação |
|---|---|
| `<leader>dpt` | debug do método de teste sob o cursor |
| `<leader>dpc` | debug da classe de teste |
| `<leader>dpf` | debug do arquivo de teste |

O runner é detectado automaticamente (`pytest`, `unittest` ou `django`).
Para forçar `pytest`, adicione em `lua/plugins/dap.lua`, antes do `setup`:

```lua
require("dap-python").test_runner = "pytest"
```

O parser `python` do treesitter é necessário para localizar método/classe —
ele já está na lista do `ensure_installed`.

### Anexar a um processo existente

No terminal, inicie o programa esperando o debugger:

```sh
python -m debugpy --listen 5678 --wait-for-client script.py
```

Depois, no Neovim, pressione `<F4>`, escolha **`attach`**, aceite o host
`127.0.0.1` e informe a porta `5678`.

### Virtualenv e dependências

O `nvim-dap-python` detecta automaticamente o interpretador do projeto
procurando por:

- `VIRTUAL_ENV` e `CONDA_PREFIX`
- pastas `venv`, `.venv`, `env` e `.env` no diretório atual ou na raiz do
  cliente LSP ativo

A autocmd deste repositório já ativa `.venv`, `venv` ou `env` ao entrar no
projeto. O adaptador (`debugpy`) usa o Python do Mason, mas o **programa** roda
com o interpretador detectado do projeto.

Se a detecção falhar, defina manualmente em `lua/plugins/dap.lua`:

```lua
require("dap-python").resolve_python = function()
  return "/caminho/do/projeto/.venv/bin/python"
end
```

Ou informe `pythonPath` em uma configuração customizada do debugpy.

### `.env`, argumentos e variáveis

- `file:args` pergunta os argumentos na hora de iniciar.
- Arquivos `.env` na raiz do projeto são carregados automaticamente e mesclados
  no ambiente do processo.
- Para variáveis fixas, adicione `env = { MINHA_VAR = "valor" }` em uma
  configuração própria do `dap.configurations.python`.

### Breakpoints condicionais e logpoints

```vim
" só para quando x > 10
:lua require("dap").set_breakpoint("x > 10")

" não para; só imprime x no console
:lua require("dap").set_breakpoint(nil, nil, "x={x}")
```

### Problemas comuns

- **`<F4>` não abre o seletor**: confirme que o buffer é Python (`:set ft?`) e que
  existe configuração (`:lua print(vim.inspect(require("dap").configurations.python))`).
- **`ModuleNotFoundError` / import errado**: o debugger está usando outro Python.
  Verifique a virtualenv ativa (`:lua print(vim.env.VIRTUAL_ENV)`) ou use
  `resolve_python`.
- **Teste não encontrado**: instale `pytest` na venv do projeto e/ou force
  `test_runner = "pytest"`.
- **Breakpoint não para**: confirme que aquela linha realmente executa e que o
  arquivo selecionado no `file` é o mesmo que está aberto.
- **`debugpy` não encontrado**: rode `:Mason`, instale/repare o pacote `debugpy`.
- **UI não abriu**: use `<leader>du`; a UI também abre automaticamente no
  início de cada sessão e fecha ao terminar.

## PlatformIO

Plugin: [`anurag3301/nvim-platformio.lua`](https://github.com/anurag3301/nvim-platformio.lua),
com `lsp = "clangd"` e `clangd_source = "compiledb"`.

### Fluxo de trabalho

1. Abra o projeto que contém `platformio.ini`.
2. Rode `<leader>pL` uma vez para gerar o `compile_commands.json` (`pio run -t compiledb`).
   O plugin também adiciona esse arquivo ao `.gitignore` do projeto.
3. O `clangd` detecta o banco de compilação e passa a resolver includes, macros e
   toolchains do ESP32/AVR/etc. automaticamente.
4. Use os binds abaixo (ou o menu completo em `<leader>P`).

O `clangd` recebe no `PATH` os diretórios `~/.platformio/packages/toolchain-*/bin`,
necessários porque o `compile_commands.json` referencia o cross-compiler pelo nome
(ex.: `xtensa-esp32s3-elf-g++`).

| Tecla | Ação |
|---|---|
| `<leader>P` | menu completo do PlatformIO (which-key) |
| `<leader>pi` | iniciar projeto (`pio project init`) |
| `<leader>pb` | build (`pio run`) |
| `<leader>pu` | upload |
| `<leader>pm` | monitor serial |
| `<leader>pc` | clean |
| `<leader>pf` | full clean |
| `<leader>pd` | listar dispositivos |
| `<leader>ps` | tamanho do firmware |
| `<leader>pL` | gerar `compile_commands.json` (`PioLSP`) |
| `<leader>pC` | compilation database (`compiledb`) |
| `<leader>pX` | rodar testes |
| `<leader>pD` | debug via `pio debug` |
| `<leader>pT` | listar terminais do PlatformIO |

## Histórico de undo/redo persistente

O histórico é gravado em disco em `~/.local/state/nvim/undo`, então `u` e `Ctrl-r`
continuam funcionando depois de fechar o arquivo e reiniciar o computador.

Configuração atual (`lua/options.lua`):

```lua
undodir    = ~/.local/state/nvim/undo
undofile   = true
undolevels = 100000     -- profundidade da árvore de undo
undoreload = 1000000    -- preserva undo ao recarregar arquivos grandes
```

Comandos úteis:

| Comando | Ação |
|---|---|
| `u` / `Ctrl-r` | desfazer / refazer |
| `:undolist` | lista os pontos de undo e ramificações |
| `:earlier 10m` | volta ao estado de 10 minutos atrás |
| `:earlier 1h` / `:later 1h` | navega por tempo no histórico |
| `:e!` | recarrega o arquivo mantendo o histórico |

O histórico é associado ao caminho absoluto do arquivo: renomear/mover o arquivo
faz com que ele perca o vínculo com o undo antigo. Para limpar o histórico de um
arquivo, feche o Neovim e apague o arquivo correspondente em `~/.local/state/nvim/undo`.

## Notificações e observabilidade

O `nvim-notify` foi configurado para ser o canal central de avisos do editor
(`lua/configs/notify.lua`):

- ícones e cores por nível (ERROR/WARN/INFO/DEBUG/TRACE)
- timeout individual por notificação, proporcional à gravidade (erros ficam até 10s na tela)
- empilhamento no **canto superior direito**, uma embaixo da outra, sem sobreposição
- merge de mensagens idênticas repetidas
- **DND** (modo não perturbe): silencia INFO/DEBUG/WARN na tela, mas **continua
  registrando** tudo no histórico e no log; erros nunca são silenciados
- histórico em memória das últimas 500 notificações da sessão
- log persistente em `~/.local/state/nvim/notify.log`, com rotação em 2 MB
  (`notify.log.1`)
- `fidget.nvim` exibe o progresso dos language servers no canto inferior direito
  (indexação, lint etc.), sem disputar espaço com as notificações

Comandos:

| Comando | Ação |
|---|---|
| `:NvNotifyHistory` | abre o histórico da sessão em janela flutuante |
| `:NvNotifyLog` | abre o log persistente em split vertical |
| `:NvNotifyDnd` | liga/desliga o modo não perturbe |
| `:NvNotifyClear` | limpa o histórico em memória |
| `:NvNotifyTest` | dispara uma notificação de cada nível (para testar tema/cores) |
| `:Notifications` | visualizador nativo do nvim-notify |

Keymaps:

| Tecla | Ação |
|---|---|
| `<leader>sn` | histórico de notificações |
| `<leader>sd` | alternar DND |
| `<leader>sl` | abrir log persistente |
| `<leader>sc` | limpar histórico |
| `<leader>st` | testar os níveis de notificação |

## Keymaps principais

Leader é **espaço**. Estes são os atalhos próprios deste repositório; os defaults do NvChad
continuam valendo (`<C-s>` salvar, `<leader>ff` arquivos, `<leader>fw` grep,
`<leader>fm` formatar, `<leader>th` temas, `<C-h/j/k/l>` janelas, `<Tab>` buffers etc.).

| Tecla | Ação |
|---|---|
| `jk` | sair do modo insert |
| `<C-q>` | fechar janela sem salvar |
| `<C-n>` | alternar Neo-tree |
| `<leader>e` | focar Neo-tree |
| `<F10>` / `<F11>` / `<F12>` | compilar e rodar arquivo C/C++/C# (vertical / flutuante / horizontal) |
| `<F4>` | DAP: iniciar/continuar |
| `<F5>` / `<F6>` / `<F7>` | DAP: step over / into / out |
| `<leader>db` | DAP: breakpoint |
| `<leader>dt` / `<leader>du` | DAP: terminar / alternar UI |
| `<leader>dpt` / `<leader>dpc` / `<leader>dpf` | DAP Python: testar método / classe / arquivo |
| `<leader>;` | adicionar `;` no fim da linha |

## Atualizando o NvChad

O core do NvChad **não é versionado** neste repositório; ele é clonado pelo
`install.sh` em `lua/nvchad/` (ignorado pelo Git).

Para atualizar o core:

1. Rode `./install.sh` novamente (ele reclona o core oficial na branch `v2.5`,
   substituindo apenas `lua/nvchad/`) ou substitua manualmente `lua/nvchad/`.
2. Preserve as customizações em `lua/plugins/`, `lua/configs/`, `lua/mappings/`,
   `lua/chadrc.lua` e `lua/options.lua`.
3. Rode `:Lazy update` para os plugins externos (incluindo `ui` e `base46`) e
   valide com `:checkhealth`.

O `init.lua` detecta o core local; se `lua/nvchad/` não existir, ele usa o
plugin oficial `NvChad/NvChad` como fallback.

## Troubleshooting

- `:Mason` — instalar/reinstalar language servers.
- `:Lazy` — plugins, logs e atualizações.
- `:checkhealth` — diagnóstico geral.
- **ESP-IDF + clangd**: o aviso `function-like macro '__GLIBC_USE' is not defined`
  em headers do toolchain é conhecido e não afeta o código do projeto.
- **Python/venv**: `.venv`, `venv` ou `env` na raiz do projeto são ativados
  automaticamente. Se trocar de venv com o buffer aberto, rode `:LspRestart`.
- **C#**: instale o .NET SDK (`sudo pacman -S dotnet-sdk`) e reinicie o Neovim;
  o `omnisharp` passa a ser instalado/habilitado automaticamente.
- **PlatformIO**: confirme `pio --version`. Se o `clangd` não achar includes,
  rode `<leader>pL` para regenerar o `compile_commands.json`.

## Licença

As customizações deste repositório são distribuídas sob a licença atual em
[`LICENSE`](LICENSE) (Unlicense). O core do NvChad clonado pelo instalador em
`lua/nvchad/` é GPL-3.0 e não faz parte deste repositório.

## Créditos

- [NvChad](https://github.com/NvChad/NvChad) — core clonado pelo instalador, GPL-3.0
- [NvChad UI](https://github.com/NvChad/ui) — GPL-3.0
- [base46](https://github.com/NvChad/base46) — consulte a licença no repositório
- [blink.cmp](https://github.com/Saghen/blink.cmp), [lazy.nvim](https://github.com/folke/lazy.nvim),
  [Mason](https://github.com/mason-org/mason.nvim),
  [nvim-platformio.lua](https://github.com/anurag3301/nvim-platformio.lua) e demais plugins
  listados no `lazy-lock.json`.
