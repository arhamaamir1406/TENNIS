`timescale 1ns / 1ns
module game_tb;
    reg clk = 0;
    always #10 clk = ~clk;

    reg frametick = 0;
    always begin
        #60 frametick = 1;
        #20 frametick = 0;
    end

    reg reset = 1;
    reg p1scores = 0, p2scores = 0;

    wire serve, gameover, winner;
    wire [2:0] score1, score2;
    wire [6:0] HEX5, HEX0;

    game DUT(.clk(clk), .reset(reset), .frametick(frametick),
             .p1scores(p1scores), .p2scores(p2scores), .serve(serve),
             .score1(score1), .score2(score2), .gameover(gameover), .winner(winner));
    hexdisplay h5(.number(score1), .segments(HEX5));
    hexdisplay h0(.number(score2), .segments(HEX0));

    initial begin
        #40 reset = 0;

        #100 p1scores = 1; #20 p1scores = 0;

        repeat (20) @(posedge frametick);
        p2scores = 1; #20 p2scores = 0;

        repeat (100) @(posedge frametick);
        p2scores = 1; #20 p2scores = 0;

        repeat (4) begin
            repeat (100) @(posedge frametick);
            p1scores = 1; #20 p1scores = 0;
        end
        repeat (100) @(posedge frametick);
        $stop;
    end
endmodule
