module player(input clk, input reset, input frametick, input jump, output [7:0] playery);
`include "importantparams.vh"

localparam playerlowesty = (groundstart - playerheight) * 16;   // standing on the ground / pixel 148 (200 - 52)

reg [15:0] y;        // top of the player in 1/16 px
reg [15:0] vy;       // vertical speed in 1/16 px per frame
reg up;              // 1=moving up 0=falling or standing
reg jumpold;         // what jump was one clock ago
reg jumppending;     // 1 = a tap happened and no frame has used it yet
//16+16+1+1+1 = 35 flipflops

// tap is 1 the clock where the button goes from not pressed to pressed
wire tap;
assign tap = jump & ~jumpold;

always @(posedge clk) begin
    jumpold <= jump;
    if (reset) begin
        y  <= playerlowesty;    // standing on the ground
        vy <= 0;
        up <= 0;
        jumppending <= 0;
    end
    else begin
        // remember a tap until the next frametick uses it
        if (tap)
            jumppending <= 1;
        else if (frametick) // no tap, but a frame just used the old one, so clear it
            jumppending <= 0;

        if (frametick) begin
            if (jumppending) begin              // tapped since the last frame so fly up
                vy <= jumpvelocity;
                up <= 1;
            end
            else if (up) begin
                if (vy > gravity) begin         // is there still upward speed left
                    if (y <= vy - gravity) begin    // would go  top of the screen so starts falling down
                        y  <= 0;
                        vy <= 0;
                        up <= 0;                 
                    end
                    else begin
                        vy <= vy - gravity;//slow it down
                        y  <= y - (vy - gravity);
                    end
                end
                else begin                      // speed is 0 at the top of the jump no upward speed so goes down
                    vy <= 0;
                    up <= 0;
                end
            end
            else begin                          // falling or standing on the ground
                if (y + vy + gravity >= playerlowesty) begin   // would reach the ground
                    y  <= playerlowesty;
                    vy <= 0;                    // land and stay there
                end
                else begin                      // still falling gravity speeds it up
                    vy <= vy + gravity;
                    y  <= y + vy + gravity;
                end
            end
        end
    end
end

// top of the player in pixels for tej 
// y is at most 148*16 = 2368 (fits in bits 11-0), drop the bottom 4 bits to get pixels
assign playery = y[11:4];
endmodule
