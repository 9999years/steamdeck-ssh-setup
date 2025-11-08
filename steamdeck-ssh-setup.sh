#!/usr/bin/env bash

# See README.md for instructions.

# https://stackoverflow.com/a/246128
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"

set -ex

echo "Setting a password so we can run sudo commands"
passwd

echo "Creating ~/.ssh/authorized_keys and setting permissions"
# See: https://superuser.com/a/215506
mkdir -p ~/.ssh
chmod 700 ~/.ssh

touch ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys

echo "Looking for a public key to add to ~/.ssh/authorized_keys"
for path in id_rsa.pub \
        id_ecdsa.pub \
        id_ecdsa_sk.pub \
        id_ed25519.pub \
        id_ed25519_sk.pub \
        id_dsa.pub; do
    abs_path="$script_dir/$path"
    if [[ -f "$abs_path" ]]; then
        echo "Adding $abs_path to ~/.ssh/authorized_keys"
        cat "$abs_path" >> ~/.ssh/authorized_keys
    fi
done

echo "Ensuring 'PermitRootLogin no' and 'PasswordAuthentication no' are set in /etc/ssh/sshd_config"
add_to_sshd_config=()

if ! grep --extended-regexp --quiet '^\s*PermitRootLogin\s+no\s*$' /etc/ssh/sshd_config; then
    add_to_sshd_config+=("PermitRootLogin no")
fi

if ! grep --extended-regexp --quiet '^\s*PasswordAuthentication\s+no\s*$' /etc/ssh/sshd_config; then
    add_to_sshd_config+=("PasswordAuthentication no")
fi

if (( ${#add_to_sshd_config[@]} != 0 )); then
    sshd_config_temp=$(mktemp)
    chmod 644 "$sshd_config_temp"
    echo "# ======= Added by https://github.com/9999years/steamdeck-ssh-setup ========" >> "$sshd_config_temp"
    for line in "${add_to_sshd_config[@]}"; do
        echo "$line" >> "$sshd_config_temp"
    done
    echo "# ====== End added by https://github.com/9999years/steamdeck-ssh-setup ======" >> "$sshd_config_temp"
    cat /etc/ssh/sshd_config >> "$sshd_config_temp"
    sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak
    sudo mv "$sshd_config_temp" /etc/ssh/sshd_config
    sudo chown root /etc/ssh/sshd_config
fi

echo "Enabling sshd.service and setting it to start automatically"
sudo systemctl enable --now sshd
