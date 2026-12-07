#!/usr/bin/env bash
# =============================================================================
# NvDigz installer — Debian/Ubuntu e Arch/Manjaro
#
# Baixa o NvChad v2.5 (core) e instala o fork NvDigz por cima em ~/.config/nvim.
#
# Uso:
#   ./install.sh                 # instala tudo
#   ./install.sh --dry-run       # mostra o que seria feito, sem alterar nada
#   ./install.sh --repo URL      # clona o fork de um repositório Git
#   ./install.sh --help
# =============================================================================
set -Eeuo pipefail

# ---------------------------------------------------------------------------
# Versões mínimas e URLs oficiais
# ---------------------------------------------------------------------------
readonly NVCHAD_VERSION="${NVCHAD_VERSION:-v2.5}"
readonly NVCHAD_REPO="https://github.com/NvChad/NvChad.git"
readonly MIN_NVIM_VERSION="0.11.0"
readonly MIN_TS_VERSION="0.26.1"
readonly NVIM_RELEASES="https://github.com/neovim/neovim/releases/latest/download"
readonly TS_RELEASES="https://github.com/tree-sitter/tree-sitter/releases/latest/download"
readonly FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip"

# ---------------------------------------------------------------------------
# Opções
# ---------------------------------------------------------------------------
DRY_RUN=0
WITH_SYSTEM=1
WITH_FONT=1
WITH_PLATFORMIO=1
WITH_PLUGINS=1
WITH_MASON=1
INSTALL_MODE="symlink" # symlink | copy
FORK_REPO="${NVDIGZ_REPO:-}"

if [ -t 1 ]; then
  C_RESET=$'\033[0m'; C_BOLD=$'\033[1m'; C_BLUE=$'\033[34m'
  C_YELLOW=$'\033[33m'; C_RED=$'\033[31m'; C_GREEN=$'\033[32m'
else
  C_RESET=""; C_BOLD=""; C_BLUE=""; C_YELLOW=""; C_RED=""; C_GREEN=""
fi

log()  { printf '%s[NvDigz]%s %s\n' "$C_BLUE$C_BOLD" "$C_RESET" "$*"; }
ok()   { printf '%s[ ok ]%s %s\n' "$C_GREEN" "$C_RESET" "$*"; }
warn() { printf '%s[aviso]%s %s\n' "$C_YELLOW" "$C_RESET" "$*" >&2; }
die()  { printf '%s[erro]%s %s\n' "$C_RED$C_BOLD" "$C_RESET" "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
NvDigz installer

Uso:
  ./install.sh [opções]

Opções:
  -y, --yes            Não faz perguntas (compatibilidade)
  --dry-run            Mostra os comandos sem executar
  --repo URL           Clona o fork de URL em vez de usar este diretório
  --copy               Copia os arquivos para ~/.config/nvim (padrão: symlink)
  --no-font            Não instala a fonte JetBrainsMono Nerd Font
  --no-platformio      Não instala o PlatformIO Core
  --no-plugins         Não roda Lazy/Mason/treesitter (só prepara a config)
  --no-mason           Não instala os language servers via Mason
  --no-system          Não instala pacotes do sistema (avançado/teste)
  -h, --help           Mostra esta ajuda

Exemplos:
  ./install.sh
  ./install.sh --dry-run
  ./install.sh --repo https://github.com/usuario/nvdigz.git
  ./install.sh --no-font --no-platformio

O NvChad v2.5 é baixado em:
  ~/.local/share/nvim/lazy/NvChad

O fork fica em:
  ~/.config/nvim  ->  <este repositório>   (symlink por padrão)
EOF
}

while (($#)); do
  case "$1" in
    -y|--yes) : ;;
    --dry-run) DRY_RUN=1 ;;
    --repo)
      [ $# -ge 2 ] || die "--repo exige uma URL"
      FORK_REPO="$2"; shift ;;
    --copy) INSTALL_MODE="copy" ;;
    --no-font) WITH_FONT=0 ;;
    --no-platformio) WITH_PLATFORMIO=0 ;;
    --no-plugins) WITH_PLUGINS=0; WITH_MASON=0 ;;
    --no-mason) WITH_MASON=0 ;;
    --no-system) WITH_SYSTEM=0 ;;
    -h|--help) usage; exit 0 ;;
    *) die "Opção desconhecida: $1 (use --help)" ;;
  esac
  shift
done

