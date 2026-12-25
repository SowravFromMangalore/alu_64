module Reg_File(
    input         clk, reset, RegWrite,
    input  [4:0]  Rs1, Rs2, Rd,
    input  [63:0] Write_data,
    output [63:0] ReadData1, ReadData2
);
    reg [63:0] Registers [0:31];

    // reset loads your original starting values
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            Registers[0]  <= 0;   Registers[1]  <= 4;   Registers[2]  <= 2;   Registers[3]  <= 24;
            Registers[4]  <= 4;   Registers[5]  <= 1;   Registers[6]  <= 44;  Registers[7]  <= 4;
            Registers[8]  <= 2;   Registers[9]  <= 1;   Registers[10] <= 23;  Registers[11] <= 4;
            Registers[12] <= 90;  Registers[13] <= 10;  Registers[14] <= 20;  Registers[15] <= 30;
            Registers[16] <= 40;  Registers[17] <= 50;  Registers[18] <= 60;  Registers[19] <= 70;
            Registers[20] <= 80;  Registers[21] <= 80;  Registers[22] <= 90;  Registers[23] <= 70;
            Registers[24] <= 60;  Registers[25] <= 65;  Registers[26] <= 4;   Registers[27] <= 32;
            Registers[28] <= 12;  Registers[29] <= 34;  Registers[30] <= 5;   Registers[31] <= 10;
        end else if (RegWrite && Rd != 0)
            Registers[Rd] <= Write_data;
    end

    // x0 reads zero; a value being written this cycle is passed to the read
    assign ReadData1 = (Rs1 == 0) ? 64'd0 :
                       (RegWrite && Rd == Rs1) ? Write_data : Registers[Rs1];
    assign ReadData2 = (Rs2 == 0) ? 64'd0 :
                       (RegWrite && Rd == Rs2) ? Write_data : Registers[Rs2];
endmodule
