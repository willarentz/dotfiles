#!/bin/sh

echo 'Backing up old settings'
# first create a backup
FILE=$HOME/dotfile_backup_`date '+%d%m%y-%H:%M'`.tar.gz
tar --ignore-failed-read -zcvpf $FILE $HOME/.vim $HOME/.vimrc $HOME/.tmux.conf $HOME/.tmux.powerline.conf $HOME/.config/fish $HOME/.config/nvim $HOME/.config/peco $HOME/.config/tmux $HOME/.config/vim || { echo 'Backup failed; aborting'; exit 1; }

echo 'Erasing old settings'

# erase current settings
rm -Rf $HOME/.vim
rm -f $HOME/.vimrc
rm -f $HOME/.tmux.conf
rm -f $HOME/.tmux.powerline.conf
rm -Rf $HOME/.config/fish
rm -Rf $HOME/.config/nvim
rm -Rf $HOME/.config/peco
rm -Rf $HOME/.config/tmux
rm -Rf $HOME/.config/vim

echo 'Installing settings'
# Install by copying the files
if [ -d $HOME/.config ]
then
  echo ".config exists"
else
  echo "making: .config"
  mkdir $HOME/.config
fi
cp -R `pwd`/.vim $HOME/.vim
cp `pwd`/.vimrc $HOME/.vimrc
cp `pwd`/.tmux.conf $HOME/.tmux.conf
cp `pwd`/.tmux.powerline.conf $HOME/.tmux.powerline.conf
cp -R `pwd`/.config/fish $HOME/.config/fish
cp -R `pwd`/.config/nvim $HOME/.config/nvim
cp -R `pwd`/.config/peco $HOME/.config/peco
cp -R `pwd`/.config/tmux $HOME/.config/tmux
cp -R `pwd`/.config/vim $HOME/.config/vim

#  Set up Neovim (see nvim_instructions.txt)
# coc.nvim needs a recent Node.js; upgrade with `n` if the installed one is older than 18
NODE_MAJOR=$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)
if [ "$NODE_MAJOR" -lt 18 ]; then
  echo "Node.js $NODE_MAJOR is too old for coc.nvim; installing latest with n"
  sudo npm install -g n && sudo n latest
fi

# vim-plug bootstrap (init.vim only fetches it on interactive startup)
PLUG_VIM=$HOME/.local/share/nvim/site/autoload/plug.vim
if [ ! -f "$PLUG_VIM" ]; then
  curl -fLo "$PLUG_VIM" --create-dirs \
    https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
fi

# install and update plugins without opening the editor
nvim --headless "+PlugUpgrade" "+PlugInstall --sync" "+PlugUpdate --sync" +qa
echo 'Neovim plugins installed'

#echo 'Installing fisher'
#curl -sL https://git.io/fisher | source && fisher install jorgebucaran/fisher
#sleep 1
#echo 'Installing fisher plugins'
# installing fisher plugins

#fisher install jorgebucaran/fisher
#fisher install eth-p/fish-plugin-sudo
#fisher install takashabe/fish-fzf
#fisher install decors/fish-ghq
#fisher install barnybug/docker-fish-completion
