# Nexys A7 SystemVerilog prototype

AI-assisted reference prototype for the CPE 487 project; review, modify and validate with your team before submission. Original Verilog is preserved outside this directory.

## Vivado
Create a separate RTL project for Nexys A7-100T (xc7a100tcsg324-1). Add only the eight .sv files in this directory as Design Sources, set slot_top as top, add slot_machine.xdc as the only constraints file, and add sim/slot_tb.sv as Simulation Sources. Do not add the legacy Verilog files (duplicate module names). Run behavioral simulation, synthesis, implementation, review timing and DRCs, then generate bitstream.

BTNR resets to 100 virtual credits; BTND spins. SW1:SW0 selects 5, 10, 20 or 50 credits. Leftmost seven-segment digits show selected bet, rightmost show balance. VGA displays four geometric symbols and a colored status bar at approximately 640x480 / 59.5 Hz. No text or audio yet. LED 0-3 indicate stopped reels; 4 spinning; 5 win; 6 jackpot; 7 insufficient credits. Payout multipliers for four matching non-seven symbols are 5x, four sevens pay 20x, three matching pays 2x; otherwise zero. Bet deducted at spin start. Virtual credits only.

Status: uncompiled, unsynthesized and not hardware-tested. Proposed rules and graphics are not the original repository's rules. Review resource use (constant divisions, geometric arithmetic) and timing. Shared LFSR is deterministic and reel independence is not guaranteed. Testbench is a basic smoke test, not comprehensive verification.

Pin reference: https://github.com/Digilent/digilent-xdc/blob/master/Nexys-A7-100T-Master.xdc

## Adaptive probability (virtual-credit classroom demo)
The next-round win probability starts at approximately 23%, increases by 4 percentage points after each loss to a 44% cap, and resets to 23% after any win. The ideal independent-random-draw model yields approximately 30.07% wins in the long run. Final symbols are selected at spin start; animation only reveals them. Conditional on a win, approximately 83.33% are small wins, 13.33% big wins, and 3.33% jackpots. Consecutive wins occur naturally, not through a forced streak. The 16-bit threshold comparison avoids modulo division. The actual LFSR-driven distribution has not been measured. The older sv/ implementation is unchanged; use only nexys-a7/ sources.