# ---------------------------------------------------------------------------
# Utilidades
# ---------------------------------------------------------------------------
run() {
  if (( DRY_RUN )); then
    printf '%s[dry-run]%s' "$C_YELLOW" "$C_RESET"
    printf ' %q' "$@"
    printf '\n'
    return 0
  fi
  printf '+'
  printf ' %q' "$@"
  printf '\n'
  "$@"
}

version_ge() {
  # version_ge A B  ->  verdadeiro se A >= B
  [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -n1)" = "$2" ]
}

new_tmp() {
  mktemp -d "${TMPDIR:-/tmp}/nvdigz.XXXXXX"
}

# ---------------------------------------------------------------------------
# Ambiente
# ---------------------------------------------------------------------------
[ "$(id -u)" -eq 0 ] && die "Rode como seu usuário normal; o script usa sudo para pacotes."

[ -r /etc/os-release ] || die "Não consegui ler /etc/os-release."
# shellcheck disable=SC1091
. /etc/os-release

DISTRO_ID="${ID:-unknown}"
DISTRO_LIKE="${ID_LIKE:-}"

case " $DISTRO_ID $DISTRO_LIKE " in
  *" debian "*|*" ubuntu "*) DISTRO_FAMILY="debian" ;;
  *" arch "*)                 DISTRO_FAMILY="arch" ;;
  *) die "Distribuição não suportada: ${DISTRO_ID}. Suportadas: Debian/Ubuntu e Arch/Manjaro." ;;
esac

if command -v sudo >/dev/null 2>&1; then
  SUDO=(sudo)
else
  die "sudo não encontrado. Instale o sudo para o script gerenciar os pacotes."
fi

ORIGINAL_PATH="$PATH"
export PATH="$HOME/.local/bin:$PATH"
if (( ! DRY_RUN )); then
  mkdir -p "$HOME/.local/bin"
fi

case "$(uname -m)" in
  x86_64|amd64)
    NVIM_ASSET="nvim-linux-x86_64.tar.gz"
    TS_ASSET="tree-sitter-cli-linux-x64.zip" ;;
  aarch64|arm64)
    NVIM_ASSET="nvim-linux-arm64.tar.gz"
    TS_ASSET="tree-sitter-cli-linux-arm64.zip" ;;
  *)
    NVIM_ASSET=""
    TS_ASSET="" ;;
esac

log "Distro: ${PRETTY_NAME:-$DISTRO_ID} (família: $DISTRO_FAMILY, arch: $(uname -m))"

if (( ! DRY_RUN && WITH_SYSTEM )); then
  log "Solicitando sudo (necessário para instalar pacotes)..."
  "${SUDO[@]}" -v
fi

# ---------------------------------------------------------------------------
# Pacotes do sistema
# ---------------------------------------------------------------------------
install_system_packages() {
  if (( ! WITH_SYSTEM )); then
    warn "Pacotes do sistema ignorados (--no-system)."
    return
  fi

  case "$DISTRO_FAMILY" in
    debian)
      log "Atualizando índices do APT..."
      run "${SUDO[@]}" apt-get update

      local pkgs=(
        git curl wget unzip tar gzip ca-certificates
        ripgrep fd-find build-essential
        nodejs npm python3 python3-venv python3-pip
        xclip wl-clipboard fontconfig cmake
      )

      local candidate=""
      candidate="$(apt-cache policy neovim 2>/dev/null | awk '/Candidate:/ {print $2; exit}')" || true
      if [ -n "$candidate" ] && [ "$candidate" != "(none)" ] && version_ge "$candidate" "$MIN_NVIM_VERSION"; then
        pkgs+=(neovim)
        log "Neovim do repositório atende (${candidate}); não será baixado binário oficial."
      else
        log "Neovim do repositório é antigo/ausente (${candidate:-nenhum}); será usado o binário oficial."
      fi

      log "Instalando pacotes Debian/Ubuntu..."
      run "${SUDO[@]}" env DEBIAN_FRONTEND=noninteractive \
        apt-get install -y --no-install-recommends "${pkgs[@]}"
      ;;

    arch)
      local pkgs=(
        base-devel git curl wget unzip tar gzip ca-certificates
        neovim ripgrep fd nodejs npm python python-pip tree-sitter-cli
        xclip wl-clipboard fontconfig cmake
      )
      if (( WITH_FONT )); then
        pkgs+=(ttf-jetbrains-mono-nerd)
      fi

      log "Instalando pacotes Arch..."
      if ! run "${SUDO[@]}" pacman -S --needed --noconfirm "${pkgs[@]}"; then
        warn "A instalação falhou (base desatualizada?). Rodando pacman -Syu e tentando de novo..."
        run "${SUDO[@]}" pacman -Syu --needed --noconfirm "${pkgs[@]}"
      fi
      ;;
  esac

  # Debian/Ubuntu: o pacote fd-find instala o binário como "fdfind".
  if ! command -v fd >/dev/null 2>&1 && command -v fdfind >/dev/null 2>&1; then
    log "Criando symlink fd -> fdfind (necessário para o Telescope)."
    run ln -sfn "$(command -v fdfind)" "$HOME/.local/bin/fd"
    hash -r
  fi
}

