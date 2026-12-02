// SW[9] = reset 
// player 1 jump = W key or KEY[3]    player 2 jump = Up arrow or KEY[0] (buttons kept as a backup)
// LEDR[9] = player 1 won LEDR[0] = player 2 won
// screen is 320x240
module top(CLOCK_50, SW, KEY, HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, LEDR,
           VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK,
           PS2_CLK, PS2_DAT);
`include "importantparams.vh"

input CLOCK_50;
input [9:0] SW;
input [3:0] KEY;
output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
output [9:0] LEDR;
output [7:0] VGA_R, VGA_G, VGA_B;
output VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK;
inout PS2_CLK, PS2_DAT;     // keyboard port 

wire clk = CLOCK_50;

wire frametick;

reg [7:0] startcount;        
always @(posedge clk) begin
    if (SW[9])
        startcount <= 0;
    else if (frametick && startcount != startpause)
        startcount <= startcount + 1;
end
wire reset = SW[9] || (startcount != startpause);   

wire [8:0] ballx;            
wire [7:0] bally;                                           
wire [7:0] p1y, p2y;        
wire [8:0] p1x = player1xposition;   // 32
wire [8:0] p2x = player2xposition;   // 272

wire serve;                  // game.v -> ball.v
wire p1scores, p2scores;     // ball.v -> game.v
wire [2:0] score1, score2;   
wire gameover;               // game.v 1 once someone has winningscore points
wire winner;                 // game.v 0 = player 1 won 1 = player 2 won


ball b(.clk(clk), .reset(reset), .frametick(frametick), .serve(serve), .p1y(p1y), .p2y(p2y),
       .ballx(ballx), .bally(bally), .p1scores(p1scores), .p2scores(p2scores));


game g(.clk(clk), .reset(reset), .frametick(frametick),
       .p1scores(p1scores), .p2scores(p2scores), .serve(serve),
       .score1(score1), .score2(score2), .gameover(gameover), .winner(winner));

// scores on the outside displays player 1 on the left (HEX5) player 2 on the right (HEX0)
hexdisplay h1(.number(score1), .segments(HEX5));
hexdisplay h2(.number(score2), .segments(HEX0));


assign HEX1 = 7'b1111111;
assign HEX2 = 7'b1111111;
assign HEX3 = 7'b1111111;
assign HEX4 = 7'b1111111;


assign LEDR[9] = gameover & ~winner;   // player 1 won (left LED)
assign LEDR[0] = gameover & winner;    // player 2 won (right LED)
assign LEDR[8:1] = 8'b0;               // the other LEDs stay off



//  w_click / up_click are 1 for one clock when the key is pressed
wire w_click, up_click;
ps2_keys kb(.CLOCK_50(clk), .reset(SW[9]), .PS2_CLK(PS2_CLK), .PS2_DAT(PS2_DAT),
            .w_click(w_click), .up_click(up_click));


player p1(.clk(clk), .reset(reset), .frametick(frametick), .jump(~KEY[3] | w_click),  .playery(p1y));
player p2(.clk(clk), .reset(reset), .frametick(frametick), .jump(~KEY[0] | up_click), .playery(p2y));

vga_min screen(.CLOCK_50(clk), .SW(SW), .KEY(KEY),
               .ball_x(ballx), .ball_y(bally),
               .p1_x(p1x), .p1_y(p1y), .p2_x(p2x), .p2_y(p2y),
               .frametick(frametick),
               .VGA_R(VGA_R), .VGA_G(VGA_G), .VGA_B(VGA_B),
               .VGA_HS(VGA_HS), .VGA_VS(VGA_VS), .VGA_BLANK_N(VGA_BLANK_N),
               .VGA_SYNC_N(VGA_SYNC_N), .VGA_CLK(VGA_CLK));

endmodule
