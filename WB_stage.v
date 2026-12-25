module WB_Stage(
    input  [63:0] ALU_result, Mem_Data,
    input         MemtoReg,
    output [63:0] WriteBack_Data
);
    assign WriteBack_Data = MemtoReg ? Mem_Data : ALU_result;
endmodule