# ---------------------------------------------------------------------------
# tree-sitter-cli (nvim-treesitter main exige >= 0.26.1)
# ---------------------------------------------------------------------------
ensure_tree_sitter() {
  local current=""
  if command -v tree-sitter >/dev/null 2>&1; then
    current="$(tree-sitter --version 2>/dev/null | awk '{print $2}' || true)"
  fi

  if [ -n "$current" ] && version_ge "$current" "$MIN_TS_VERSION"; then
    ok "tree-sitter-cli $current"
    return
  fi

  [ -n "$TS_ASSET" ] || die "Sem binário oficial do tree-sitter-cli para $(uname -m)."
  log "Instalando tree-sitter-cli >= $MIN_TS_VERSION a partir do release oficial..."

  if (( DRY_RUN )); then
    log "[dry-run] baixaria $TS_ASSET para ~/.local/bin/tree-sitter"
    return
  fi

  local tmp; tmp="$(new_tmp)"
  curl -fsSL "$TS_RELEASES/$TS_ASSET" -o "$tmp/ts.zip"
  unzip -qo "$tmp/ts.zip" -d "$tmp"
  install -m 0755 "$tmp/tree-sitter" "$HOME/.local/bin/tree-sitter"
  rm -rf "$tmp"
  hash -r

  current="$(tree-sitter --version 2>/dev/null | awk '{print $2}' || true)"
  version_ge "$current" "$MIN_TS_VERSION" || die "tree-sitter-cli instalado ($current) < $MIN_TS_VERSION."
  ok "tree-sitter-cli $current"
}

# ---------------------------------------------------------------------------
# Neovim >= 0.11
# ---------------------------------------------------------------------------
ensure_neovim() {
  local current=""
  if command -v nvim >/dev/null 2>&1; then
    current="$(nvim --version 2>/dev/null | sed -n '1s/^NVIM v//p' || true)"
  fi

  if [ -n "$current" ] && version_ge "$current" "$MIN_NVIM_VERSION"; then
    ok "Neovim $current"
    return
  fi

  [ -n "$NVIM_ASSET" ] || die "Neovim >= $MIN_NVIM_VERSION é necessário; sem binário oficial para $(uname -m)."
  log "Instalando Neovim oficial (>= $MIN_NVIM_VERSION) em ~/.local/opt/nvim..."

  if (( DRY_RUN )); then
    log "[dry-run] baixaria $NVIM_ASSET e criaria ~/.local/bin/nvim"
    return
  fi

  local tmp; tmp="$(new_tmp)"
  curl -fsSL "$NVIM_RELEASES/$NVIM_ASSET" -o "$tmp/$NVIM_ASSET"
  tar -xzf "$tmp/$NVIM_ASSET" -C "$tmp"

  mkdir -p "$HOME/.local/opt"
  rm -rf "$HOME/.local/opt/nvim"
  mv "$tmp/${NVIM_ASSET%.tar.gz}" "$HOME/.local/opt/nvim"
  ln -sfn "$HOME/.local/opt/nvim/bin/nvim" "$HOME/.local/bin/nvim"
  rm -rf "$tmp"
  hash -r

  current="$(nvim --version 2>/dev/null | sed -n '1s/^NVIM v//p' || true)"
  version_ge "$current" "$MIN_NVIM_VERSION" || die "Neovim instalado ($current) < $MIN_NVIM_VERSION."
  ok "Neovim $current"
}

