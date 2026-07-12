# Rush Legends

A Roblox game project managed with [Rojo](https://rojo.space/).

## Requirements

- [Rojo](https://rojo.space/docs/v7/getting-started/installation/) 7.x
- [Roblox Studio](https://create.roblox.com/) with the Rojo plugin installed

## Project structure

```
.
├── default.project.json   # Rojo project definition (maps files -> Roblox instances)
└── src/
    ├── client/            # LocalScripts (StarterPlayerScripts)
    ├── server/            # ServerScripts (ServerScriptService)
    └── shared/            # ModuleScripts (ReplicatedStorage)
```

## Getting started

1. Install Rojo (prebuilt binary or `cargo install rojo`).
2. Serve the project so Studio can sync to it:

   ```bash
   rojo serve
   ```

3. In Roblox Studio, open the Rojo plugin and click **Connect**.

## Building a place file

To build a standalone `.rbxlx` place file:

```bash
rojo build -o RushLegends.rbxlx
```
