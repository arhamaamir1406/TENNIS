// game.v is the referee
module game(input clk, input reset, input frametick,
            input p1scores, input p2scores,
            output reg serve,
            output reg [2:0] score1, output reg [2:0] score2,
            output gameover, output reg winner);
`include "importantparams.vh"

//ball.v tells it when a point ends (p1scores or p2scores)
// game.v waits pointpause frames, then sends serve for one clock to start the next point
// the first player to winningscore points wins, then there are no more serves until reset

localparam play  = 2'b00;
localparam pause = 2'b01;
localparam over  = 2'b10;  // someone reached winningscore


reg [1:0] state;
reg [5:0] count;   // frames waited so far in the pause

assign gameover = (state == over);   // 1 while the game is over

always @(posedge clk) begin
    serve <= 0;

    if (reset) begin
        state <= play;
        count <= 0;
        score1 <= 0;      
        score2 <= 0;
        winner <= 0;
    end
    else begin
        case (state)
            play: begin
                if (p1scores) begin                           // player 1 got the point
                    score1 <= score1 + 1;
                    if (score1 == winningscore - 1) begin     // currently in the clock edge it hasnt finished so say its equal to 5 wont work we need to tell it the old value
                        state <= over;
                        winner <= 0;                          // 0 = player 1 won
                    end
                    else begin                                // not 5 yet so pause the game
                        state <= pause;
                        count <= 0;                           // start the pause count from 0
                    end
                end
                else if (p2scores) begin                      // player 2 got the point
                    score2 <= score2 + 1;
                    if (score2 == winningscore - 1) begin     // this point is player 2's 5th
                        state <= over;
                        winner <= 1;                          // 1 = player 2 won
                    end
                    else begin
                        state <= pause;
                        count <= 0;
                    end
                end
            end
            pause: begin
                if (frametick) begin                      // only works once per frame
                    if (count == pointpause - 1) begin    // if count is at 60 frames it goes to the next point
                        serve <= 1;
                        state <= play;
                    end
                    else
                        count <= count + 1;
                end
            end
            over: begin
                // nothin happens here ball stays at wall only reset gets out of this state
            end
        endcase
    end
end

endmodule



module hexdisplay (number, segments);
    input  [2:0] number;
    output [6:0] segments;

    wire c2;
    wire c1;
    wire c0;
    wire [6:0] chars;

    assign c2 = number[2];
    assign c1 = number[1];
    assign c0 = number[0];

    assign chars[6] = c2 | c1;                          // middle bar for 2 3 4 5
    assign chars[5] = c2 | (~c1 & ~c0);                 // top left bar for 0 4 5
    assign chars[4] = ~c2 & ~c0;                        // bottom left bar for 0 2
    assign chars[3] = c1 | (~c2 & ~c0) | (c2 & c0);     // bottom bar for 0 2 3 5
    assign chars[2] = ~c1 | c0;                         // bottom right bar for 0 1 3 4 5
    assign chars[1] = ~c2 | ~c0;                        // top right bar for 0 1 2 3 4
    assign chars[0] = c1 | (~c2 & ~c0) | (c2 & c0);     // top bar for 0 2 3 5

    assign segments = ~chars;
endmodule
