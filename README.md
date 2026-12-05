# vimeworld-nix

VimeWorld launcher for Nix/NixOS. Runs the official `.deb` in an FHS sandbox.

[Русская версия](README.ru.md)

![VimeWorld launcher](preview.png)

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

## Update

```bash
./update.sh
```

The GitHub workflow updates `sources.json` every day.

The launcher is unfree. Game data is stored in `~/.vimeworld`.
