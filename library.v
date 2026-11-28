
`include "constants.h"    // Header file with opcodes

`define tpd 1
`timescale 1ns/1ps

/********************  ALU module *********************/
module ALU #(parameter N = 32) (
    output reg [N-1:0] out,
    output             zero,
    input      [N-1:0] inA,
    input      [N-1:0] inB,
    input      [3:0]   op
);


// Combinational ALU, operation selected by op (codes in constants.h).
// zero = 1 when the result is 0 (used by beq/bne).
always @(*)begin
    case (op)
        `ALU_AND: out = inA & inB; /*bitwise and*/
        `ALU_OR : out = inA | inB; /*bitwise or*/
        `ALU_ADD: out = inA + inB; /*add*/
        `ALU_SUB: out = inA - inB; /*sub*/
        `ALU_SLT: out = ($signed(inA) < $signed(inB)) ? 1:0; /*set on less than*/
        `ALU_XOR: out= inA ^ inB;/*bitwise xor*/
        default: out = 32'd2026; /*NOP or unknown op: don't-care value*/
    endcase
end
assign zero = (out == 0);


endmodule


/********************  Register File module *********************/
// Writes happen on the negedge of clock.
// Async active-low reset clears all registers. x0 is never written.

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

    assign rdA = data[raA]; /*asynchronous read: rdA = x[raA]*/
    assign rdB = data[raB]; /*asynchronous read: rdB = x[raB]*/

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
    input         ren,
    input         wen,
    input  [31:0] addr,
    input  [31:0] din,
    output [31:0] dout
);

    reg [31:0] data [0:1023];

    wire [9:0] word_addr = addr[11:2];


// word_addr = addr[11:2]: byte address -> word index (divide by 4).
// Read is combinational, dout = x when not reading.
assign  dout =  (ren == 1'b1) && (wen == 1'b0) ? data[word_addr] : 32'bx ; //read memory

always @(negedge clock)begin
    if(ren == 1'b0 && wen == 1'b1)begin //write memory

        data[word_addr] <= din; 
    end

end

endmodule


/********************  Immediate Generator *********************/
// Supports formats: I (addi, lw, jalr), S (sw), SB (beq, bne).
// All immediates are sign-extended with $signed.
// SB: bit 0 is always 0, so the result is already a byte offset (no shift).

module ImmediateGenerator #(parameter N = 32) (
    output reg [N-1:0] immediate,
    input [31:0]       instr
);

wire [6:0] opcode = instr[6:0];

always @(*)begin
    case (opcode)
        `R_format: immediate = 1'b0;
        `I_format_ALU: immediate = $signed(instr[31:20]); //-I-Format
        `I_format_Loads: immediate =  $signed(instr[31:20]); //-I-Format
        `I_format_Jalr  : immediate = $signed(instr[31:20]); //-I-Format
        `S_format: immediate = $signed({instr[31:25],  instr[11:7]});  //-S-Format
        `SB_format  : immediate = $signed({instr[31], instr[7], instr[30:25], instr[11:8], 1'b0}); //-SB-Format
        default: immediate = 1'b0;
    endcase

end
endmodule

