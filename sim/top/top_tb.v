`timescale 1ns / 1ns

// whole system: top.v = ball + 2 players + game (referee) + HEX + LEDs + the 4 s start wait
// vga_min_sim.v stands in for the screen (1 frame = 4 clocks), so a whole game runs in seconds
module top_tb();
`include "importantparams.vh"

reg CLOCK_50;
reg [9:0] SW;
reg [3:0] KEY;
wire [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
wire [9:0] LEDR;
wire [7:0] VGA_R, VGA_G, VGA_B;
wire VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK;

top dut(.CLOCK_50(CLOCK_50), .SW(SW), .KEY(KEY),
        .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3), .HEX4(HEX4), .HEX5(HEX5), .LEDR(LEDR),
        .VGA_R(VGA_R), .VGA_G(VGA_G), .VGA_B(VGA_B), .VGA_HS(VGA_HS), .VGA_VS(VGA_VS),
        .VGA_BLANK_N(VGA_BLANK_N), .VGA_SYNC_N(VGA_SYNC_N), .VGA_CLK(VGA_CLK));

initial CLOCK_50 = 0;
always #10 CLOCK_50 = ~CLOCK_50;

// frame counter (counts frameticks, which stop while SW[9] is up)
integer frame;
initial frame = 0;
always @(posedge CLOCK_50)
    if (dut.frametick) frame <= frame + 1;

// testbench only: turn the 7 segments back into the digit they draw (radix ascii in the waveform)
function [7:0] digit;
    input [6:0] seg;
    case (seg)
        7'b1000000: digit = "0";
        7'b1111001: digit = "1";
        7'b0100100: digit = "2";
        7'b0110000: digit = "3";
        7'b0011001: digit = "4";
        7'b0010010: digit = "5";
        7'b1111111: digit = " ";      // blank
        default:    digit = "?";
    endcase
endfunction
wire [7:0] hex5shows = digit(HEX5);
wire [7:0] hex0shows = digit(HEX0);
wire [7:0] middleshows = digit(HEX4 & HEX3 & HEX2 & HEX1);   // " " if all four middle displays are blank

// testbench only: print when things happen
integer startframe;
initial startframe = 0;
always @(negedge dut.reset) begin
    $display("frame %0d: game starts (%0d frames after SW[9] went down)", frame, frame - startframe);
end
always @(dut.score1 or dut.score2)
    #1 $display("frame %0d: score %0d-%0d -> HEX5 shows %s, HEX0 shows %s", frame, dut.score1, dut.score2, hex5shows, hex0shows);
always @(posedge dut.gameover) #1 $display("frame %0d: GAME OVER %0d-%0d, LEDR = %b", frame, dut.score1, dut.score2, LEDR);

// press one KEY for 8 clocks (KEYs are 0 when pressed)
task tap;
    input integer k;
    begin
        @(negedge CLOCK_50) KEY[k] = 0;
        repeat (8) @(negedge CLOCK_50);
        KEY[k] = 1;
    end
endtask

initial begin
    SW = 10'b1000000000;          // SW[9] up = reset
    KEY = 4'b1111;                // no buttons pressed
    #100 @(negedge CLOCK_50) SW[9] = 0;   // flip SW[9] down: frame 0

    // 1) frame 100 is still inside the 4 s wait: KEY[3] does nothing, the ball stays at (156,80)
    wait (frame == 100); tap(3);

    // 2) the game starts after 240 frames. KEY[3] -> player 1 jumps, KEY[0] -> player 2 jumps
    wait (frame == 260); tap(3);
    wait (frame == 300); tap(0);

    // 3) the game plays itself until someone has 5 points (HEX5 / HEX0 count up, then one LED lights)
    wait (dut.gameover);
    repeat (400) @(negedge CLOCK_50);

    // 4) reset after the game: scores back to 0, LEDs off, and another 4 s wait before the ball moves
    @(negedge CLOCK_50) SW[9] = 1;
    repeat (20) @(negedge CLOCK_50);
    SW[9] = 0;
    startframe = frame;
    $display("frame %0d: SW[9] flipped up and down again -> score %0d-%0d, LEDR = %b", frame, dut.score1, dut.score2, LEDR);
    wait (frame == startframe + 300);
    $stop;
end

endmodule