# ---------------------------------------------------------------------------
# Nerd Font (JetBrainsMono Nerd Font, variante sem "Mono")
# ---------------------------------------------------------------------------
ensure_font() {
  if (( ! WITH_FONT )); then
    log "Fonte ignorada (--no-font)."
    return
  fi

  local has_font=0
  if command -v fc-match >/dev/null 2>&1; then
    local family
    family="$(fc-match -f '%{family}' 'JetBrainsMono Nerd Font' 2>/dev/null || true)"
    if [[ "$family" == *"JetBrainsMono Nerd Font"* ]]; then
      has_font=1
    fi
  fi

  if (( has_font )); then
    ok "JetBrainsMono Nerd Font já instalada."
    return
  fi

  log "Instalando JetBrainsMono Nerd Font em ~/.local/share/fonts..."
  if (( DRY_RUN )); then
    log "[dry-run] baixaria $FONT_URL e rodaria fc-cache"
    return
  fi

  local tmp; tmp="$(new_tmp)"
  curl -fsSL "$FONT_URL" -o "$tmp/JetBrainsMono.zip"
  mkdir -p "$HOME/.local/share/fonts/JetBrainsMonoNerd"
  unzip -qo "$tmp/JetBrainsMono.zip" -d "$HOME/.local/share/fonts/JetBrainsMonoNerd"
  rm -rf "$tmp"
  fc-cache -f >/dev/null 2>&1 || true
  ok "Fonte instalada (defina 'JetBrainsMono Nerd Font' no terminal)."
}

# ---------------------------------------------------------------------------
# PlatformIO Core (venv próprio, evita PEP 668)
# ---------------------------------------------------------------------------
ensure_platformio() {
  if (( ! WITH_PLATFORMIO )); then
    log "PlatformIO ignorado (--no-platformio)."
    return
  fi

  if command -v pio >/dev/null 2>&1; then
    ok "PlatformIO já instalado: $(pio --version 2>/dev/null || echo pio)"
    return
  fi

  log "Instalando PlatformIO Core em ~/.local/share/platformio/venv..."
  if (( DRY_RUN )); then
    log "[dry-run] criaria venv e instalaria platformio"
    return
  fi

  local venv="$HOME/.local/share/platformio/venv"
  mkdir -p "$(dirname "$venv")"
  python3 -m venv "$venv"
  "$venv/bin/python" -m pip install --upgrade pip >/dev/null
  "$venv/bin/pip" install --upgrade platformio >/dev/null
  ln -sfn "$venv/bin/pio" "$HOME/.local/bin/pio"
  ln -sfn "$venv/bin/platformio" "$HOME/.local/bin/platformio"
  hash -r
  ok "PlatformIO instalado: $(pio --version)"
}

# ---------------------------------------------------------------------------
# NvChad v2.5 (core)
# ---------------------------------------------------------------------------
install_nvchad_core() {
  local lazy_dir core
  lazy_dir="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/lazy"
  core="$lazy_dir/NvChad"

  if [ -d "$core/.git" ]; then
    if [ "$(git -C "$core" rev-parse --is-shallow-repository 2>/dev/null || true)" = "true" ]; then
      log "Completando o histórico do NvChad core (necessário para o commit do lazy-lock)..."
      run git -C "$core" fetch --unshallow
    fi

    local branch
    branch="$(git -C "$core" rev-parse --abbrev-ref HEAD 2>/dev/null || true)"
    log "NvChad core já existe em $core (branch: ${branch:-?})."
    return
  fi

  log "Baixando NvChad ${NVCHAD_VERSION} (core) em $core..."
  run mkdir -p "$lazy_dir"
  run git clone --branch "$NVCHAD_VERSION" "$NVCHAD_REPO" "$core"
}

# ---------------------------------------------------------------------------
# Fork NvDigz -> ~/.config/nvim
# ---------------------------------------------------------------------------
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR=""

backup_existing() {
  if [ -e "$CONFIG_DIR" ] || [ -L "$CONFIG_DIR" ]; then
    BACKUP_DIR="${CONFIG_DIR}.bak.$(date +%Y%m%d-%H%M%S)"
    log "Backup da config atual: $BACKUP_DIR"
    run mv "$CONFIG_DIR" "$BACKUP_DIR"
  fi
}

