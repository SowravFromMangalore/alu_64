module ALU_Control(
    input      [6:0] opcode,
    input      [2:0] funct3,
    input      [6:0] funct7,
    output reg [3:0] ALU_Control,
    output           word_op
);
    assign word_op = (opcode == 7'b0111011) || (opcode == 7'b0011011);

    always @(*) begin
        case (opcode)
            7'b0110011, 7'b0111011:                              // R, R word
                case ({funct7, funct3})
                    10'b0000000_000: ALU_Control = 4'b0010;      // add
                    10'b0100000_000: ALU_Control = 4'b0110;      // sub
                    10'b0000000_001: ALU_Control = 4'b0100;      // sll
                    10'b0000000_010: ALU_Control = 4'b1000;      // slt
                    10'b0000000_011: ALU_Control = 4'b1001;      // sltu
                    10'b0000000_100: ALU_Control = 4'b0011;      // xor
                    10'b0000000_101: ALU_Control = 4'b0101;      // srl
                    10'b0100000_101: ALU_Control = 4'b0111;      // sra
                    10'b0000000_110: ALU_Control = 4'b0001;      // or
                    10'b0000000_111: ALU_Control = 4'b0000;      // and
                    default:         ALU_Control = 4'b1111;
                endcase
            7'b0010011, 7'b0011011:                              // I, I word
                case (funct3)
                    3'b000: ALU_Control = 4'b0010;
                    3'b001: ALU_Control = 4'b0100;
                    3'b010: ALU_Control = 4'b1000;
                    3'b011: ALU_Control = 4'b1001;
                    3'b100: ALU_Control = 4'b0011;
                    // bit 25 is part of the shift amount on RV64
                    3'b101: ALU_Control = funct7[5] ? 4'b0111 : 4'b0101;
                    3'b110: ALU_Control = 4'b0001;
                    3'b111: ALU_Control = 4'b0000;
                endcase
            default: ALU_Control = 4'b0010;                      // address, LUI, AUIPC
        endcase
    end
endmodule
