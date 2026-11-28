<div align="center">
  <img src="assets/icon.png" width="128" alt="computercraft icon">

  # computercraft

  A collection of programs for [CC: Tweaked](https://tweaked.cc/) computers.
</div>

`root/` mirrors a CC:Tweaked computer's filesystem root and is what you copy onto an in-game computer (or mount via `craftos-pc`).

## Layout

```
root/
├── startup.lua              -- sets up FHS dirs (/bin, /lib, /home) and PATH on boot
├── bin/
│   └── agent.lua             -- entry point for the AI agent program (see below)
├── home/.secret/apikey.lua   -- (gitignored) secrets, e.g. the AI agent's OpenAI API key
└── lib/
    ├── ai/                   -- library backing the AI agent program
    └── tools/                -- tool implementations the AI agent can call
```

More programs and libraries will be added here over time; the sections below only cover what currently exists.

## Programs

Programs live in `/bin`, which `startup.lua` adds to the shell `PATH` on boot, so each one can be launched from the CraftOS shell just by typing its name.

| Program | Description |
| --- | --- |
| `agent` | Runs a custom harness (`lib/ai/chat.lua`) driving a REPL chat loop against the OpenAI Responses API, with tool access to peripherals, weather data, and geocoding so it can act on the world around it (e.g. "say hi in chat" via a chatbox peripheral). |

## Running in an emulator

Enter the dev shell to get `craftos-pc` (and `lua`, `envsubst`):

```sh
nix develop
```

Then launch [CraftOS-PC](https://www.craftos-pc.cc/) pointed at `root/` as the startup computer's filesystem:

```sh
craftos-pc --start-dir root
```

This boots a computer straight into `root/`, so `startup.lua` runs and any program under `bin/` (e.g. `agent`) can be launched by name from the shell, same as on a real in-game computer.
