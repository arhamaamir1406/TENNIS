`timescale 1ns / 1ns

module player_tb();
`include "importantparams.vh"

reg clk;
reg reset;
reg frametick;
reg jump;
wire [7:0] playery;

player dut(.clk(clk), .reset(reset), .frametick(frametick), .jump(jump), .playery(playery));

// clock: one period = 20 ns
initial clk = 0;
always #10 clk = ~clk;

// frametick: low for 3 clocks, high for 1 clock, repeat forever
initial frametick = 0;
always begin
    #60 frametick = 1;
    #20 frametick = 0;
end

// frame counter, only so the waveform shows which frame we are on
integer frame;
initial frame = 0;
always @(posedge clk)
    if (frametick) frame <= frame + 1;

// how high the player is above the ground in pixels (0 = standing)
wire [7:0] height;   // 0 standing, 168 at the ceiling
assign height = (groundstart - playerheight) - playery;

initial begin
    jump = 0;
    reset = 1;
    #40 reset = 0;

    // 1) one tap, button held down for 5 frames: should only jump once
    #1000 jump = 1;
    #400  jump = 0;

    // 2) wait until it lands, then tap fast (every 10 frames) to fly up to the ceiling
    #6000;
    repeat (12) begin
        jump = 1;
        #200 jump = 0;
        #600;
    end

    // 3) stop tapping: it falls all the way down and lands
    #6400;

    // 4) tap, then press reset while it is in the air
    jump = 1;
    #200 jump = 0;
    #1000 reset = 1;
    #40 reset = 0;
    #800 $stop;
end

endmodule
