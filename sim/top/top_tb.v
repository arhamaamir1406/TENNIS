`timescale 1ns / 1ns
module top_tb;
    reg CLOCK_50 = 0;
    always #10 CLOCK_50 = ~CLOCK_50;

    reg [9:0] SW = 10'b1000000000;
    reg [3:0] KEY = 4'b1111;

    wire [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
    wire [9:0] LEDR;
    wire [7:0] VGA_R, VGA_G, VGA_B;
    wire VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK;
    wire PS2_CLK, PS2_DAT;

    top DUT(.CLOCK_50(CLOCK_50), .SW(SW), .KEY(KEY),
            .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3), .HEX4(HEX4), .HEX5(HEX5), .LEDR(LEDR),
            .VGA_R(VGA_R), .VGA_G(VGA_G), .VGA_B(VGA_B), .VGA_HS(VGA_HS), .VGA_VS(VGA_VS),
            .VGA_BLANK_N(VGA_BLANK_N), .VGA_SYNC_N(VGA_SYNC_N), .VGA_CLK(VGA_CLK),
            .PS2_CLK(PS2_CLK), .PS2_DAT(PS2_DAT));

    initial begin
        #100 SW[9] = 0;
        repeat (300) @(posedge DUT.frametick);

        KEY[3] = 0; #200 KEY[3] = 1;

        wait (LEDR[9] | LEDR[0]);
        #1000 $stop;
    end
endmodule
