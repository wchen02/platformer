# Documentation

Team collaboration documentation for the Super Mario-style 2D platformer.

## Guides

| Document | Audience | Purpose |
|----------|----------|---------|
| [CONTRIBUTING.md](../CONTRIBUTING.md) | All contributors | Branching, PRs, spec-first workflow, adding content |
| [DEVELOPER_GUIDE.md](DEVELOPER_GUIDE.md) | New developers | Setup, project structure, common tasks, troubleshooting |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Developers | Scene hierarchy, data flow, system design, signal architecture |
| [TESTING.md](TESTING.md) | Developers, QA | Headless tests, level validation, acceptance criteria, manual checklist |
| [STYLE_GUIDE.md](STYLE_GUIDE.md) | Developers | GDScript conventions, naming, scene and script patterns |

## Specs (design source of truth)

All game design and technical specifications live in `specs/`:

| Spec | Content |
|------|---------|
| [00-overview.md](../specs/00-overview.md) | Vision, scope, core loop, feature list |
| [01-mechanics-physics.md](../specs/01-mechanics-physics.md) | Movement, jump, gravity, camera, blocks, death |
| [02-characters-enemies.md](../specs/02-characters-enemies.md) | Player states, enemy types, power-ups, scoring |
| [03-levels-world.md](../specs/03-levels-world.md) | Level structure, tiles, objects, design guidelines |
| [04-technical-godot.md](../specs/04-technical-godot.md) | Project structure, scenes, physics layers, groups, signals |
| [05-ui-audio.md](../specs/05-ui-audio.md) | HUD, menus, SFX, BGM, persistence |
| [06-implementation-next.md](../specs/06-implementation-next.md) | Step-by-step implementation order |
| [07-quality-gate.md](../specs/07-quality-gate.md) | Acceptance criteria, QA plan, tuning targets |

## Other references

| Document | Content |
|----------|---------|
| [tools/README.md](../tools/README.md) | CLI tools (level generation, validation, placeholder art) |
| [assets/audio/AUDIO_ASSETS.md](../assets/audio/AUDIO_ASSETS.md) | SFX/BGM asset list, AI generation prompts |
| [AGENTS.md](../AGENTS.md) | Cursor IDE agent/command/skill configuration |

## Quick Links

- **New here?** Start with [DEVELOPER_GUIDE.md](DEVELOPER_GUIDE.md)
- **Want to contribute?** Read [CONTRIBUTING.md](../CONTRIBUTING.md)
- **Need to understand the code?** See [ARCHITECTURE.md](ARCHITECTURE.md)
- **Writing GDScript?** Follow [STYLE_GUIDE.md](STYLE_GUIDE.md)
- **Testing your changes?** Use [TESTING.md](TESTING.md)
