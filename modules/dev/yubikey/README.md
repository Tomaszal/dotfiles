# YubiKey PIV

Configures [yubikey-agent](https://github.com/FiloSottile/yubikey-agent) for SSH and [age-plugin-yubikey](https://github.com/str4d/age-plugin-yubikey) with [rage](https://github.com/str4d/rage) for `age` in [module.nix](module.nix). Public keys and the YubiKey `age` identity stub live in [tomaszal/keys](https://github.com/tomaszal/keys) and are wired into Git in [keys.nix](../../users/tomaszal/keys.nix).

## Provisioning

Resetting PIV leaves FIDO2/WebAuthn untouched. Do not use `yubikey-agent -setup`; it provisions a single always-touch slot instead of the two-slot layout below. See [Yubico PIV commands](https://docs.yubico.com/software/yubikey/tools/ykman/PIV_Commands.html) for flag details.

Reset PIV and set a PIN, PUK, and PIN-protected management key:

```sh
ykman piv reset
ykman piv access change-pin
ykman piv access change-puk
ykman piv access change-management-key --algorithm tdes --protect
```

Generate the SSH keys (`O=yubikey-agent` is required for retired-slot discovery; placing `interactive` in slot `82` before `unattended` in `83` makes unpinned hosts require touch):

```sh
ykman piv keys generate --algorithm eccp384 --pin-policy once --touch-policy cached 82 /tmp/yk-82.pem
ykman piv certificates generate --hash-algorithm sha384 --valid-days 15330 --subject "CN=SSH interactive,O=yubikey-agent" 82 /tmp/yk-82.pem

ykman piv keys generate --algorithm eccp384 --pin-policy once --touch-policy never 83 /tmp/yk-83.pem
ykman piv certificates generate --hash-algorithm sha384 --valid-days 15330 --subject "CN=SSH unattended,O=yubikey-agent" 83 /tmp/yk-83.pem
```

Generate the hybrid `age` key in retired slot `84` (UI slot `3`; pair `age1tagpq1...` only with PQ recipients such as `age1pq1...`):

```sh
age-plugin-yubikey --generate --slot 3 --type tagpq --name age --pin-policy once --touch-policy cached
```

Require touch for management-key operations last so `age-plugin-yubikey` does not stall on an unprompted touch:

```sh
ykman piv access change-management-key --algorithm tdes --protect --touch
```

Export the SSH public keys with `ssh-add -L`, publish them alongside the `age` recipient and identity stub in [tomaszal/keys](https://github.com/tomaszal/keys), and remove `/tmp/yk-82.pem` and `/tmp/yk-83.pem`.
