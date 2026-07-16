`timescale 1ns / 1ps

module tb_traffic_light;

    // Inputs
    reg clk;
    reg rst;
    reg emg_ns;
    reg emg_ew;

    // Outputs
    wire ns_r, ns_y, ns_g;
    wire ew_r, ew_y, ew_g;

    // Instantiate the Unit Under Test (UUT)
    traffic_light_top uut (
        .clk(clk), 
        .rst(rst), 
        .emg_ns(emg_ns), 
        .emg_ew(emg_ew), 
        .ns_r(ns_r), .ns_y(ns_y), .ns_g(ns_g), 
        .ew_r(ew_r), .ew_y(ew_y), .ew_g(ew_g)
    );

    // Clock Generation
    always #10 clk = ~clk; // 50 MHz clock

    initial begin
        // Initialize Inputs
        clk = 0;
        rst = 1;
        emg_ns = 0;
        emg_ew = 0;

        // Wait 100 ns for global reset to finish
        #100;
        rst = 0;

        // Observe normal operation for some time
        #500;
        
        // --- TRIGGER EMERGENCY ---
        // Ambulance arrives at East-West route
        $display("Time %0t: Emergency Vehicle on East-West detected!", $time);
        emg_ew = 1;
        #100;
        
        // Ambulance passes, clear emergency
        $display("Time %0t: East-West Emergency Cleared.", $time);
        emg_ew = 0;
        
        #300;
        
        // Ambulance arrives at North-South route
        $display("Time %0t: Emergency Vehicle on North-South detected!", $time);
        emg_ns = 1;
        #100;
        emg_ns = 0;
        
        // Let it run to verify it returns to normal cycle
        #500;
        
        $stop; // End simulation
    end
    
    // Monitor outputs in the console
    initial begin
        $monitor("Time=%0t | rst=%b | EMG(NS/EW)=%b%b | NS_Lights(R Y G)=%b %b %b | EW_Lights(R Y G)=%b %b %b", 
                 $time, rst, emg_ns, emg_ew, ns_r, ns_y, ns_g, ew_r, ew_y, ew_g);
    end

endmodule