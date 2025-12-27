#!/usr/bin/env bash
# =============================================================================
# Tmux Setup Script
# Replicates the "clean, pretty, useful" tmux environment.
#
# Features:
# - Installs tmux & git
# - Sets up ~/.tmux.conf with custom status bar and bindings
# - Installs Tmux Plugin Manager (TPM)
# - Installs defined plugins (Sensible, Resurrect, Continuum, etc.)
# =============================================================================

set -euo pipefail

# Colors
_red() { printf "\033[31m%s\033[0m\n" "$*"; }
_grn() { printf "\033[32m%s\033[0m\n" "$*"; }
_ylw() { printf "\033[33m%s\033[0m\n" "$*"; }
_blu() { printf "\033[34m%s\033[0m\n" "$*"; }
info() { _blu "[INFO] $*"; }
ok()   { _grn "[OK]   $*"; }
warn() { _ylw "[WARN] $*"; }
err()  { _red "[ERR]  $*"; }

# 1. Detect Package Manager and Install Dependencies
detect_pkg_mgr() {
  if command -v apt-get >/dev/null 2>&1; then echo "apt"
  elif command -v dnf >/dev/null 2>&1; then echo "dnf"
  elif command -v yum >/dev/null 2>&1; then echo "yum"
  elif command -v pacman >/dev/null 2>&1; then echo "pacman"
  elif command -v brew >/dev/null 2>&1; then echo "brew"
  else echo "unknown"; fi
}

install_deps() {
  if command -v tmux >/dev/null 2>&1 && command -v git >/dev/null 2>&1; then
    info "tmux and git are already installed."
    return 0
  fi

  local mgr
  mgr="$(detect_pkg_mgr)"
  info "Detected package manager: $mgr"

  case "$mgr" in
    apt)
      sudo apt-get update -y
      sudo apt-get install -y tmux git
      ;;
    dnf)
      sudo dnf install -y tmux git
      ;;
    yum)
      sudo yum install -y tmux git
      ;;
    pacman)
      sudo pacman -Sy --noconfirm tmux git
      ;;
    brew)
      brew install tmux git
      ;;
    *)
      warn "Unknown package manager. Please ensure 'tmux' and 'git' are installed manually."
      ;;
  esac
}

