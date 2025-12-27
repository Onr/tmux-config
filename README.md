# tmux-config

A "clean, pretty, useful" tmux configuration script.

## Features

- **Automated Setup**: Installs `tmux`, `git`, and TPM (Tmux Plugin Manager).
- **Custom Status Bar**: Includes CPU, RAM, and GPU usage, plus date/time and user/host info.
- **Plugins**: Pre-configured with:
    - `tmux-sensible`
    - `tmux-resurrect`
    - `tmux-continuum`
    - `tmux-battery`
    - `tmux-cpu`
- **Quality of Life**:
    - Mouse support
    - Vim-style pane navigation
    - Smarter splits

## Usage

1.  Clone this repository:
    ```bash
    git clone https://github.com/<your-username>/tmux-config.git
    cd tmux-config
    ```

2.  Run the setup script:
    ```bash
    chmod +x setup.sh
    ./setup.sh
    ```

3.  Start tmux:
    ```bash
    tmux
    ```

## Requirements

- Linux or macOS
- `bash`
- A [Nerd Font](https://www.nerdfonts.com/) installed for the status bar icons.
