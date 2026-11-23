// SIMULATION ONLY - do NOT add this file to the Quartus project.
// Stand-in for the course vga_adapter so ModelSim can run top.v without the real
// adapter (which needs Quartus-only PLL and memory blocks). It just accepts the
// pixels vga_min sends and drives the VGA pins with constants.
module vga_adapter(resetn, clock, color, x, y, write, VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK);
    input resetn, clock, write;
    input [8:0] color;
    input [8:0] x;      // 320x240 screen: x is 0-319
    input [7:0] y;      //                 y is 0-239
    output [7:0] VGA_R, VGA_G, VGA_B;
    output VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK;

    assign VGA_R = 0;
    assign VGA_G = 0;
    assign VGA_B = 0;
    assign VGA_HS = 1;
    assign VGA_VS = 1;
    assign VGA_BLANK_N = 1;
    assign VGA_SYNC_N = 0;
    assign VGA_CLK = clock;
endmodule
