module vga_min(CLOCK_50, reset, ball_x, ball_y, p1_x, p1_y, p2_x, p2_y, frametick,
               VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS, VGA_BLANK_N,
               VGA_SYNC_N, VGA_CLK);
    input  wire CLOCK_50;
    input  wire reset;                   // active-high, SW[9] from top.v (was KEY[0], which is P1's jump)
    input       [9:0] ball_x;
    input       [8:0] ball_y;
    input       [9:0] p1_x;
    input       [8:0] p1_y;
    input       [9:0] p2_x;
    input       [8:0] p2_y;
    output wire frametick;               // 1 for one clock, 60 times a second: drives ball.v and player.v
    output wire [7:0] VGA_R, VGA_G, VGA_B;
    output wire VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK;

    wire Resetn = ~reset;
    reg [9:0] x;  
    reg [8:0] y;
    reg [9:0] sbx, sp1x, sp2x;
    reg [9:0] sby, sp1y, sp2y;
    reg [9:0] bx, p1x, p2x;
    reg [9:0] by, p1y, p2y;
    wire [8:0] p1c, p2c, bc;
    reg [19:0] count;
    reg [4:0] y_Q;
    reg [4:0] Y_D;
    reg [8:0] colour;

    localparam SKY   = 9'b011_101_111;   // Light blue
    localparam GRASS = 9'b001_110_001;   // Green
    localparam DIRT  = 9'b101_011_001;   // Brown
    localparam PLAYER_WIDTH = 32;        // Player width
    localparam PLAYER_HEIGHT = 64;       // Player height
    localparam BALL_WIDTH = 16;          // Ball width
    localparam BALL_HEIGHT = 16;         // Ball height
    parameter A_init = 5'd0, A = 5'd1, B_init = 5'd2, B = 5'd3,
              C_init = 5'd4, C = 5'd5, D_init = 5'd6, D = 5'd7,
              E_init = 5'd8, E = 5'd9, F_init = 5'd10, F = 5'd11,
              Z = 5'd31;

    // Register
    always @(posedge CLOCK_50) begin
        if (~Resetn) begin 
            y_Q <= A_init; 
        end
        else begin         
            y_Q <= Y_D; 
        end
    end

    // Next state logic
    always @(*) begin
        case (y_Q)
            A_init: Y_D = A;
            A: Y_D = (x == 10'd639 && y == 9'd439) ? B_init : A;   // sky rows 0-439 (ground starts at 440 = groundstart)
            B_init: Y_D = B;
            B: Y_D = (x == 10'd639 && y == 9'd448) ? C_init : B;
            C_init: Y_D = C;
            C: Y_D = (x == 10'd639 && y == 9'd479) ? D_init : C;
            D_init: Y_D = D;
            D: Y_D = (sp1x == p1x + PLAYER_WIDTH - 1 && sp1y == p1y + PLAYER_HEIGHT - 1) ? E_init : D;
            E_init: Y_D = E;
            E: Y_D = (sp2x == p2x + PLAYER_WIDTH - 1 && sp2y == p2y + PLAYER_HEIGHT - 1) ? F_init : E; 
            F_init: Y_D = F;
            F: Y_D = (sbx == bx + BALL_WIDTH - 1 && sby == by + BALL_HEIGHT - 1) ? Z : F;
            Z: Y_D = (count == 20'd833332) ? A_init : Z;
            default: Y_D = A_init;
        endcase
    end

    // Counter
    always @(posedge CLOCK_50) begin
        if (~Resetn || count == 20'd833332) begin
            count <= 0;
            p1x <= p1_x;
            p1y <= p1_y;
            p2x <= p2_x;
            p2y <= p2_y;
            bx <= ball_x;
            by <= ball_y;
        end
        else begin
            count <= count + 1;
        end
    end

    // same moment the positions above are copied: ball.v and player.v move on this clock
    assign frametick = (count == 20'd833332);

    // Output logic
    always @(posedge CLOCK_50) begin
        if (!Resetn) begin x <= 0; y <= 0; end
        else begin
            case (y_Q)
                A_init: begin
                    x <= 0;
                    y <= 0;
                    colour <= SKY;
                end
                A: begin
                    if (x == 10'd639) begin
                        x <= 0;
                        y <= (y == 9'd439) ? 0 : y + 1;
                    end
                    else begin
                        x <= x + 1;
                    end

                    colour <= SKY;
                end
                B_init: begin
                    x <= 0;
                    y <= 440;
                    colour <= GRASS;
                end
                B: begin
                    if (x == 10'd639) begin
                        x <= 0;
                        y <= (y == 9'd448) ? 440 : y + 1;
                    end
                    else begin
                        x <= x + 1;
                    end

                    colour <= GRASS;
                end
                C_init: begin
                    x <= 0;
                    y <= 449;
                    colour <= DIRT;
                end
                C: begin
                    if (x == 10'd639) begin
                        x <= 0;
                        y <= (y == 9'd479) ? 449 : y + 1;
                    end
                    else begin
                        x <= x + 1;
                    end

                    colour <= DIRT;
                end
                D_init: begin
                    sp1x <= p1x;
                    sp1y <= p1y;
                end
                D: begin
                    if (sp1x == p1x + PLAYER_WIDTH - 1) begin
                        sp1x <= p1x;
                        sp1y <= (sp1y == p1y + PLAYER_HEIGHT - 1) ? p1y : sp1y + 1;
                    end
                    else begin
                        sp1x <= sp1x + 1;
                    end

                    x <= sp1x;
                    y <= sp1y;
                end
                E_init: begin
                    sp2x <= p2x;
                    sp2y <= p2y;
                end
                E: begin
                    if (sp2x == p2x + PLAYER_WIDTH - 1) begin
                        sp2x <= p2x;
                        sp2y <= (sp2y == p2y + PLAYER_HEIGHT - 1) ? p2y : sp2y + 1;
                    end
                    else begin
                        sp2x <= sp2x + 1;
                    end

                    x <= sp2x;
                    y <= sp2y;
                end
                F_init: begin
                    sbx <= bx;
                    sby <= by;
                end
                F: begin
                    if (sbx == bx + BALL_WIDTH - 1) begin
                        sbx <= bx;
                        sby <= (sby == by + BALL_HEIGHT - 1) ? by : sby + 1;
                    end
                    else begin
                        sbx <= sbx + 1;
                    end

                    x <= sbx;
                    y <= sby;
                end
                Z: begin
                    x <= 0;
                    y <= 0;
                    colour <= SKY;
                end
                default: begin
                    x <= 0;
                    y <= 0;
                    colour <= SKY;
                end
            endcase
        end
    end

    wire [5:0] s1y = sp1y - p1y;
    wire [4:0] s1x = sp1x - p1x;
    wire [5:0] s2y = sp2y - p2y;
    wire [4:0] s2x = sp2x - p2x;
    wire [3:0] s3y = sby - by;
    wire [3:0] s3x = sbx - bx;

    p1_rom P1 ({s1y, s1x}, CLOCK_50, p1c);
    p2_rom P2 ({s2y, s2x}, CLOCK_50, p2c);
    ball_rom BALL ({s3y, s3x}, CLOCK_50, bc);

    reg inD, inE, inF;
    always @(posedge CLOCK_50) begin
        inD <= (y_Q == D);
        inE <= (y_Q == E);
        inF <= (y_Q == F);
    end

    vga_adapter VGA (
        .resetn(Resetn), .clock(CLOCK_50),
        .color((inD) ? p1c : ((inE) ? p2c : ((inF) ? bc : colour))),
        .x(x), .y(y),
        .write(y_Q == A || y_Q == B || y_Q == C || (inD && p1c != 9'h1C7) ||
               (inE && p2c != 9'h1C7) || (inF && bc != 9'h1C7)),
        .VGA_R(VGA_R), .VGA_G(VGA_G), .VGA_B(VGA_B),
        .VGA_HS(VGA_HS), .VGA_VS(VGA_VS),
        .VGA_BLANK_N(VGA_BLANK_N), .VGA_SYNC_N(VGA_SYNC_N), .VGA_CLK(VGA_CLK));
endmodule

module p1_rom (address, clock, q);
    input  wire [10:0] address; // {sy[5:0], sx[4:0]}
    input  wire clock;
    output reg  [8:0]  q;

    (* ram_init_file = "./MIF/p1_32x64.mif" *) reg [8:0] mem [0:2047];

    always @(posedge clock)
        q <= mem[address];
endmodule

// Player 2 ROM
module p2_rom (address, clock, q);
    input  wire [10:0] address; // {sy[5:0], sx[4:0]}
    input  wire clock;
    output reg  [8:0]  q;

    (* ram_init_file = "./MIF/p2_32x64.mif" *) reg [8:0] mem [0:2047];

    always @(posedge clock)
        q <= mem[address];
endmodule

/* 
    Potentially change directions of pinepple after being hit from one side
*/ 

// Ball ROM
module ball_rom (address, clock, q);
    input  wire [7:0] address; // {sy[3:0], sx[3:0]}
    input  wire clock;
    output reg  [8:0]  q;

    (* ram_init_file = "./MIF/pineapple_left.mif" *) reg [8:0] mem [0:255];

    always @(posedge clock)
        q <= mem[address];
endmodule