# Two-board carry-save adder over UART

Two Basys 3 FPGA boards joined by one UART wire, written in Verilog. The **loader board** reads three 8-bit numbers from its switches and sends them to the **main board**, which adds them with a carry-save adder and shows the result on its LEDs.

University of Galway, EE345 Digital Systems mini-project, Group 8, autumn 2026.

![The two boards showing 255 + 255 + 255 = 765](docs/images/demo-setup-765.jpg)

*255 + 255 + 255 = 765 (`1011111101`) on the main board, top.*

## How it works

![System flowchart](docs/images/system-flowchart.png)

*In the flowchart, `main_top` is the module now called `top_mboard1sboard`.*

### UART link

- 9600 baud, 8 data bits, no parity, 1 stop bit, least significant bit first. At 100 MHz that is 10,416 clocks per bit.
- `uart_tx` and `uart_rx` are four-state machines: idle, start, data, stop.
- The receiver passes the line through two flip-flops, checks the start bit again at its midpoint to reject glitches, then samples each bit in the middle. A byte with a bad stop bit is dropped.

### Framing

The loader sends A, B and C back to back, leaves the line quiet for 40 bit times, then repeats:

```
A, B, C, gap, A, B, C, gap, ...
```

After more than 20 quiet bit times, the main board treats the next byte as A. A gap is used instead of a header byte because the operands can be any value from 0 to 255, so no value is free to act as a marker.

The main board updates A, B and C together when the third byte arrives, so the adder never sees a half-updated set. A frame takes about 7.3 ms, so values refresh about 137 times a second.

### Adder

`csa_8` uses eight full adders in parallel to turn A, B and C into a sum vector and a carry vector. `rca10`, a 10-bit ripple-carry adder, then adds the sum to the carry shifted left by one. The largest result is 765, which needs 10 bits.

## Using it

### Wiring

| Loader board | Main board |
|---|---|
| JA1 (`uart_tx_pin`) | JA1 (`rx`) |
| GND | GND |

### Loader board

1. Set a number on SW0–SW7.
2. Press btnL to load it into A, btnU for B or btnR for C.
3. Repeat for the other two numbers.

LD0–LD7 follow the switches. LD13, LD14 and LD15 light once A, B and C are loaded. btnC resets.

### Main board

SW12–SW10 choose what LD0–LD9 show:

| SW12–SW10 | Shown |
|---|---|
| `000` | Total |
| `001` | Sum vector |
| `010` | Carry vector |
| `011` | Carry vector shifted left by one |
| `100` | A |
| `101` | B |
| `110` | C |
| `111` | Total |

LD10–LD12 repeat the mode. LD15 is on while frames are arriving and goes off about 50 ms after they stop. btnC resets.

## Repository layout

| Path | Contents |
|---|---|
| `rtl/uart/` | UART transmitter and receiver |
| `rtl/csa/` | Full adder, carry-save stage, ripple-carry adder and adder top level |
| `rtl/main_board/` | Main board top level, `top_mboard1sboard` |
| `rtl/loader_board/` | Loader board top level, `loader_top` |
| `sim/` | Testbenches |
| `constraints/` | Basys 3 pin assignments for each board |
| `scripts/build.tcl` | Command-line build |
| `docs/report.pdf`, `docs/report.docx` | Project report |
| `docs/presentation.pptx` | Presentation slides |
| `docs/images/` | Photos, flowchart and simulation output |

## Building

Needs Vivado; tested with 2019.1. The part is `xc7a35tcpg236-1`. From the repository root:

```
vivado -mode batch -source scripts/build.tcl -tclargs main
vivado -mode batch -source scripts/build.tcl -tclargs loader
```

The bitstreams and reports go in `build/main` and `build/loader`. Program each board with its own bitstream using Vivado's Hardware Manager.

To use the Vivado GUI instead, make one project per board and add the source files listed for that board in `scripts/build.tcl`, plus its constraints file.

## Simulation

Add the files from `rtl/uart`, `rtl/csa` and `sim` to a Vivado project, set one of these as the simulation top, and run a behavioural simulation:

| Testbench | What it does |
|---|---|
| `tb_carry_save_adder8` | Self-checking: 10 chosen cases and 100 random cases. All 110 pass. |
| `tb_uart` | Sends 0xA5 from `uart_tx` to `uart_rx`. It has no automatic check, so look for `rx_data` = `a5` in the waveform. Use `run all`, as it lasts about 25 µs. |

![Adder testbench summary](docs/images/tb-random-tests.png)

## Results

After place and route at 100 MHz:

| | Main board | Loader board |
|---|---|---|
| LUTs | 102 (0.49%) | 55 (0.26%) |
| Flip-flops | 144 (0.35%) | 108 (0.26%) |
| Worst setup slack | 5.102 ns | 6.293 ns |
| Worst hold slack | 0.165 ns | 0.161 ns |

Both boards meet timing. Neither uses block RAM or DSP slices.

![Main board LEDs during the demo](docs/images/demo-led-sequence.jpg)

*Main board LEDs with 255 on the loader switches: (a) A loaded, 255; (b) A and B, 510; (c) A, B and C, 765; (d) carry vector; (e) A; (f) C.*
