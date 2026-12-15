
`timescale 1ns / 1ps

module tb_microwave_top;

    reg clk = 0;
    reg btnC = 0;
    reg btnU = 0;
    reg btnD = 0;
    reg btnL = 0;
    reg btnR = 0;

    reg [15:0] sw = 0;

    reg rotary_clk = 1;
    reg rotary_dt  = 1;
    reg rotary_sw  = 1;

    wire [6:0] seg;
    wire dp;
    wire [3:0] an;
    wire buzzer;
    wire servo_pwm_out;
    wire motor_pwm_out;
    wire [3:0] led;

    // ====================================
    // DUT
    // ====================================

    microwave_top dut(
        .clk(clk),
        .btnC(btnC),
        .btnU(btnU),
        .btnD(btnD),
        .btnL(btnL),
        .btnR(btnR),

        .sw(sw),

        .rotary_clk(rotary_clk),
        .rotary_dt(rotary_dt),
        .rotary_sw(rotary_sw),

        .seg(seg),
        .dp(dp),
        .an(an),

        .buzzer(buzzer),
        .servo_pwm_out(servo_pwm_out),
        .motor_pwm_out(motor_pwm_out),

        .led(led)
    );

    // 100MHz Clock
    always #5 clk = ~clk;

    // ====================================
    // Button press (10ms debounce)
    // ====================================

    task press_start;
    begin
        btnL = 1;
        #12_000_000;
        btnL = 0;
        #12_000_000;
    end
    endtask

    task press_pause;
    begin
        btnD = 1;
        #12_000_000;
        btnD = 0;
        #12_000_000;
    end
    endtask

    task press_door;
    begin
        btnC = 1;
        #12_000_000;
        btnC = 0;
        #12_000_000;
    end
    endtask

    // ====================================
    // Accelerate countdown by 1 second
    // Simulation only
    // ====================================

    task tick_one_second;
    begin
        @(negedge clk);
        force dut.timer0.divcnt = 99_999_999;
        @(posedge clk);
        #1;
        release dut.timer0.divcnt;
        #30;
    end
    endtask

    // ====================================
    // Accelerate FND blinking
    // ====================================

    task blink_tick;
    begin
        @(negedge clk);
        force dut.fsm.blink_cnt = 49_999_999;
        @(posedge clk);
        #1;
        release dut.fsm.blink_cnt;
        #30;
    end
    endtask

    // ====================================
    // Test Procedure
    // ====================================

    initial begin

        $display("===== MICROWAVE TEST START =====");

        // -----------------------------
        // TEST 1 : RESET
        // -----------------------------

        btnR = 1;
        #100;
        btnR = 0;
        #100;

        $display("[TEST1] RESET");
        $display("STATE = %d", dut.state);

        // -----------------------------
        // TEST 2 : ROTARY KEY
        // -----------------------------

        $display("[TEST2] ROTARY KEY");

        rotary_sw = 0;
        #12_000_000;
        rotary_sw = 1;
        #12_000_000;

        $display("SELECT_SEC = %b",
                 dut.select_sec);

        // -----------------------------
        // TEST 3 : TIME SETTING
        // Set 3 seconds for fast testing
        // -----------------------------

        $display("[TEST3] SET TIME");

        force dut.encoder0.set_seconds = 3;
        #100;
        release dut.encoder0.set_seconds;

        #100;

        $display("SET_SECONDS = %d",
                 dut.set_seconds);

        $display("SECONDS_LEFT = %d",
                 dut.seconds_left);

        // -----------------------------
        // TEST 4 : START
        // -----------------------------

        $display("[TEST4] START");

        press_start();

        $display("STATE = %d", dut.state);
        $display("RUN_TIMER = %b",
                 dut.run_timer);

        // -----------------------------
        // TEST 5 : COUNTDOWN
        // -----------------------------

        $display("[TEST5] COUNTDOWN");

        tick_one_second();

        $display("SECONDS_LEFT = %d",
                 dut.seconds_left);

        // -----------------------------
        // TEST 6 : PAUSE
        // -----------------------------

        $display("[TEST6] PAUSE");

        press_pause();

        $display("STATE = %d", dut.state);
        $display("RUN_TIMER = %b",
                 dut.run_timer);
        $display("LED3 = %b", led[3]);

        // Timer must remain stopped
        #1000;

        $display("PAUSED TIME = %d",
                 dut.seconds_left);

        // -----------------------------
        // TEST 7 : RESUME
        // -----------------------------

        $display("[TEST7] RESUME");

        press_start();

        $display("STATE = %d", dut.state);
        $display("RUN_TIMER = %b",
                 dut.run_timer);

        // -----------------------------
        // TEST 8 : COOKING COMPLETE
        // -----------------------------

        $display("[TEST8] COMPLETE");

        tick_one_second();
        tick_one_second();

        #100;

        $display("SECONDS_LEFT = %d",
                 dut.seconds_left);
        $display("STATE = %d", dut.state);
        $display("DOOR_OPEN = %b",
                 dut.door_open);
        $display("DONE_P = %b",
                 dut.done_p);

        // -----------------------------
        // TEST 9 : FND BLINK 3 TIMES
        // -----------------------------

        $display("[TEST9] FND BLINK");

        repeat(6) begin
            blink_tick();
            $display("VISIBLE = %b",
                     dut.complete_visible);
        end

        #100;

        $display("FINAL STATE = %d",
                 dut.state);

        // -----------------------------
        // TEST 10 : MANUAL DOOR
        // -----------------------------

        $display("[TEST10] MANUAL DOOR");

        press_door();

        $display("DOOR_OPEN = %b",
                 dut.door_open);

        // -----------------------------
        // FINISH
        // -----------------------------

        $display("===== MICROWAVE TEST END =====");

        #1000;
        $finish;

    end

endmodule
