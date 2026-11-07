   
// Instructions Opcodes: instr[6:0]
    `define R_format           7'b0110011
    `define I_format_ALU       7'b0010011
    `define I_format_Loads     7'b0000011
    `define I_format_Jalr      7'b1100111
    `define S_format           7'b0100011
    `define SB_format          7'b1100011
    `define U_format           7'b0110111
    `define UJ_format          7'b1101111

// ALUControl: control inputs for the ALU
    `define ALU_NOP  4'b0000
    `define ALU_AND  4'b0000
    `define ALU_OR   4'b0001
    `define ALU_ADD  4'b0010
    `define ALU_SUB  4'b0110
    `define ALU_SLT  4'b0111
    `define ALU_XOR  4'b1111
