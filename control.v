`include "constants.h"
`timescale 1ns/1ps

module Control (
      output reg RegWrite,  
      output reg [3:0] ALUControl,  
      input [6:0] opcode, 
      input [2:0] funct3,    
      input [6:0] funct7
);
           
// Write the code of the Control module here...
assign RegWrite = 1'b1;

always @(*)begin
    case(opcode)
    `R_format:
        if({funct7,funct3} == 10'b0000000_111)
            ALUControl = `ALU_AND;
        else if({funct7,funct3} == 10'b0000000_110)
            ALUControl = `ALU_OR;
        else if({funct7,funct3} == 10'b0000000_000)
            ALUControl = `ALU_ADD;
        else if({funct7,funct3} == 10'b0100000_000)
            ALUControl = `ALU_SUB;
        else if({funct7,funct3} == 10'b0000000_010)
            ALUControl = `ALU_SLT;
        else if({funct7,funct3} == 10'b0000000_100)
            ALUControl = `ALU_XOR;    
        else 
            ALUControl = `ALU_NOP;     
    default: ALUControl = `ALU_NOP;
    endcase

end
endmodule

