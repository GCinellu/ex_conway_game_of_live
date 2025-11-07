# 🧬 Massive Concurrent Simulation

A **real-time, concurrent simulation** of **Conway’s Game of Life** built with **Elixir** and **Phoenix LiveView**.

Originally designed to spawn **one GenServer per cell** (to test Elixir’s massive concurrency), the system was later **optimized** to update all cells **in a single GenServer process** for performance — while still simulating concurrent evolution across the grid.

---

## 🚀 Features

- **Game of Life rules**:  
  Classic Conway logic — cells live, die, or are born based on neighbors.

- **Efficient updates**:  
  All cells are updated in batches inside the `World` GenServer for speed.

- **Smooth real-time rendering**:  
  The grid is drawn via `<canvas>` using a lightweight JS hook (no DOM bloat).

- **Scalable performance**:  
  Runs 50×50–200×200 grids easily on modest hardware.

- **Reactive LiveView UI**:  
  Displays tick count and continuously updates in real time.

---

## 🧠 Architecture Overview
MassiveConcurrentSim
├── lib/
│ ├── massive_concurrent_sim/
│ │ ├── application.ex # App supervisor tree
│ │ ├── world.ex # Single GenServer controlling grid & ticks
│ │ └── world_supervisor.ex # (Legacy) Optional for distributed scaling
│ └── massive_concurrent_sim_web/
│ ├── live/simulation_live.ex # LiveView for real-time display
│ ├── router.ex # Root "/" → SimulationLive
│ └── endpoint.ex
└── assets/
├── js/app.js # Canvas rendering hook
└── css/app.css



---

## ⚙️ How It Works

### 1. `World` GenServer
- Maintains a full **2D grid** (list of maps or tuples).
- Every tick:
  - Counts live neighbors for each cell.
  - Applies Conway’s rules to produce the next grid.
  - Broadcasts the updated grid via `PubSub`.

### 2. `SimulationLive`
- Subscribes to `world:updates` via `Phoenix.PubSub`.
- Renders the new grid on a `<canvas>` through a JS hook.
- Displays the tick counter.

### 3. Frontend (Canvas Hook)
- Efficiently draws colored squares for alive/dead cells.
- Reduces CPU usage drastically vs. DOM rendering.

---

## 🧩 Performance Insights

✅ **Before optimization:**  
Each cell was its own `GenServer` (up to 10,000+ concurrent processes).  
It worked — but BEAM scheduling and message passing made it **slow for large grids**.

✅ **After optimization:**  
Now all cells are managed in-memory by **one GenServer (`World`)**.  
This makes each tick **orders of magnitude faster**, while still demonstrating concurrency through ticking, rendering, and LiveView updates.

---

## ⚡ Configuration

In `lib/massive_concurrent_sim/world.ex`:

```elixir
@grid_size 50       # Number of cells per dimension
@tick_interval 100  # Milliseconds between generations
```

Increase @grid_size for more cells
Increase @tick_interval to slow down evolution


🧠 Possible Enhancements
- Adjustable grid and speed controls
- Toggle between “concurrent-process” and “single-process” simulation modes
- Step/pause functionality
- Zoom & pan for large grids
- User-drawn initial states

📜 License
MIT License © 2025
Created with ❤️ in Elixir by GCinellu
