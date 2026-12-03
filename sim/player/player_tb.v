`timescale 1ns / 1ns
module player_tb;
    reg clk = 0;
    always #10 clk = ~clk;

    reg frametick = 0;
    always begin
        #60 frametick = 1;
        #20 frametick = 0;
    end

    reg reset = 1;
    reg jump = 0;
    wire [7:0] playery;

    player DUT(.clk(clk), .reset(reset), .frametick(frametick), .jump(jump), .playery(playery));

    initial begin
        #40 reset = 0;
        repeat (10) @(posedge frametick);

        jump = 1;
        repeat (5) @(posedge frametick);
        jump = 0;
        repeat (80) @(posedge frametick);

        repeat (12) begin
            #40 jump = 1;
            #20 jump = 0;
            repeat (10) @(posedge frametick);
        end

        repeat (150) @(posedge frametick);
        $stop;
    end
endmodule