install_fork() {
  if (( ! DRY_RUN )); then
    mkdir -p "$(dirname "$CONFIG_DIR")"
  fi

  if [ -n "$FORK_REPO" ]; then
    log "Clonando fork de $FORK_REPO em $CONFIG_DIR..."
    backup_existing
    run git clone --depth 1 "$FORK_REPO" "$CONFIG_DIR"
    return
  fi

  [ -f "$SCRIPT_DIR/init.lua" ] && [ -d "$SCRIPT_DIR/lua" ] \
    || die "Execute o script de dentro do repositório NvDigz ou use --repo URL."

  if [ "$INSTALL_MODE" = "symlink" ] && [ -L "$CONFIG_DIR" ] && [ "$(readlink -f "$CONFIG_DIR")" = "$SCRIPT_DIR" ]; then
    ok "Config já aponta para este repositório: $CONFIG_DIR"
    return
  fi

  backup_existing

  if [ "$INSTALL_MODE" = "copy" ]; then
    log "Instalando o fork NvDigz (cópia) em $CONFIG_DIR..."
    run mkdir -p "$CONFIG_DIR"
    if (( ! DRY_RUN )); then
      ( cd "$SCRIPT_DIR" && tar --exclude=.git --exclude=.mypy_cache -cf - . ) \
        | tar -C "$CONFIG_DIR" -xf -
    fi
  else
    log "Instalando o fork NvDigz (symlink) em $CONFIG_DIR..."
    run ln -sfn "$SCRIPT_DIR" "$CONFIG_DIR"
  fi
}

# ---------------------------------------------------------------------------
# Plugins, Mason e parsers
# ---------------------------------------------------------------------------
install_mason() {
  log "Instalando language servers/formatadores via Mason (pode demorar)..."

  if (( DRY_RUN )); then
    log "[dry-run] instalaria pacotes Mason"
    return
  fi

  local tmp; tmp="$(new_tmp)"
  cat > "$tmp/mason.lua" <<'LUA'
local function get_opts(name)
  local spec = require("lazy.core.config").plugins[name]
  if not spec then
    return {}
  end
  local opts = spec.opts or {}
  if type(opts) == "function" then
    local ok, value = pcall(opts, spec)
    if ok and type(value) == "table" then
      return value
    end
    return {}
  end
  return opts
end

local names = get_opts("mason.nvim").ensure_installed or {}
if #names == 0 then
  print("[nvdigz] Mason: nenhum pacote em ensure_installed, pulando.")
  return
end

local registry = require("mason-registry")
local pending = {}

for _, name in ipairs(names) do
  local ok, pkg = pcall(registry.get_package, name)
  if ok and not pkg:is_installed() then
    print(("[nvdigz] Mason: instalando %s"):format(name))
    pkg:install()
    table.insert(pending, pkg)
  end
end

if #pending == 0 then
  print("[nvdigz] Mason: tudo já instalado.")
  return
end

local done = vim.wait(2400000, function()
  for _, pkg in ipairs(pending) do
    if not pkg:is_installed() then
      return false
    end
  end
  return true
end, 1000)

print(done and "[nvdigz] Mason: instalação concluída."
  or "[nvdigz] Mason: timeout; rode :Mason no Neovim para concluir.")
LUA

  if ! timeout 2400 nvim --headless -c "luafile $tmp/mason.lua" -c "qa"; then
    warn "Mason: a instalação não terminou. Abra o Neovim e rode :Mason."
  fi
  rm -rf "$tmp"
}

install_treesitter() {
  log "Instalando parsers do treesitter..."

  if (( DRY_RUN )); then
    log "[dry-run] instalaria parsers do treesitter"
    return
  fi

  local tmp; tmp="$(new_tmp)"
  cat > "$tmp/treesitter.lua" <<'LUA'
local function get_opts(name)
  local spec = require("lazy.core.config").plugins[name]
  if not spec then
    return {}
  end
  local opts = spec.opts or {}
  if type(opts) == "function" then
    local ok, value = pcall(opts, spec)
    if ok and type(value) == "table" then
      return value
    end
    return {}
  end
  return opts
end

local names = get_opts("nvim-treesitter").ensure_installed or {}
if #names == 0 then
  print("[nvdigz] treesitter: nenhuma linguagem configurada, pulando.")
  return
end

local ok, ts = pcall(require, "nvim-treesitter")
if not ok or type(ts.install) ~= "function" then
  print("[nvdigz] treesitter: API de instalação indisponível, pulando.")
  return
end

local installed_ok, err = pcall(ts.install, names)
if not installed_ok then
  print("[nvdigz] treesitter: erro ao instalar: " .. tostring(err))
  return
end

local function installed_set()
  local set = {}
  local ok_list, list = pcall(ts.get_installed)
  if ok_list and type(list) == "table" then
    for _, lang in ipairs(list) do
      set[lang] = true
    end
  end
  return set
end

local done = vim.wait(1800000, function()
  local set = installed_set()
  for _, lang in ipairs(names) do
    if not set[lang] then
      return false
    end
  end
  return true
end, 1000)

print(done and "[nvdigz] treesitter: parsers concluídos."
  or "[nvdigz] treesitter: timeout; rode :TSInstallAll no Neovim.")
LUA

  if ! timeout 1800 nvim --headless -c "luafile $tmp/treesitter.lua" -c "qa"; then
    warn "treesitter: a instalação não terminou. Abra o Neovim e rode :TSInstallAll."
  fi
  rm -rf "$tmp"
}

