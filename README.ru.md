# vimeworld-nix

Лаунчер VimeWorld для Nix/NixOS. Официальный `.deb` запускается в FHS-песочнице.

[English version](README.md)

![Лаунчер VimeWorld](preview.png)

```bash
nix run github:coloramamoe/vimeworld-nix
```

## NixOS

```nix
inputs.vimeworld-nix.url = "github:coloramamoe/vimeworld-nix";
```

```nix
modules = [ vimeworld-nix.nixosModules.default ];
programs.vimeworld.enable = true;
```

Home Manager: `vimeworld-nix.homeManagerModules.default`.

## Обновление

```bash
./update.sh
```

Workflow обновляет `sources.json` раз в день.

Лаунчер `unfree`. Данные игры хранятся в `~/.vimeworld`.
