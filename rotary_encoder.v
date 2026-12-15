
`timescale 1ns / 1ps

module rotary_encoder(
    input clk,
    input reset,
    input enable,
    input rotary_clk,
    input rotary_dt,
    input rotary_sw,

    output reg [13:0] set_seconds = 0,
    output reg select_sec = 0,
    output reg step_pulse = 0,
    output reg click_pulse = 0
);

    reg [1:0] a_sync = 2'b11;
    reg [1:0] b_sync = 2'b11;
    reg [1:0] k_sync = 2'b11;

    reg a_stable = 1'b1;
    reg k_stable = 1'b1;

    reg [15:0] a_cnt = 0;
    reg [19:0] k_cnt = 0;

    wire [5:0] sec_part = set_seconds % 60;

    always @(posedge clk) begin
        a_sync <= {a_sync[0], rotary_clk};
        b_sync <= {b_sync[0], rotary_dt};
        k_sync <= {k_sync[0], rotary_sw};

        step_pulse <= 0;
        click_pulse <= 0;

        if (reset) begin
            set_seconds <= 0;
            select_sec <= 0;
            a_stable <= 1;
            k_stable <= 1;
            a_cnt <= 0;
            k_cnt <= 0;
        end
        else begin

            // Encoder rotation debounce: 100us
            if (a_sync[1] == a_stable)
                a_cnt <= 0;

            else if (a_cnt == 9_999) begin
                a_cnt <= 0;
                a_stable <= a_sync[1];

                if (a_stable && !a_sync[1] && enable) begin

                    if (b_sync[1]) begin
                        // Clockwise
                        if (select_sec) begin
                            if (sec_part < 59) begin
                                set_seconds <= set_seconds + 1;
                                step_pulse <= 1;
                            end
                        end
                        else if (set_seconds < 5940) begin
                            set_seconds <= set_seconds + 60;
                            step_pulse <= 1;
                        end
                    end
                    else begin
                        // Counterclockwise
                        if (select_sec) begin
                            if (sec_part > 0) begin
                                set_seconds <= set_seconds - 1;
                                step_pulse <= 1;
                            end
                        end
                        else if (set_seconds >= 60) begin
                            set_seconds <= set_seconds - 60;
                            step_pulse <= 1;
                        end
                    end
                end
            end
            else
                a_cnt <= a_cnt + 1;

            // KEY debounce: 10ms
            if (k_sync[1] == k_stable)
                k_cnt <= 0;

            else if (k_cnt == 999_999) begin
                k_cnt <= 0;
                k_stable <= k_sync[1];

                if (k_stable && !k_sync[1] && enable) begin
                    select_sec <= ~select_sec;
                    click_pulse <= 1;
                end
            end
            else
                k_cnt <= k_cnt + 1;
        end
    end

endmodule
