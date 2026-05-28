#!/usr/bin/env bash
RICE_DIR="${RICE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$RICE_DIR/lib/common.sh"

# ── Starship ──────────────────────────────────────────────────────────────────
step "8. Starship"
if ! command -v starship &>/dev/null; then
    info "Installation Starship via apt..."
    sudo apt install -y starship 2>/dev/null \
        || { curl -sS https://starship.rs/install.sh | sh -s -- --yes \
             && ok "Starship installé (curl fallback)" \
             || warn "Starship install échoué — relance manuellement"; }
fi
ok "Starship prêt"

backup_file "$HOME/.config/starship.toml"
cat <<'EOF' > "$HOME/.config/starship.toml"
"$schema" = 'https://starship.rs/config-schema.json'
add_newline  = true
command_timeout = 1000

format = """
[╭─](bold #7aa2f7)\
$os$username$directory$git_branch$git_status\
$python$nodejs$rust$golang$cmd_duration\
$line_break\
[╰─](bold #7aa2f7)$character"""

[os]
disabled = false
style    = "bold #bb9af3"

[os.symbols]
Ubuntu = ""
Linux  = ""

[directory]
style             = "bold #7aa2f7"
format            = "[ $path]($style)[$read_only]($read_only_style) "
truncation_length = 3
truncation_symbol = "…/"
read_only         = " 󰌾"

[git_branch]
style  = "bold #9ece6a"
format = "[$symbol$branch]($style) "
symbol = " "

[git_status]
style  = "bold #f7768e"
format = '([$all_status$ahead_behind]($style) )'

[cmd_duration]
min_time = 2000
style    = "bold #e0af68"
format   = "[⏱ $duration]($style) "

[character]
success_symbol = "[❯](bold #9ece6a)"
error_symbol   = "[❯](bold #f7768e)"

[python]
symbol = " "
style  = "bold #e0af68"

[nodejs]
symbol = " "
style  = "bold #9ece6a"
EOF
ok "starship.toml écrit"

# ── Zsh + Oh My Zsh ───────────────────────────────────────────────────────────
step "8. Zsh + Oh My Zsh"
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    info "Installation Oh My Zsh..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
        "" --unattended && ok "Oh My Zsh installé" || warn "Oh My Zsh install échoué"
else
    ok "Oh My Zsh déjà présent"
fi

ZSH_CUSTOM="${HOME}/.oh-my-zsh/custom"
if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]]; then
    git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions \
        "$ZSH_CUSTOM/plugins/zsh-autosuggestions" 2>/dev/null \
        && ok "zsh-autosuggestions cloné" || warn "Clonage zsh-autosuggestions échoué"
fi
if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]]; then
    git clone --depth 1 https://github.com/zsh-users/zsh-syntax-highlighting \
        "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" 2>/dev/null \
        && ok "zsh-syntax-highlighting cloné" || warn "Clonage zsh-syntax-highlighting échoué"
fi

backup_file "$HOME/.zshrc"
cat <<'EOF' > "$HOME/.zshrc"
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
ENABLE_CORRECTION="true"
HIST_STAMPS="yyyy-mm-dd"
plugins=(git zsh-autosuggestions zsh-syntax-highlighting fzf z)
source $ZSH/oh-my-zsh.sh

export PATH="$HOME/.local/bin:$PATH"
export QT_QPA_PLATFORMTHEME=qt5ct
export BAT_THEME="Dracula"
export FZF_DEFAULT_OPTS='
  --color=bg+:#24283b,bg:#1a1b26,spinner:#7aa2f7,hl:#f7768e
  --color=fg:#a9b1d6,header:#f7768e,info:#9ece6a,pointer:#7aa2f7
  --color=marker:#7aa2f7,fg+:#c0caf5,prompt:#bb9af3,hl+:#f7768e'

# Aliases
alias ls='eza --icons --group-directories-first 2>/dev/null || ls --color=auto'
alias ll='eza -la --icons --group-directories-first 2>/dev/null || ls -la --color=auto'
alias lt='eza --tree --icons --level=2 2>/dev/null || true'
alias cat='bat --style=plain 2>/dev/null || cat'
alias grep='grep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
alias cp='cp -iv'
alias mv='mv -iv'
alias mkdir='mkdir -pv'

# zoxide
eval "$(zoxide init zsh 2>/dev/null)" || true

# Starship
eval "$(starship init zsh 2>/dev/null)" || true

# fastfetch au démarrage (terminal interactif hors tmux)
[[ $- == *i* && -z "$TMUX" ]] && command -v fastfetch &>/dev/null && fastfetch
EOF

if [[ "$SHELL" != "$(which zsh 2>/dev/null)" ]]; then
    chsh -s "$(which zsh)" 2>/dev/null \
        && ok "Shell → zsh" \
        || warn "chsh échoué — lance 'chsh -s \$(which zsh)' manuellement"
fi
ok "Zsh + Oh My Zsh configurés"
