`timescale 1ns/1ps

module traffic_light_top_tb;

    //========================================================
    // DUT INPUTS
    //========================================================
    reg clk;
    reg rst;
    reg emg_ns;
    reg emg_ew;

    //========================================================
    // DUT OUTPUTS
    //========================================================
    wire ns_r, ns_y, ns_g;
    wire ew_r, ew_y, ew_g;

    // Simulation-only 1 Hz equivalent clock.
    // We use this to exercise the FSM quickly instead of
    // simulating 25,000,000 board-clock cycles per toggle.
    reg sim_clk_1hz;

    //========================================================
    // DUT
    //========================================================
    traffic_light_top dut (
        .clk    (clk),
        .rst    (rst),
        .emg_ns (emg_ns),
        .emg_ew (emg_ew),
        .ns_r   (ns_r),
        .ns_y   (ns_y),
        .ns_g   (ns_g),
        .ew_r   (ew_r),
        .ew_y   (ew_y),
        .ew_g   (ew_g)
    );

    //========================================================
    // 50 MHz-equivalent board clock for the DUT divider
    // Period = 20 ns
    //========================================================
    always #10 clk = ~clk;

    //========================================================
    // Fast simulation clock used instead of the real 1 Hz
    // divided clock. Period = 20 ns.
    //========================================================
    always #10 sim_clk_1hz = ~sim_clk_1hz;

    //========================================================
    // Force the DUT FSM/timer clock to the fast simulation
    // clock. This keeps functional simulation short.
    //========================================================
    initial begin
        force dut.clk_1hz = sim_clk_1hz;
    end

    //========================================================
    // ERROR CHECKS
    //========================================================

    // Safety: both directions must never be green together.
    always @(posedge sim_clk_1hz) begin
        if (ns_g && ew_g) begin
            $display("FAIL @ %0t ns: BOTH NS AND EW ARE GREEN!", $time);
            $fatal;
        end

        // No direction should have two colors on simultaneously.
        if ((ns_r + ns_y + ns_g) != 1) begin
            $display("FAIL @ %0t ns: Invalid NS light combination!", $time);
            $fatal;
        end

        if ((ew_r + ew_y + ew_g) != 1) begin
            $display("FAIL @ %0t ns: Invalid EW light combination!", $time);
            $fatal;
        end
    end

    //========================================================
    // TASK: CHECK EXPECTED LIGHTS
    //========================================================
    task check_lights;
        input exp_ns_r, exp_ns_y, exp_ns_g;
        input exp_ew_r, exp_ew_y, exp_ew_g;
        input [8*40-1:0] test_name;
        begin
            #1;
            if ({ns_r,ns_y,ns_g,ew_r,ew_y,ew_g} !==
                {exp_ns_r,exp_ns_y,exp_ns_g,exp_ew_r,exp_ew_y,exp_ew_g}) begin

                $display("FAIL @ %0t ns: %s", $time, test_name);
                $display("  Expected NS={%b%b%b} EW={%b%b%b}",
                         exp_ns_r,exp_ns_y,exp_ns_g,
                         exp_ew_r,exp_ew_y,exp_ew_g);
                $display("  Actual   NS={%b%b%b} EW={%b%b%b}",
                         ns_r,ns_y,ns_g,
                         ew_r,ew_y,ew_g);
                $fatal;
            end
            else begin
                $display("PASS @ %0t ns: %s", $time, test_name);
            end
        end
    endtask

    //========================================================
    // TEST SEQUENCE
    //========================================================
    initial begin

        clk        = 0;
        sim_clk_1hz = 0;
        rst        = 1;
        emg_ns     = 0;
        emg_ew     = 0;

        $display("");
        $display("====================================================");
        $display(" TRAFFIC LIGHT CONTROLLER - SELF CHECKING TESTBENCH");
        $display("====================================================");

        // ---------------------------------------------------
        // TEST 1: RESET
        // ---------------------------------------------------
        #5;
        check_lights(
            1'b0,1'b0,1'b1,   // NS GREEN
            1'b1,1'b0,1'b0,   // EW RED
            "RESET -> NS GREEN / EW RED"
        );

        // Release reset
        #15;
        rst = 0;

        // ---------------------------------------------------
        // TEST 2: NORMAL NS GREEN
        // ---------------------------------------------------
        check_lights(
            1'b0,1'b0,1'b1,
            1'b1,1'b0,1'b0,
            "NORMAL -> NS GREEN"
        );

        // Give enough simulation ticks for NS_GREEN -> NS_YELLOW
        repeat (11) @(posedge sim_clk_1hz);

        check_lights(
            1'b0,1'b1,1'b0,
            1'b1,1'b0,1'b0,
            "NORMAL -> NS YELLOW"
        );

        // ---------------------------------------------------
        // TEST 3: NS YELLOW -> EW GREEN
        // ---------------------------------------------------
        repeat (4) @(posedge sim_clk_1hz);

        check_lights(
            1'b1,1'b0,1'b0,
            1'b0,1'b0,1'b1,
            "NORMAL -> EW GREEN"
        );

        // ---------------------------------------------------
        // TEST 4: EW GREEN -> EW YELLOW
        // ---------------------------------------------------
        repeat (11) @(posedge sim_clk_1hz);

        check_lights(
            1'b1,1'b0,1'b0,
            1'b0,1'b1,1'b0,
            "NORMAL -> EW YELLOW"
        );

        // ---------------------------------------------------
        // TEST 5: EW YELLOW -> NS GREEN
        // ---------------------------------------------------
        repeat (4) @(posedge sim_clk_1hz);

        check_lights(
            1'b0,1'b0,1'b1,
            1'b1,1'b0,1'b0,
            "NORMAL -> NS GREEN AGAIN"
        );

        // ---------------------------------------------------
        // TEST 6: NORTH-SOUTH EMERGENCY
        // ---------------------------------------------------
        emg_ns = 1;

        // Wait for FSM to sample emergency input
        @(posedge sim_clk_1hz);

        check_lights(
            1'b0,1'b0,1'b1,   // NS GREEN
            1'b1,1'b0,1'b0,   // EW RED
            "NS EMERGENCY -> NS GREEN / EW RED"
        );

        // Clear emergency
        emg_ns = 0;

        @(posedge sim_clk_1hz);

        check_lights(
            1'b0,1'b0,1'b1,
            1'b1,1'b0,1'b0,
            "NS EMERGENCY CLEARED -> NORMAL"
        );

        // ---------------------------------------------------
        // TEST 7: EAST-WEST EMERGENCY
        // ---------------------------------------------------
        emg_ew = 1;

        @(posedge sim_clk_1hz);

        check_lights(
            1'b1,1'b0,1'b0,   // NS RED
            1'b0,1'b0,1'b1,   // EW GREEN
            "EW EMERGENCY -> NS RED / EW GREEN"
        );

        // Clear emergency
        emg_ew = 0;

        @(posedge sim_clk_1hz);

        check_lights(
            1'b1,1'b0,1'b0,
            1'b0,1'b0,1'b1,
            "EW EMERGENCY CLEARED -> NORMAL"
        );

        // ---------------------------------------------------
        // TEST 8: BOTH EMERGENCIES
        // Current design gives NS priority because:
        // if (emg_ns) ... else if (emg_ew) ...
        // ---------------------------------------------------
        emg_ns = 1;
        emg_ew = 1;

        @(posedge sim_clk_1hz);

        check_lights(
            1'b0,1'b0,1'b1,   // NS GREEN
            1'b1,1'b0,1'b0,   // EW RED
            "BOTH EMERGENCIES -> NS PRIORITY"
        );

        // Clear both
        emg_ns = 0;
        emg_ew = 0;

        @(posedge sim_clk_1hz);

        check_lights(
            1'b0,1'b0,1'b1,
            1'b1,1'b0,1'b0,
            "BOTH EMERGENCIES CLEARED"
        );

        // ---------------------------------------------------
        // FINAL
        // ---------------------------------------------------
        $display("");
        $display("====================================================");
        $display(" ALL FUNCTIONAL TESTS PASSED SUCCESSFULLY!");
        $display("====================================================");
        $display("");

        $finish;
    end

endmodule
