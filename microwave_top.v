
`timescale 1ns / 1ps

module microwave_top(
    input clk,
    input btnC, btnU, btnD, btnL, btnR,
    input [15:0] sw,
    input rotary_clk, rotary_dt, rotary_sw,

    output [6:0] seg,
    output dp,
    output [3:0] an,
    output buzzer,
    output servo_pwm_out,
    output motor_pwm_out,
    output [3:0] led
);

    // BTNR : RESET
    // BTNL : START / RESUME
    // BTND : PAUSE
    // BTNC : DOOR OPEN / CLOSE

    wire reset = btnR;

    wire start_p;
    wire pause_p;
    wire door_p;

    button_debounce b_start(
        clk, btnL, start_p
    );

    button_debounce b_pause(
        clk, btnD, pause_p
    );

    button_debounce b_door(
        clk, btnC, door_p
    );

    // =====================================
    // Rotary Encoder
    // =====================================

    wire [13:0] set_seconds;
    wire select_sec;
    wire enc_step;
    wire enc_click;

    wire [2:0] state;
    wire allow_edit = (state == 3'd0);

    rotary_encoder encoder0(
        clk,
        reset,
        allow_edit,
        rotary_clk,
        rotary_dt,
        rotary_sw,
        set_seconds,
        select_sec,
        enc_step,
        enc_click
    );

    // =====================================
    // Microwave FSM
    // =====================================

    wire door_open;
    wire load_timer;
    wire run_timer;
    wire done_p;
    wire door_event;
    wire complete_visible;

    wire [13:0] seconds_left;

    microwave_fsm fsm(
        clk,
        reset,
        start_p,
        pause_p,
        door_p,
        (seconds_left == 0),
        (set_seconds != 0),
        state,
        door_open,
        load_timer,
        run_timer,
        done_p,
        door_event,
        complete_visible
    );

    // =====================================
    // Countdown Timer
    // =====================================

    microwave_timer timer0(
        clk,
        reset,
        load_timer,
        run_timer,
        set_seconds,
        seconds_left
    );

    // =====================================
    // FND : MM:SS
    // No animation during cooking
    // =====================================

    wire [6:0] mins = seconds_left / 60;
    wire [5:0] secs = seconds_left % 60;

    wire [3:0] d3 = mins / 10;
    wire [3:0] d2 = mins % 10;
    wire [3:0] d1 = secs / 10;
    wire [3:0] d0 = secs % 10;

    wire is_done = (state == 3'd3);

    wire [3:0] f3 = is_done ? 4'd0 : d3;
    wire [3:0] f2 = is_done ? 4'd0 : d2;
    wire [3:0] f1 = is_done ? 4'd0 : d1;
    wire [3:0] f0 = is_done ? 4'd0 : d0;

    wire fnd_blank =
        is_done && !complete_visible;

    fnd_controller fnd(
        clk,
        f3, f2, f1, f0,
        fnd_blank,
        !is_done,
        seg, dp, an
    );

    // =====================================
    // Servo Motor : Door Control
    // =====================================

    servo_pwm servo0(
        clk,
        door_open,
        servo_pwm_out
    );

    // =====================================
    // DC Motor
    // =====================================

    motor_pwm motor0(
        clk,
        run_timer,
        sw[1:0],
        motor_pwm_out
    );

    // =====================================
    // Buzzer
    // =====================================

    wire button_sound =
        start_p |
        pause_p |
        enc_step |
        enc_click;

    buzzer_controller buzz0(
        clk,
        reset,
        button_sound,
        door_event,
        done_p,
        buzzer
    );

    // =====================================
    // LED Status
    // =====================================

    // LED0 : Second setting mode
    // LED1 : Cooking
    // LED2 : Door open
    // LED3 : Paused

    assign led[0] = select_sec;
    assign led[1] = (state == 3'd1);
    assign led[2] = door_open;
    assign led[3] = (state == 3'd2);

endmodule
