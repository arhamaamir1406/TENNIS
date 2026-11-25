module ball(input clk, input reset, input frametick, input serve,
            input [7:0] p1y, input [7:0] p2y,
            output [8:0] ballx, output [7:0] bally,
            output reg p1scores, output reg p2scores);
`include "importantparams.vh"

// serve is 1 for one clock from game.v put the ball back in the middle and start a new point
// p1scores= 1 for one clock when the ball reaches the right wall
// p2scores =1 for one clock when the ball reaches the left wall
// p1y, p2y = top of each player in pixels 

localparam balllowesty = (groundstart - ballsize) * 16;      // ball sitting on the ground / pixel 192
localparam ballearliestx = (screenwidthpixels - ballsize) * 16; // ball touching the right wall / pixel 312

// racquets (in pixels)
localparam racquet1left = player1xposition + playerwidth;    
localparam racquet2left = player2xposition - racquetwidth;  

//overlapping means the ball is past the near edge and not yet past the far edge
//first check is to see if the left edge of the ball has gone past the right edge of the racquet and the right edg eof the ball hasnt gone past the left edge of the racqure
wire hitp1 = (ballx < racquet1left + racquetwidth) && (ballx + ballsize > racquet1left)
          && (bally < p1y + racquetheight)         && (bally + ballsize > p1y);//The ball's top is above the racquet's bottom and its bottom is below the racquets top
wire hitp2 = (ballx < racquet2left + racquetwidth) && (ballx + ballsize > racquet2left) 
          && (bally < p2y + racquetheight)         && (bally + ballsize > p2y);

localparam resetstartx = (screenwidthpixels / 2 - ballsize / 2) * 16; //resets at pixel 156 (middle of the screen)
localparam resetstarty = 80 * 16;   // starts at pixel 80 then falls

reg [15:0] x, y;    // store position in 1/16 px
reg [15:0] vy;      //store vertical speed 1/16 px per frame
reg up;             // 1 = moving up 0 = moving down
reg left;           // 1= moving left 0 = moving right
reg inplay;         // 1 = ball is movin 0 = point is over and the ball waits for a serve

always @(posedge clk) begin
    // the scores are 0 on every clock. the wall checks below set one of them to 1and with <= the last assignment wins, so they are 1 for exactly one clock
    p1scores <= 0;
    p2scores <= 0;

    if (reset) begin
        x <= resetstartx;
        y <= resetstarty;
        vy<= 0; //ball will fall
        up <= 0;
        left<= 0;
        inplay <= 1;    // ball starts moving as soon as reset is let go
    end
    else if (serve) begin   // new point ball goes back to the middle and falls again
        x <= resetstartx;
        y <= resetstarty;
        vy <= 0;
        up <= 0;
        inplay <= 1;
        // left is not changedthe wall already flipped it so the serve goes toward the player who won the point
    end
    else if (frametick && inplay) begin 
        //vertical movement
        if (up) begin
            if (vy > gravity) begin          // ball rising and gravity slows it
                vy <= vy - gravity;
                y  <= y - (vy - gravity);
            end
            else begin                       // speed is 0 at top of the bounce
                vy <= 0;
                up <= 0;
            end
        end
        else begin //up=0 so falling
            if (y + vy + gravity >= balllowesty) begin   // would reach the ground
                y  <= balllowesty;
                vy <= bouncevelocity;
                up <= 1;//goes back to rising (bouncing)
            end
            else begin                 // still falling so gravity speeds it up
                vy <= vy + gravity;
                y  <= y + vy + gravity;
            end
        end

        // horizontal movement
        //ballvelocityx is how much x changes per frame (32 sub pixels = 2 pixels)
        if (left) begin
            if (hitp1)
                left <= 0;      // hit player 1 racquet go right
            else if (x <= ballvelocityx) begin    // next step would reach the left wall. is the ball within 2 pixels (32/16) of the left wall
                x    <= 0;
                left <= 0;      // next serve goes right
                inplay <= 0;    // point over the ball got past player 1
                p2scores <= 1;  // player 2 wins the point
            end
            else
                x <= x - ballvelocityx; //move left 32
        end
        else begin
            if (hitp2)
                left <= 1;      // hit player 2 raccquet go right
            else if (x + ballvelocityx >= ballearliestx) begin   // would reach the right wall
                x    <= ballearliestx;
                left <= 1;      // next serve goes left
                inplay <= 0;    // point over the ball got past player 2
                p1scores <= 1;  // player 1 wins the point
            end
            else
                x <= x + ballvelocityx;//continue moving right
        end
    end
end
//positions of balls top left corner for tej
assign ballx = x[12:4];
assign bally = y[11:4];
endmodule
