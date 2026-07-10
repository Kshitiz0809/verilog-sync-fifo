# Week 2 — Synchronous FIFO

A parameterized synchronous FIFO (First-In-First-Out) buffer built around
`always @(posedge clk)` sequential logic.

## Files
- `sync_fifo.v` — the FIFO module
- `sync_fifo_tb.v` — self-checking testbench (uses a 4-deep FIFO)

## Parameters
- `DATA_WIDTH` — width of each data word (default 8)
- `FIFO_DEPTH` — number of storage slots (default 16)

## Interface

| Signal     | Dir | Description                          |
|------------|-----|---------------------------------------|
| `clk`      | in  | Clock                                 |
| `rst_n`    | in  | Active-low synchronous reset          |
| `wr_en`    | in  | Write enable                          |
| `rd_en`    | in  | Read enable                           |
| `data_in`  | in  | Data to write                         |
| `data_out` | out | Data read (registered, valid 1 cycle after `rd_en`) |
| `full`     | out | High when FIFO cannot accept writes   |
| `empty`    | out | High when FIFO has no data to read    |

Writes while `full` and reads while `empty` are safely ignored.
Simultaneous write+read is supported and keeps the fill count unchanged.

## Simulate (Icarus Verilog)

```bash
iverilog -o sim.out sync_fifo.v sync_fifo_tb.v
vvp sim.out
```

Open `sync_fifo_tb.vcd` in GTKWave to inspect waveforms.
