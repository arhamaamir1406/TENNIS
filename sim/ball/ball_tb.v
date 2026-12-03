`timescale 1ns / 1ns
module ball_tb;
    reg clk = 0;
    always #10 clk = ~clk;

    reg frametick = 0;
    always begin
        #60 frametick = 1;
        #20 frametick = 0;
    end

    reg reset = 1;
    reg serve = 0;
    reg [7:0] p1y = 200, p2y = 200;

    wire [8:0] ballx;
    wire [7:0] bally;
    wire p1scores, p2scores;

    ball DUT(.clk(clk), .reset(reset), .frametick(frametick), .serve(serve),
             .p1y(p1y), .p2y(p2y), .ballx(ballx), .bally(bally),
             .p1scores(p1scores), .p2scores(p2scores));

    initial begin
        #40 reset = 0;
        repeat (100) @(posedge frametick);

        serve = 1; #20 serve = 0;
        repeat (100) @(posedge frametick);

        p1y = 100; p2y = 100;
        reset = 1; #20 reset = 0;
        repeat (300) @(posedge frametick);

        p1y = 140; p2y = 125;
        reset = 1; #20 reset = 0;
        repeat (200) @(posedge frametick);
        $stop;
    end
endmodule
