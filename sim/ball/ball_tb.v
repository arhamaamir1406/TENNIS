`timescale 1ns / 1ns

module ball_tb();
`include "importantparams.vh"

reg clk;
reg reset;
reg frametick;
reg serve;                 // the testbench plays game.v's job: it sends the serve by hand
reg [7:0] p1y, p2y;        // the testbench plays player.v's job: it sets the players' heights by hand
wire [8:0] ballx;
wire [7:0] bally;
wire p1scores, p2scores;   // 1 for one clock when a player wins the point

ball test(.clk(clk), .reset(reset), .frametick(frametick), .serve(serve), .p1y(p1y), .p2y(p2y),
          .ballx(ballx), .bally(bally), .p1scores(p1scores), .p2scores(p2scores));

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

// testbench only: add up the 1-clock score pulses so they are easy to see when zoomed out
integer p1points, p2points;
initial begin
    p1points = 0;
    p2points = 0;
end
always @(posedge clk) begin
    if (p1scores) p1points <= p1points + 1;
    if (p2scores) p2points <= p2points + 1;
end

initial begin
    serve = 0;
    p1y = 200;            // testbench trick: both players pushed below the ground (y 200 to 251),
    p2y = 200;            // so their racquets can never touch the ball and parts 1-4 give the same results as step 1
    reset = 1;
    #40 reset = 0;        // hold reset for 2 clock edges then let the ball go (frame 0)

    // 1) the ball moves right and reaches the right wall at frame 78:
    //    p1scores is 1 for one clock and the ball freezes there

    // 2) frame 100: serve. the ball goes back to the middle and moves LEFT
    //    (toward player 1, who just won). it reaches the left wall at frame 178: p2scores
    wait (frame == 100);
    @(negedge clk) serve = 1;   // change inputs on the falling edge so the next rising edge sees a clean 1
    @(negedge clk) serve = 0;   // serve is 1 for exactly one clock, the same as game.v will do

    // 3) frame 200: serve again. the ball moves RIGHT and reaches the right wall at frame 278: p1scores
    wait (frame == 200);
    @(negedge clk) serve = 1;
    @(negedge clk) serve = 0;

    // 4) frame 300: reset while the ball is frozen. it must start moving again without a serve
    //    (goes right, reaches the right wall at frame 378)
    wait (frame == 300);
    @(negedge clk) reset = 1;
    @(negedge clk) reset = 0;

    // 5) frame 400: both racquets raised to y 100 (like both players in the air) and reset.
    //    now the ball hits them: P2's racquet at frame 452, P1's at 552, P2's at 652.
    //    hitp2/hitp1 stay 1 for 2 frames each time, but left only flips on the first one,
    //    and nobody scores (p1points and p2points don't change after frame 400)
    wait (frame == 400);
    p1y = 100;
    p2y = 100;
    @(negedge clk) reset = 1;
    @(negedge clk) reset = 0;

    // 6) frame 700: POWER SHOT. P2 in the air at y 125 and reset (ball goes right again).
    //    frame 752: the ball's middle (136+4 = 140) is on P2's strings rows 11-18 (136-143) -> sweet2 = 1:
    //    power = 1 and the ball stops for 30 frames (freeze counts 30 -> 0, frames 753-782)
    //    then flies LEFT flat (bally stays 136) at 4 px per frame (speedx = 64).
    //    frame 833: P1 (in the air at y 140, ball middle 140 is NOT on rows 151-158) hits it normally:
    //    power goes back to 0, the ball drops from 136, bounces and moves right at 2 px per frame
    wait (frame == 700);
    p1y = 140;
    p2y = 125;
    @(negedge clk) reset = 1;
    @(negedge clk) reset = 0;

    wait (frame == 950);
    $stop;
end

endmodule
