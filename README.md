# Digital Waveform Synthesizer

An 8-bit accumulator advances modulo 256. Its four most significant bits select one of 16 unsigned sine samples. Phase load takes precedence over enable.

[Interactive demo](https://thinh-2149.github.io/dds-wave-generator/) · [GitHub Actions](https://github.com/Thinh-2149/dds-wave-generator/actions/workflows/verify.yml)

## Block diagram

```mermaid
flowchart LR
    n0["Phase increment"]
    n1["8-bit phase accumulator"]
    n2["16-entry sine ROM"]
    n3["Amplitude"]
    n0 --> n1 --> n2 --> n3
```

## Signal interface

| Signal | Direction | Width | Meaning |
| --- | --- | ---: | --- |
| `clk` | Input | 1 | Rising-edge clock. |
| `rst` | Input | 1 | Synchronous active-high reset. |
| `enable` | Input | 1 | Advance the oscillator. |
| `increment` | Input | 8 | Unsigned phase step. |
| `load_phase` | Input | 1 | Load a starting phase. |
| `phase_in` | Input | 8 | Phase value to load. |
| `phase` | Output | 8 | Current phase. |
| `amplitude` | Output | 8 | Lookup-table output. |

All sequential state changes on the rising edge of `clk`. Assert `rst` high across a rising edge to reset the controller. Inputs are assumed synchronous in this educational design.

## Try the lab

- **Frozen phase.** Step 0 holds amplitude 128.
- **One full cycle.** Step 16 wraps after 16 ticks.
- **Cross 255.** 250 + 10 wraps to phase 4.

The live controls use an independent JavaScript model. Open **Recorded RTL samples** for post-edge values written by the SystemVerilog testbench. Hardware ports are hexadecimal, and the cycle counter is decimal. The sample viewer lets you choose any contiguous window from the run.

## Reproduce

On Ubuntu, install Icarus Verilog, Yosys, Node.js and Bash. From the repository root run:

```sh
bash verify.sh
python3 -m http.server 8000 --directory dist
```

Open `http://localhost:8000`. The self-checking testbench stops on the first mismatch. The script also synthesizes the design and checks the netlist with Yosys. The **rtl-verification** Actions artifact includes `trace.vcd`, CSV and JSON samples, simulation and synthesis logs, and the synthesized JSON netlist. After deployment, a browser check opens the public page at 390 px, runs the three scenarios, checks the source link and opens the recorded samples.
