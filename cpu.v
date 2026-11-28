`include "constants.h"    // Header file with opcodes
`timescale 1ns/1ps

/*  Single-cycle RISC-V CPU: R-format (add, sub, and, or, slt, xor), addi, lw, sw, beq, bne */
//  It contains both the Datapath and the Control Unit

module CPU #(parameter N = 32) (
      input wire clock, 
      input wire reset);

reg [31:0] PC;
 
  // ------------------------------------------------------------
  // Program Counter
  // Async active-low reset -> PC = 0, otherwise PC = PC + PCIncr on posedge
  // ------------------------------------------------------------

      always @(negedge reset or posedge clock)begin
            if(reset == 1'b0) begin
            PC <= 32'h00000000;
            end
            else  
                  PC <= PC + PCIncr;
      end

  // ------------------------------------------------------------
  // Branch decision and next-PC increment
  //   beq: taken if zero = 1, bne: taken if zero = 0
  //   PCIncr = immediate if taken, else 4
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
    // Immediate Generator
    // Builds the sign-extended immediate (I, S, SB formats)
    // ------------------------------------------------------------
    ImmediateGenerator #(.N(N)) cpu_immed_gen (
      .instr(instr),
      .immediate(immediate)
    );


    // ------------------------------------------------------------
    // ALU
    // inA = rs1, inB = rs2 or immediate (selected by ALUSrc)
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
    // lw: MemRead = 1, sw: MemWrite = 1 (data to store = rs2)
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
    // MemToReg = 1 (lw):   write-back data = DMemOut
    // MemToReg = 0 (other): write-back data = ALUOut
    // ------------------------------------------------------------
    assign wRegData = (MemToReg == 1) ? DMemOut : ALUOut; 


    // ------------------------------------------------------------
    // Control Unit
    // Decodes opcode/funct3/funct7 into the control signals
    //-------------------------------------------------------------
    Control control(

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