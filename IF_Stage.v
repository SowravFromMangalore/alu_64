module IF_Stage(
    input         clk, reset, stall, redirect,
    input  [63:0] target,
    output [31:0] instruction,
    output [63:0] PC_out
);
    wire [63:0] next_PC = redirect ? target :
                          stall    ? PC_out : PC_out + 64'd4;

    Program_Counter PC (.clk(clk), .reset(reset), .PC_in(next_PC), .PC_out(PC_out));
    Instruction_Mem Inst_Mem (.addr(PC_out), .instruction(instruction));
endmodule
