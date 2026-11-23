module ball(input clk, input reset, input frametick, output [8:0] ballx, output [7:0] bally);
`include "importantparams.vh"

localparam balllowesty = (groundstart - ballsize) * 16;      // ball sitting on the ground / pixel 212
localparam ballearliestx = (screenwidthpixels - ballsize) * 16; // ball touching the right wall / pixel 312

localparam resetstartx = (screenwidthpixels / 2 - ballsize / 2) * 16; //resets at pixel 156 (middle of the screen)
localparam resetstarty = 80 * 16;   // starts at pixel 80 then falls

reg [15:0] x, y;    // store position in 1/16 px
reg [15:0] vy;      //store vertical speed 1/16 px per frame
reg up;             // 1 = moving up 0 = moving down
reg left;           // 1 = moving left 0 = moving right
//16+16+16+1+1=50 flipflops

always @(posedge clk) begin
    if (reset) begin
        x <= resetstartx;
        y <= resetstarty;
        vy<= 0; //ball will fall
        up <= 0;
        left<= 0;
    end
    else if (frametick) begin //register counts in frames not pixels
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
            if (x <= ballvelocityx) begin    // next step would reach the left wall. is the ball within 2 pixels (32/16) of the left wall
                x    <= 0;
                left <= 0;//now go right
            end
            else
                x <= x - ballvelocityx; //move left 64
        end
        else begin
            if (x + ballvelocityx >= ballearliestx) begin   // would reach the right wall
                x    <= ballearliestx;
                left <= 1;//now go left
            end
            else
                x <= x + ballvelocityx;//continue moving right
        end
    end
end
//positions of balls top left corner for tej
// pixel = sub pixel / 16, so drop the bottom 4 bits
// x is at most 312*16 = 4992 (fits in bits 12-0), y is at most 212*16 = 3392 (fits in bits 11-0)
assign ballx = x[12:4];
assign bally = y[11:4];
endmodule