// SIMULATION ONLY - do NOT add this file to the Quartus project.
// Stand-in for Tej's image.v (module vga_min) so ModelSim can run a whole game in a few seconds.
// Same ports and the same reset as image.v (SW[9] up = reset), and like image.v it grabs the
// positions it would draw at every frametick. The differences: 1 frame = 4 clocks instead of
// 833,333, and it draws nothing.
module vga_min(CLOCK_50, ball_x, ball_y, p1_x, p1_y, p2_x, p2_y, frametick, KEY, SW,
               VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS, VGA_BLANK_N,
               VGA_SYNC_N, VGA_CLK);
    input CLOCK_50;
    input [9:0] ball_x;
    input [8:0] ball_y;
    input [9:0] p1_x;
    input [8:0] p1_y;
    input [9:0] p2_x;
    input [8:0] p2_y;
    input [3:0] KEY;
    input [9:0] SW;
    output frametick;
    output [7:0] VGA_R, VGA_G, VGA_B;
    output VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK;

    wire Resetn = ~SW[9];

    reg [1:0] count;                 // image.v counts to 833,332, this counts to 3
    reg [8:0] bx;                    // the positions it would draw this frame
    reg [7:0] by, p1y, p2y;

    always @(posedge CLOCK_50) begin
        if (~Resetn || count == 2'd3) begin
            count <= 0;
            bx  <= ball_x;
            by  <= ball_y;
            p1y <= p1_y;
            p2y <= p2_y;
        end
        else
            count <= count + 1;
    end

    assign frametick = (count == 2'd3);

    assign VGA_R = 0;
    assign VGA_G = 0;
    assign VGA_B = 0;
    assign VGA_HS = 1;
    assign VGA_VS = 1;
    assign VGA_BLANK_N = 1;
    assign VGA_SYNC_N = 0;
    assign VGA_CLK = CLOCK_50;
endmodule
