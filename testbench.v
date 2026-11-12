// Define top-level testbench
// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// Top level has no inputs or outputs
// It only needs to instantiate CPU, Drive the inputs to CPU (clock, reset)
// and monitor the outputs. This is what all testbenches do

`include "constants.h"    // Header file with opcodes

`timescale 1ns/1ps
`define CLOCK_PERIOD 10


/******** This is the testbench module *******/
module cpu_tb();

    integer i;

    reg clock;
    reg reset;

    localparam N = 32;

    // ------------------------------------------------------------
    // Instantiate CPU
    // ------------------------------------------------------------
    CPU cpu0 (
        .clock (clock),
        .reset (reset)
    );


    // ------------------------------------------------------------
    // Clock generation
    // ------------------------------------------------------------
    initial begin
        clock = 1'b0;
        forever #(`CLOCK_PERIOD / 2) clock = ~clock;
    end


    // ------------------------------------------------------------
    // Load instruction memory
    // ------------------------------------------------------------
    initial begin
        $readmemh("program.hex", cpu0.cpu_IMem.data);
    end


    // ------------------------------------------------------------
    // Waveform dump
    // ------------------------------------------------------------
    initial begin
        $dumpfile("tb_dumpfile.vcd");
        $dumpvars(0, cpu_tb);

      for (i = 0; i < 32; i = i + 1) begin
          $dumpvars(1, cpu0.cpu_regs.data[i]);
          $dumpvars(1, cpu0.cpu_IMem.data[i]);
          $dumpvars(1, cpu0.cpu_DMem.data[i]);
      end
    end


    // ------------------------------------------------------------
    // Optional register initialization: x_i = i
    //
    // This should be done AFTER reset is released, because reset may clear
    // the register file.
    // ------------------------------------------------------------
    task init_registers;
    begin
        for (i = 0; i < 32; i = i + 1) begin
            cpu0.cpu_regs.data[i] = i;
        end

        // RISC-V x0 must always be zero.
        cpu0.cpu_regs.data[0] = 32'b0;
    end
    endtask


    // ------------------------------------------------------------
    // Simulation control
    // ------------------------------------------------------------
    initial begin
        // Start with reset inactive-high, then assert active-low reset.
        reset = 1'b1;
        #1;
        reset = 1'b0;

        // Keep reset active for a few cycles.
        repeat (4) @(posedge clock);

        // Release reset.
        #1
        reset = 1'b1;


       // wait a tiny amount of simulation time
       // so reset effects have finished
        #1;

       // initialize registers 
        init_registers();

        // Run program.
        repeat (200) @(posedge clock);

        // Print useful final state.
        $display("\nFinal register state:");
        for (i = 0; i < 32; i = i + 1) begin
            $display("x%0d = %0d   0x%08h", i, cpu0.cpu_regs.data[i], cpu0.cpu_regs.data[i]);
        end

        $display("\nSimulation finished.");
        $finish;
    end

endmodule