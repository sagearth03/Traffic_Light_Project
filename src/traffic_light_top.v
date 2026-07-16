`timescale 1ns / 1ps

module traffic_light_top(
    input clk,          // High-frequency board clock (e.g., 50MHz)
    input rst,          // Active-high reset
    input emg_ns,       // Emergency vehicle on North-South route
    input emg_ew,       // Emergency vehicle on East-West route
    output reg ns_r, ns_y, ns_g, // North-South lights
    output reg ew_r, ew_y, ew_g  // East-West lights
);

    // FSM State Encoding
    parameter S_NS_GREEN  = 3'b000;
    parameter S_NS_YELLOW = 3'b001;
    parameter S_EW_GREEN  = 3'b010;
    parameter S_EW_YELLOW = 3'b011;
    parameter S_EMG_NS    = 3'b100;
    parameter S_EMG_EW    = 3'b101;

    // Timing Constants (in seconds)
    parameter GREEN_TIME  = 4'd10;
    parameter YELLOW_TIME = 4'd3;

    reg [2:0] current_state, next_state;
    reg [3:0] timer;
    reg clk_1hz;
    reg [25:0] clk_divider; // Assuming 50MHz clock: 50,000,000 / 2 = 25,000,000

    // Clock Divider Logic: Generates a 1Hz clock tick for the timer
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            clk_divider <= 0;
            clk_1hz <= 0;
        end else begin
            if (clk_divider >= 26'd24_999_999) begin
                clk_divider <= 0;
                clk_1hz <= ~clk_1hz;
            end else begin
                clk_divider <= clk_divider + 1;
            end
        end
    end

    // Timer Logic
    always @(posedge clk_1hz or posedge rst) begin
        if (rst) begin
            timer <= 0;
        end else if (current_state != next_state) begin
            timer <= 0; // Reset timer on state change
        end else begin
            timer <= timer + 1;
        end
    end

    // FSM: State Register
    always @(posedge clk_1hz or posedge rst) begin
        if (rst)
            current_state <= S_NS_GREEN;
        else
            current_state <= next_state;
    end

    // FSM: Next State Logic & Priority Override
    always @(*) begin
        // Default assignment
        next_state = current_state;

        // Emergency Overrides (Highest Priority)
        if (emg_ns) begin
            next_state = S_EMG_NS;
        end else if (emg_ew) begin
            next_state = S_EMG_EW;
        end else begin
            // Standard Traffic Light Sequence
            case (current_state)
                S_NS_GREEN:  if (timer >= GREEN_TIME)  next_state = S_NS_YELLOW;
                S_NS_YELLOW: if (timer >= YELLOW_TIME) next_state = S_EW_GREEN;
                S_EW_GREEN:  if (timer >= GREEN_TIME)  next_state = S_EW_YELLOW;
                S_EW_YELLOW: if (timer >= YELLOW_TIME) next_state = S_NS_GREEN;
                
                // If emergency clears, revert to normal operation
                S_EMG_NS: next_state = S_NS_GREEN; 
                S_EMG_EW: next_state = S_EW_GREEN;
                default: next_state = S_NS_GREEN;
            endcase
        end
    end

    // FSM: Output Logic
    always @(*) begin
        // Default all to red
        ns_r = 1'b1; ns_y = 1'b0; ns_g = 1'b0;
        ew_r = 1'b1; ew_y = 1'b0; ew_g = 1'b0;

        case (current_state)
            S_NS_GREEN: begin
                ns_r = 1'b0; ns_g = 1'b1;
                ew_r = 1'b1;
            end
            S_NS_YELLOW: begin
                ns_r = 1'b0; ns_y = 1'b1;
                ew_r = 1'b1;
            end
            S_EW_GREEN: begin
                ns_r = 1'b1;
                ew_r = 1'b0; ew_g = 1'b1;
            end
            S_EW_YELLOW: begin
                ns_r = 1'b1;
                ew_r = 1'b0; ew_y = 1'b1;
            end
            S_EMG_NS: begin // Override: Force NS to Green safely
                ns_r = 1'b0; ns_g = 1'b1;
                ew_r = 1'b1;
            end
            S_EMG_EW: begin // Override: Force EW to Green safely
                ns_r = 1'b1;
                ew_r = 1'b0; ew_g = 1'b1;
            end
        endcase
    end
endmodule