# TENNIS!

A two-player tennis game built in Verilog for the DE1-SoC FPGA board. Each player jumps to meet the ball with their racquet. The ball moves with simple gravity physics, and the game is drawn on a VGA monitor at 320 x 240.

ECE241 (Digital Systems) final project, University of Toronto, Fall 2026, by **Arham Aamir** and **Tej Patel**.

![TENNIS! running on the DE1-SoC](docs/images/gameplay.jpg)

**Final presentation:** [PDF](presentation/TENNIS_Final_Presentation.pdf) | [PowerPoint](presentation/TENNIS_Final_Presentation.pptx)

Inspiration: the tennis game in the mobile app *2 Player Games*.

---

## Contents

- [How to play](#how-to-play)
- [Run it on the board](#run-it-on-the-board)
- [How it works](#how-it-works)
  - [System overview](#system-overview)
  - [Timing: one update per screen refresh](#timing-one-update-per-screen-refresh)
  - [Fixed-point positions](#fixed-point-positions)
  - [Ball physics (ball.v)](#ball-physics-ballv)
  - [The power shot](#the-power-shot)
  - [Players (player.v)](#players-playerv)
  - [Game controller (game.v)](#game-controller-gamev)
  - [Keyboard (ps2_keys.v)](#keyboard-ps2_keysv)
  - [Drawing the screen (image.v)](#drawing-the-screen-imagev)
  - [Racing the beam](#racing-the-beam)
- [Tuning parameters](#tuning-parameters)
- [Simulation](#simulation)
- [Repository layout](#repository-layout)
- [Bugs we fixed](#bugs-we-fixed)
- [Future work](#future-work)
- [Who built what](#who-built-what)

---

## How to play

Each player has one control: **jump**.

| | Player 1 (left) | Player 2 (right) |
|---|---|---|
| Jump (PS/2 keyboard) | `W` | Up arrow |
| Jump (board buttons, backup) | `KEY[3]` | `KEY[0]` |

| Switch | Effect |
|---|---|
| `SW[9]` up | Reset (everything is held) |
| `SW[9]` down | Start. The ball is served 4 seconds later. |

Rules:

- The ball is served from the middle and bounces on its own. Be at the ball's height when it reaches you and your racquet sends it back.
- If the ball gets past you to your wall, your opponent scores. After a 1 second pause the ball is served toward the player who won the point.
- One press is one jump. Holding the key still counts once. Pressing again in the air gives another boost, so you can climb higher.
- **Power shot:** hit the ball with the middle of your strings while you are in the air. The ball stops on the racquet for a moment, then flies straight across at double speed.
- **First to 5 wins.** Scores are on `HEX5` (Player 1) and `HEX0` (Player 2). The winner's LED lights up: `LEDR9` for Player 1, `LEDR0` for Player 2. Flip `SW[9]` up and down to play again.

![Final score 5-0 on the HEX displays, LEDR9 on](docs/images/board_winner.jpg)

---

## Run it on the board

**You need:**

- A DE1-SoC board (Cyclone V, `5CSEMA5F31C6`)
- A VGA monitor
- A PS/2 keyboard (optional, the `KEY` buttons work too)
- Quartus Prime Lite 18.1 with Cyclone V support

**Steps:**

1. Clone the repository:
   ```
   git clone https://github.com/arhamaamir1406/TENNIS-241project-.git
   ```
2. In Quartus, open `Background/tennis.qpf`. The project has to stay in `Background/` because the sprite ROMs load their art from `./MIF/*.mif`, relative to that folder.
3. **Processing > Start Compilation.** This writes `Background/tennis.sof`.
4. **Tools > Programmer.** Hardware Setup: `DE-SoC`. Click Auto Detect and choose `5CSEMA5` (not the `SOCVHPS`). Select the FPGA, Change File to `tennis.sof`, tick Program/Configure, then Start.
5. Plug in the monitor (VGA) and keyboard (PS/2), flip `SW[9]` up and then down, and the ball is served after 4 seconds.

**Build results** (Quartus Prime Lite 18.1, full compile, 0 errors):

| Resource | Used |
|---|---|
| Logic | 987 / 32,070 ALMs (3%) |
| Registers | 514 |
| Block memory | 1,401,408 / 4,065,280 bits (34%), 174 / 397 RAM blocks (frame buffer + sprite ROMs) |
| DSP blocks | 2 (sprite ROM address multiplies) |
| PLLs | 1 (25 MHz VGA pixel clock) |
| Fmax, `CLOCK_50` | 80.1 MHz against the 50 MHz requirement (setup slack +7.5 ns, hold slack +0.36 ns) |

---

## How it works

### System overview

![System block diagram](docs/images/block_diagram.png)

The design has three parts:

- **Inputs:** the PS/2 keyboard, the `KEY` buttons and the reset switch.
- **Game logic:** two players, the ball, and a referee that keeps score. All of this works with numbers only: positions, speeds and scores.
- **Outputs:** a drawing FSM that turns those positions into pixels on the monitor, the HEX score displays and the winner LEDs.

Blue blocks were written by Arham, orange by Tej, and grey blocks are provided course IP.

| File | Module | Job |
|---|---|---|
| `src/top.v` | `top` | Top level. Connects every module to the board pins, adds the 4 s start wait and drives the winner LEDs. |
| `src/ball.v` | `ball` | Ball physics, racquet hit test, power shot, point detection. |
| `src/player.v` | `player` (x2) | Jump physics and catching key presses. |
| `src/game.v` | `game`, `hexdisplay` | Referee FSM and score counters, plus the 7-segment decoder. |
| `src/importantparams.vh` | | Shared sizes, speeds and timings, included by every game module. |
| `Background/image.v` | `vga_min`, `rom` | Drawing FSM, sprite ROMs, and the `frametick` pulse. |
| `Background/ps2_keys.v` | `ps2_keys` | Turns keyboard bytes into one-clock `W` / Up arrow clicks. |
| `Background/vga_adapter.v` and friends | `vga_adapter` | Provided: 320 x 240 frame buffer and 640 x 480 VGA timing. |
| `Background/PS2_Controller.v` and `Altera_UP_PS2_*.v` | `PS2_Controller` | Provided: receives bytes from the keyboard. |

### Timing: one update per screen refresh

The whole design runs on the 50 MHz `CLOCK_50`, but the game only moves once per screen refresh. `image.v` produces `frametick`, a pulse that is 1 for a single clock once per VGA frame (59.5 times a second, every 840,000 clocks). `ball.v`, `player.v` and `game.v` only update when `frametick` is 1, so:

- every speed in the design is "per frame",
- the physics and the picture stay in step: each new picture shows exactly one physics step.

(One VGA frame is 800 x 525 pixel clocks at 25 MHz = 16.8 ms = 840,000 cycles of `CLOCK_50`.)

### Fixed-point positions

Positions and speeds are stored in 16-bit registers in units of **1/16 of a pixel**. This lets gravity be a fraction of a pixel per frame (2/16), so the ball follows a smooth curve without any fractional or floating-point maths. The screen only needs whole pixels, so the modules output the upper bits:

```verilog
assign ballx = x[12:4];   // 0..319
assign bally = y[11:4];   // 0..239
```

There are no signed numbers. Each moving object stores a speed (always positive) plus a direction flag (`up`, `left`), and every boundary is checked **before** subtracting, so a register can never wrap below zero.

### Ball physics (ball.v)

On every `frametick` the ball does the following:

- **Vertical.** Rising: the speed drops by `gravity` and the ball moves up by the new speed. When the speed reaches zero it is at the top and starts falling. Falling: the speed grows by `gravity` and the ball moves down. If the next step would reach the ground (ball top at row 192, so its bottom touches the ground at row 200), the ball is placed on the ground and launched back up at `bouncevelocity`. Because the launch speed is always the same, every bounce has the same height: about **153 px**, taking **99 frames** (about 1.7 s).
- **Horizontal.** The ball moves **2 px per frame** left or right, depending on `left`.
- **Racquet hit.** A hit is a rectangle overlap test between the 8 x 8 ball and the 6 x 52 racquet. Player 1's racquet is on their right side (x 58 to 63), Player 2's is on their left side (x 266 to 271), and each racquet's top is at its player's `y`. Two rectangles overlap when each one starts before the other one ends, on both axes:
  ```verilog
  wire hitp1 = (ballx < racquet1left + racquetwidth) && (ballx + ballsize > racquet1left)
            && (bally < p1y + racquetheight)         && (bally + ballsize > p1y);
  ```
  Only the racquet the ball is moving toward is checked, and a hit just flips `left`. The vertical motion carries on as before.
- **Point.** If the ball reaches the left wall (x = 0), `p2scores` is 1 for one clock. If it reaches the right wall (x = 312), `p1scores` is 1 for one clock. The ball then stops (`inplay = 0`) and waits for a serve.
- **Serve.** When `game.v` sends `serve`, the ball goes back to (156, 80) and falls. `left` is not changed, and the wall has already pointed it back the way it came, so the serve goes toward the player who just won the point.

### The power shot

A hit is a power shot when the **centre of the ball is on rows 11 to 18 of the racquet** (the middle of the strings) **and the hitter is in the air**:

```verilog
wire sweet1 = (bally + ballsize/2 >= p1y + sweettop) && (bally + ballsize/2 <= p1y + sweetbottom)
           && (p1y < standingy);   // standingy = 148, the top of a standing player
```

On a power hit:

1. `power` is set and `freeze` is loaded with 8. The ball stays exactly where it touched the strings for 8 frames (about 0.13 s).
2. While `power` is 1, the vertical update is skipped and the sideways speed changes from 2 to **4 px per frame**, so the ball flies flat at double speed.
3. The next normal hit clears `power`. The ball then drops from that height and goes back into its normal bounce. A serve also clears it.

Why "in the air": without that rule, a standing player's racquet met every incoming ball inside rows 11 to 18, so every shot in a rally was a power shot. Now you have to time a jump to get one.

The power speed has to stay below `racquetwidth + ballsize` (14 px per frame). Any faster and the ball could step straight past a racquet between two frames without ever overlapping it.

### Players (player.v)

Players use the same gravity as the ball. A standing player's top is at row 148 (ground 200 minus height 52). A jump launches at `jumpvelocity`, rises **62 px** and lands about **64 frames** (1.1 s) later. If a jump would go above row 0, the player is stopped at the top of the screen and starts falling.

The tricky part is not missing a key press. A keyboard click lasts **1 clock (20 ns)**, but the physics only looks once per frame (16.8 ms). So `player.v` finds the first clock of each press and remembers it until the next frame uses it:

```verilog
assign tap = jump & ~jumpold;     // 1 only on the first clock of a press

if (tap)            jumppending <= 1;   // remember the press
else if (frametick) jumppending <= 0;   // this frame used it, clear it
```

Holding a key down is still one tap. A tap in mid-air resets the upward speed, which is how a player climbs higher. The keyboard and the button both drive the same input: `.jump(~KEY[3] | w_click)` (the `KEY` buttons are active-low).

### Game controller (game.v)

`game.v` is the referee. It is a three-state FSM:

| State | Code | What happens | Leaves when |
|---|---|---|---|
| `play` | `00` | The ball is in play. | A point: add 1 to that player's score. Go to `over` if it was their 5th point, otherwise `pause`. |
| `pause` | `01` | The ball waits at the wall while 60 frames (1 s) are counted. Point pulses are ignored. | The 60th frame: send `serve` for one clock and go back to `play`. |
| `over` | `10` | The game is frozen. `gameover` is 1 and `winner` says who won (0 = P1, 1 = P2). | Only reset. |

The win check compares the **old** score: `score1 == winningscore - 1`. With nonblocking assignments, the new score is not visible until the next clock, so at the moment of the 5th point the register still holds 4.

**HEX displays.** `hexdisplay` turns a 3-bit score into an active-low 7-segment pattern. Each segment is one Boolean equation simplified with a K-map, with 6 and 7 as don't-cares because the score stops at 5. Player 1's score is on `HEX5`, Player 2's on `HEX0`, and `HEX1` to `HEX4` are off.

**Winner LEDs.** `LEDR[9] = gameover & ~winner` and `LEDR[0] = gameover & winner`.

**Start wait (top.v).** After `SW[9]` goes down, `top.v` holds the ball, players and referee in reset for another 240 frames (4 s). While `SW[9]` is up, the VGA controller stops sending sync pulses, and the monitor takes 1 to 3 s to lock back on. Without the wait, the first point was over before the picture appeared.

### Keyboard (ps2_keys.v)

The provided `PS2_Controller` hands over each byte the keyboard sends, with a one-clock `received_data_en` strobe. Keyboards use scan code set 2:

| Event | Bytes sent |
|---|---|
| W pressed | `1D` |
| W released | `F0 1D` |
| Up arrow pressed | `E0 75` |
| Up arrow released | `E0 F0 75` |

`ps2_keys` remembers the `E0` (extended key) and `F0` (key released) prefixes. When the final byte arrives it sets `w_down` / `up_down` on a press and clears it on a release. The output is a rising-edge pulse, `w_click = w_down & ~w_prev`, so a held key gives a single click even while the keyboard keeps repeating `1D`.

### Drawing the screen (image.v)

The provided `vga_adapter` holds a **320 x 240 frame buffer** with 9-bit colour (3 bits each of red, green and blue) and keeps sending it to the monitor as a 640 x 480 signal, so each stored pixel shows up as a 2 x 2 block. `image.v` writes **one pixel per clock** into that buffer and redraws the whole screen every frame, from back to front, so that the sprites end up on top:

`SKY -> GROUND -> BUILDINGS -> SPRITES -> wait for the next frame`

| State | Draws | Pixel writes |
|---|---|---|
| `SKY` | Rows 0 to 199, coloured by row in 8 bands of 25 rows (indigo to yellow), then the 72 x 45 cloud, which moves 1 px left every frame. | 64,000 + 3,240 |
| `GROUND` | Rows 200 to 239: the court line (rows 200 to 202, x 20 to 299) and the ground. | 12,800 |
| `BUILDINGS` | The 320 x 110 skyline image on rows 90 to 199. | 35,200 |
| `SPRITES` | Player 1 and Player 2 (26 x 52 each), the ball (8 x 8), both racquets (6 x 52 each). | 3,392 |
| `Z` | Nothing. Waits for the next `frame_start`. | 0 |

That is about **118,600 clocks (2.4 ms)** per redraw, out of 16.8 ms per frame.

- **Sprites** are our own pixel art, converted from BMP to `.mif` files and loaded into one ROM (`altsyncram`) per sprite. The ROM address is `row * width + column`, since most sprites are not a power of two wide.
- **Transparency:** magenta (`9'h1C7`) pixels are not written, so the background shows through around each sprite.
- **Positions are copied once per frame** (on `frame_start`), so a single picture never mixes old and new positions.

### Racing the beam

There is only one frame buffer, and the monitor reads it 60 times a second, even while we are redrawing it. If the monitor scans a sprite's rows after the sky has painted over the sprite but before the sprite is drawn back, that sprite flickers.

The fix is to redraw while the monitor is looking somewhere else:

1. `image.v` passes `VGA_VS` through 3 flip-flops and detects its falling edge, which is the start of vertical sync (scan line 493 of 525).
2. It then waits `FRAME_INIT = 728,000` clocks (455 scan lines) before starting the redraw. At that point the monitor is around row 211 of 240, in the ground strip below the players.
3. The redraw takes about 74 scan lines and ends during vertical blanking, before the monitor returns to row 0. So every row a sprite can be on is redrawn while the monitor is away from it.

The same `frame_start` pulse is the `frametick` for the physics. Our first version started the redraw right at the sync edge. The redraw then ran into the top rows of the next frame, and a player who jumped to the top of the screen flickered.

---

## Tuning parameters

Every size, speed and timing used by the game logic is in `src/importantparams.vh`. Speeds are in 1/16 px per frame.

| Parameter | Value | Meaning |
|---|---|---|
| `screenwidthpixels` x `screenheightpixels` | 320 x 240 | Screen size in pixels |
| `groundstart` | 200 | First row of the ground |
| `ballsize` | 8 | Ball is 8 x 8 px |
| `playerwidth` x `playerheight` | 26 x 52 | Player sprite size |
| `player1xposition` / `player2xposition` | 32 / 272 | Left edge of each player |
| `racquetwidth` x `racquetheight` | 6 x 52 | Racquet hitbox |
| `gravity` | 2 | Speed change per frame (2/16 px) |
| `ballvelocityx` | 32 | Sideways speed: 2 px per frame |
| `bouncevelocity` | 100 | Launch speed at each bounce: 6.25 px per frame |
| `jumpvelocity` | 64 | Launch speed of a jump: 4 px per frame |
| `sweettop` / `sweetbottom` | 11 / 18 | Power shot rows on the racquet |
| `powerspeed` | 64 | Power shot speed: 4 px per frame |
| `powerpause` | 8 | Frames the ball freezes before a power shot |
| `pointpause` | 60 | Frames between a point and the next serve (1 s) |
| `startpause` | 240 | Frames of start wait after reset (4 s) |
| `winningscore` | 5 | Points needed to win |

Things to keep in mind when changing them:

- `image.v` has its own copies of the sprite sizes (`PLAYER_WIDTH`, `BALL_WIDTH`, ...). Change both files together, and redraw the art to match.
- `winningscore` above 5 needs new K-maps in `hexdisplay` (6 and 7 were don't-cares), and above 7 needs wider score registers.
- `powerspeed` must stay below 14 px per frame (224) or the ball can pass through a racquet.

---

## Simulation

Each game-logic module has a testbench in `sim/`. The testbenches use a fast fake `frametick` (one pulse every 4 clocks instead of every 840,000), so a whole game runs in seconds.

Run them from the ModelSim (18.1) transcript. For example, for the ball:

```tcl
cd <path to this repo>/sim/ball
vlib work
vlog +incdir+../../src ../../src/ball.v ball_tb.v
vsim ball_tb
add wave -radix unsigned *
run -all
```

`+incdir+../../src` lets ModelSim find `importantparams.vh`. The other testbenches work the same way:

| Folder | `vlog` files | `vsim` |
|---|---|---|
| `sim/ball` | `../../src/ball.v ball_tb.v` | `ball_tb` |
| `sim/player` | `../../src/player.v player_tb.v` | `player_tb` |
| `sim/game` | `../../src/game.v game_tb.v` | `game_tb` |
| `sim/top` | `../../src/top.v ../../src/ball.v ../../src/player.v ../../src/game.v top_standins.v top_tb.v` | `top_tb` |

What each one shows (frame N = the Nth `frametick` pulse):

- **ball_tb**
  - *Players out of the way:* P1 scores at frame 78 (right wall). After the serve at frame 100, P2 scores at frame 178.
  - *Both players at y = 100:* a rally with hits at frames 253, 353 and 453, and no points.
  - *P1 at y = 140, P2 at y = 125 (both in the air):* P2's hit at frame 553 is a power shot. The ball freezes for 8 frames, flies flat at y = 136, and P1's normal return at frame 612 ends it.
- **player_tb**
  - A key held for 5 frames gives one jump: y goes from 148 to 86 (62 px) and the player lands at frame 74.
  - Then 12 taps, 10 frames apart: the player climbs, stays at the ceiling (y = 0) from frame 144, and lands at frame 256.
- **game_tb**
  - P1 scores at frame 2 (1-0). A P2 point during the pause (frame 22) is ignored.
  - Each serve comes 60 frames after the point.
  - P1's 5th point at frame 522 ends the game: `gameover` = 1, `winner` = 0, `HEX5` = `0010010` (5), `HEX0` = `1111001` (1).
- **top_tb** (`top.v` with the ball, players and referee)
  - Nothing moves for the first 240 frames (start wait).
  - P1 wins 5-0 at frame 2850 and `LEDR` = `1000000000`.

`top_standins.v` replaces `image.v` and `ps2_keys.v` for the top-level simulation with a 4-clock `frametick` and no key presses. The real drawing FSM needs the VGA hardware, and the course `PS2_Controller.v` does not compile in ModelSim. Tej's testbenches for the drawing FSM are in `Background/ModelSim/`.

---

## Repository layout

```
src/                      Game logic (Arham)
  top.v                   Top level: board pins, start wait, winner LEDs
  ball.v                  Ball physics, racquet hits, power shot, scoring
  player.v                Player jump physics and key press capture
  game.v                  Referee FSM + hexdisplay (7-segment decoder)
  importantparams.vh      Shared sizes, speeds and timings

Background/               Quartus project, display and keyboard (Tej)
  tennis.qpf / .qsf       Quartus project and pin assignments (top = top)
  tennis.sdc              50 MHz clock constraint
  image.v                 Drawing FSM (module vga_min) and sprite ROMs
  ps2_keys.v              W / Up arrow click detector
  MIF/                    Sprite ROM contents (.mif)
  BMP/, PNG/              Source pixel art for the sprites
  MIF_c/                  Course tools for converting images to .mif
  ModelSim/, sim/         Testbenches, scripts and screenshots for the drawing FSM
  vga_*.v                 Provided VGA adapter
  PS2_Controller.v, Altera_UP_PS2_*.v   Provided PS/2 receiver

sim/                      ModelSim testbenches for the game logic
presentation/             Final presentation (PowerPoint and PDF)
docs/images/              Pictures used in this README
```

`Background/background.v` is the Milestone 1 drawing module and is no longer part of the build. The `animate`, `colors`, `display_mif` and `object` folders (and their `_pro` versions) are the course's VGA example projects that we started from. They are not part of the build either.

---

## Bugs we fixed

| Bug | Cause | Fix |
|---|---|---|
| Every hit was a power shot | Standing players met the ball on the sweet spot | Power shots now need the hitter to be in the air |
| A point was scored before the picture appeared | The monitor needs a few seconds to re-sync after reset | 4 s start wait in `top.v` |
| Key presses could be missed | A click lasts 1 clock, but physics runs once per frame | `jumppending` remembers the press until the next frame |
| Sprites never finished drawing | Sprite position registers were too narrow for screen coordinates | Widened them to 9 bits |
| Magenta box around the cloud | The sky state wrote every cloud pixel, even transparent ones | Writes now skip magenta |
| Drawing FSM state went to X | Position registers had no starting value | Every register is set before it is used |
| Sprites flickered at the top of the screen | The redraw ran into the next frame's scan | Redraw starts 728,000 clocks after vertical sync ([Racing the beam](#racing-the-beam)) |

---

## Future work

- A computer opponent
- Moving left and right, not just jumping
- Shot angle set by where the ball hits the strings
- Sound through the board's audio codec
- Title and winner screens

---

## Who built what

| | |
|---|---|
| **Arham Aamir** | Ball physics and the power shot, players, game controller, HEX and winner LEDs (`src/`, `sim/`) |
| **Tej Patel** | Drawing FSM, sprite pixel art and `.mif` files, frame timing, PS/2 keyboard (`Background/`) |
| **Provided by the course** | VGA adapter and PS/2 controller |
