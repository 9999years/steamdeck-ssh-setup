# steamdeck-ssh-setup.sh

Having `sshd` enabled on your Steam Deck is very convenient. But getting `sshd`
enabled and adding your public key to `~/.ssh/authorized_keys` is very finicky.
Unless you have a USB-C dock with a keyboard and mouse handy to plug your Steam
Deck into, typing the shell commands needed to enable `sshd` is annoying to say
the least!

This script automates `sshd` setup for Steam Decks. You _will_ need to type a
password three times (twice to set the password and once for `sudo`), but
that's it; no typing commands into the shell manually.

## Usage

1. Connect a USB drive to your computer.
2. Format it with exFAT, which makes it readable/writable from macOS, Windows,
   and Linux.
3. Copy `steamdeck-ssh-setup.sh` to the USB drive.

4. Put your public key in a file named e.g. `id_ed25519.pub`.
   Put the public key file in the same directory as `steamdeck-ssh-setup.sh`.

   The public key file can have any of these names: `id_rsa.pub`,
   `id_ecdsa.pub`, `id_ecdsa_sk.pub`, `id_ed25519.pub`, `id_ed25519_sk.pub`, or
   `id_dsa.pub`. The name doesn't matter, only the contents are used.

   E.g. `id_ed25519.pub` might contain:

   ```
   ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKXCjUXZdC0+FiilbVLqnWRL4KsHICae/q0cqfvwXZW3 my-cool-key-2025-11-07
   ```

5. Enter Desktop Mode in the Steam Deck from the Power menu.
6. Eject the USB drive from your computer and plug it into your Steam Deck.
7. Open a file browser and navigate to the USB drive.
8. Double click `steamdeck-ssh-setup.sh` to launch it.
9. Sorry, you need to type for this part:
   1. Enter a new password for your Linux account on your Steam Deck.
   2. Enter the password again to confirm it.
   3. Enter the password again for the `sudo` prompt.
10. Enjoy!

## What does it do?

`steamdeck-ssh-setup.sh` does a couple things:

1. Sets a password for your Linux account with `passwd` so you can run `sudo` commands.

2. Creates `~/.ssh/authorized_keys` and copies public keys from the script
   directory into it.

3. Ensures that `PermitRootLogin no` and `PasswordAuthentication no` are set in
   `/etc/ssh/sshd_config`. (If you want to configure other settings, it should
   be pretty easy to extend, though note that it adds the settings to the
   _start_ of the `sshd_config` file so that they don't get unintentionally
   added to a `Match` block.)

4. Enables and starts `sshd.service`.
