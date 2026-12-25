module MEM_Stage(
    input         clk, reset, MemWrite, MemRead,
    input  [2:0]  funct3,
    input  [63:0] addr, store_data,
    output [63:0] Mem_Data_Out
);
    Data_Memory mem (.clk(clk), .reset(reset), .MemWrite(MemWrite), .MemRead(MemRead),
                     .funct3(funct3), .addr(addr), .write_data(store_data),
                     .read_data(Mem_Data_Out));
endmodule
