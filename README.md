# Xenko Outpost

A **sci-fi colony management sim** with voxel terrain, power grids, and hostile fauna. Built in **Godot 4**.

![Godot](https://img.shields.io/badge/Godot-4.6-blue?style=flat&logo=godot-engine)

## Features

- **Voxel Terrain** — Procedural Perlin noise terrain with 5 biome types
- **Power Grid Simulation** — Energy generation, storage, and consumption
- **Building System** — 6 building types with costs and benefits
- **Research Tree** — 4 research paths with prerequisites
- **Enemy Waves** — Hostile fauna attacks every 30 seconds
- **Resource Management** — Materials, energy, population

## Controls

| Key | Action |
|-----|--------|
| WASD | Move camera |
| 1-6 | Select building |
| Click | Place building |
| X | Demolish |
| Esc | Pause |

## Build & Run

1. Install [Godot 4.6+](https://godotengine.org/)
2. Open Godot, click **Import**, select `project.godot`
3. Click **Import & Edit**
4. Press **F5**

## Buildings

| Building | Cost | Function |
|----------|------|----------|
| Solar Panel | 50 mats | +25 energy/tick |
| Battery | 30 mats | +50 energy storage |
| Habitat | 100 mats, 10 energy | +5 population |
| Mining Drill | 80 mats, 20 energy | +5 materials/tick |
| Turret | 60 mats, 15 energy | Defends base |
| Lab | 150 mats, 30 energy | Research |

## License

MIT
