# Rush Legend

A professional multiplayer endless runner built on Roblox using Roblox Studio, Rojo, Cursor, and Git.

## Project structure

```
RushLegend/
├── src/
│   ├── client/                 # Client-side (StarterPlayerScripts)
│   │   ├── Controllers/        # Client controllers
│   │   ├── UI/                 # Client-side UI logic
│   │   └── Init.client.lua     # Client entry point
│   ├── server/                 # Server-side (ServerScriptService)
│   │   ├── Managers/           # High-level managers
│   │   ├── Services/           # Backend services
│   │   ├── Systems/            # Gameplay systems
│   │   └── Init.server.lua     # Server entry point
│   ├── shared/                 # Shared modules (ReplicatedStorage)
│   │   ├── Core/               # Core framework code
│   │   ├── Config/             # Game configuration
│   │   ├── Networking/         # Remote event/function wrappers
│   │   ├── Utils/              # Utility helpers
│   │   └── Types/              # Shared Luau type definitions
│   ├── ui/                     # UI instances (StarterGui)
│   └── assets/                 # Game assets
├── docs/                       # Documentation
├── tests/                      # Tests
├── .gitignore
├── README.md
└── default.project.json
```

## Requirements

- [Roblox Studio](https://create.roblox.com/)
- [Rojo](https://rojo.space/) 7.x
- [Git](https://git-scm.com/)

## Getting started

Serve the project so Roblox Studio can sync to it:

```bash
rojo serve
```

Then connect from the Rojo plugin inside Roblox Studio.
