module Control_Unit(
    input  [6:0] opcode,
    output reg   RegWrite, ALUSrc, MemRead, MemWrite,
    output reg   Branch, Jump, Jalr, Lui, Auipc
);
    always @(*) begin
        {RegWrite, ALUSrc, MemRead, MemWrite, Branch, Jump, Jalr, Lui, Auipc} = 9'd0;
        case (opcode)
            7'b0110011,                                              // R
            7'b0111011: RegWrite = 1;                                // R word
            7'b0010011,                                              // I
            7'b0011011: begin RegWrite = 1; ALUSrc = 1; end          // I word
            7'b0000011: begin RegWrite = 1; ALUSrc = 1; MemRead = 1; end
            7'b0100011: begin ALUSrc = 1; MemWrite = 1; end
            7'b1100011: Branch = 1;
            7'b1101111: begin RegWrite = 1; Jump = 1; end            // JAL
            7'b1100111: begin RegWrite = 1; Jump = 1; Jalr = 1; end  // JALR
            7'b0110111: begin RegWrite = 1; ALUSrc = 1; Lui = 1; end
            7'b0010111: begin RegWrite = 1; ALUSrc = 1; Auipc = 1; end
            default: ;                              // system, FP: NOP
        endcase
    end
endmodule
