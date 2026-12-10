# FPGA Slot Machine

A CPE 487 Digital Systems Design project at Stevens Institute of Technology. The goal is to build a three-reel slot machine in SystemVerilog on the Digilent Nexys A7-100T. A player uses the board controls to set a bet, spin the reels, and cash out virtual credits. A VGA monitor shows the reels, balance, bet, and round result.

**Project status:** Design proposal. The `main` branch currently contains this README only. RTL, pin constraints, testbenches, and a bitstream are pending.

## How a round works

1. **Place a bet.** The player selects a wager from the available credits. The controller accepts a spin only when the bet is positive and the balance covers it.
2. **Spin.** One accepted press deducts the wager once. The three reels animate on screen and stop in sequence. The controller keeps the wager fixed until the round ends.
3. **Settle.** Once all three symbols are locked, the payout logic evaluates their combination against the paytable. The controller adds the award once and displays the result. For example, starting with 20 credits, betting 2, and receiving a 6-credit award leaves 24 credits.
4. **Cash out.** Between rounds, one press of **Cash Out** copies the remaining balance into a payout register and clears the playable balance on the same clock edge. The screen displays a receipt with the captured amount. Holding the button must produce only one receipt. All payouts are virtual.

The starting balance, allowed bets, symbol paytable, and physical button assignments are open design decisions. The numbers above illustrate the accounting only.

## Proposed hardware design

| Block | Responsibility |
| --- | --- |
| Input controller | Synchronize and debounce the board buttons, then generate a one-clock event for each press. |
| Game controller | Use a finite-state machine to sequence betting, spinning, settlement, and cash-out. Enable each balance update only in its corresponding state. |
| Reel logic | Use a linear-feedback shift register (LFSR) to generate pseudorandom symbol values. Latch each reel’s final symbol so the renderer and payout logic use the same result. |
| Credit and payout logic | Store the balance and wager, evaluate the three-symbol result, and capture the balance for the cash-out receipt. |
| VGA timing and renderer | Target 640 × 480 at 60 Hz. Use pixel coordinates to draw reel symbols from sprite ROM and credit values from a font ROM. This allows the FPGA to draw each scan line without storing a full frame. |

### Decimal credits on screen

The reference design’s `split_nums.v` extracts four decimal digits from a binary score using division and subtraction. Two approaches came out of the project discussion:

- **Binary balance with Double Dabble.** Keep wager and payout arithmetic in binary. When a displayed value changes, a shift-and-add-3 converter produces one binary-coded decimal (BCD) nibble per digit for the renderer.
- **Native BCD balance.** Store one decimal digit per nibble and propagate decimal carries and borrows during credit updates. The renderer can read the digits directly.

These are candidate implementations of the same credit display. Whichever approach is selected should handle decimal boundaries such as a deduction from 100 to 99.

## Development and verification

The target setup is AMD Vivado, a Nexys A7-100T, a USB programming cable, and a VGA-compatible monitor. Once the sources are available, the bring-up sequence is to simulate the controller and arithmetic, apply the Nexys A7 pin and timing constraints, run synthesis and implementation, and program the board through Vivado Hardware Manager.

| Check | Expected behavior |
| --- | --- |
| Hold Spin or attempt a bet larger than the balance | A held press starts at most one round. An unaffordable bet leaves the balance unchanged. |
| Apply known winning and losing symbol combinations | Each final balance equals the starting balance minus the wager plus the specified award. |
| Press Cash Out during a spin, then press it after settlement | The first press leaves the active round intact. The second captures the settled balance and clears it once. |
| Display a known sequence of reel symbols and balances | The monitor shows the same symbols used for scoring, legible credit digits, and a stable image. |

## Reference design

Ryan Yeo’s FPGA slot machine was discussed as a reference for the reel and scoring logic. Its decimal score module is the starting point for the conversion discussion above. [Reference repository](https://github.com/ryandc-yeo/FPGA-Slot-Machine) · [Original `split_nums.v`](https://github.com/ryandc-yeo/FPGA-Slot-Machine/blob/main/split_nums.v)
