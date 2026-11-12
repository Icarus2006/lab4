`include "constants.h"    // Header file with opcodes
`timescale 1ns/1ps

/*  The CPU for RISCV instruction of R-format only */
//  It contains bith the Datapath and the Control Unit 

module CPU #(parameter N = 32) (
      input wire clock, 
      input wire reset);

reg [31:0] PC;
 
  // ------------------------------------------------------------
  // Program Counter
  // ------------------------------------------------------------

      always @(negedge reset or posedge clock)begin
            if(reset == 1'b0) begin
            PC <= 32'h00000000;
            end
            else  
                  PC <= PC + PCIncr;
      end

  // ------------------------------------------------------------
  // Branching goes here
  // ------------------------------------------------------------
   wire        branch_taken; 
   wire [31:0] PCIncr;

  assign branch_taken = (BranchEQ & zero) | (BranchNEQ & !zero);
  
  assign PCIncr =  (branch_taken == 1'b1) ? immediate : 4;

   // ------------------------------------------------------------
   // Instruction fields
   // ------------------------------------------------------------
    wire [31:0] instr;

    wire [6:0] opcode;
    wire [4:0] rd;
    wire [2:0] funct3;
    wire [4:0] rs1;
    wire [4:0] rs2;
    wire [6:0] funct7;

    assign opcode = instr[6:0];
    assign rd     = instr[11:7];
    assign funct3 = instr[14:12];
    assign rs1    = instr[19:15];
    assign rs2    = instr[24:20];
    assign funct7 = instr[31:25];

    // ------------------------------------------------------------
    // Datapath wires
    // ------------------------------------------------------------
   wire [N-1:0] rdA;
    wire [N-1:0] rdB;
    wire [N-1:0] immediate;
    wire [N-1:0] ALUInA;
    wire [N-1:0] ALUInB;
    wire [N-1:0] ALUOut;
    wire [N-1:0] wRegData;

    wire [3:0] ALUControl;
    wire       RegWrite;
    wire       zero;

    wire [N-1:0] DMemIn;
    wire [N-1:0] DMemOut;

    wire MemRead;
    wire MemWrite;
    wire MemToReg;
    wire BranchEQ;
    wire BranchNEQ;
    wire ALUSrc;

    // ------------------------------------------------------------
    // Instruction Memory
    //
    // Assumption:
    // Memory is word-addressed internally, so we use PC[11:2]
    // to select one of 1024 32-bit words.
    // ------------------------------------------------------------
    Memory cpu_IMem ( 
      .clock(clock),
      .ren(1'b1),
      .wen(1'b0),
      .addr(PC),
      .din(32'd2026),
      .dout(instr)                             
    ); 

      

    // ------------------------------------------------------------
    // Register File
    //
    // Read:
    //   rdA = Register[rs1]
    //   rdB = Register[rs2]
    //
    // Write:
    //   Register[rd] = wRegData, if RegWrite = 1
    // ------------------------------------------------------------
    RegFile #(.N(N)) cpu_regs ( 
      .rdA(rdA),
      .rdB(rdB), 
      .wen(RegWrite), 
      .wd(wRegData), 
      .wa(rd), 
      .clock(clock), 
      .reset(reset), 
      .raA(rs1), 
      .raB(rs2)

    );
    // ------------------------------------------------------------
    // Image Generator 
    // ------------------------------------------------------------
    ImmediateGenerator #(.N(N)) cpu_immed_gen (
      .instr(instr),
      .immediate(immediate)
    );


    // ------------------------------------------------------------
    // ALU
    // ------------------------------------------------------------
    assign ALUInA = rdA;
    assign ALUInB = (ALUSrc == 1) ? immediate : rdB;

    ALU #(.N(N)) cpu_alu (
      .out(ALUOut),
      .zero(zero),
      .inA(ALUInA),
      .inB(ALUInB),
      .op(ALUControl)
    ); 

    // ------------------------------------------------------------
    // Data Memory
    //
    // Assumption:
    // Memory is word-addressed internally, so we use addr[11:2]
    // to select one of 1024 32-bit words.
    // ------------------------------------------------------------
    assign DMemIn = rdB;

    
    Memory cpu_DMem (
      .clock(clock),
      .ren(MemRead),
      .wen(MemWrite),
      .dout(DMemOut),
      .din(DMemIn),
      .addr(ALUOut) 
    );


    // ------------------------------------------------------------
    // Write-back path
    //
    // For R-format only:
    //   write-back data = ALUOut
    // ------------------------------------------------------------
    assign wRegData = (MemToReg == 1) ? DMemOut : ALUOut; 


    // ------------------------------------------------------------
    // Control Unit
    //
    //-------------------------------------------------------------
    Control control(//διόρθωση για φάση β

     .RegWrite(RegWrite),
     .MemRead(MemRead),
     .MemWrite(MemWrite),
     .MemToReg(MemToReg),
     .ALUControl(ALUControl),
     .ALUSrc(ALUSrc),
     .BranchEQ(BranchEQ),
     .BranchNEQ(BranchNEQ),
     .opcode(opcode),
     .funct3(funct3),
     .funct7(funct7)
    );

endmodule