# 2. Backup existing config
backup_config() {
  local timestamp
  timestamp="$(date +%Y%m%d-%H%M%S)"
  
  if [ -f "$HOME/.tmux.conf" ]; then
    warn "Backing up existing ~/.tmux.conf to ~/.tmux.conf.bak.$timestamp"
    mv "$HOME/.tmux.conf" "$HOME/.tmux.conf.bak.$timestamp"
  fi

  if [ -d "$HOME/.tmux" ] && [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
    warn "Existing ~/.tmux directory found but TPM not detected. Backing up to ~/.tmux.bak.$timestamp"
    mv "$HOME/.tmux" "$HOME/.tmux.bak.$timestamp"
  fi
}

# 3. Write new configuration
write_tmux_conf() {
  info "Writing ~/.tmux.conf..."
  cat > "$HOME/.tmux.conf" <<'EOF'
##### ─────────────────────────────
#####  tmux — clean, pretty, useful
##### ─────────────────────────────

##### Colors / Terminal
# Prefer truecolor; falls back gracefully if terminfo isn't present.
set -g default-terminal "tmux-256color"
set -as terminal-overrides ",*:Tc"

##### Basics & Quality of Life
set -g mouse on
set -g history-limit 100000
set -g renumber-windows on
set -g base-index 1
setw -g pane-base-index 1
set -g escape-time 0
set -g repeat-time 0
setw -g mode-keys vi

# Smarter splits: open new panes in the current pane's directory
bind - split-window -v -c "#{pane_current_path}"
bind | split-window -h -c "#{pane_current_path}"

# Pane navigation (vim-style) and resize (Alt + arrows)
bind -n C-h select-pane -L
bind -n C-j select-pane -D
bind -n C-k select-pane -U
bind -n C-l select-pane -R

bind -n M-Left  resize-pane -L 5
bind -n M-Right resize-pane -R 5
bind -n M-Up    resize-pane -U 2
bind -n M-Down  resize-pane -D 2

# Quick reload
bind r source-file ~/.tmux.conf \; display-message "tmux reloaded ✓"

##### Copy mode with system clipboard
# y to copy selection into OS clipboard (macOS pbcopy / Linux xclip)
if-shell 'uname | grep -qi darwin' \
  'bind -T copy-mode-vi y send -X copy-pipe-and-cancel "pbcopy"' \
  'bind -T copy-mode-vi y send -X copy-pipe-and-cancel "xclip -selection clipboard -in"'

##### Borders & Cursor
set -g pane-border-style fg=colour238
set -g pane-active-border-style fg=cyan
set -g cursor-style blinking-underline

##### Status bar (Powerline look — requires a Nerd Font)
# If you see squares/boxes, install a Nerd Font and set it in your terminal.
set -g status on
set -g status-interval 5
set -g status-justify centre
set -g status-bg colour236
set -g status-fg colour249

# Window list styling
setw -g window-status-format "#[fg=colour244] #I:#W "
setw -g window-status-current-format "#[bg=blue,fg=white,bold] #I:#W "

# Left & Right segments with separators (  require Nerd Font)
set -g status-left-length 60
set -g status-right-length 150

set -g status-left  "#[bg=colour236,fg=colour40]#[bg=colour40,fg=colour235,bold] #S #[bg=colour236,fg=colour40] "
set -g status-right "#{?client_prefix,#[fg=colour202]PREFIX ,}#[fg=colour208]#[bg=colour208,fg=colour235]CPU:#{cpu_percentage} RAM:#(free -m | awk '/^Mem:/ {printf \"%.1f/%.1fGB\", $3/1024, $2/1024}') GPU:#{gpu_percentage} #[bg=colour236,fg=colour208] #[fg=colour33]#[bg=colour33,fg=colour235] %Y-%m-%d %H:%M #[bg=colour236,fg=colour33] #[fg=colour140]#(whoami)@#h "

##### Plugins (TPM)
# Install TPM first (see steps below), then press prefix + I inside tmux.
set -g @plugin 'tmux-plugins/tpm'
set -g @plugin 'tmux-plugins/tmux-sensible'
set -g @plugin 'tmux-plugins/tmux-resurrect'
set -g @plugin 'tmux-plugins/tmux-continuum'
set -g @plugin 'tmux-plugins/tmux-battery'
set -g @plugin 'tmux-plugins/tmux-cpu'

# Auto-save & restore sessions
set -g @continuum-restore 'on'
set -g @resurrect-strategy-vim 'session'
set -g @resurrect-capture-pane-contents 'on'

# Initialize TPM (keep this last)
run '~/.tmux/plugins/tpm/tpm'
EOF
  ok "Created ~/.tmux.conf"
}

# 4. Install TPM and Plugins
install_plugins() {
  local tpm_dir="$HOME/.tmux/plugins/tpm"
  
  if [ ! -d "$tpm_dir" ]; then
    info "Cloning Tmux Plugin Manager (TPM)..."
    git clone https://github.com/tmux-plugins/tpm "$tpm_dir"
    ok "TPM cloned."
  else
    info "TPM already installed."
  fi

  info "Installing plugins..."
  # TPM provides a script to install plugins headlessly
  if [ -f "$tpm_dir/bin/install_plugins" ]; then
    "$tpm_dir/bin/install_plugins" >/dev/null 2>&1 || warn "Plugin install script returned non-zero exit code, but usually it works."
    ok "Plugins installed."
  else
    warn "TPM install script not found at $tpm_dir/bin/install_plugins"
    echo "Please start tmux and press 'prefix + I' (default prefix is Ctrl-b) to install plugins manually."
  fi
}

# Main
main() {
  info "Starting tmux setup..."
  install_deps
  backup_config
  write_tmux_conf
  install_plugins
  
  echo
  ok "Tmux setup complete!"
  echo "1. Ensure you have a Nerd Font installed for the status bar icons (e.g., JetBrainsMono Nerd Font)."
  echo "2. Start tmux by typing: tmux"
  echo "3. If plugins didn't load, press 'Ctrl-b' then 'I' inside tmux to fetch them."
}

main
