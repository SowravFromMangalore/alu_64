module ID_Stage(
    input         clk, reset,
    input  [31:0] instruction,
    input         RegWrite_WB,
    input  [4:0]  rd_WB,
    input  [63:0] Result_WB,
    output [63:0] ImmExt, ReadData1, ReadData2,
    output [3:0]  ALU_Control,
    output        word_op,
    output        RegWrite, ALUSrc, MemRead, MemWrite,
    output        Branch, Jump, Jalr, Lui, Auipc
);
    wire reg_write;

    Control_Unit ctrl_unit (
        .opcode(instruction[6:0]), .RegWrite(reg_write), .ALUSrc(ALUSrc),
        .MemRead(MemRead), .MemWrite(MemWrite), .Branch(Branch), .Jump(Jump),
        .Jalr(Jalr), .Lui(Lui), .Auipc(Auipc));

    Reg_File reg_file (
        .clk(clk), .reset(reset), .RegWrite(RegWrite_WB),
        .Rs1(instruction[19:15]), .Rs2(instruction[24:20]), .Rd(rd_WB),
        .Write_data(Result_WB), .ReadData1(ReadData1), .ReadData2(ReadData2));

    ImmGen imm_gen (.instruction(instruction), .ImmExt(ImmExt));

    ALU_Control alu_ctrl (
        .opcode(instruction[6:0]), .funct3(instruction[14:12]),
        .funct7(instruction[31:25]), .ALU_Control(ALU_Control), .word_op(word_op));

    assign RegWrite = reg_write && (ALU_Control != 4'b1111);    // ignore unknown ops
endmodule
