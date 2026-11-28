`include "constants.h"
`timescale 1ns/1ps

module Control (
      output reg RegWrite,  
      output reg MemRead,
      output reg MemWrite,
      output reg MemToReg,
      output reg BranchEQ,
      output reg BranchNEQ,
      output reg ALUSrc,
      output reg [3:0] ALUControl,  

      input [6:0] opcode, 
      input [2:0] funct3,    
      input [6:0] funct7
);

    // Main decoder: one case per instruction format.
    // Every branch assigns all 8 outputs (no latches).
always @(*)begin
    case(opcode)
    `R_format: begin
        ALUSrc = 1'b0;
        MemRead = 1'b0;
        MemWrite = 1'b0;
        BranchEQ = 1'b0;
        BranchNEQ = 1'b0;
        MemToReg = 1'b0;
        
        if({funct7,funct3} == 10'b0000000_111)begin
            ALUControl = `ALU_AND;
            RegWrite = 1'b1;
        end
        else if({funct7,funct3} == 10'b0000000_110)begin
            ALUControl = `ALU_OR;
            RegWrite = 1'b1;
        end
        else if({funct7,funct3} == 10'b0000000_000)begin
            ALUControl = `ALU_ADD;
            RegWrite = 1'b1;
        end
        else if({funct7,funct3} == 10'b0100000_000)begin
            ALUControl = `ALU_SUB;
            RegWrite = 1'b1;
        end
        else if({funct7,funct3} == 10'b0000000_010)begin
            ALUControl = `ALU_SLT;
            RegWrite = 1'b1;
        end
        else if({funct7,funct3} == 10'b0000000_100)begin
            ALUControl = `ALU_XOR;
            RegWrite = 1'b1;
        end
        else begin
            ALUControl = `ALU_NOP;
            RegWrite = 1'b0;
        end
    end
    `I_format_ALU: begin
        RegWrite = 1'b1;
        ALUSrc = 1'b1;
        MemRead = 1'b0;
        MemWrite = 1'b0;
        BranchEQ = 1'b0;
        BranchNEQ = 1'b0;
        MemToReg = 1'b0;

        if(funct3 == 3'b000)begin
            ALUControl = `ALU_ADD;
        end
        else begin
            ALUControl = `ALU_NOP;
        end
    end
    `I_format_Loads: begin
        RegWrite = 1'b1;
        ALUSrc = 1'b1;
        MemRead = 1'b1;
        MemWrite = 1'b0;
        MemToReg = 1'b1;
        BranchEQ = 1'b0;
        BranchNEQ = 1'b0;
        if(funct3 == 3'b010)begin
            ALUControl = `ALU_ADD;
        end
        else begin
            ALUControl = `ALU_NOP;
        end
    end
    `S_format: begin
        RegWrite = 1'b0;
        ALUSrc = 1'b1;
        MemRead = 1'b0;
        MemWrite = 1'b1;
        MemToReg = 1'b0;
        BranchEQ = 1'b0;
        BranchNEQ = 1'b0;
        if(funct3 == 3'b010)begin
            ALUControl = `ALU_ADD;
        end
        else begin
            ALUControl = `ALU_NOP;
        end
    end
    `SB_format:begin    
        RegWrite = 1'b0;
        ALUSrc = 1'b0;
        MemRead = 1'b0;
        MemWrite = 1'b0;
        MemToReg = 1'b0;
        if(funct3 == 3'b000)begin
            ALUControl = `ALU_SUB;
            BranchEQ = 1'b1;
            BranchNEQ = 1'b0;
        end
        else if(funct3 == 3'b001)begin
            ALUControl = `ALU_SUB;
            BranchEQ = 1'b0;
            BranchNEQ = 1'b1;
        end
        else begin
            ALUControl = `ALU_NOP;
            BranchEQ = 1'b0;
            BranchNEQ = 1'b0;
        end        
    end
    default: begin
        ALUControl = `ALU_NOP;
        RegWrite = 1'b0;
        ALUSrc = 1'b0;
        MemRead = 1'b0;
        MemWrite = 1'b0;
        BranchEQ = 1'b0;
        BranchNEQ = 1'b0;
        MemToReg = 1'b0;
    end
    endcase

end

endmodule
