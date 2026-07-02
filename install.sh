#!/usr/bin/env bash
# Reproduz o ambiente (zsh + oh-my-zsh + powerlevel10k + tools) num PC novo.
# Funciona em Ubuntu/WSL (apt) e Fedora (dnf).
# Uso: cd ~/dotfiles && ./install.sh
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

# --- Detectar gerenciador de pacotes ---
if command -v apt >/dev/null 2>&1; then
  PM=apt
  UPDATE="sudo apt update"
  INSTALL="sudo apt install -y"
  BASE_PKGS="zsh git curl wget unzip fontconfig"
elif command -v dnf >/dev/null 2>&1; then
  PM=dnf
  UPDATE="sudo dnf -y check-update || true"
  INSTALL="sudo dnf install -y"
  BASE_PKGS="zsh git curl wget unzip fontconfig util-linux-user"  # util-linux-user traz o chsh
else
  echo "ERRO: nem apt nem dnf encontrados. Gerenciador nao suportado." >&2
  exit 1
fi

# --- É WSL? (no WSL a fonte e o WezTerm sao do Windows) ---
IS_WSL=0
grep -qiE 'microsoft|wsl' /proc/version 2>/dev/null && IS_WSL=1

echo "==> Gerenciador: $PM | WSL: $IS_WSL"
echo "==> Dependencias base..."
eval "$UPDATE"
$INSTALL $BASE_PKGS

echo "==> Oh My Zsh..."
[ -d "$HOME/.oh-my-zsh" ] || \
  RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

echo "==> Plugins..."
[ -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ] || \
  git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
[ -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ] || \
  git clone https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"

echo "==> Powerlevel10k..."
[ -d "$ZSH_CUSTOM/themes/powerlevel10k" ] || \
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$ZSH_CUSTOM/themes/powerlevel10k"

echo "==> Configs (.zshrc, .p10k.zsh)..."
cp "$DOTFILES_DIR/.zshrc"    "$HOME/.zshrc"
cp "$DOTFILES_DIR/.p10k.zsh" "$HOME/.p10k.zsh"

echo "==> lazydocker..."
mkdir -p "$HOME/.local/bin"
command -v lazydocker >/dev/null 2>&1 || \
  curl https://raw.githubusercontent.com/jesseduffield/lazydocker/master/scripts/install_update_linux.sh | bash

echo "==> yazi..."
if ! command -v yazi >/dev/null 2>&1; then
  tmp="$(mktemp -d)"; cd "$tmp"
  curl -L https://github.com/sxyazi/yazi/releases/latest/download/yazi-x86_64-unknown-linux-gnu.zip -o yazi.zip
  unzip -o yazi.zip
  mv yazi-x86_64-unknown-linux-gnu/yazi "$HOME/.local/bin/"
  mv yazi-x86_64-unknown-linux-gnu/ya   "$HOME/.local/bin/"
  cd - >/dev/null; rm -rf "$tmp"
fi

echo "==> nvm + Node (22.22.0)..."
[ -d "$HOME/.nvm" ] || curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
export NVM_DIR="$HOME/.nvm"
# shellcheck disable=SC1090
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
nvm install 22.22.0 || true

echo "==> Claude Code (via npm)..."
command -v claude >/dev/null 2>&1 || npm install -g @anthropic-ai/claude-code

echo "==> Cores do git..."
git config --global color.ui auto

# --- Em Linux nativo (Fedora): instala fonte e copia config do WezTerm ---
if [ "$IS_WSL" -eq 0 ]; then
  echo "==> Fonte MesloLGS NF..."
  FONT_DIR="$HOME/.local/share/fonts"; mkdir -p "$FONT_DIR"
  base="https://github.com/romkatv/powerlevel10k-media/raw/master"
  for f in "MesloLGS NF Regular.ttf" "MesloLGS NF Bold.ttf" "MesloLGS NF Italic.ttf" "MesloLGS NF Bold Italic.ttf"; do
    [ -f "$FONT_DIR/$f" ] || curl -fsSL "$base/${f// /%20}" -o "$FONT_DIR/$f"
  done
  fc-cache -f "$FONT_DIR" >/dev/null 2>&1 || true

  echo "==> Config do WezTerm (~/.wezterm.lua)..."
  cp "$DOTFILES_DIR/windows/.wezterm.lua" "$HOME/.wezterm.lua"
  echo "    (instale o WezTerm pelo gerenciador — veja o README)"
fi

echo "==> Definindo zsh como shell padrao..."
if [ "${SHELL:-}" != "$(which zsh)" ]; then
  chsh -s "$(which zsh)" || echo "  (se falhar, rode manualmente: chsh -s \$(which zsh))"
fi

cat <<EOF

============================================================
 Ambiente configurado ($PM).
EOF
if [ "$IS_WSL" -eq 1 ]; then
cat <<'EOF'
 Passos manuais no WINDOWS:
   1. winget install wez.wezterm
   2. Copiar  windows/.wezterm.lua  para  C:\Users\<voce>\.wezterm.lua
   3. Instalar a fonte MesloLGS NF (4 .ttf) e reiniciar o terminal
EOF
else
cat <<'EOF'
 Falta so instalar o WezTerm (veja o README para Fedora).
 Fonte e config do WezTerm ja foram aplicadas.
EOF
fi
echo " Abra um terminal novo para o zsh carregar."
echo "============================================================"
