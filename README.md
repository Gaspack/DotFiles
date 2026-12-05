# 1. Install chezmoi + apply in one shot (even if chezmoi isn't installed yet)
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply gaspack/dotfiles

# 2. Testing and SSH

- pass-cli login
- pass-cli ssh-agent start
- chezmoi state reset

# 3. Re-apply so encrypted files (SSH keys) get decrypted
chezmoi apply

# Package installation
# Packages are declared in `.chezmoidata/packages.yaml`.
# `run_once_install-packages.sh.tmpl` installs those packages the first time `chezmoi apply` runs.
# from https://github.com/PatFitzner/dotfiles/tree/main/dot_config