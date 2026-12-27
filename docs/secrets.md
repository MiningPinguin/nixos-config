# Secrets

Keys never enter the Nix store or the repository in clear text. agenix encrypts each secret to the public keys of the machines allowed to read it, and NixOS decrypts it at activation.

## Pieces

- `secrets/secrets.nix` maps each encrypted file to its recipients.
- `secrets/<name>.age` is that file, encrypted with age.
- `age.secrets.<name>` in a host file says where it decrypts and who may read it. The path is `/run/agenix/<name>`.

The host module comes from the `agenix` input, imported by the host that needs a secret. A host without the import has no `age` options.

## Post-quantum keys

age 1.4 generates hybrid ML-KEM-768 + X25519 keys by default (`age1pq1...`). SSH keys and classic `age1...` keys are X25519 only, so age warns that recorded ciphertext could be decrypted by a future quantum computer. The secrets here use a post-quantum age key; do not add SSH host keys as recipients.

The private key lives at `~/.config/age/keys.txt`, outside Git. Back it up: without it the encrypted files cannot be decrypted. Replacing it means generating a new key, updating `secrets/secrets.nix`, re-encrypting every file, and updating `age.identityPaths`.

## Editing

On d-mk4, `edit-secret` wraps ragenix with the rules and identity paths:

```bash
edit-secret secrets/openrouter-api-key.age
```

Run it from the repository root. It opens the decrypted value in `$EDITOR` and re-encrypts it on save. The new value reaches `/run/agenix` on the next rebuild. Without the wrapper:

```bash
ragenix --rules secrets/secrets.nix --identity ~/.config/age/keys.txt \
  --edit secrets/openrouter-api-key.age
```

## Adding one

1. Add the file and its recipient to `secrets/secrets.nix`.
2. Encrypt it:

   ```bash
   age -r "$(age-keygen -y ~/.config/age/keys.txt)" -o secrets/<name>.age
   ```

   Type the value and end with Ctrl-D.
3. Declare `age.secrets.<name>` in the host file that uses it, with the owner and mode the consumer needs.
4. Point the program at `/run/agenix/<name>`.

`age-inspect` on an encrypted file should list `mlkem768x25519`; anything else is not post-quantum.

## On d-mk4

`hosts/d-mk4/secrets.nix` declares `age.secrets.openrouter-api-key`, which activation decrypts to `/run/agenix/openrouter-api-key`, owned by `miningpinguin` with mode `0400`. OpenCode reads the key from there; see [Local models](local-models.md#openrouter).

The identity path is `/home/miningpinguin/.config/age/keys.txt`, which must exist before activation. The rebuild does not create it.
