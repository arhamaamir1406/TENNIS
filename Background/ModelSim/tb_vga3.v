`timescale 1ns/1ps
// Testbench for vga_min, round 3 (cloud write, court width, sbuildings_y)
module tb_vga3;
    reg CLOCK_50 = 0;
    always #10 CLOCK_50 = ~CLOCK_50;          // 50 MHz

    reg  [3:0] KEY    = 4'b1110;               // KEY[0]=0 -> reset held
    reg  [9:0] ball_x = 10'd150;
    reg  [8:0] ball_y = 9'd120;
    reg  [9:0] p1_x   = 10'd40;
    reg  [8:0] p1_y   = 9'd140;
    reg  [9:0] p2_x   = 10'd250;
    reg  [8:0] p2_y   = 9'd140;

    wire [7:0] VGA_R, VGA_G, VGA_B;
    wire VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK;

    vga_min DUT (
        .CLOCK_50(CLOCK_50),
        .ball_x(ball_x), .ball_y(ball_y),
        .p1_x(p1_x), .p1_y(p1_y), .p2_x(p2_x), .p2_y(p2_y),
        .KEY(KEY),
        .VGA_R(VGA_R), .VGA_G(VGA_G), .VGA_B(VGA_B),
        .VGA_HS(VGA_HS), .VGA_VS(VGA_VS),
        .VGA_BLANK_N(VGA_BLANK_N), .VGA_SYNC_N(VGA_SYNC_N), .VGA_CLK(VGA_CLK));

    initial begin
        #200 KEY[0] = 1'b1;                    // release reset
    end
endmodule
