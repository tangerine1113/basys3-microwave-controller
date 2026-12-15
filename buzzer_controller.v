
`timescale 1ns / 1ps

module buzzer_controller(
    input clk,
    input reset,
    input button_p,
    input door_p,
    input done_p,
    output reg buzzer = 0
);

    // 100MHz clock
    // mode 0 : idle
    // mode 1 : button beep
    // mode 2 : door sound
    // mode 3 : completion melody

    reg [1:0] mode = 0;
    reg [2:0] note = 0;

    reg [24:0] duration = 0;
    reg [16:0] tone_count = 0;
    reg [16:0] half_period = 50_000;

    always @(posedge clk) begin

        if (reset) begin
            mode <= 0;
            note <= 0;
            duration <= 0;
            tone_count <= 0;
            half_period <= 50_000;
            buzzer <= 0;
        end
        else begin

            // -------------------------
            // Completion Melody
            // -------------------------
            if (done_p) begin
                mode <= 3;
                note <= 0;

                duration <= 15_999_999;
                half_period <= 95_602;

                tone_count <= 0;
                buzzer <= 0;
            end

            // -------------------------
            // Door sound
            // -------------------------
            else if (door_p && mode != 3) begin
                mode <= 2;
                note <= 0;

                duration <= 11_999_999;
                half_period <= 50_000;

                tone_count <= 0;
                buzzer <= 0;
            end

            // -------------------------
            // Encoder / Button BEEP
            // -------------------------
            else if (button_p && mode != 3
                     && mode != 2) begin

                mode <= 1;
                note <= 0;

                duration <= 7_999_999;
                half_period <= 50_000;

                tone_count <= 0;
                buzzer <= 0;
            end

            // -------------------------
            // Generate square wave
            // -------------------------
            else if (mode != 0) begin

                if (duration == 0) begin
                    tone_count <= 0;
                    buzzer <= 0;

                    if (mode == 3 && note < 3) begin
                        note <= note + 1;
                        duration <= 15_999_999;

                        case (note)
                            0: half_period <= 75_873;
                            1: half_period <= 63_776;
                            2: half_period <= 47_755;
                            default:
                                half_period <= 95_602;
                        endcase
                    end

                    else if (mode == 2 && note == 0) begin
                        note <= 1;
                        duration <= 11_999_999;
                        half_period <= 38_168;
                    end

                    else begin
                        mode <= 0;
                    end
                end
                else begin
                    duration <= duration - 1;

                    if (tone_count >= half_period - 1) begin
                        tone_count <= 0;
                        buzzer <= ~buzzer;
                    end
                    else begin
                        tone_count <= tone_count + 1;
                    end
                end
            end
            else begin
                buzzer <= 0;
                tone_count <= 0;
            end
        end
    end
endmodule
