`timescale 1ns / 1ns

// whole-system test: top.v = ball + 2 players + vga_min, with the real 60 Hz frametick
module top_tb();
`include "importantparams.vh"

localparam FRAME = 833333 * 20;   // one frame = 833,333 clocks of 20 ns = 16.7 ms

reg CLOCK_50;
reg [9:0] SW;
reg [3:0] KEY;
wire [7:0] VGA_R, VGA_G, VGA_B;
wire VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK;

top dut(.CLOCK_50(CLOCK_50), .SW(SW), .KEY(KEY), .VGA_R(VGA_R), .VGA_G(VGA_G), .VGA_B(VGA_B),
        .VGA_HS(VGA_HS), .VGA_VS(VGA_VS), .VGA_BLANK_N(VGA_BLANK_N), .VGA_SYNC_N(VGA_SYNC_N), .VGA_CLK(VGA_CLK));

initial CLOCK_50 = 0;
always #10 CLOCK_50 = ~CLOCK_50;

// frame counter, only so the waveform shows which frame we are on
integer frame;
initial frame = 0;
always @(posedge CLOCK_50)
    if (dut.frametick) frame <= frame + 1;

// heights above the ground in pixels, so the graphs go UP when things go up
// (ball sitting on the ground is at pixel 212, player standing is at pixel 168)
wire [7:0] ballheight = (groundstart - ballsize) - dut.bally;
wire [7:0] p1height   = (groundstart - playerheight) - dut.p1y;
wire [7:0] p2height   = (groundstart - playerheight) - dut.p2y;

initial begin
    SW = 10'b1000000000;          // SW[9] = 1: reset
    KEY = 4'b1111;                // KEYs are 1 when NOT pressed
    #60 SW[9] = 0;                // release reset
    #(FRAME*2)  KEY[0] = 0;       // player 1 presses jump
    #4000000    KEY[0] = 1;       // ...holds it for 4 ms (a quick tap)
    #(FRAME*6)  KEY[3] = 0;       // player 2 presses jump
    #4000000    KEY[3] = 1;
    #(FRAME*8)  SW[9] = 1;        // reset in the middle of the game
    #(FRAME)    SW[9] = 0;
    #(FRAME*4)  $stop;
end

endmodule
