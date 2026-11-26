module vga_min(CLOCK_50, ball_x, ball_y, p1_x, p1_y, p2_x, p2_y, KEY, 
               VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS, VGA_BLANK_N, 
               VGA_SYNC_N, VGA_CLK);
    input  wire CLOCK_50;
    input       [9:0] ball_x;
    input       [8:0] ball_y;
    input       [9:0] p1_x;
    input       [8:0] p1_y;
    input       [9:0] p2_x;
    input       [8:0] p2_y;
    input  wire [3:0] KEY;
    output wire [7:0] VGA_R, VGA_G, VGA_B;
    output wire VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK;

    // ADD A SWITCH THAT CAN CHANGE THE PLAYER ICONS
    wire Resetn = KEY[0];

    reg [8:0] x;  
    reg [7:0] y;

    wire [8:0] p1c, p2c, bc, cc, buildings_c, redraw_c, r1c, r2c;
    // round 5: position registers widened (x -> [8:0], y -> [7:0]); were 3/5/6 bits and truncated
    reg [8:0] sr1x, sr2x, sbx, bx;
    reg [7:0] sby, by;
    reg [8:0] sp1x, p1x, sp2x, p2x;
    reg [7:0] sr1y, sp1y, p1y, sp2y, p2y;
    reg [7:0] sbuildings_y;   // round 3: was [6:0], wrapped at 127 (needs 90..199)
    reg [8:0] scx;         // round 3: was [6:0], wrapped at 127 (cloud spans x=215..286)
    reg [7:0] scy;         // round 3: was [5:0], widened to match y
    reg [8:0] sbuildings_x;
    reg [8:0] cx;          // cloud position (was undeclared)
    reg [7:0] cy;
    reg [7:0] sr2y;        // racquet 2 scan y (was undeclared; widened round 5)

    reg [8:0] p1x_l, p2x_l;
    reg [7:0] p1y_l, p2y_l, r1y_l, r2y_l;
    reg [8:0] bx_l, r1x_l, r2x_l;
    reg [7:0] by_l;

    reg [19:0] count;
    reg [2:0] y_Q;
    reg [2:0] Y_D;
    reg [8:0] colour;
    reg [3:0] colour_sel;
    reg [2:0] stage = 0;

    localparam INDIGO = 9'b001_000_011;
    localparam PURPLE = 9'b010_000_100;
    localparam MAGENTA = 9'b100_001_100;
    localparam HOT_PINK = 9'b101_001_100;
    localparam FLAMINGO = 9'b110_010_011;
    localparam ORANGE = 9'b111_011_010;
    localparam LIGHT_ORANGE = 9'b111_101_010;
    localparam YELLOW = 9'b111_110_011;
    localparam COURTS = 9'b010_100_001;
    localparam TOP_GROUND = 9'b001_001_001;
    localparam BOTTOM_GROUND = 9'b010_010_010;

    localparam PLAYER_WIDTH = 26;
    localparam PLAYER_HEIGHT = 52;
    localparam BALL_WIDTH = 8;
    localparam BALL_HEIGHT = 8;
    localparam RACQUET_WIDTH = 6;
    localparam RACQUET_HEIGHT = 52;
    localparam CLOUD_X = 215;
    localparam CLOUD_Y = 15;
    localparam CLOUD_WIDTH = 72;
    localparam CLOUD_HEIGHT = 45;
    localparam REDRAW_WIDTH = 280;
    localparam REDRAW_HEIGHT = 200;

    parameter SKY = 3'd0, GROUND = 3'd1, BUILDINGS = 3'd2, SPRITES1 = 3'd3,
              REDRAW = 3'd4, SPRITES2 = 3'd5, Z = 3'd6;

    // Register
    always @(posedge CLOCK_50) begin
        if (~Resetn) begin 
            y_Q <= SKY; 
        end
        else begin         
            y_Q <= Y_D; 
        end
    end

    // Next state logic
    always @(*) begin
        case (y_Q)
            SKY: Y_D = (scx == cx + CLOUD_WIDTH - 1 && scy == cy + CLOUD_HEIGHT - 1) ? GROUND : SKY;
            GROUND: Y_D = (x == 9'd319 && y == 9'd239) ? BUILDINGS : GROUND;
            BUILDINGS: Y_D = (sbuildings_x == 9'd319 && sbuildings_y == 8'd199) ? SPRITES1 : BUILDINGS;
            SPRITES1: Y_D = (sr2x == p2x + PLAYER_WIDTH + RACQUET_WIDTH - 1 && sr2y == p2y + RACQUET_HEIGHT - 1 && stage == 5) ? REDRAW : SPRITES1;   // round 6: only exit after last stage 
            REDRAW: Y_D = (sr2x == r2x_l + RACQUET_WIDTH - 1 && sr2y == r2y_l + RACQUET_HEIGHT - 1 && stage == 5) ? SPRITES2 : REDRAW;   // round 6: only exit after last stage
            SPRITES2: Y_D = (sr2x == p2x + PLAYER_WIDTH + RACQUET_WIDTH - 1 && sr2y == p2y + RACQUET_HEIGHT - 1 && stage == 5) ? Z : SPRITES2;   // round 6: only exit after last stage
            Z: Y_D = (count == 20'd833332) ? REDRAW : Z;
            default: Y_D = SKY;
        endcase

        if      (y < 8'd25)                             colour = INDIGO;
        else if (y < 8'd50)                             colour = PURPLE;
        else if (y < 8'd75)                             colour = MAGENTA;
        else if (y < 8'd100)                            colour = HOT_PINK;
        else if (y < 8'd125)                            colour = FLAMINGO;
        else if (y < 8'd150)                            colour = ORANGE;
        else if (y < 8'd175)                            colour = LIGHT_ORANGE;
        else if (y < 8'd200)                            colour = YELLOW;
        else if (y < 8'd203 && x > 9'd19 && x < 9'd300) colour = COURTS;   // round 3: 8'd300 truncated to 44
        else if (y < 8'd204)                            colour = TOP_GROUND;
        else                                            colour = BOTTOM_GROUND;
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

            if (~Resetn) begin
                cx <= CLOUD_X;
                cy <= CLOUD_Y;
            end
            else begin
                cx <= cx + 1;
            end
        end
        else begin
            count <= count + 1;
        end
    end

    // Output logic
    always @(posedge CLOCK_50) begin
        if (!Resetn) begin
            x <= 0; y <= 0;
            sbuildings_x <= 0;   // round 4: was uninitialized (X) when BUILDINGS started
            sbuildings_y <= 0;
        end
        else begin
            case (y_Q)
                SKY: begin
                    if (stage == 0) begin
                        stage <= 1;
                        x <= 0;
                        y <= 0;
                    end
                    else if (stage == 1) begin
                        if (x == 9'd319) begin
                            x <= 0;

                            if (y == 8'd199) begin
                                y <= 0;
                                scx <= CLOUD_X;
                                scy <= CLOUD_Y;

                                stage <= 2;
                            end
                            else begin
                                y <= y + 1;
                            end
                        end
                        else begin
                            x <= x + 1;
                        end
                    end
                    else if (stage == 2) begin
                        if (scx == cx + CLOUD_WIDTH - 1) begin
                            scx <= CLOUD_X;
                            if (scy == CLOUD_Y + CLOUD_HEIGHT - 1) begin
                                scy <= CLOUD_Y;
                                stage <= 0;
                            end
                            else begin
                                scy <= scy + 1;
                            end
                        end
                        else begin
                            scx <= scx + 1;
                        end

                        x <= scx;
                        y <= scy;
                    end
                end
                GROUND: begin
                    if (stage == 0) begin
                        stage <= 1;
                        x <= 0;
                        y <= 8'd200;
                    end
                    else if (stage == 1) begin
                        if (x == 9'd319) begin
                            x <= 0;

                            if (y == 8'd239) begin
                                y <= 8'd200;
                                stage <= 0;
                            end
                            else begin
                                y <= y + 1;
                            end
                        end
                        else begin
                            x <= x + 1;
                        end
                    end
                end
                BUILDINGS: begin
                    if (stage == 0) begin
                        stage <= 1;
                        sbuildings_x <= 0;
                        sbuildings_y <= 90;
                    end
                    else if (stage == 1) begin
                        if (sbuildings_x == 9'd319) begin
                            sbuildings_x <= 0;
                            if (sbuildings_y == 8'd199) begin
                                stage <= 0;
                                sbuildings_y <= 90;
                            end
                            else begin
                                sbuildings_y <= sbuildings_y + 1;
                            end
                        end
                        else begin
                            sbuildings_x <= sbuildings_x + 1;
                        end

                        x <= sbuildings_x;
                        y <= sbuildings_y;
                    end
                end
                SPRITES1: begin
                    case (stage)
                        3'd0: begin
                            sp1x <= p1x;
                            sp1y <= p1y;
                            stage <= 1;
                        end
                        3'd1: begin
                            colour_sel <= 0;

                            if (sp1x == p1x + PLAYER_WIDTH - 1) begin
                                sp1x <= p1x;

                                if (sp1y == p1y + PLAYER_HEIGHT - 1) begin
                                    stage <= 2;
                                    sp1y <= p1y;

                                    sp2x <= p2x;
                                    sp2y <= p2y;
                                end
                                else begin
                                    sp1y <= sp1y + 1;
                                end
                            end
                            else begin
                                sp1x <= sp1x + 1;
                            end

                            x <= sp1x;
                            y <= sp1y;
                        end
                        3'd2: begin
                            colour_sel <= 1;

                            if (sp2x == p2x + PLAYER_WIDTH - 1) begin
                                sp2x <= p2x;

                                if (sp2x == PLAYER_HEIGHT - 1) begin
                                    sp2y <= p2y;
                                    stage <= 3;

                                    sbx <= bx;
                                    sby <= by;
                                end
                                else begin
                                    sp2y <= sp2y + 1;
                                end
                            end
                            else begin
                                sp2x <= sp2x + 1;
                            end

                            x <= sp2x;
                            y <= sp2y;
                        end
                        3'd3: begin
                            colour_sel <= 2;

                            if (sbx == bx + BALL_WIDTH - 1) begin
                                sbx <= bx;
                                if (sby == by + BALL_HEIGHT - 1) begin
                                    stage <= 4;
                                    sby <= by;

                                    sr1x <= p1x + PLAYER_WIDTH;
                                    sr1y <= p1y;
                                end
                                else begin
                                    sby <= sby + 1;
                                end
                            end
                            else begin
                                sbx <= sbx + 1;
                            end

                            x <= sbx;
                            y <= sby;
                        end
                        3'd4: begin
                            colour_sel <= 3;

                            if (sr1x == p1x + PLAYER_WIDTH + RACQUET_WIDTH - 1) begin
                                sr1x <= p1x + PLAYER_WIDTH;
                                if (sr1y == p1y + RACQUET_HEIGHT - 1) begin
                                    stage <= 5;
                                    
                                    sr1y <= p1y;
                                    sr2x <= p2x + PLAYER_WIDTH;
                                    sr2x <= p2y;
                                end
                                else begin
                                    sr1y <= sr1y + 1;
                                end
                            end
                            else begin
                                sr1x <= sr1x + 1;
                            end

                            x <= sr1x;
                            y <= sr1y;
                        end
                        3'd5: begin
                            colour_sel <= 4;

                            if (sr2x == p2x + PLAYER_WIDTH + RACQUET_WIDTH - 1) begin
                                sr2x <= p2x + PLAYER_WIDTH;
                                if (sr2y == p2y + RACQUET_HEIGHT - 1) begin
                                    stage <= 0;
                                    
                                    sr2y <= p2y;
                                    p1x_l <= p1x;
                                    p2x_l <= p2x;
                                    p1y_l <= p1y;
                                    p2y_l <= p2y;
                                    bx_l <= bx;
                                    by_l <= by;
                                    r1x_l <= p1x + PLAYER_WIDTH;
                                    r1y_l <= p1y;
                                    r2x_l <= p2x + PLAYER_WIDTH;
                                    r2y_l <= p2y;
                                end
                                else begin
                                    sr2y <= sr2y + 1;
                                end
                            end
                            else begin
                                sr2x <= sr2x + 1;
                            end
                        end
                    endcase
                end
                REDRAW: begin
                    case (stage)
                        3'd0: begin
                            sp1x <= p1x_l;
                            sp1y <= p1y_l;
                            stage <= 1;
                        end
                        3'd1: begin
                            colour_sel <= 0;

                            if (sp1x == p1x_l + PLAYER_WIDTH - 1) begin
                                sp1x <= p1x_l;

                                if (sp1y == p1y_l + PLAYER_HEIGHT - 1) begin
                                    stage <= 2;
                                    
                                    sp1y <= p1y_l;
                                    sp2x <= p2x_l;
                                    sp2y <= p2y_l;
                                end
                                else begin
                                    sp1y <= sp1y + 1;
                                end
                            end
                            else begin
                                sp1x <= sp1x + 1;
                            end

                            x <= sp1x;
                            y <= sp1y;
                        end
                        3'd2: begin
                            colour_sel <= 1;

                            if (sp2x == p2x_l + PLAYER_WIDTH - 1) begin
                                sp2x <= p2x_l;

                                if (sp2y == p2y_l + PLAYER_HEIGHT - 1) begin
                                    stage <= 3;
                                    
                                    sp2y <= p2y_l;
                                    sbx <= bx_l;
                                    sby <= by_l;
                                end
                                else begin
                                    sp2y <= sp2y + 1;
                                end
                            end
                            else begin
                                sp2x <= sp2x + 1;
                            end

                            x <= sp2x;
                            y <= sp2y;
                        end
                        3'd3: begin
                            colour_sel <= 2;

                            if (sbx == bx_l + BALL_WIDTH - 1) begin
                                sbx <= bx_l;

                                if (sby == by_l + BALL_HEIGHT - 1) begin
                                    stage <= 4;
                                    
                                    sby <= by_l;
                                    sr1x <= r1x_l;
                                    sr1y <= r1y_l;
                                end
                                else begin
                                    sby <= sby + 1;
                                end
                            end
                            else begin
                                sbx <= sbx + 1;
                            end

                            x <= sbx;
                            y <= sby;
                        end
                        3'd4: begin
                            colour_sel <= 3;

                            if (sr1x == r1x_l + RACQUET_WIDTH - 1) begin
                                sr1x <= r1x_l;

                                if (sr1y == r1y_l + RACQUET_HEIGHT - 1) begin
                                    stage <= 5;
                                    
                                    sr1y <= r1y_l;
                                    sr2x <= r2x_l;
                                    sr2y <= r2y_l;
                                end
                                else begin
                                    sr1y <= sr1y + 1;
                                end
                            end
                            else begin
                                sr1x <= sr1x + 1;
                            end

                            x <= sr1x;
                            y <= sr1y;
                        end
                        3'd5: begin
                            colour_sel <= 4;

                            if (sr2x == r2x_l + RACQUET_WIDTH - 1) begin
                                sr2x <= r2x_l;

                                if (sr2y == r2y_l + RACQUET_HEIGHT - 1) begin
                                    stage <= 0;
                                    
                                    sr2y <= r2y_l;
                                end
                                else begin
                                    sr2y <= sr2y + 1;
                                end
                            end
                            else begin
                                sr2x <= sr2x + 1;
                            end

                            x <= sr2x;
                            y <= sr2y;
                        end
                    endcase
                end
                SPRITES2: begin
                    case (stage)
                        3'd0: begin
                            sp1x <= p1x;
                            sp1y <= p1y;
                            stage <= 1;
                        end
                        3'd1: begin
                            colour_sel <= 0;

                            if (sp1x == p1x + PLAYER_WIDTH - 1) begin
                                sp1x <= p1x;

                                if (sp1y == p1y + PLAYER_HEIGHT - 1) begin
                                    stage <= 2;
                                    
                                    sp1y <= p1y;
                                    sp2x <= p2x;
                                    sp2y <= p2y;
                                end
                                else begin
                                    sp1y <= sp1y + 1;
                                end
                            end
                            else begin
                                sp1x <= sp1x + 1;
                            end

                            x <= sp1x;
                            y <= sp1y;
                        end
                        3'd2: begin
                            colour_sel <= 1;

                            if (sp2x == p2x + PLAYER_WIDTH - 1) begin
                                sp2x <= p2x;

                                if (sp2y == p2y + PLAYER_HEIGHT - 1) begin
                                    stage <= 3;
                                    
                                    sp2y <= p2y;
                                    sbx <= bx;
                                    sby <= by;
                                end
                                else begin
                                    sp2y <= sp2y + 1;
                                end
                            end
                            else begin
                                sp2x <= sp2x + 1;
                            end

                            x <= sp2x;
                            y <= sp2y;
                        end
                        3'd3: begin
                            colour_sel <= 2;

                            if (sbx == bx + BALL_WIDTH - 1) begin
                                sbx <= bx;

                                if (sby == by + BALL_HEIGHT - 1) begin
                                    stage <= 4;
                                    
                                    sby <= by;
                                    sr1x <= (p1x + PLAYER_WIDTH);
                                    sr1y <= p1y;
                                end
                                else begin
                                    sby <= sby + 1;
                                end
                            end
                            else begin
                                sbx <= sbx + 1;
                            end

                            x <= sbx;
                            y <= sby;
                        end
                        3'd4: begin
                            colour_sel <= 3;

                            if (sr1x == p1x + PLAYER_WIDTH + RACQUET_WIDTH - 1) begin
                                sr1x <= p1x + PLAYER_WIDTH;

                                if (sr1y == p1y + RACQUET_HEIGHT - 1) begin
                                    stage <= 5;
                                    
                                    sr1y <= p1y;
                                    sr2x <= (p2x + PLAYER_WIDTH);
                                    sr2y <= p2y;
                                end
                                else begin
                                    sr1y <= sr1y + 1;
                                end
                            end
                            else begin
                                sr1x <= sr1x + 1;
                            end

                            x <= sr1x;
                            y <= sr1y;
                        end
                        3'd5: begin
                            colour_sel <= 4;

                            if (sr2x == p2x + PLAYER_WIDTH + RACQUET_WIDTH - 1) begin
                                sr2x <= p2x + PLAYER_WIDTH;

                                if (sr2y == p2y + RACQUET_HEIGHT - 1) begin
                                    stage <= 0;
                                    
                                    sr2y <= p2y;
                                end
                                else begin
                                    sr2y <= sr2y + 1;
                                end
                            end
                            else begin
                                sr2x <= sr2x + 1;
                            end

                            x <= sr2x;
                            y <= sr2y;
                        end
                    endcase
                end
                Z: begin
                    x <= 0;
                    y <= 0;
                    // Reset other X and Y values as well
                    scx <= 0;
                    scy <= 0;
                end
                default: begin
                    x <= 0;
                    y <= 0;
                    scx <= 0;
                    scy <= 0;
                end
            endcase
        end
    end

    // Add more variables for redraw state (p1y_l instead of p1y)
    wire [5:0] s1y = sp1y - p1y;
    wire [4:0] s1x = sp1x - p1x;
    wire [5:0] s2y = sp2y - p2y;
    wire [4:0] s2x = sp2x - p2x;
    wire [2:0] s3y = sby - by;
    wire [2:0] s3x = sbx - bx;
    wire [5:0] s4y = scy - cy;
    wire [6:0] s4x = scx - cx;
    wire [6:0] s5y = sbuildings_y - 90;    // Buildings start at y=90
    wire [8:0] s5x = sbuildings_x;         // Buildings start at x=0
    // Redraw ROM address follows whichever sprite counter is active (was undeclared)
    localparam REDRAW_X = 20;
    localparam REDRAW_Y = 0;
    reg [8:0] sredraw_x;
    reg [7:0] sredraw_y;
    always @(*) begin
        case (stage)
            3'd1:    begin sredraw_x = sp1x; sredraw_y = sp1y; end
            3'd2:    begin sredraw_x = sp2x; sredraw_y = sp2y; end
            3'd3:    begin sredraw_x = sbx;  sredraw_y = sby;  end
            3'd4:    begin sredraw_x = sr1x; sredraw_y = sr1y; end
            default: begin sredraw_x = sr2x; sredraw_y = sr2y; end
        endcase
    end
    wire [8:0] redraw_x = REDRAW_X;
    wire [7:0] redraw_y = REDRAW_Y;
    wire [7:0] s6y = sredraw_y - redraw_y;
    wire [8:0] s6x = sredraw_x - redraw_x;
    wire [5:0] s7y = sr1y - p1y;
    wire [2:0] s7x = sr1x - (p1x + PLAYER_WIDTH);
    wire [5:0] s8y = sr2y - p2y;
    wire [2:0] s8x = sr2x - (p2x + PLAYER_WIDTH);
    
    rom P1 ({s1y, s1x}, CLOCK_50, p1c);
    defparam P1.Mn = 11;
    defparam P1.INIT_FILE = "./MIF/p1.mif";

    rom P2 ({s2y, s2x}, CLOCK_50, p2c);
    defparam P2.Mn = 11;
    defparam P2.INIT_FILE = "./MIF/p2_new.mif";

    rom BALL ({s3y, s3x}, CLOCK_50, bc);
    defparam BALL.Mn = 8;
    defparam BALL.INIT_FILE = "./MIF/BALL.mif";

    rom CLOUD ({s4y, s4x}, CLOCK_50, cc);
    defparam CLOUD.Mn = 13;
    defparam CLOUD.INIT_FILE = "./MIF/LARGE_CLOUD.mif";

    rom ROM_BUILDINGS ({s5y, s5x}, CLOCK_50, buildings_c);
    defparam ROM_BUILDINGS.Mn = 16;
    defparam ROM_BUILDINGS.INIT_FILE = "./MIF/BUILDINGS.mif";

    rom ROM_REDRAW ({s6y, s6x}, CLOCK_50, redraw_c);
    defparam ROM_REDRAW.Mn = 17;
    defparam ROM_REDRAW.INIT_FILE = "./MIF/REDRAW.mif";

    rom RACQUET1 ({s7y, s7x}, CLOCK_50, r1c);
    defparam RACQUET1.Mn = 9;
    defparam RACQUET1.INIT_FILE = "./MIF/RACQUET1.mif";

    rom RACQUET2 ({s8y, s8x}, CLOCK_50, r2c);
    defparam RACQUET2.Mn = 9;
    defparam RACQUET2.INIT_FILE = "./MIF/RACQUET2.mif";

    reg inBUILDINGS, inSPRITES, inCLOUD;
    always @(posedge CLOCK_50) begin
        inBUILDINGS <= (y_Q == BUILDINGS);
        inSPRITES <= (y_Q == SPRITES1 || y_Q == SPRITES2 || y_Q == REDRAW);
        inCLOUD <= (y_Q == SKY && stage == 2);   // round 3: registered cloud flag
    end

    vga_adapter VGA (
        .resetn(Resetn), .clock(CLOCK_50),
        .color((inCLOUD) ? cc : ((inBUILDINGS) ? buildings_c : ((inSPRITES && colour_sel == 0) ? p1c : 
               ((inSPRITES && colour_sel == 1) ? p2c : ((inSPRITES && colour_sel == 2) ? bc : ((inSPRITES && colour_sel == 3) ? r1c :
               ((inSPRITES && colour_sel == 4) ? r2c : (colour)))))))),
        .x(x), .y(y),
        .write((y_Q == SKY && stage == 1) || (inCLOUD && cc != 9'h1C7) || y_Q == GROUND ||   // round 3: skip transparent cloud pixels
               (inBUILDINGS && buildings_c != 9'h1C7) ||
              (inSPRITES && colour_sel == 0 && p1c != 9'h1C7) || (inSPRITES && colour_sel == 1 && p2c != 9'h1C7) ||
              (inSPRITES && colour_sel == 2 && bc != 9'h1C7) || (inSPRITES && colour_sel == 3 && r1c != 9'h1C7) ||
              (inSPRITES && colour_sel == 4 && r2c != 9'h1C7)),
        .VGA_R(VGA_R), .VGA_G(VGA_G), .VGA_B(VGA_B),
        .VGA_HS(VGA_HS), .VGA_VS(VGA_VS),
        .VGA_BLANK_N(VGA_BLANK_N), .VGA_SYNC_N(VGA_SYNC_N), .VGA_CLK(VGA_CLK));
endmodule

module rom (address, clock, q);
    parameter n = 9;    // Memory width (color bits)
    parameter Mn = 8;   // Address bits: {sy[3:0], sx[3:0]} -> 256 words
    parameter INIT_FILE;

    input  wire [Mn-1:0] address;
    input  wire clock;
    output wire [n-1:0]  q;

    altsyncram altsyncram_component (
                .address_a (address),
                .clock0 (clock),
                .q_a (q),
                .aclr0 (1'b0),
                .aclr1 (1'b0),
                .address_b (1'b1),
                .addressstall_a (1'b0),
                .addressstall_b (1'b0),
                .byteena_a (1'b1),
                .byteena_b (1'b1),
                .clock1 (1'b1),
                .clocken0 (1'b1),
                .clocken1 (1'b1),
                .clocken2 (1'b1),
                .clocken3 (1'b1),
                .data_a ({n{1'b1}}),
                .data_b (1'b1),
                .eccstatus (),
                .q_b (),
                .rden_a (1'b1),
                .rden_b (1'b1),
                .wren_a (1'b0),
                .wren_b (1'b0));
    defparam
        altsyncram_component.address_aclr_a = "NONE",
        altsyncram_component.clock_enable_input_a = "BYPASS",
        altsyncram_component.clock_enable_output_a = "BYPASS",
        altsyncram_component.init_file = INIT_FILE,
        altsyncram_component.intended_device_family = "Cyclone V",
        altsyncram_component.lpm_hint = "ENABLE_RUNTIME_MOD=NO",
        altsyncram_component.lpm_type = "altsyncram",
        altsyncram_component.numwords_a = 1 << Mn,
        altsyncram_component.operation_mode = "ROM",
        altsyncram_component.outdata_aclr_a = "NONE",
        altsyncram_component.outdata_reg_a = "UNREGISTERED",
        altsyncram_component.widthad_a = Mn,
        altsyncram_component.width_a = n,
        altsyncram_component.width_byteena_a = 1;
endmodule