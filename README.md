# dotfiles

Meu ambiente de terminal: zsh + Oh My Zsh + Powerlevel10k, com lazydocker,
yazi, nvm/Node e Claude Code. Emulador: WezTerm.

Funciona em **Ubuntu/WSL** (apt) e **Fedora** (dnf) — o `install.sh` detecta
o sistema sozinho.

## Conteúdo

```
dotfiles/
├── install.sh          # instala tudo e aplica os configs (apt ou dnf)
├── .zshrc              # config do zsh (plugins, tema, PATH, nvm)
├── .p10k.zsh           # aparência do prompt Powerlevel10k
└── windows/
    └── .wezterm.lua    # config do WezTerm (portável: Windows OU Linux)
```

> O `.wezterm.lua` é o mesmo nos dois mundos: no Windows ele abre no WSL Ubuntu;
> no Linux nativo (Fedora) usa o shell local. A troca é automática (detecta o SO).

## Instalar

### Fedora (Linux nativo)

```bash
git clone <URL-DESTE-REPO> ~/dotfiles
cd ~/dotfiles && chmod +x install.sh && ./install.sh
```

O script instala tudo, **a fonte MesloLGS NF** e copia o `~/.wezterm.lua`
automaticamente. Só falta instalar o **WezTerm**:

```bash
# opção 1 — COPR oficial
sudo dnf copr enable wezfurlong/wezterm-nightly
sudo dnf install wezterm

# opção 2 — Flatpak
flatpak install flathub org.wezfurlong.wezterm
```

### Ubuntu / WSL (no trabalho)

```bash
# (Windows, se ainda nao tiver WSL) PowerShell admin:
#   wsl --install -d Ubuntu ; wsl --set-default Ubuntu

git clone <URL-DESTE-REPO> ~/dotfiles
cd ~/dotfiles && chmod +x install.sh && ./install.sh
```

No WSL, fonte e WezTerm são do lado Windows — faça manual:
1. `winget install wez.wezterm`
2. Copiar `windows/.wezterm.lua` → `C:\Users\<voce>\.wezterm.lua`
3. Instalar a fonte **MesloLGS NF** (4 `.ttf`):
   https://github.com/romkatv/powerlevel10k#manual-font-installation

## Observações

- O `install.sh` pode pedir a senha do sudo e trocar o shell padrão para zsh
  (pede a senha do usuário). Feche e reabra o terminal ao final.
- Se der `bad interpreter: ...^M` (fim de linha do Windows):
  `sed -i 's/\r$//' install.sh` e rode de novo.
- No Fedora, `chsh` vem do pacote `util-linux-user` (o script já instala).

## Atualizar os dotfiles (quando mudar algo)

```bash
cp ~/.zshrc ~/.p10k.zsh ~/dotfiles/
cp ~/.wezterm.lua ~/dotfiles/windows/          # no Fedora
# (no WSL, copie de C:\Users\<voce>\.wezterm.lua)
cd ~/dotfiles && git add -A && git commit -m "atualiza configs" && git push
```