install_plugins() {
  if (( ! WITH_PLUGINS )); then
    log "Plugins ignorados (--no-plugins)."
    return
  fi

  log "Baixando plugins com lazy.nvim..."
  if (( DRY_RUN )); then
    log "[dry-run] nvim --headless '+Lazy! install' +qa"
    log "[dry-run] nvim --headless '+Lazy! restore' +qa"
    return
  fi

  if ! timeout 1800 nvim --headless "+Lazy! install" +qa; then
    warn "Lazy install retornou erro; abra o Neovim e rode :Lazy install."
  fi
  if ! timeout 1800 nvim --headless "+Lazy! restore" +qa; then
    warn "Lazy restore retornou erro; abra o Neovim e rode :Lazy restore."
  fi

  if (( WITH_MASON )); then
    install_mason
  fi
  install_treesitter
}

# ---------------------------------------------------------------------------
# PATH em novos shells
# ---------------------------------------------------------------------------
ensure_path_in_rc() {
  case ":$ORIGINAL_PATH:" in
    *":$HOME/.local/bin:"*) return ;;
  esac

  if (( DRY_RUN )); then
    log "[dry-run] adicionaria ~/.local/bin ao PATH dos shells"
    return
  fi

  local line='export PATH="$HOME/.local/bin:$PATH"'
  for rc in "$HOME/.zshrc" "$HOME/.bashrc"; do
    [ -f "$rc" ] || continue
    if ! grep -qF 'NvDigz: ~/.local/bin' "$rc"; then
      printf '\n# NvDigz: ~/.local/bin\n%s\n' "$line" >> "$rc"
      log "Adicionado ~/.local/bin ao PATH em $rc"
    fi
  done
}

# ---------------------------------------------------------------------------
# Verificação final
# ---------------------------------------------------------------------------
verify() {
  if (( DRY_RUN )); then
    log "Validação ignorada em --dry-run."
    return
  fi

  log "Versões instaladas:"
  if command -v nvim >/dev/null 2>&1; then printf '  nvim:        %s\n' "$(nvim --version | head -1)"; fi
  if command -v rg >/dev/null 2>&1; then printf '  rg:          %s\n' "$(rg --version | head -1)"; fi
  if command -v fd >/dev/null 2>&1; then printf '  fd:          %s\n' "$(fd --version | head -1)"; fi
  if command -v tree-sitter >/dev/null 2>&1; then printf '  tree-sitter: %s\n' "$(tree-sitter --version | head -1)"; fi
  if command -v node >/dev/null 2>&1; then printf '  node:        %s\n' "$(node --version)"; fi
  if command -v python3 >/dev/null 2>&1; then printf '  python3:     %s\n' "$(python3 --version)"; fi
  if command -v pio >/dev/null 2>&1; then printf '  pio:         %s\n' "$(pio --version)"; fi
  return 0
}

summary() {
  local dotnet_hint
  if [ "$DISTRO_FAMILY" = "arch" ]; then
    dotnet_hint="sudo pacman -S dotnet-sdk"
  else
    dotnet_hint="instale o .NET SDK pelo repositório oficial da Microsoft"
  fi

  cat <<EOF

${C_GREEN}${C_BOLD}NvDigz instalado.${C_RESET}

  Config:       ${CONFIG_DIR}
  NvChad core:  ${XDG_DATA_HOME:-$HOME/.local/share}/nvim/lazy/NvChad (${NVCHAD_VERSION})
  Backup:       ${BACKUP_DIR:-nenhum}

Próximos passos:
  1. Abra o Neovim:  nvim
  2. Aguarde o lazy.nvim/Mason terminarem (veja :Lazy e :Mason)
  3. Rode :checkhealth
  4. Opcional (C#):  ${dotnet_hint}

Notas:
  - A fonte do terminal deve ser "JetBrainsMono Nerd Font" (sem o sufixo Mono).
  - PlatformIO: abra um projeto com platformio.ini e rode <leader>pL.
EOF
}

# ---------------------------------------------------------------------------
# Execução
# ---------------------------------------------------------------------------
install_system_packages
ensure_tree_sitter
ensure_neovim
ensure_font
ensure_platformio
install_nvchad_core
install_fork
install_plugins
ensure_path_in_rc
verify
summary
