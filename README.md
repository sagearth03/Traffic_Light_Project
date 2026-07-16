# FPGA-Based Traffic Light Controller with Emergency Priority 🚦

## Overview
This project implements a finite state machine (FSM) based Traffic Light Controller using Verilog. It features a real-time clock divider and a priority-based emergency override system designed for implementation on FPGA boards (e.g., Xilinx Spartan series). 

Whenever an emergency vehicle (like an ambulance) is detected on a specific route, the system safely interrupts the normal traffic sequence to immediately grant a green light to the emergency vehicle, resuming normal operation once the vehicle has passed.

## Features
* **FSM-Based Architecture:** Robust state transitions for standard North-South and East-West traffic control.
* **Emergency Override:** High-priority inputs (`emg_ns`, `emg_ew`) to force immediate green lights for emergency routes.
* **Hardware-Ready:** Includes a clock divider to convert a high-frequency board clock (e.g., 50 MHz) to a practical 1 Hz timer for real-time traffic light durations.
* **Fully Tested:** Includes a simulation testbench to verify all standard cycles and emergency interruptions.

## Repository Structure
* `/src` - Contains the main RTL Verilog design (`traffic_light_top.v`).
* `/sim` - Contains the simulation testbench (`tb_traffic_light.v`).
* `/constraints` - Contains the Xilinx Constraints File (`.xdc`) for physical FPGA pin mapping.

## State Machine Sequence
1. **S_NS_GREEN:** North-South Green (10s) | East-West Red
2. **S_NS_YELLOW:** North-South Yellow (3s) | East-West Red
3. **S_EW_GREEN:** North-South Red | East-West Green (10s)
4. **S_EW_YELLOW:** North-South Red | East-West Yellow (3s)
* **S_EMG_NS / S_EMG_EW:** Immediate switch to Green for the respective route when triggered.

## Tools & Technologies Used
* **Hardware Description Language:** Verilog (RTL)
* **Simulation/Synthesis:** Xilinx Vivado / ModelSim
* **Target Hardware:** Xilinx Spartan FPGA

## How to Run Simulation
1. Create a new project in Vivado/ModelSim.
2. Add `traffic_light_top.v` as a design source.
3. Add `tb_traffic_light.v` as a simulation source.
4. *Note for Simulation:* Temporarily modify the `clk_divider` max value in the RTL from `24_999_999` to a small number like `2` to avoid long simulation times.
5. Run Behavioral Simulation and observe the waveform/console output.

## Future Scope
* Integration of IR sensors for dynamic density-based traffic control.
* Pedestrian crossing button implementation.