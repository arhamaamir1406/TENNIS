// SW[9] = reset
 //KEY[0] = player 1 jump, KEY[3] = player 2 jump
// screen is 320x240 
module top(CLOCK_50, SW, KEY, VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK);
`include "importantparams.vh"

input CLOCK_50;
input [9:0] SW;
input [3:0] KEY;
output [7:0] VGA_R, VGA_G, VGA_B;
output VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK;

wire clk = CLOCK_50;
wire reset = SW[9];

wire frametick;              // from vga_min-> 1 for one clock, 60 times a second
wire [8:0] ballx;            // ball topleft corner in pixels (x is 0-319 so 9 bits)
wire [7:0] bally;            //                               (y is 0-239 so 8 bits)
wire [7:0] p1y, p2y;         // players top in pixels (their x never changes)

wire [8:0] p1x = player1xposition;   // 32
wire [8:0] p2x = player2xposition;   // 272

wire serve;                  // game.v -> ball.v
wire p1scores, p2scores;     // ball.v -> game.v
wire [2:0] score1, score2;   // game.v -> HEX display (step 5), 0 to 5
wire gameover;               // game.v: 1 once someone has winningscore points
wire winner;                 // game.v: 0 = player 1 won, 1 = player 2 won

// the ball needs the players' heights to know where their racquets are
ball b(.clk(clk), .reset(reset), .frametick(frametick), .serve(serve), .p1y(p1y), .p2y(p2y),
       .ballx(ballx), .bally(bally), .p1scores(p1scores), .p2scores(p2scores));

// the referee: waits pointpause frames after each point, then serves
game g(.clk(clk), .reset(reset), .frametick(frametick),
       .p1scores(p1scores), .p2scores(p2scores), .serve(serve),
       .score1(score1), .score2(score2), .gameover(gameover), .winner(winner));

// KEYs are 0 when pressed, so ~KEY = 1 when pressed
player p1(.clk(clk), .reset(reset), .frametick(frametick), .jump(~KEY[0]), .playery(p1y));
player p2(.clk(clk), .reset(reset), .frametick(frametick), .jump(~KEY[3]), .playery(p2y));

vga_min screen(.CLOCK_50(clk), .reset(reset),
               .ball_x(ballx), .ball_y(bally),
               .p1_x(p1x), .p1_y(p1y), .p2_x(p2x), .p2_y(p2y),
               .frametick(frametick),
               .VGA_R(VGA_R), .VGA_G(VGA_G), .VGA_B(VGA_B),
               .VGA_HS(VGA_HS), .VGA_VS(VGA_VS), .VGA_BLANK_N(VGA_BLANK_N),
               .VGA_SYNC_N(VGA_SYNC_N), .VGA_CLK(VGA_CLK));

endmodule
