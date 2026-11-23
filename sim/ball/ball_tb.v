`timescale 1ns / 1ns

module ball_tb();
`include "importantparams.vh"

reg clk;
reg reset;
reg frametick;
wire [8:0] ballx;
wire [7:0] bally;

ball test(.clk(clk), .reset(reset), .frametick(frametick), .ballx(ballx), .bally(bally));

// clock flips every 10 ns
//clock cycle every 20 ns
initial clk = 0;
always #10 clk = ~clk;

// low for 3 clocks high for 1 clock
// 1 frame every 80ns
initial frametick = 0;
always begin
    #60 frametick = 1;
    #20 frametick = 0;
end

// frame counterso the waveform shows which frame we are on
integer frame;
initial frame = 0;
always @(posedge clk)
    if (frametick) frame <= frame + 1;

// height of the ball above the ground in pixels (bally grows downward so flip by subtracting bally to make the graph look like a real bounce)
wire [7:0] height;   // 0 on the ground, 212 at the very top
assign height = (groundstart - ballsize) - bally;

initial begin
    reset = 1;
    #40 reset = 0;        // hold reset for 2 clock edges then let the ball go
    #40000 reset = 1;     // 500 frames later press reset again
    #40 reset = 0;        
    #4000 $stop;         
end

endmodule
