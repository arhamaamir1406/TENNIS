module ps2_keys (
    input        CLOCK_50,
    input        reset,
    input        PS2_CLK,
    input        PS2_DAT,
    output       w_click,
    output       up_click
);

    wire [7:0] data;
    wire data_en; 
    reg extended;
    reg released;
    reg w_down;
    reg up_down;
    reg w_prev;
    reg up_prev;

    assign w_click  = w_down  & ~w_prev;
    assign up_click = up_down & ~up_prev;

    always @(posedge CLOCK_50) begin
        if (reset) begin
            extended     <= 1'b0;
            released     <= 1'b0;
            w_down  <= 1'b0;
            up_down <= 1'b0;
        end else if (data_en) begin
            if (data == 8'hE0)
                extended <= 1'b1;
            else if (data == 8'hF0)
                released <= 1'b1;
            else begin
                if (!extended && data == 8'h1D) begin
                    w_down  <= ~released;
                end
                if (extended && data == 8'h75) begin
                    up_down <= ~released;
                end
                extended <= 1'b0;
                released <= 1'b0;
            end
        end
    end

    always @(posedge CLOCK_50) begin
        if (reset) begin
            w_prev  <= 1'b0;
            up_prev <= 1'b0;
        end else begin
            w_prev  <= w_down;
            up_prev <= up_down;
        end
    end

    PS2_Controller ps2 (
        .CLOCK_50                     (CLOCK_50),
        .reset                        (reset),
        .the_command                  (8'h00),
        .send_command                 (1'b0),
        .PS2_CLK                      (PS2_CLK),
        .PS2_DAT                      (PS2_DAT),
        .command_was_sent             (),
        .error_communication_timed_out(),
        .received_data                (data),
        .received_data_en             (data_en)
    );
endmodule
