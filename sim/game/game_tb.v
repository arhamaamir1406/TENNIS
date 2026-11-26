`timescale 1ns / 1ns

// game.v (the referee) on its own
// the testbench plays ball.v's job: it sends the p1scores / p2scores pulses by hand
module game_tb();
`include "importantparams.vh"

reg clk;
reg reset;
reg frametick;
reg p1scores, p2scores;     // 1 for one clock = that player just won a point
wire serve;
wire [2:0] score1, score2;
wire gameover;
wire winner;

game g(.clk(clk), .reset(reset), .frametick(frametick),
       .p1scores(p1scores), .p2scores(p2scores), .serve(serve),
       .score1(score1), .score2(score2), .gameover(gameover), .winner(winner));

// the two score displays and the two winner LEDs, wired the same way as top.v
wire [6:0] hex5, hex0;
hexdisplay h1(.number(score1), .segments(hex5));
hexdisplay h2(.number(score2), .segments(hex0));
wire ledr9 = gameover & ~winner;   // player 1 won
wire ledr0 = gameover & winner;    // player 2 won

// clock: 20 ns period
initial clk = 0;
always #10 clk = ~clk;

// frametick: 1 clock out of every 4 (1 frame = 80 ns, much faster than the real 1/60 s)
initial frametick = 0;
always begin
    #60 frametick = 1;
    #20 frametick = 0;
end

// frame counter so the waveform shows which frame we are on
integer frame;
initial frame = 0;
always @(posedge clk)
    if (frametick) frame <= frame + 1;

// testbench only: count the serves and print when things happen
integer serves;
initial serves = 0;
always @(posedge clk) begin
    if (serve) begin
        serves <= serves + 1;
        $display("frame %0d: serve (score %0d-%0d)", frame, score1, score2);
    end
end
always @(posedge gameover) $display("frame %0d: GAME OVER  score %0d-%0d  winner %0d  LEDR9 %b LEDR0 %b", frame, score1, score2, winner, ledr9, ledr0);

// one point: a 1-clock pulse, changed on the falling edge so the rising edge sees a clean value
task point;
    input who;   // 0 = player 1, 1 = player 2
    begin
        @(negedge clk);
        if (who == 0) p1scores = 1; else p2scores = 1;
        @(negedge clk);
        p1scores = 0;
        p2scores = 0;
        $display("frame %0d: point for player %0d -> score %0d-%0d", frame, who + 1, score1, score2);
    end
endtask

initial begin
    p1scores = 0;
    p2scores = 0;
    reset = 1;
    #40 reset = 0;

    // 1) frame 10: player 1 wins a point -> 1-0, pause, serve 60 frames later (frame 70)
    wait (frame == 10);  point(0);

    // 2) frame 20: a point arrives DURING the pause -> must be ignored (still 1-0)
    wait (frame == 20);  point(1);

    // 3) player 2 scores at frame 100, then player 1 four times -> 5-1, game over, winner 0, LEDR9 on
    wait (frame == 100); point(1);
    wait (frame == 200); point(0);
    wait (frame == 300); point(0);
    wait (frame == 400); point(0);
    wait (frame == 500); point(0);

    // 4) frame 600: a point after the game is over -> ignored, and no more serves
    wait (frame == 600); point(1);

    // 5) frame 650: reset -> 0-0, LEDs off. then player 2 wins 5 in a row -> winner 1, LEDR0 on
    wait (frame == 650);
    @(negedge clk) reset = 1;
    @(negedge clk) reset = 0;
    wait (frame == 700);  point(1);
    wait (frame == 800);  point(1);
    wait (frame == 900);  point(1);
    wait (frame == 1000); point(1);
    wait (frame == 1100); point(1);

    wait (frame == 1200);
    $display("total serves: %0d", serves);
    $stop;
end

endmodule
