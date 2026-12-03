module vga_min(CLOCK_50, ball_x, ball_y, p1_x, p1_y, p2_x, p2_y, frametick, KEY, SW,
               VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK);
    input CLOCK_50;
    input [8:0] ball_x, p1_x, p2_x;
    input [7:0] ball_y, p1_y, p2_y;
    input [3:0] KEY;
    input [9:0] SW;
    output frametick;
    output [7:0] VGA_R, VGA_G, VGA_B;
    output VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK;

    reg [1:0] count = 0;
    always @(posedge CLOCK_50)
        count <= SW[9] ? 2'd0 : count + 1;

    assign frametick = (count == 2'd3);
endmodule

module ps2_keys(input CLOCK_50, input reset, inout PS2_CLK, inout PS2_DAT,
                output w_click, output up_click);
    assign w_click = 0;
    assign up_click = 0;
endmodule
