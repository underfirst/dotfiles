########################################
# Install OS Specific common packages
########################################
if [ "$(uname)" = 'Darwin' ]; then
  echo "Setup MacOS specific packages."

  echo "Finish MacOS specific setup."
elif [ "$(uname)" = 'Linux' ]; then
  echo "Setup Linux specific packages."
  if [ "$(command -v apt)" ]; then
    echo "Start apt based setup."
    apt -y update
    export DEBIAN_FRONTEND=noninteractive
    export TZ="Asia/Tokyo"
    apt install -y tzdata
    ln -fs /usr/share/zoneinfo/$TZ/ /etc/localtime
    dpkg-reconfigure --frontend noninteractive tzdata

    apt -y upgrade

    apt install -y build-essential libffi-dev libssl-dev zlib1g-dev liblzma-dev libbz2-dev \
      libreadline-dev libsqlite3-dev libopencv-dev tk-dev libz-dev git curl zsh
  fi
fi

########################################
# Install brew package manager
########################################
echo "Install brew."
if [ ! "$(command -v brew)" ]; then
  export NONINTERACTIVE=1
  echo "Homebrew is not installed, Installing homebrew."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  if [ "$(uname)" = "Darwin" ]; then
    echo 'export PATH=$PATH:/opt/homebrew/bin' >>~/.zshrc
    echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >>~/.zshrc
    source ~/.zshrc
  elif [ "$(uname)" = "Linux" ]; then
    echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"' >>~/.zshrc
    echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"' >>~/.bashrc
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
    source ~/.bashrc
  fi
fi

########################################
# Install common packages
########################################
echo "Install common packages with brew."
brew update
brew upgrade
brew bundle install

source ~/.zshrc

pipx install sqlit-tui

# Install cod
cd ~
git clone https://github.com/dim-an/cod.git
cd cod
go build
cd ~

# Install starship
if [ ! -e ~/.config/starship.toml ]; then
  mkdir -p ~/.config
  cp ~/dotfiles/configs/starship.toml ~/.config/starship.toml
fi

# Install yazi
git clone https://github.com/sxyazi/yazi.git ~/.config/yazi/yazi
git clone https://github.com/yazi-rs/flavors.git ~/.config/yazi/flavors
mkdir -p ~/.config/yazi
ln -s ~/dotfiles/configs/yazi/ ~/.config/yazi/
ln -s ~/dotfiles/configs/yazi/flavors/ ~/.config/yazi/flavors/
ln -s /root/dotfiles/configs/yazi/init.lua ~/.config/yazi/init.lua
ln -s /root/dotfiles/configs/yazi/keymap.toml ~/.config/yazi/keymap.toml
ln -s /root/dotfiles/configs/yazi/package.toml ~/.config/yazi/package.toml
ln -s /root/dotfiles/configs/yazi/theme.toml ~/.config/yazi/theme.toml
ln -s /root/dotfiles/configs/yazi/yazi.toml ~/.config/yazi/yazi.toml
ya pkg install

# Install tmux plugin manager
if [ ! -e ~/.tmux/plugins/tpm ]; then
  git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
  ~/.tmux/plugins/tpm/bin/install_plugins
fi

# git configs
git config --global merge.tool ec
git config --global pull.rebase true
git config --global rerere.enabled true
git config --global fetch.prune true
git config --global rebase.autoStash true
git config --global core.editor "nvim"
git config --global core.excludesFile ~/.config/git/ignore

# nvim headless setup
nvim --headless "+Lazy! sync" +qa
nvim --headless "+TSUpdate" +qa
nvim --headless "+MasonInstall lua-language-server pyright clangd cmakelang cmakelint docker-compose-language-service dockerfile-language-server json-lsp markdownlint-cli2 marksman ruff shfmt tree-sitter-cli yaml-language-server" +qa
nvim --headless "+MasonUpdate" +qa

########################################
# common dotfile settings
########################################
echo "Link dotfiles."
ln -s ~/dotfiles/.tmux.conf ~/.tmux.conf
ln -s ~/dotfiles/.vimrc ~/.vimrc
ln -s ~/dotfiles/vim ~/.vim

mkdir -p ~/.config
mkdir -p ~/.config/herdr
if [ -e ~/.config/herdr/config.toml ] && [ ! -L ~/.config/herdr/config.toml ]; then
  herdr_config_backup="$HOME/.config/herdr/config.toml.backup.$(date +%Y%m%d%H%M%S)"
  mv ~/.config/herdr/config.toml "$herdr_config_backup" || exit 1
fi
ln -sfn ~/dotfiles/configs/herdr/config.toml ~/.config/herdr/config.toml

# GitHub Copilot CLI skills are instruction files, separate from Herdr's UI config.
copilot_home="${COPILOT_HOME:-$HOME/.copilot}"
copilot_skills_dir="$copilot_home/skills"
copilot_herdr_orchestrator="$copilot_skills_dir/herdr-copilot-orchestrator"
mkdir -p "$copilot_skills_dir"
if [ -e "$copilot_herdr_orchestrator" ] && [ ! -L "$copilot_herdr_orchestrator" ]; then
  copilot_skill_backup="$copilot_herdr_orchestrator.backup.$(date +%Y%m%d%H%M%S)"
  mv "$copilot_herdr_orchestrator" "$copilot_skill_backup" || exit 1
fi
ln -sfn "$HOME/dotfiles/configs/copilot/skills/herdr-copilot-orchestrator" "$copilot_herdr_orchestrator"

ln -s ~/dotfiles/nvim ~/.config/nvim
if [ ! -e ~/.config/mise ]; then
  ln -s ~/dotfiles/configs/mise ~/.config/mise
fi
echo 'source ~/dotfiles/.zshrc' >>~/.zshrc

ln -s ~/.dotfiles/configs/wezterm/wezterm.lua ~/.config/wezterm/wezterm.lua
