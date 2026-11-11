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


    // Place the code for the control module here 

endmodule
