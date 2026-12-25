module Hazard(
    input  [4:0] rs1_ID, rs2_ID, rs1_EX, rs2_EX,
    input  [4:0] rd_EX, rd_MEM, rd_WB,
    input        MemRead_EX, RegWrite_MEM, RegWrite_WB,
    output       stall,
    output [1:0] ForwardA, ForwardB
);
    // load-use: wait one cycle
    assign stall = MemRead_EX && rd_EX != 0 && (rd_EX == rs1_ID || rd_EX == rs2_ID);

    // newest result (MEM) has priority over WB
    assign ForwardA = (RegWrite_MEM && rd_MEM != 0 && rd_MEM == rs1_EX) ? 2'b10 :
                      (RegWrite_WB  && rd_WB  != 0 && rd_WB  == rs1_EX) ? 2'b01 : 2'b00;
    assign ForwardB = (RegWrite_MEM && rd_MEM != 0 && rd_MEM == rs2_EX) ? 2'b10 :
                      (RegWrite_WB  && rd_WB  != 0 && rd_WB  == rs2_EX) ? 2'b01 : 2'b00;
endmodule
