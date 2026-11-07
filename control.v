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

endmodule
