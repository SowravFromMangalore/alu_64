module EX_Stage(
    input  [63:0] ReadData1, ReadData2, ImmExt, PC_in,
    input  [3:0]  ALU_Control,
    input  [2:0]  funct3,
    input         word_op, ALUSrc, Branch, Jump, Jalr, Lui, Auipc,
    input  [1:0]  ForwardA, ForwardB,
    input  [63:0] MEM_result, WB_result,
    output [63:0] result, store_data, target,
    output        redirect
);
    wire [63:0] rs1 = (ForwardA == 2'b10) ? MEM_result :
                      (ForwardA == 2'b01) ? WB_result : ReadData1;
    wire [63:0] rs2 = (ForwardB == 2'b10) ? MEM_result :
                      (ForwardB == 2'b01) ? WB_result : ReadData2;

    wire [63:0] A = Lui ? 64'd0 : Auipc ? PC_in : rs1;
    wire [63:0] B = ALUSrc ? ImmExt : rs2;
    wire [63:0] alu_out;
    wire        cond;

    ALU_Unit alu (.A(A), .B(B), .ALU_Control(ALU_Control), .word_op(word_op),
                  .ALU_Result(alu_out));
    ALU_Branch cmp (.A(rs1), .B(rs2), .funct3(funct3), .branch_taken(cond));

    assign store_data = rs2;
    assign result     = Jump ? PC_in + 64'd4 : alu_out;          // link address
    assign target     = Jalr ? ((rs1 + ImmExt) & ~64'd1) : PC_in + ImmExt;
    assign redirect   = Jump | (Branch & cond);
endmodule
