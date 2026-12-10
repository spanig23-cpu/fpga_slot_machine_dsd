# Starter code (not our work)

Every `.v` file in this folder is an **unmodified copy** of Ryan Yeo's FPGA Slot Machine:

- Repository: https://github.com/ryandc-yeo/FPGA-Slot-Machine
- Author: Ryan Yeo
- Copied from commit `ec97d1e` (2024-01-01)
- Original target: Xilinx Basys 3 (Artix-7). It has four reels shown on the 4-digit 7-segment display, written in Verilog.

We kept it here because the course asks groups to share and credit any starter code. Our own design lives outside this folder. The "Modifications" section of the main README describes how ours differs.

| File | Role in the original design |
| --- | --- |
| `top.v` | Top level: wires the modules to the Basys 3 buttons, switches and 7-segment display |
| `clk_dv.v` | Divides the 100 MHz clock into 1 Hz, 2 Hz, ~200 Hz and 4 Hz signals |
| `debounce.v` | Button debouncer |
| `lfsr.v` | 5-bit LFSR mapped to a weighted digit 0–9 (one per reel) |
| `stop.v` | Starts a spin and stops the four reels one after another |
| `display.v` | Digit → 7-segment pattern; holds the pattern once a reel stops |
| `scoring.v` | Updates the score after a spin |
| `split_nums.v` | Splits the binary score into four decimal digits |
| `actual_display.v` | Multiplexes the four 7-segment digits |
| `tb.v`, `tb_score.v` | Testbenches from the original repo |
| `clk_gradual.v`, `random_gen.v` | Not used by `top.v` |
