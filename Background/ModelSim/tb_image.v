`timescale 1ns/1ps
// Testbench for the working design (sim/image_sim.v = image.v + FRAME_COUNT parameter + sbuildings reset)
module tb_image;
    reg CLOCK_50 = 0;
    always #10 CLOCK_50 = ~CLOCK_50;           // 50 MHz

    reg  [3:0] KEY    = 4'b1111;
    reg  [9:0] SW     = 10'b0;                  // SW[9]=0 -> reset held
    reg  [9:0] ball_x = 10'd150;
    reg  [8:0] ball_y = 9'd120;
    reg  [9:0] p1_x   = 10'd40;
    reg  [8:0] p1_y   = 9'd140;
    reg  [9:0] p2_x   = 10'd250;
    reg  [8:0] p2_y   = 9'd140;

    wire frametick;
    wire [7:0] VGA_R, VGA_G, VGA_B;
    wire VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK;

    vga_min DUT (
        .CLOCK_50(CLOCK_50),
        .ball_x(ball_x), .ball_y(ball_y),
        .p1_x(p1_x), .p1_y(p1_y), .p2_x(p2_x), .p2_y(p2_y),
        .frametick(frametick), .KEY(KEY), .SW(SW),
        .VGA_R(VGA_R), .VGA_G(VGA_G), .VGA_B(VGA_B),
        .VGA_HS(VGA_HS), .VGA_VS(VGA_VS),
        .VGA_BLANK_N(VGA_BLANK_N), .VGA_SYNC_N(VGA_SYNC_N), .VGA_CLK(VGA_CLK));

    // Short frames for simulation: 20,000 clocks = 0.4 ms (board uses 833,333 = 16.7 ms)
    defparam DUT.FRAME_COUNT = 20'd19999;

    initial begin
        #200 SW[9] = 1'b1;                      // release reset
    end

    // Move player 1 right and the ball up-right once per frame
    always @(posedge CLOCK_50) begin
        if (SW[9] && frametick) begin
            p1_x   <= p1_x + 10'd4;
            ball_x <= ball_x + 10'd3;
            ball_y <= ball_y - 9'd2;
        end
    end
endmodule
