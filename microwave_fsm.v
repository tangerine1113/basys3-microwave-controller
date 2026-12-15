
`timescale 1ns / 1ps

module microwave_fsm(
    input clk,
    input reset,
    input start_p,
    input pause_p,
    input door_p,
    input time_zero,
    input time_valid,

    output reg [2:0] state,
    output reg door_open,
    output wire load_timer,
    output wire run_timer,
    output reg done_p,
    output reg door_event,
    output reg complete_visible
);

    // =====================================
    // FSM STATES
    // =====================================

    localparam READY  = 3'd0;
    localparam COOK   = 3'd1;
    localparam PAUSED = 3'd2;
    localparam DONE   = 3'd3;

    // =====================================
    // FND BLINK TIMER
    // 100MHz -> 0.5 second
    // =====================================

    reg [25:0] blink_cnt;
    reg [2:0] blink_count;

    // =====================================
    // TIMER CONTROL
    // =====================================

    assign load_timer = (state == READY);
    assign run_timer  = (state == COOK);

    // =====================================
    // FSM
    // =====================================

    always @(posedge clk) begin

        if (reset) begin
            state <= READY;
            door_open <= 1'b0;
            done_p <= 1'b0;
            door_event <= 1'b0;
            complete_visible <= 1'b1;

            blink_cnt <= 0;
            blink_count <= 0;
        end

        else begin

            done_p <= 1'b0;
            door_event <= 1'b0;

            case (state)

                // =========================
                // READY
                // =========================
                READY: begin

                    complete_visible <= 1'b1;
                    blink_cnt <= 0;
                    blink_count <= 0;

                    // BTNC : Door toggle
                    if (door_p) begin
                        door_open <= ~door_open;
                        door_event <= 1'b1;
                    end

                    // BTNL : Start cooking
                    else if (start_p &&
                             !door_open &&
                             time_valid) begin

                        state <= COOK;
                    end
                end

                // =========================
                // COOKING
                // =========================
                COOK: begin

                    // Cooking complete
                    if (time_zero) begin

                        state <= DONE;

                        // Stop motor via run_timer
                        // Open door automatically
                        door_open <= 1'b1;

                        // Completion melody pulse
                        done_p <= 1'b1;

                        // Start FND blinking
                        complete_visible <= 1'b1;
                        blink_cnt <= 0;
                        blink_count <= 0;
                    end

                    // BTNC : Open door + pause
                    else if (door_p) begin

                        door_open <= 1'b1;
                        door_event <= 1'b1;
                        state <= PAUSED;
                    end

                    // BTND : Pause
                    else if (pause_p) begin

                        state <= PAUSED;
                    end
                end

                // =========================
                // PAUSED
                // =========================
                PAUSED: begin

                    // BTNC : Door toggle
                    if (door_p) begin

                        door_open <= ~door_open;
                        door_event <= 1'b1;
                    end

                    // BTNL : Resume cooking
                    else if (start_p &&
                             !door_open &&
                             !time_zero) begin

                        state <= COOK;
                    end
                end

                // =========================
                // DONE
                // =========================
                DONE: begin

                    // Blink every 0.5 second
                    if (blink_cnt == 49_999_999) begin

                        blink_cnt <= 0;

                        if (blink_count == 5) begin

                            // 3 blink cycles finished
                            state <= READY;

                            blink_count <= 0;
                            complete_visible <= 1'b1;
                        end

                        else begin

                            blink_count <= blink_count + 1;
                            complete_visible <=
                                ~complete_visible;
                        end
                    end

                    else begin
                        blink_cnt <= blink_cnt + 1;
                    end
                end

                // =========================
                // DEFAULT
                // =========================
                default: begin

                    state <= READY;
                    door_open <= 1'b0;
                    complete_visible <= 1'b1;

                    blink_cnt <= 0;
                    blink_count <= 0;
                end

            endcase
        end
    end

endmodule
