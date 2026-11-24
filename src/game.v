// game.v is the referee
module game(input clk, input reset, input frametick,
            input p1scores, input p2scores,
            output reg serve);
`include "importantparams.vh"

//ball.v tells it when a point ends (p1scores or p2scores)
// game.v waits pointpause frames, then sends serve for one clock to start the next point

localparam play  = 2'b00;  
localparam pause = 2'b01;  


reg [1:0] state;
reg [5:0] count;   // frames waited so far in the pause

always @(posedge clk) begin
    serve <= 0;    

    if (reset) begin
        state <= play;     
        count <= 0;
    end
    else begin
        case (state)
            play: begin
                if (p1scores || p2scores) begin   // one guy got a point so pause the game
                    state <= pause;
                    count <= 0;                    // start the pause count from 0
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
        endcase
    end
end

endmodule
