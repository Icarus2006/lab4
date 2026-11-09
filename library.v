
`include "constants.h"    // Header file with opcodes

`define tpd 1
`timescale 1ns/1ps

/********************  ALU module *********************/
module ALU #(parameter N = 32) (
    output reg [N-1:0] out,
    output             zero,
    input      [N-1:0] inA,
    input      [N-1:0] inB,
    input      [6:0]   op
);


// Write the code of the ALU module here...
always @(*)begin
    case (op)
        `ALU_AND: out = inA & inB; /*bitwise and*/
        `ALU_OR : out = inA | inB; /*bitwise or*/
        `ALU_ADD: out = inA + inB; /*add*/
        `ALU_SUB: out = inA - inB; /*sub*/
        `ALU_SLT: out = ($signed(inA) < $signed(inB)) ? 1:0; /*set on less than*/
        `ALU_XOR: out= inA ^ inB;/*bitwise xor*/
        default: out = 32'd2026; /*base, dont care*/
    endcase
end
assign zero = (out == 0);


endmodule


/********************  Register File module *********************/
// Writes happen on the negedge of clock.

module RegFile #(parameter N = 32) (
    input         clock,
    input         reset,
    input  [4:0]  raA,
    input  [4:0]  raB,
    input  [4:0]  wa,
    input         wen,
    input  [N-1:0] wd,
    output [N-1:0] rdA,
    output [N-1:0] rdB
);

    integer i;
    reg [31:0] data [N-1:0];

    assign rdA = data[raA]; /*giving the value of an address*/
    assign rdB = data[raB];

    always @(negedge clock or negedge reset)begin 
        if(reset == 1'b0)begin
            for(i=0; i< 32; i = i+1)begin
                data[i] <= 32'b0;
            end
        end
        else if((wen == 1'b1) && (wa != 5'b0))begin
        data[wa] <= wd;
        end
    end

endmodule



/********************  Memory module *********************/
// 1024-word memory, 32 bits per word.
// Byte addressing.
// Read : ren = 1, wen = 0, address addr, output dout.
// Write: wen = 1, ren = 0, address addr, input din.
// Writes happen on the negedge of clock.

module Memory (
    input         clock,
    input         reset,
    input         ren,
    input         wen,
    input  [31:0] addr,
    input  [31:0] din,
    output [31:0] dout
);

    reg [31:0] data [0:1023];

    wire [9:0] word_addr = addr[11:2];


// Write the code of the Memory module here...
assign  dout =  (ren == 1'b1) && (wen == 1'b0) ? data[word_addr] : 32'bx ; //read memory

always @(negedge clock)begin
    if(ren == 1'b0 && wen == 1'b1)begin //write memory

        data[word_addr] <= din; 
    end

end

endmodule

/*#####-Control Unit-#####*/

module Control_Unit (
    input [6:0] opcode,
    input [14:12] funct3,
    input [31:25] funct7,
    output RegWrite,
    output reg [7:0] ALUControl
);

assign RegWrite = 1'b1;

always @(*)begin
    case(opcode)
    `R_format:b0000000_111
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


/********************  Immediate Generator *********************/
// It covers all formats : I, S, SB, U, UJ 

module ImmediateGenerator #(parameter N = 32) (
    output reg [N-1:0] immediate,
    input [31:0]       instr
);

wire [6:0] opcode = instr[6:0];

// Write the code of the Immediate Generator here...

endmodule

